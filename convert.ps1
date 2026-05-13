#Requires -Version 5.1
$ErrorActionPreference = 'Stop'

$ScriptDir = $PSScriptRoot
if (-not $ScriptDir) {
    $ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
}

$ImgsDir = Join-Path $ScriptDir 'imgs'
$OutputDir = Join-Path $ScriptDir 'output'
$PyScript = Join-Path $ScriptDir 'src\convert.py'

if (-not (Get-Command conda -ErrorAction SilentlyContinue)) {
    Write-Error "未找到 conda。请在已执行 conda init 的终端中运行，或将 conda 加入 PATH。"
    exit 1
}

if (-not (Test-Path -LiteralPath $ImgsDir)) {
    Write-Error "找不到 imgs 目录: $ImgsDir"
    exit 1
}

$folders = @(Get-ChildItem -LiteralPath $ImgsDir -Directory -ErrorAction Stop | Sort-Object { $_.Name })
if ($folders.Count -eq 0) {
    Write-Error "imgs 下没有子文件夹可选"
    exit 1
}

Write-Host "`nimgs 下的文件夹：" -ForegroundColor Cyan
for ($i = 0; $i -lt $folders.Count; $i++) {
    Write-Host ("  [{0}] {1}" -f $i, $folders[$i].Name)
}

$choice = 0
$max = $folders.Count - 1
while ($true) {
    $raw = Read-Host "`n请输入序号 (0-$max)"
    $parsed = 0
    if (-not [int]::TryParse($raw, [ref]$parsed)) {
        Write-Host "无效序号，请重试。" -ForegroundColor Yellow
        continue
    }
    if ($parsed -lt 0 -or $parsed -gt $max) {
        Write-Host "无效序号，请重试。" -ForegroundColor Yellow
        continue
    }
    $choice = $parsed
    break
}

$selected = $folders[$choice]
$pdfName = $selected.Name + '.pdf'
$outPath = Join-Path $OutputDir $pdfName

if (-not (Test-Path -LiteralPath $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir | Out-Null
}

$inputPath = $selected.FullName

Write-Host "`n正在生成: $outPath" -ForegroundColor Green
& conda run -n Doc --no-capture-output python "$PyScript" --input-dir "$inputPath" --output "$outPath"
if ($LASTEXITCODE -ne 0) {
    Write-Error "转换失败 (退出码 $LASTEXITCODE)。请确认 Doc 环境中已安装 Pillow: conda run -n Doc pip install Pillow"
    exit $LASTEXITCODE
}

Write-Host "完成。" -ForegroundColor Green