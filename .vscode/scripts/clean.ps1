# ============================================================
# 清理脚本
#   -Scope BuildOnly        只删除构建目录 build-ninja/<type>
#   -Scope BuildAndInstall  同时删除安装目录 install/ninja-<type>（默认）
# ============================================================
param(
    [ValidateSet("Debug", "Release", "RelWithDebInfo", "All")]
    [string]$BuildType = "Release",

    [ValidateSet("BuildOnly", "BuildAndInstall")]
    [string]$Scope = "BuildAndInstall"
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\env.ps1"

$types = if ($BuildType -eq "All") { @("Debug", "Release", "RelWithDebInfo") } else { @($BuildType) }
Write-Host "=== $AppName Clean $BuildType ($Scope) ===" -ForegroundColor Cyan

$runningProcs = Get-Process -Name $AppName -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$Workspace\*" }
if ($runningProcs) {
    Write-Host "Closing running $AppName.exe before clean..." -ForegroundColor Yellow
    $runningProcs | Stop-Process -Force
    Start-Sleep -Milliseconds 300
}

foreach ($bt in $types) {
    $dirs = @(Get-BuildDir $bt)
    if ($Scope -eq "BuildAndInstall") { $dirs += Get-InstallDir $bt }
    foreach ($dir in $dirs) {
        if (Test-Path $dir) {
            Write-Host "Removing: $dir"
            Remove-Item -LiteralPath $dir -Recurse -Force
        } else {
            Write-Host "Not found (skip): $dir"
        }
    }
}
Write-Host "Clean complete." -ForegroundColor Green
