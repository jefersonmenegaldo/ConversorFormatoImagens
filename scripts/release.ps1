<#
.SYNOPSIS
    Compila o instalador (Inno Setup) e publica um Release no GitHub com o instalador anexado.

.DESCRIPTION
    Fluxo manual de release:
      1. Compile o projeto no RAD Studio (configuracao Release, plataforma Win64) ANTES de rodar este script.
      2. Este script atualiza a versao no .iss, roda o ISCC (Inno Setup) para gerar o instalador,
         cria a tag git e publica um Release no GitHub anexando o instalador via `gh release create`.

.PARAMETER Version
    Versao do release, ex: 1.0.1 (sem o "v"). Sera usada na tag "v1.0.1" e no nome do instalador.

.EXAMPLE
    ./scripts/release.ps1 -Version 1.0.1
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$Version,

    [string]$IsccPath = "C:\Program Files (x86)\Inno Setup 6\ISCC.exe",

    [switch]$Draft,

    [switch]$SkipTag
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$IssPath = Join-Path $RepoRoot "installer\ConversorDeImagens.iss"
$ExePath = Join-Path $RepoRoot "Win64\Release\ConversorDeImagens.exe"
$OutputDir = Join-Path $RepoRoot "Output"
$Tag = "v$Version"

if (-not (Test-Path $ExePath)) {
    throw "Executavel nao encontrado em '$ExePath'. Compile o projeto no RAD Studio (Release/Win64) antes de rodar este script."
}

if (-not (Test-Path $IsccPath)) {
    throw "ISCC.exe (Inno Setup) nao encontrado em '$IsccPath'. Ajuste -IsccPath se estiver instalado em outro local."
}

Write-Host "==> Atualizando versao no script Inno Setup ($Version)" -ForegroundColor Cyan
$issContent = Get-Content $IssPath -Raw
$issContent = $issContent -replace '#define MyAppVersion "[^"]*"', "#define MyAppVersion `"$Version`""
Set-Content -Path $IssPath -Value $issContent -NoNewline

Write-Host "==> Compilando instalador com Inno Setup" -ForegroundColor Cyan
& $IsccPath $IssPath
if ($LASTEXITCODE -ne 0) {
    throw "Falha ao compilar o instalador (ISCC saiu com codigo $LASTEXITCODE)"
}

$SetupFile = Join-Path $OutputDir "ConversorDeImagens-Setup-$Version.exe"
if (-not (Test-Path $SetupFile)) {
    throw "Instalador esperado nao encontrado em '$SetupFile'"
}

if (-not $SkipTag) {
    Write-Host "==> Commitando bump de versao e criando tag $Tag" -ForegroundColor Cyan
    git -C $RepoRoot add $IssPath
    $hasChanges = git -C $RepoRoot diff --cached --quiet; $hasStaged = $LASTEXITCODE -ne 0
    if ($hasStaged) {
        git -C $RepoRoot commit -m "chore: bump installer version to $Version"
    }
    git -C $RepoRoot tag $Tag
    git -C $RepoRoot push origin HEAD
    git -C $RepoRoot push origin $Tag
}

Write-Host "==> Publicando release $Tag no GitHub" -ForegroundColor Cyan
$ghArgs = @("release", "create", $Tag, $SetupFile, "--title", "Conversor de Imagens $Tag", "--generate-notes")
if ($Draft) {
    $ghArgs += "--draft"
}
gh @ghArgs

Write-Host "==> Release publicado com sucesso: $Tag" -ForegroundColor Green
