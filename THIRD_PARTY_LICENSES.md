# Licenças de terceiros

Este projeto redistribui as bibliotecas binárias abaixo em `redist/`. Nenhuma delas é código deste repositório — são dependências de runtime necessárias para a conversão WEBP.

## libwebp / libsharpyuv

Copyright (c) 2010, Google Inc. All rights reserved.

Licença BSD (3-Clause). Texto completo:

```
Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are
met:

  * Redistributions of source code must retain the above copyright
    notice, this list of conditions and the following disclaimer.

  * Redistributions in binary form must reproduce the above copyright
    notice, this list of conditions and the following disclaimer in
    the documentation and/or other materials provided with the
    distribution.

  * Neither the name of Google nor the names of its contributors may
    be used to endorse or promote products derived from this software
    without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
"AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

Projeto oficial: https://github.com/webmproject/libwebp

> **Nota sobre a origem do binário atual:** o `libwebp.dll`/`libsharpyuv-*.dll` incluídos em `redist/win64/` neste repositório foram extraídos de um pacote Python (PyAV) por conveniência durante o desenvolvimento — por isso o nome do arquivo `libsharpyuv` tem um sufixo hash. Antes de publicar uma release oficial, troque por um build oficial do libwebp (compilado a partir do código-fonte oficial ou de uma distribuição confiável), mantendo o nome `libwebp.dll` padrão, para deixar a procedência clara e auditável.

## ONNX Runtime

Copyright (c) Microsoft Corporation. Licença MIT. Texto completo: https://github.com/microsoft/onnxruntime/blob/main/LICENSE

Projeto oficial: https://github.com/microsoft/onnxruntime

> `onnxruntime.dll` deve ser colocado em `redist/win64/` (build CPU-only para Win64) — não está incluído neste repositório por ser um binário de terceiros; baixar a release oficial em https://github.com/microsoft/onnxruntime/releases (arquivo `onnxruntime-win-x64-<versao>.zip`, pasta `lib\onnxruntime.dll`).

## Modelo U2Net

Copyright (c) 2020, Xuebin Qin et al. Licença Apache License 2.0. Texto completo: https://github.com/xuebinqin/U-2-Net/blob/master/LICENSE

Projeto oficial: https://github.com/xuebinqin/U-2-Net

> O modelo `u2net.onnx` (~170MB) usado pela função "Remover Fundo" deve ser colocado em `redist/models/u2net.onnx`. Ele não está incluído neste repositório git por exceder o limite de tamanho de arquivo do GitHub (100MB) — ver nota abaixo sobre Git LFS/distribuição.

### Nota importante sobre o tamanho do modelo e distribuição via git

O arquivo `u2net.onnx` tem ~170MB, o que **excede o limite de 100MB por arquivo imposto pelo GitHub** para pushes normais (sem Git LFS). Antes de efetivamente commitar esse arquivo em `redist/models/`, é necessário decidir entre:
- **Git LFS**: rastrear `*.onnx` via LFS (`git lfs track "*.onnx"`), que tem seu próprio limite de armazenamento/banda gratuito por repositório.
- **Trocar para U2Netp** (~4-5MB, mesma licença Apache 2.0), que cabe sem LFS, ao custo de qualidade de borda ligeiramente inferior.
- **Não versionar o binário**: manter `redist/models/` fora do git (adicionar ao `.gitignore`) e anexar o modelo apenas aos artefatos do GitHub Release (igual ao instalador), documentando que quem for compilar localmente precisa baixar o modelo manualmente antes de gerar o instalador.
