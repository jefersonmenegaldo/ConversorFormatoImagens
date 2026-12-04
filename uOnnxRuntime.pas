unit uOnnxRuntime;

{ Binding minimo da C API do ONNX Runtime (onnxruntime.dll), cobrindo apenas
  o que e necessario para rodar um modelo com 1 entrada / 1 saida, tensor
  float32 (uso: uBgRemove.pas / modelo U2Net).

  A C API do ONNX Runtime e exposta atraves de uma struct de ponteiros de
  funcao (OrtApi), obtida via OrtGetApiBase (unico simbolo exportado
  diretamente pela DLL). A ordem dos campos dentro de OrtApi e estavel:
  a Microsoft so acrescenta novos campos no final da struct entre versoes,
  nunca reordena ou remove os existentes (garantia de compatibilidade ABI).
  Por isso, mesmo nao implementando 100% da struct, os campos aqui
  declarados (CreateEnv, CreateSession, Run, etc.) ficam nos offsets
  corretos desde que a lista comece do primeiro campo e nao "pule" nenhum.

  IMPORTANTE: se ao testar houver falha/crash dentro de alguma chamada da
  OrtApi, o motivo mais provavel e um desalinhamento desta struct com a
  versao real do onnxruntime.dll distribuido - validar contra o arquivo
  oficial "onnxruntime_c_api.h" da versao embutida em redist\win64. }

interface

uses
  Winapi.Windows, System.SysUtils;

type
  EOnnxError = class(Exception);

  POrtEnv = Pointer;
  POrtStatus = Pointer;
  POrtSessionOptions = Pointer;
  POrtSession = Pointer;
  POrtMemoryInfo = Pointer;
  POrtValue = Pointer;
  POrtTypeInfo = Pointer;
  POrtTensorTypeAndShapeInfo = Pointer;
  POrtRunOptions = Pointer;
  POrtAllocator = Pointer;
  POrtCustomOpDomain = Pointer;
  POrtKernelInfo = Pointer;
  POrtKernelContext = Pointer;

  TOrtLoggingLevel = (ORT_LOGGING_LEVEL_VERBOSE, ORT_LOGGING_LEVEL_INFO,
    ORT_LOGGING_LEVEL_WARNING, ORT_LOGGING_LEVEL_ERROR, ORT_LOGGING_LEVEL_FATAL);

  TOrtErrorCode = Integer;

  { Apenas o prefixo da struct OrtApi, na ordem oficial, cobrindo tudo que
    e usado por este binding (e os campos anteriores, como placeholders,
    para manter os offsets corretos). }
  TOrtApi = record
    CreateStatus: function(code: TOrtErrorCode; const msg: PAnsiChar): POrtStatus; cdecl;
    GetErrorCode: function(status: POrtStatus): TOrtErrorCode; cdecl;
    GetErrorMessage: function(status: POrtStatus): PAnsiChar; cdecl;

    CreateEnv: function(logSeverityLevel: TOrtLoggingLevel; const logid: PAnsiChar;
      out outp: POrtEnv): POrtStatus; cdecl;
    CreateEnvWithCustomLogger: Pointer;
    EnableTelemetryEvents: Pointer;
    DisableTelemetryEvents: Pointer;

    CreateSession: function(env: POrtEnv; const model_path: PWideChar;
      options: POrtSessionOptions; out outp: POrtSession): POrtStatus; cdecl;
    CreateSessionFromArray: Pointer;
    Run: function(session: POrtSession; run_options: POrtRunOptions;
      const input_names: PPAnsiChar; const inputs: PPointer; input_len: NativeUInt;
      const output_names: PPAnsiChar; output_names_len: NativeUInt;
      outputs: PPointer): POrtStatus; cdecl;

    CreateSessionOptions: function(out options: POrtSessionOptions): POrtStatus; cdecl;
    SetOptimizedModelFilePath: Pointer;
    CloneSessionOptions: Pointer;
    SetSessionExecutionMode: Pointer;
    EnableProfiling: Pointer;
    DisableProfiling: Pointer;
    EnableMemPattern: Pointer;
    DisableMemPattern: Pointer;
    EnableCpuMemArena: Pointer;
    DisableCpuMemArena: Pointer;
    SetSessionLogId: Pointer;
    SetSessionLogVerbosityLevel: Pointer;
    SetSessionLogSeverityLevel: Pointer;
    SetSessionGraphOptimizationLevel: Pointer;
    SetIntraOpNumThreads: function(options: POrtSessionOptions; intra_op_num_threads: Integer): POrtStatus; cdecl;
    SetInterOpNumThreads: Pointer;

    CreateCustomOpDomain: Pointer;
    CustomOpDomain_Add: Pointer;
    AddCustomOpDomain: Pointer;
    RegisterCustomOpsLibrary: Pointer;

    SessionGetInputCount: function(session: POrtSession; out outp: NativeUInt): POrtStatus; cdecl;
    SessionGetOutputCount: function(session: POrtSession; out outp: NativeUInt): POrtStatus; cdecl;
    SessionGetOverridableInitializerCount: Pointer;
    SessionGetInputTypeInfo: Pointer;
    SessionGetOutputTypeInfo: Pointer;
    SessionGetOverridableInitializerTypeInfo: Pointer;
    SessionGetInputName: function(session: POrtSession; index: NativeUInt;
      allocator: POrtAllocator; out value: PAnsiChar): POrtStatus; cdecl;
    SessionGetOutputName: function(session: POrtSession; index: NativeUInt;
      allocator: POrtAllocator; out value: PAnsiChar): POrtStatus; cdecl;
    SessionGetOverridableInitializerName: Pointer;

    CreateRunOptions: function(out outp: POrtRunOptions): POrtStatus; cdecl;
    RunOptionsSetRunLogVerbosityLevel: Pointer;
    RunOptionsSetRunLogSeverityLevel: Pointer;
    RunOptionsSetRunTag: Pointer;
    RunOptionsGetRunLogVerbosityLevel: Pointer;
    RunOptionsGetRunLogSeverityLevel: Pointer;
    RunOptionsGetRunTag: Pointer;
    RunOptionsSetTerminate: Pointer;
    RunOptionsUnsetTerminate: Pointer;

    CreateTensorAsOrtValue: Pointer;
    CreateTensorWithDataAsOrtValue: function(info: POrtMemoryInfo; p_data: Pointer;
      p_data_len: NativeUInt; const shape: PInt64; shape_len: NativeUInt;
      ttype: Integer; out outp: POrtValue): POrtStatus; cdecl;
    IsTensor: Pointer;
    GetTensorMutableData: function(value: POrtValue; out outp: Pointer): POrtStatus; cdecl;
    FillStringTensor: Pointer;
    GetStringTensorDataLength: Pointer;
    GetStringTensorContent: Pointer;

    CastTypeInfoToTensorInfo: Pointer;
    GetOnnxTypeFromTypeInfo: Pointer;
    CreateTensorTypeAndShapeInfo: Pointer;
    SetTensorElementType: Pointer;
    SetDimensions: Pointer;
    GetTensorElementType: Pointer;
    GetDimensionsCount: Pointer;
    GetDimensions: Pointer;
    GetSymbolicDimensions: Pointer;
    GetTensorShapeElementCount: function(info: POrtTensorTypeAndShapeInfo; out outp: NativeUInt): POrtStatus; cdecl;
    GetTensorTypeAndShape: function(value: POrtValue; out outp: POrtTensorTypeAndShapeInfo): POrtStatus; cdecl;
    GetTypeInfo: Pointer;
    GetValueType: Pointer;

    CreateMemoryInfo: Pointer;
    CreateCpuMemoryInfo: function(allocator_type: Integer; mem_type: Integer;
      out outp: POrtMemoryInfo): POrtStatus; cdecl;
    CompareMemoryInfo: Pointer;
    MemoryInfoGetName: Pointer;
    MemoryInfoGetId: Pointer;
    MemoryInfoGetMemType: Pointer;
    MemoryInfoGetType: Pointer;

    AllocatorAlloc: Pointer;
    AllocatorFree: Pointer;
    AllocatorGetInfo: Pointer;
    GetAllocatorWithDefaultOptions: function(out outp: POrtAllocator): POrtStatus; cdecl;
    AddFreeDimensionOverride: Pointer;

    GetValue: Pointer;
    GetValueCount: Pointer;
    CreateValue: Pointer;
    CreateOpaqueValue: Pointer;
    GetOpaqueValue: Pointer;

    KernelInfoGetAttribute_float: Pointer;
    KernelInfoGetAttribute_int64: Pointer;
    KernelInfoGetAttribute_string: Pointer;
    KernelContext_GetInputCount: Pointer;
    KernelContext_GetOutputCount: Pointer;
    KernelContext_GetInput: Pointer;
    KernelContext_GetOutput: Pointer;

    ReleaseEnv: procedure(input: POrtEnv); cdecl;
    ReleaseStatus: procedure(input: POrtStatus); cdecl;
    ReleaseMemoryInfo: procedure(input: POrtMemoryInfo); cdecl;
    ReleaseSession: procedure(input: POrtSession); cdecl;
    ReleaseValue: procedure(input: POrtValue); cdecl;
    ReleaseRunOptions: procedure(input: POrtRunOptions); cdecl;
    ReleaseTypeInfo: procedure(input: POrtTypeInfo); cdecl;
    ReleaseTensorTypeAndShapeInfo: procedure(input: POrtTensorTypeAndShapeInfo); cdecl;
    ReleaseSessionOptions: procedure(input: POrtSessionOptions); cdecl;
    ReleaseCustomOpDomain: Pointer;
  end;
  POrtApi = ^TOrtApi;

  TOrtApiBase = record
    GetApi: function(version: Cardinal): POrtApi; cdecl;
    GetVersionString: function: PAnsiChar; cdecl;
  end;
  POrtApiBase = ^TOrtApiBase;

const
  ORT_API_VERSION = 16;
  ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT = 1;
  OrtDeviceAllocatorVal = 0;
  OrtMemTypeDefaultVal = 0;

function OrtGetApiBase: POrtApiBase; cdecl; external 'onnxruntime.dll';

function IsOnnxRuntimeAvailable: Boolean;

type
  { Sessao de alto nivel: 1 entrada / 1 saida, tensores float32 NCHW. }
  TOnnxSession = class
  private
    FApi: POrtApi;
    FEnv: POrtEnv;
    FSession: POrtSession;
    FMemInfo: POrtMemoryInfo;
    FInputName: PAnsiChar;
    FOutputName: PAnsiChar;
    FAllocator: POrtAllocator;
    procedure CheckStatus(Status: POrtStatus);
  public
    constructor Create(const ModelPath: string);
    destructor Destroy; override;
    { Input em NCHW (N=1). Output: buffer plano com os mesmos elementos
      descritos por OutputShape (produto das dimensoes). }
    procedure Run(const Input: TArray<Single>; const InputShape: TArray<Int64>;
      out Output: TArray<Single>; out OutputShape: TArray<Int64>);
  end;

implementation

uses
  System.IOUtils, System.Math;

function IsOnnxRuntimeAvailable: Boolean;
var
  Handle: HMODULE;
begin
  Handle := LoadLibrary('onnxruntime.dll');
  Result := Handle <> 0;
  if Result then
    FreeLibrary(Handle);
end;

{ TOnnxSession }

procedure TOnnxSession.CheckStatus(Status: POrtStatus);
var
  Msg: string;
begin
  if Status = nil then
    Exit;
  try
    Msg := string(UTF8String(AnsiString(FApi.GetErrorMessage(Status))));
  finally
    FApi.ReleaseStatus(Status);
  end;
  raise EOnnxError.CreateFmt('Erro no ONNX Runtime: %s', [Msg]);
end;

constructor TOnnxSession.Create(const ModelPath: string);
var
  ApiBase: POrtApiBase;
  Options: POrtSessionOptions;
begin
  inherited Create;

  if not TFile.Exists(ModelPath) then
    raise EOnnxError.CreateFmt('Modelo nao encontrado: %s', [ModelPath]);

  ApiBase := OrtGetApiBase;
  if ApiBase = nil then
    raise EOnnxError.Create('Nao foi possivel inicializar o ONNX Runtime (OrtGetApiBase).');

  FApi := ApiBase.GetApi(ORT_API_VERSION);
  if FApi = nil then
    raise EOnnxError.Create('Versao da OrtApi incompativel com onnxruntime.dll instalado.');

  CheckStatus(FApi.CreateEnv(ORT_LOGGING_LEVEL_WARNING, 'ConversorDeImagens', FEnv));
  CheckStatus(FApi.CreateSessionOptions(Options));
  try
    CheckStatus(FApi.SetIntraOpNumThreads(Options, 1));
    CheckStatus(FApi.CreateSession(FEnv, PWideChar(ModelPath), Options, FSession));
  finally
    FApi.ReleaseSessionOptions(Options);
  end;

  CheckStatus(FApi.CreateCpuMemoryInfo(OrtDeviceAllocatorVal, OrtMemTypeDefaultVal, FMemInfo));
  CheckStatus(FApi.GetAllocatorWithDefaultOptions(FAllocator));
  CheckStatus(FApi.SessionGetInputName(FSession, 0, FAllocator, FInputName));
  CheckStatus(FApi.SessionGetOutputName(FSession, 0, FAllocator, FOutputName));
end;

destructor TOnnxSession.Destroy;
begin
  if FApi <> nil then
  begin
    if FMemInfo <> nil then
      FApi.ReleaseMemoryInfo(FMemInfo);
    if FSession <> nil then
      FApi.ReleaseSession(FSession);
    if FEnv <> nil then
      FApi.ReleaseEnv(FEnv);
  end;
  inherited;
end;

procedure TOnnxSession.Run(const Input: TArray<Single>; const InputShape: TArray<Int64>;
  out Output: TArray<Single>; out OutputShape: TArray<Int64>);
var
  InputValue, OutputValue: POrtValue;
  InputNames, OutputNames: array[0..0] of PAnsiChar;
  Inputs, Outputs: array[0..0] of Pointer;
  ShapeInfo: POrtTensorTypeAndShapeInfo;
  DataPtr: Pointer;
  ElemCount: NativeUInt;
begin
  InputValue := nil;
  CheckStatus(FApi.CreateTensorWithDataAsOrtValue(FMemInfo, @Input[0],
    Length(Input) * SizeOf(Single), @InputShape[0], Length(InputShape),
    ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT, InputValue));
  try
    InputNames[0] := FInputName;
    OutputNames[0] := FOutputName;
    Inputs[0] := InputValue;
    Outputs[0] := nil;

    CheckStatus(FApi.Run(FSession, nil, @InputNames[0], @Inputs[0], 1,
      @OutputNames[0], 1, @Outputs[0]));
    OutputValue := Outputs[0];
    try
      CheckStatus(FApi.GetTensorTypeAndShape(OutputValue, ShapeInfo));
      try
        CheckStatus(FApi.GetTensorShapeElementCount(ShapeInfo, ElemCount));
      finally
        FApi.ReleaseTensorTypeAndShapeInfo(ShapeInfo);
      end;

      CheckStatus(FApi.GetTensorMutableData(OutputValue, DataPtr));
      SetLength(Output, ElemCount);
      Move(DataPtr^, Output[0], ElemCount * SizeOf(Single));
      { O shape detalhado (N,C,H,W) nao e recuperado aqui pois GetDimensions
        nao esta implementado neste binding minimo; o chamador (uBgRemove.pas)
        ja conhece a resolucao fixa H=W=320 usada pelo U2Net e deriva H/W de
        ElemCount, nao precisando do shape explicito. }
      SetLength(OutputShape, 1);
      OutputShape[0] := ElemCount;
    finally
      FApi.ReleaseValue(OutputValue);
    end;
  finally
    FApi.ReleaseValue(InputValue);
  end;
end;

end.
