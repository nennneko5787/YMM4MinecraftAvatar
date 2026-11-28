<#
.SYNOPSIS
    YMM4MinecraftAvatar の .ymme (YMM4プラグイン配布ファイル) を作成します。

.DESCRIPTION
    1. dotnet で Release ビルドを行う
    2. 出力されたプラグインDLLをルートに含むZIP (= .ymme) を dist フォルダに作成する

    .ymme は「プラグインのDLLをルートに置いたZIP」という形式です。
    YMM4本体のDLL (YukkuriMovieMaker* / Vortice* / SharpGen* など) は同梱しません。

.PARAMETER Configuration
    ビルド構成。既定値は Release。

.PARAMETER Version
    成果物のファイル名に付けるバージョン表記 (例: 1.0.2)。
    省略時は .csproj の <Version> を使用します。

.PARAMETER OutputDir
    .ymme の出力先フォルダ。既定値はリポジトリルートの dist 。

.EXAMPLE
    pwsh ./build-ymme.ps1

.EXAMPLE
    pwsh ./build-ymme.ps1 -Version 1.0.2
#>
[CmdletBinding()]
param(
    [string]$Configuration = "Release",
    [string]$Version,
    [string]$OutputDir,
    [string]$Ymm4Path
)

$ErrorActionPreference = "Stop"

# リポジトリルート (このスクリプトと同じ場所) を基準にする
$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$project  = Join-Path $repoRoot "YMM4MinecraftAvatar/YMM4MinecraftAvatar.csproj"
$assemblyName = "YMM4MinecraftAvatar"

if (-not (Test-Path $project)) {
    throw "プロジェクトファイルが見つかりません: $project"
}

# バージョンが未指定なら .csproj の <Version> を読む
if ([string]::IsNullOrWhiteSpace($Version)) {
    [xml]$csproj = Get-Content -LiteralPath $project
    $Version = $csproj.Project.PropertyGroup.Version | Select-Object -First 1
}
if ([string]::IsNullOrWhiteSpace($Version)) {
    $Version = "unknown"
}

if ([string]::IsNullOrWhiteSpace($OutputDir)) {
    $OutputDir = Join-Path $repoRoot "dist"
}

Write-Host "==> ビルド ($Configuration) を実行します..." -ForegroundColor Cyan
$buildArgs = @($project, '-c', $Configuration, '-v', 'quiet', '--nologo')
if (-not [string]::IsNullOrWhiteSpace($Ymm4Path)) {
    # CI 等で YMM4 本体の参照先を差し替える
    $buildArgs += "-p:YMM4Path=$Ymm4Path"
}
if (-not [string]::IsNullOrWhiteSpace($Version) -and $Version -ne 'unknown') {
    # タグ等で指定されたバージョンをアセンブリに反映する
    $buildArgs += "-p:Version=$Version"
}
dotnet build @buildArgs
if ($LASTEXITCODE -ne 0) {
    throw "ビルドに失敗しました (終了コード $LASTEXITCODE)。"
}

$buildOutput = Join-Path $repoRoot "YMM4MinecraftAvatar/bin/$Configuration"
if (-not (Test-Path $buildOutput)) {
    throw "ビルド出力が見つかりません: $buildOutput"
}

# YMM4本体に含まれるDLL (同梱してはいけないもの)
$ymm4Prefixes = @(
    "YukkuriMovieMaker",
    "Vortice",
    "SharpGen",
    "ComputeSharp",
    "DynamicAero2",
    "ExtendedNumerics",
    "MathNet",
    "MeltySynth",
    "FFmpeg",
    "CsvHelper",
    "LibNMeCab",
    "LlmTornado"
)

# 同梱対象: ビルド出力の DLL のうち、YMM4本体のものを除いたもの (pdb は除外)
$files = Get-ChildItem -LiteralPath $buildOutput -Filter *.dll | Where-Object {
    $name = $_.Name
    -not ($ymm4Prefixes | Where-Object { $name.StartsWith($_) })
}

if (-not $files) {
    throw "同梱対象のDLLが見つかりません: $buildOutput"
}

Write-Host "==> 同梱ファイル:" -ForegroundColor Cyan
$files | ForEach-Object { Write-Host "      $($_.Name)" }

# ステージング用フォルダにコピーしてからZIP化する (ルートにDLLが来るようにする)
$staging = Join-Path ([System.IO.Path]::GetTempPath()) ("ymme_" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $staging -Force | Out-Null
try {
    foreach ($f in $files) {
        Copy-Item -LiteralPath $f.FullName -Destination $staging -Force
    }

    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
    $ymmePath = Join-Path $OutputDir "$assemblyName.ymme"
    if (Test-Path $ymmePath) {
        Remove-Item -LiteralPath $ymmePath -Force
    }

    Write-Host "==> .ymme を作成します: $ymmePath" -ForegroundColor Cyan
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::CreateFromDirectory(
        $staging,
        $ymmePath,
        [System.IO.Compression.CompressionLevel]::Optimal,
        $false
    )
}
finally {
    Remove-Item -LiteralPath $staging -Recurse -Force -ErrorAction SilentlyContinue
}

$info = Get-Item -LiteralPath $ymmePath
Write-Host ""
Write-Host "完成しました (v$Version)" -ForegroundColor Green
Write-Host "  $($info.FullName)  ($([math]::Round($info.Length / 1KB, 1)) KB)"