<div align="center">

# 🖼️ Conversor de Imagens

**Converta imagens em lote e remova fundos com IA, direto no Windows, 100% offline.**

[![Última versão](https://img.shields.io/github/v/release/jefersonmenegaldo/ConversorFormatoImagens?label=vers%C3%A3o&color=4f46e5)](https://github.com/jefersonmenegaldo/ConversorFormatoImagens/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/jefersonmenegaldo/ConversorFormatoImagens/total?color=06b6d4)](https://github.com/jefersonmenegaldo/ConversorFormatoImagens/releases)
[![Licença MIT](https://img.shields.io/github/license/jefersonmenegaldo/ConversorFormatoImagens?color=059669)](LICENSE)
![Windows 10/11](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?logo=windows)

### [⬇️ Página de download](https://jefersonmenegaldo.github.io/ConversorFormatoImagens/)

[Baixar o instalador](https://github.com/jefersonmenegaldo/ConversorFormatoImagens/releases/latest) · [Como usar](#como-usar) · [Como compilar](#como-compilar) · [Reportar um problema](https://github.com/jefersonmenegaldo/ConversorFormatoImagens/issues)

</div>

---

## ✨ Recursos

- **Conversão em lote**: selecione várias imagens de formatos diferentes e converta todas de uma vez.
- **Remoção de fundo com IA**: o modelo [U2Net](https://github.com/xuebinqin/U-2-Net) detecta o objeto principal e troca o fundo por branco, com bordas suaves.
- **Fotos do iPhone (HEIC/HEIF)**: abra fotos HEIC e converta para formatos universais.
- **Qualidade ajustável** para JPG e WebP.
- **Privado e offline**: nenhuma imagem sai do seu computador.
- **Não altera as imagens de origem**: sempre gera arquivos novos.

| Entrada | Saída |
|---|---|
| WEBP, PNG, JPG, BMP, GIF, HEIC/HEIF | WEBP, PNG, JPG, BMP, GIF |

## 📦 Instalação

1. Acesse a **[página de download](https://jefersonmenegaldo.github.io/ConversorFormatoImagens/)** (ou a [última release](https://github.com/jefersonmenegaldo/ConversorFormatoImagens/releases/latest)) e baixe `ConversorDeImagens-Setup-<versão>.exe`.
2. Execute o instalador e siga o assistente em português.
3. Abra o **Conversor de Imagens** pelo Menu Iniciar.

**Requisitos:** Windows 10 ou 11, 64 bits. O instalador (~170 MB) já inclui todas as DLLs e o modelo de IA. Quase todo o tamanho é o modelo U2Net.

> [!NOTE]
> O Windows pode exibir o aviso do SmartScreen ("O Windows protegeu o computador"), porque o instalador não tem assinatura digital paga. Clique em **Mais informações → Executar assim mesmo**. O código-fonte completo está neste repositório para auditoria.

> [!TIP]
> Para abrir arquivos **HEIC**, o Windows precisa das [Extensões de Imagem HEIF](https://apps.microsoft.com/detail/9pmmsr1cgpwg) (gratuitas, na Microsoft Store).

## 🚀 Como usar

1. Clique em **Adicionar Imagens** e selecione um ou mais arquivos.
2. Escolha o formato em **Converter para** e ajuste a **Qualidade** (usada em JPG/WebP).
3. Deixe marcado **Salvar na mesma pasta de origem** ou escolha outra pasta de destino.
4. Clique em:
   - **Converter**: gera `nome.<formato>` (ou `nome_convertido.<formato>`, se o resultado fosse substituir o próprio original);
   - **Remover Fundo**: gera `nome_semfundo.<ext>`, no mesmo formato da imagem original, com fundo branco. HEIC ainda não é suportado nessa função.

> [!WARNING]
> Se na pasta de destino já houver outro arquivo com o mesmo nome do resultado, ele é substituído.

A barra de progresso e a coluna **Status** mostram o resultado de cada arquivo.

## ⚙️ Como funciona

| Etapa | Tecnologia |
|---|---|
| Interface | Delphi VCL (`uMain.pas`) |
| BMP, JPG, PNG, GIF | Codecs nativos da VCL (`uConverter.pas`) |
| WebP | Bindings diretos para a `libwebp.dll` do Google (`uWebP.pas`) |
| HEIC/HEIF | Windows Imaging Component, o decodificador HEIF do próprio Windows (`uHeic.pas`) |
| Remoção de fundo | Modelo U2Net (ONNX) executado pelo [ONNX Runtime](https://onnxruntime.ai/) em CPU (`uOnnxRuntime.pas`, `uBgRemove.pas`) |

Na remoção de fundo, a imagem é redimensionada para 320×320 e passada pelo U2Net, que devolve uma máscara de saliência (0 a 1). Essa máscara é ampliada para o tamanho original e usada como canal alfa para misturar a imagem com um fundo branco. Assim as bordas ficam suaves, sem um recorte serrilhado.

## 🛠️ Como compilar

**Requisitos:**
- Delphi / RAD Studio (testado no 12 Athens / 23.0), apenas com os pacotes padrão `rtl`, `vcl` e `vclx`
- [Inno Setup 6](https://jrsoftware.org/isinfo.php), só para gerar o instalador

**Dependências de runtime** (devem ficar ao lado do `.exe`):

| Arquivo | Origem | No git? |
|---|---|---|
| `libwebp.dll`, `libsharpyuv-*.dll` | `redist/win64/` | ✅ |
| `onnxruntime.dll` | [Releases do ONNX Runtime](https://github.com/microsoft/onnxruntime/releases): `onnxruntime-win-x64-<versão>.zip`, pasta `lib/`. Coloque em `redist/win64/` | ❌ |
| `models/u2net.onnx` | [U-2-Net](https://github.com/xuebinqin/U-2-Net) (~170 MB). Coloque em `redist/models/` | ❌ (excede o limite do GitHub) |

**Passos:**
1. Abra `ConversorDeImagens.dproj` no RAD Studio.
2. Copie o conteúdo de `redist/win64/` para `Win64\Release\` e `redist/models/` para `Win64\Release\models\`.
3. Compile em **Release / Win64**.

## 🚢 Publicando uma nova versão

```powershell
./scripts/release.ps1 -Version 1.3.0.0
```

O script atualiza a versão no `installer/ConversorDeImagens.iss`, gera o instalador com o Inno Setup, cria a tag `v<versão>`, faz o push e publica a release no GitHub com o instalador anexado (`-Draft` cria a release como rascunho). Ao publicar a release, o workflow [`pages.yml`](.github/workflows/pages.yml) atualiza a [página de download](https://jefersonmenegaldo.github.io/ConversorFormatoImagens/) automaticamente.

## 📁 Estrutura do projeto

```
uMain.pas / uMain.dfm     Tela principal (VCL)
uConverter.pas            Detecção de formato e conversão
uWebP.pas                 Bindings para libwebp.dll
uHeic.pas                 Leitura de HEIC/HEIF via WIC
uOnnxRuntime.pas          Bindings mínimos para a C API do ONNX Runtime
uBgRemove.pas             Remoção de fundo com U2Net
installer/                Script do Inno Setup
scripts/release.ps1       Gera instalador e publica a release
docs/                     Página de download (GitHub Pages)
redist/                   DLLs e modelo distribuídos com o programa
```

## 📄 Licença

Código deste repositório sob a [MIT License](LICENSE).

O programa redistribui `libwebp` (Google, BSD), ONNX Runtime (Microsoft, MIT) e o modelo U2Net (Apache 2.0). Veja [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
