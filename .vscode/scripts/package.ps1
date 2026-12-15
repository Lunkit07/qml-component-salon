# ============================================================
# 发布打包脚本：一键产出 GitHub Releases 标准分发产物
#   1. dist/qml-component-salon-Setup-<version>.exe     (Inno Setup 安装版，免管理员权限)
#   2. dist/qml-component-salon-Portable-<version>.zip  (免安装绿色便携版)
#   3. dist/SHA256SUMS.txt                              (SHA-256 完整性校验文件)
#
# 版本号自动从 src/version.h 读取，并在打包前后自动校验 EXE 与安装包版本一致性。
# ============================================================
param(
    # 跳过重新构建（仅当 install/ninja-release/bin 已是最新全量构建产物时使用）
    [switch]$SkipBuild,

    # 使用增量构建代替全量清理构建
    [switch]$Incremental
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\env.ps1"

$sw = [System.Diagnostics.Stopwatch]::StartNew()
$ver = Get-SalonVersionInfo
$Version = $ver.SemVer
$FileVersion = $ver.FileVer

Write-Host "=== Packaging $AppName v$Version (FileVersion $FileVersion) ===" -ForegroundColor Cyan

# ---------- 1. 构建并部署最新 Release 产物 ----------
if (-not $SkipBuild) {
    $buildMode = if ($Incremental) { "Incremental" } else { "Full" }
    & "$PSScriptRoot\build.ps1" -Mode $buildMode -BuildType Release
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { throw "Build failed before packaging" }
}

$installDir = Get-InstallDir "Release"
$binDir     = "$installDir\bin"
$appExe     = "$binDir\$AppName.exe"
$distDir    = "$Workspace\dist"

if (-not (Test-Path -LiteralPath $appExe -PathType Leaf)) {
    throw "Executable not found: $appExe (please run without -SkipBuild)"
}

# ---------- 2. 严格校验已编译 EXE 的版本号与 src/version.h 一致 ----------
$exeVerInfo = (Get-Item -LiteralPath $appExe).VersionInfo
$actualProdVer = ($exeVerInfo.ProductVersion -as [string]).Trim()
$actualFileVer = ($exeVerInfo.FileVersion -as [string]).Trim()
Write-Host "Verified EXE VersionInfo -> ProductVersion: $actualProdVer | FileVersion: $actualFileVer" -ForegroundColor DarkCyan
if ($actualProdVer -ne $Version -or $actualFileVer -ne $FileVersion) {
    throw "EXE version mismatch! Expected ProductVersion=$Version, FileVersion=$FileVersion, but got ProductVersion=$actualProdVer, FileVersion=$actualFileVer. Please run a full build."
}

# 同步第三方开源许可证到部署目录 licenses/
$licenseDir = "$binDir\licenses"
New-Item -ItemType Directory -Path $licenseDir -Force | Out-Null
if (Test-Path "$Workspace\3rdparty\FluentUI\License") {
    Copy-Item -LiteralPath "$Workspace\3rdparty\FluentUI\License" -Destination "$licenseDir\FluentUI-LICENSE.txt" -Force
}
if (Test-Path "$Workspace\3rdparty\FluentUI\THIRD_PARTY_COPYRIGHT.txt") {
    Copy-Item -LiteralPath "$Workspace\3rdparty\FluentUI\THIRD_PARTY_COPYRIGHT.txt" -Destination "$licenseDir\FluentUI-THIRD_PARTY_COPYRIGHT.txt" -Force
}

# 清理本地运行产生的临时日志目录，确保发布包绝对干净
if (Test-Path "$binDir\logs") {
    Remove-Item -LiteralPath "$binDir\logs" -Recurse -Force
}

if (Test-Path $distDir) {
    Remove-Item -LiteralPath $distDir -Recurse -Force
}
New-Item -ItemType Directory -Path $distDir -Force | Out-Null

# ---------- 3. 生成安装版 Setup.exe (Inno Setup 6) ----------
$Iscc = $IsccCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $Iscc) {
    $cmdIscc = Get-Command iscc -ErrorAction SilentlyContinue
    if ($cmdIscc) { $Iscc = $cmdIscc.Source }
}
if (-not $Iscc) {
    throw "Inno Setup compiler (ISCC.exe) not found. Install via: winget install --id JRSoftware.InnoSetup -e"
}

$issPath = "$Workspace\packaging\installer.iss"
Write-Host ""
Write-Host "=== [1/3] Building Setup Installer via Inno Setup ===" -ForegroundColor Cyan
Write-Host "ISCC : $Iscc"
& $Iscc `
    "/DMyAppVersion=$Version" `
    "/DMyAppFileVersion=$FileVersion" `
    "/DSourceBinDir=$binDir" `
    "/DOutputDistDir=$distDir" `
    "$issPath" | Out-Host
if ($LASTEXITCODE -ne 0) {
    throw "Inno Setup compilation failed (exit code $LASTEXITCODE)"
}

$setupExe = "$distDir\$AppName-Setup-$Version.exe"
if (-not (Test-Path -LiteralPath $setupExe -PathType Leaf)) {
    throw "Expected installer not found: $setupExe"
}
$setupVerInfo = (Get-Item -LiteralPath $setupExe).VersionInfo
if (($setupVerInfo.ProductVersion -as [string]).Trim() -ne $Version) {
    throw "Installer ProductVersion mismatch: expected $Version, got $($setupVerInfo.ProductVersion)"
}

# ---------- 4. 生成免安装便携版 Portable.zip ----------
Write-Host ""
Write-Host "=== [2/3] Building Portable ZIP Archive ===" -ForegroundColor Cyan
$stageRoot      = "$distDir\_portable_stage"
$portableFolder = "$stageRoot\$AppName-$Version"
New-Item -ItemType Directory -Path $portableFolder -Force | Out-Null

Get-ChildItem -LiteralPath $binDir -Force |
    Where-Object { $_.Name -notin @("logs") -and $_.Extension -ne ".pdb" } |
    ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $portableFolder -Recurse -Force
    }
New-Item -ItemType File -Path "$portableFolder\portable.flag" -Force | Out-Null

$zipPath = "$distDir\$AppName-Portable-$Version.zip"
if ($SevenZip -and (Test-Path -LiteralPath $SevenZip)) {
    Push-Location $stageRoot
    try {
        & $SevenZip a -tzip -mx=9 "$zipPath" "$AppName-$Version" | Out-Host
        if ($LASTEXITCODE -ne 0) { throw "7-Zip compression failed (exit code $LASTEXITCODE)" }
    }
    finally {
        Pop-Location
    }
} else {
    Compress-Archive -Path $portableFolder -DestinationPath $zipPath -CompressionLevel Optimal -Force
}
Remove-Item -LiteralPath $stageRoot -Recurse -Force

# ---------- 5. 生成 SHA256SUMS.txt ----------
Write-Host ""
Write-Host "=== [3/3] Generating SHA256SUMS.txt ===" -ForegroundColor Cyan
$releaseArtifacts = Get-ChildItem -LiteralPath $distDir -File | Where-Object { $_.Name -ne "SHA256SUMS.txt" } | Sort-Object Name
$shaLines = foreach ($file in $releaseArtifacts) {
    $hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    "$hash  $($file.Name)"
}
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText("$distDir\SHA256SUMS.txt", (($shaLines -join "`n") + "`n"), $utf8NoBom)

$sw.Stop()
Write-Host ""
Write-Host ("=== Packaging v{0} completed in {1:N1}s ===" -f $Version, $sw.Elapsed.TotalSeconds) -ForegroundColor Green
Write-Host "Output directory: $distDir"
Get-ChildItem -LiteralPath $distDir -File |
    Select-Object Name, @{Name = "Size (MB)"; Expression = { [Math]::Round($_.Length / 1MB, 2) }} |
    Format-Table -AutoSize | Out-Host
Write-Host "SHA256SUMS.txt:" -ForegroundColor DarkCyan
Get-Content -LiteralPath "$distDir\SHA256SUMS.txt" | Out-Host
