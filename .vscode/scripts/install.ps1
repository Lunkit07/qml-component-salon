# ============================================================
# 安装脚本：cmake --install + windeployqt 部署 Qt 依赖 + VS2019 CRT
# ============================================================
param(
    [ValidateSet("Debug", "Release", "RelWithDebInfo")]
    [string]$BuildType = "Release",

    # 全量构建时强制覆盖部署文件
    [switch]$Force
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\env.ps1"

$buildDir   = Get-BuildDir $BuildType
$installDir = Get-InstallDir $BuildType
$appExe     = "$installDir\bin\$AppName.exe"
$windeployqt = "$QtDir\bin\windeployqt.exe"

Write-Host "=== CMake Install ===" -ForegroundColor Cyan
$runningProcs = Get-Process -Name $AppName -ErrorAction SilentlyContinue | Where-Object { $_.Path -ieq $appExe }
if ($runningProcs) {
    Write-Host "Closing running $AppName.exe before updating binary..." -ForegroundColor Yellow
    $runningProcs | Stop-Process -Force
    Start-Sleep -Milliseconds 300
}
& $Cmake --install "$buildDir"
if ($LASTEXITCODE -ne 0) { throw "CMake install failed (exit code $LASTEXITCODE)" }

if (-not (Test-Path -LiteralPath $appExe -PathType Leaf)) { throw "Application not found after install: $appExe" }

Write-Host "=== Qt Deploy ===" -ForegroundColor Cyan
$deployArgs = @(
    $(if ($BuildType -eq "Debug") { "--debug" } else { "--release" }),
    "--no-compiler-runtime",
    "--no-translations",
    "--qmldir", "$Workspace\controls",
    "--qmldir", "$Workspace\gallery",
    "--qmldir", "$Workspace\3rdparty\FluentUI\src\Qt6\imports",
    "--dir", "$installDir\bin"
)
if ($Force) { $deployArgs += "--force" }
& $windeployqt @deployArgs $appExe | Out-Host
if ($LASTEXITCODE -ne 0) { throw "windeployqt failed (exit code $LASTEXITCODE)" }

Write-Host "=== VS2019 x64 CRT ===" -ForegroundColor Cyan
foreach ($dllName in $Vs2019CrtNames) {
    $src = Join-Path $Vs2019CrtDir $dllName
    $dst = Join-Path "$installDir\bin" $dllName
    if (-not (Test-Path -LiteralPath $src)) { Write-Warning "CRT not found: $src"; continue }
    if ($Force -or -not (Test-Path -LiteralPath $dst)) { Copy-Item -LiteralPath $src -Destination $dst -Force }
}

# 本地开发/便携目录标记文件（使日志默认输出到当前 bin/logs；制作安装版 Setup.exe 时自动排除此标记）
$portableFlag = Join-Path "$installDir\bin" "portable.flag"
if (-not (Test-Path -LiteralPath $portableFlag)) {
    New-Item -ItemType File -Path $portableFlag -Force | Out-Null
}

Write-Host "Install complete: $appExe" -ForegroundColor Green
