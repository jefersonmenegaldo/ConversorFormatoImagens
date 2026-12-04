unit uBgRemove;

{ Remocao de fundo usando o modelo U2Net (ONNX, licenca Apache 2.0) via
  uOnnxRuntime.pas. O fundo detectado e substituido por branco, usando a
  mascara de saliencia (0..1) como alpha para um blend suave nas bordas,
  em vez de um corte binario.

  Requer, ao lado do executavel:
    - onnxruntime.dll   (redist\win64, mesma pasta do .exe)
    - models\u2net.onnx (modelo de segmentacao) }

interface

uses
  System.SysUtils, System.IOUtils, System.Math, Vcl.Graphics, uOnnxRuntime;

const
  BG_MODEL_INPUT_SIZE = 320; // resolucao de entrada/saida do U2Net

function IsBgRemoveAvailable: Boolean;
function BgModelPath: string;

procedure RemoveBackgroundToWhite(Src: TBitmap; Dest: TBitmap);

implementation

function BgModelPath: string;
begin
  Result := TPath.Combine(ExtractFilePath(ParamStr(0)), 'models\u2net.onnx');
end;

function IsBgRemoveAvailable: Boolean;
begin
  Result := IsOnnxRuntimeAvailable and TFile.Exists(BgModelPath);
end;

{ Redimensiona Src (qualquer tamanho) para um buffer float32 NCHW 1x3x320x320,
  normalizado para a faixa [0,1] (normalizacao usada no treinamento original
  do U2Net - mean=0, std=1 sobre pixels 0..1). }
procedure BitmapToTensor(Src: TBitmap; out Tensor: TArray<Single>);
var
  Resized: TBitmap;
  X, Y: Integer;
  Row: PByte;
  R, G, B: Byte;
  PlaneSize: Integer;
begin
  Resized := TBitmap.Create;
  try
    Resized.PixelFormat := pf24bit;
    Resized.SetSize(BG_MODEL_INPUT_SIZE, BG_MODEL_INPUT_SIZE);
    Resized.Canvas.StretchDraw(Rect(0, 0, BG_MODEL_INPUT_SIZE, BG_MODEL_INPUT_SIZE), Src);

    PlaneSize := BG_MODEL_INPUT_SIZE * BG_MODEL_INPUT_SIZE;
    SetLength(Tensor, 3 * PlaneSize);

    for Y := 0 to BG_MODEL_INPUT_SIZE - 1 do
    begin
      Row := Resized.ScanLine[Y];
      for X := 0 to BG_MODEL_INPUT_SIZE - 1 do
      begin
        B := Row[X * 3 + 0];
        G := Row[X * 3 + 1];
        R := Row[X * 3 + 2];
        { NCHW: canal R, depois G, depois B, cada um W*H contiguo }
        Tensor[0 * PlaneSize + Y * BG_MODEL_INPUT_SIZE + X] := R / 255.0;
        Tensor[1 * PlaneSize + Y * BG_MODEL_INPUT_SIZE + X] := G / 255.0;
        Tensor[2 * PlaneSize + Y * BG_MODEL_INPUT_SIZE + X] := B / 255.0;
      end;
    end;
  finally
    Resized.Free;
  end;
end;

{ Amostra a mascara 320x320 (valores 0..1) na posicao (X,Y) do bitmap
  original (NormX/NormY em 0..1), com interpolacao bilinear. }
function SampleMask(const Mask: TArray<Single>; NormX, NormY: Double): Single;
var
  FX, FY: Double;
  X0, Y0, X1, Y1: Integer;
  TX, TY: Double;
  V00, V10, V01, V11: Single;
begin
  FX := NormX * (BG_MODEL_INPUT_SIZE - 1);
  FY := NormY * (BG_MODEL_INPUT_SIZE - 1);
  X0 := Trunc(FX);
  Y0 := Trunc(FY);
  X1 := Min(X0 + 1, BG_MODEL_INPUT_SIZE - 1);
  Y1 := Min(Y0 + 1, BG_MODEL_INPUT_SIZE - 1);
  TX := FX - X0;
  TY := FY - Y0;

  V00 := Mask[Y0 * BG_MODEL_INPUT_SIZE + X0];
  V10 := Mask[Y0 * BG_MODEL_INPUT_SIZE + X1];
  V01 := Mask[Y1 * BG_MODEL_INPUT_SIZE + X0];
  V11 := Mask[Y1 * BG_MODEL_INPUT_SIZE + X1];

  Result := V00 * (1 - TX) * (1 - TY) + V10 * TX * (1 - TY) +
            V01 * (1 - TX) * TY + V11 * TX * TY;
end;

procedure RemoveBackgroundToWhite(Src: TBitmap; Dest: TBitmap);
var
  Session: TOnnxSession;
  Tensor: TArray<Single>;
  InputShape: TArray<Int64>;
  Mask: TArray<Single>;
  OutputShape: TArray<Int64>;
  MinV, MaxV, Range: Single;
  I: Integer;
  X, Y: Integer;
  SrcBmp: TBitmap;
  SrcRow, DstRow: PByte;
  Alpha: Single;
  SrcB, SrcG, SrcR: Byte;
begin
  if not IsBgRemoveAvailable then
    raise EOnnxError.Create('Remocao de fundo indisponivel: onnxruntime.dll ou models\u2net.onnx nao encontrados.');

  BitmapToTensor(Src, Tensor);
  InputShape := [1, 3, BG_MODEL_INPUT_SIZE, BG_MODEL_INPUT_SIZE];

  Session := TOnnxSession.Create(BgModelPath);
  try
    Session.Run(Tensor, InputShape, Mask, OutputShape);
  finally
    Session.Free;
  end;

  if Length(Mask) <> BG_MODEL_INPUT_SIZE * BG_MODEL_INPUT_SIZE then
    raise EOnnxError.CreateFmt(
      'Saida inesperada do modelo de remocao de fundo (%d elementos, esperado %d).',
      [Length(Mask), BG_MODEL_INPUT_SIZE * BG_MODEL_INPUT_SIZE]);

  { Normaliza a mascara para 0..1 (o U2Net produz valores de saliencia que
    podem nao estar perfeitamente limitados a essa faixa). }
  MinV := Mask[0];
  MaxV := Mask[0];
  for I := 1 to High(Mask) do
  begin
    if Mask[I] < MinV then MinV := Mask[I];
    if Mask[I] > MaxV then MaxV := Mask[I];
  end;
  Range := MaxV - MinV;
  if Range < 1E-6 then
    Range := 1;
  for I := 0 to High(Mask) do
    Mask[I] := (Mask[I] - MinV) / Range;

  SrcBmp := TBitmap.Create;
  try
    SrcBmp.Assign(Src);
    SrcBmp.PixelFormat := pf24bit;

    Dest.PixelFormat := pf24bit;
    Dest.SetSize(SrcBmp.Width, SrcBmp.Height);

    for Y := 0 to SrcBmp.Height - 1 do
    begin
      SrcRow := SrcBmp.ScanLine[Y];
      DstRow := Dest.ScanLine[Y];
      for X := 0 to SrcBmp.Width - 1 do
      begin
        Alpha := SampleMask(Mask, X / Max(SrcBmp.Width - 1, 1), Y / Max(SrcBmp.Height - 1, 1));
        if Alpha < 0 then Alpha := 0;
        if Alpha > 1 then Alpha := 1;

        SrcB := SrcRow[X * 3 + 0];
        SrcG := SrcRow[X * 3 + 1];
        SrcR := SrcRow[X * 3 + 2];

        DstRow[X * 3 + 0] := Round(SrcB * Alpha + 255 * (1 - Alpha));
        DstRow[X * 3 + 1] := Round(SrcG * Alpha + 255 * (1 - Alpha));
        DstRow[X * 3 + 2] := Round(SrcR * Alpha + 255 * (1 - Alpha));
      end;
    end;
  finally
    SrcBmp.Free;
  end;
end;

end.
