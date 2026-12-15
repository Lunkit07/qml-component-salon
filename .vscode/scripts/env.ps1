# ============================================================
# qml-component-salon 构建环境配置（Qt 6.6.2 MSVC2019 x64 统一环境配置）
# Qt 6.6.2 msvc2019_64 + VS2019 v142 + Ninja + QtCreator 自带 CMake
# 换机器时只需要修改本文件中的路径。
# ============================================================

$Workspace   = (Resolve-Path "$PSScriptRoot\..\..").Path

# 默认使用本机固定工具链路径；若路径不存在（如换机或 GitHub Actions 云端构建），自动回退至环境变量 / PATH / vswhere 自动探测
$Cmake        = if ($env:CS_CMAKE) { $env:CS_CMAKE } elseif (Test-Path "E:\soft\QtCreator\Tools\CMake_64\bin\cmake.exe") { "E:\soft\QtCreator\Tools\CMake_64\bin\cmake.exe" } else { (Get-Command cmake -ErrorAction Stop).Source }
$QtDir        = if ($env:CS_QT_DIR) {
    $env:CS_QT_DIR
} elseif ($env:QT_ROOT_DIR -and (Test-Path "$env:QT_ROOT_DIR\bin\windeployqt.exe")) {
    $env:QT_ROOT_DIR
} elseif ($env:Qt6_DIR -and (Test-Path "$env:Qt6_DIR\bin\windeployqt.exe")) {
    $env:Qt6_DIR
} elseif (Test-Path "E:\soft\QtCreator\6.6.2\msvc2019_64\bin\windeployqt.exe") {
    "E:\soft\QtCreator\6.6.2\msvc2019_64"
} elseif (Get-Command windeployqt -ErrorAction SilentlyContinue) {
    Split-Path (Split-Path (Get-Command windeployqt).Source -Parent) -Parent
} else {
    "E:\soft\QtCreator\6.6.2\msvc2019_64"
}

if ($env:CS_VSDEVCMD -and $env:CS_CL_EXE) {
    $VsDevCmd     = $env:CS_VSDEVCMD
    $ClExe        = $env:CS_CL_EXE
    $Vs2019CrtDir = $env:CS_CRT_DIR
} elseif (Test-Path "E:\soft\VisualStudio\2019\Professional\Common7\Tools\VsDevCmd.bat") {
    $VsDevCmd     = "E:\soft\VisualStudio\2019\Professional\Common7\Tools\VsDevCmd.bat"
    $ClExe        = "E:\soft\VisualStudio\2019\Professional\VC\Tools\MSVC\14.29.30133\bin\Hostx64\x64\cl.exe"
    $Vs2019CrtDir = "E:\soft\VisualStudio\2019\Professional\VC\Redist\MSVC\14.29.30133\x64\Microsoft.VC142.CRT"
} else {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (-not (Test-Path -LiteralPath $vswhere)) { throw "vswhere.exe not found and default VS2019 path missing." }
    $vsPath = (& $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1).Trim()
    if (-not $vsPath) { throw "No Visual Studio C++ x64 workload found via vswhere." }
    $VsDevCmd     = "$vsPath\Common7\Tools\VsDevCmd.bat"
    $ClExe        = (Get-ChildItem "$vsPath\VC\Tools\MSVC\*\bin\Hostx64\x64\cl.exe" | Sort-Object FullName -Descending | Select-Object -First 1).FullName
    $crtMatch     = Get-ChildItem "$vsPath\VC\Redist\MSVC\*\x64\Microsoft.VC14*.CRT" -Directory -ErrorAction SilentlyContinue |
                        Where-Object { $_.Name -notmatch "Debug" } |
                        Sort-Object FullName -Descending |
                        Select-Object -First 1
    $Vs2019CrtDir = if ($crtMatch) { $crtMatch.FullName } else { "" }
}

if ($env:CS_NINJA) {
    $Ninja = $env:CS_NINJA
} elseif (Test-Path "E:\soft\QtCreator\Tools\Ninja\ninja.exe") {
    $Ninja = "E:\soft\QtCreator\Tools\Ninja\ninja.exe"
} else {
    $cmdNinja = Get-Command ninja -ErrorAction SilentlyContinue
    if ($cmdNinja) {
        $Ninja = $cmdNinja.Source
    } else {
        $vsNinja = Join-Path (Split-Path (Split-Path (Split-Path $VsDevCmd -Parent) -Parent) -Parent) "Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe"
        if (Test-Path -LiteralPath $vsNinja) { $Ninja = $vsNinja } else { throw "ninja.exe not found in PATH or Visual Studio." }
    }
}
$Vs2019CrtNames = @(
    "concrt140.dll", "msvcp140_1.dll", "msvcp140_2.dll",
    "msvcp140_atomic_wait.dll", "msvcp140_codecvt_ids.dll", "msvcp140.dll",
    "vccorlib140.dll", "vcruntime140_1.dll", "vcruntime140.dll"
)

$AppName     = "qml-component-salon"
$SevenZip    = if ($env:CS_SEVENZIP) { $env:CS_SEVENZIP } elseif (Test-Path "E:\soft\7z\7-Zip\7z.exe") { "E:\soft\7z\7-Zip\7z.exe" } elseif (Test-Path "C:\Program Files\7-Zip\7z.exe") { "C:\Program Files\7-Zip\7z.exe" } else { "" }
$IsccCandidates = @(
    "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe",
    "$env:LOCALAPPDATA\Programs\Inno Setup 7\ISCC.exe",
    "C:\Program Files (x86)\Inno Setup 6\ISCC.exe",
    "C:\Program Files\Inno Setup 6\ISCC.exe",
    "C:\Program Files (x86)\Inno Setup 7\ISCC.exe",
    "C:\Program Files\Inno Setup 7\ISCC.exe"
)

# 从 src/version.h 读取全局统一版本号（单一数据源）
function Get-SalonVersionInfo {
    $verHeader = "$Workspace\src\version.h"
    if (-not (Test-Path -LiteralPath $verHeader)) {
        throw "Version header not found: $verHeader"
    }
    $text  = Get-Content -LiteralPath $verHeader -Raw -Encoding UTF8
    $major = [regex]::Match($text, '#define\s+APP_VER_MAJOR\s+(\d+)').Groups[1].Value
    $minor = [regex]::Match($text, '#define\s+APP_VER_MINOR\s+(\d+)').Groups[1].Value
    $patch = [regex]::Match($text, '#define\s+APP_VER_PATCH\s+(\d+)').Groups[1].Value
    $build = [regex]::Match($text, '#define\s+APP_VER_BUILD\s+(\d+)').Groups[1].Value
    if (-not $major -or -not $minor -or -not $patch) {
        throw "Failed to parse APP_VER_MAJOR/MINOR/PATCH from $verHeader"
    }
    if (-not $build) { $build = "0" }
    return [PSCustomObject]@{
        Major   = [int]$major
        Minor   = [int]$minor
        Patch   = [int]$patch
        Build   = [int]$build
        SemVer  = "$major.$minor.$patch"
        FileVer = "$major.$minor.$patch.$build"
    }
}

# 可选：设置环境变量 CS_BUILD_TAG 可使用独立的构建/安装目录（并行开发互不干扰），默认不设置
$BuildTagSuffix = if ($env:CS_BUILD_TAG) { "-$($env:CS_BUILD_TAG)" } else { "" }
function Get-BuildDir([string]$BuildType)   { return "$Workspace\build-ninja\$($BuildType.ToLower())$BuildTagSuffix" }
function Get-InstallDir([string]$BuildType) { return "$Workspace\install\ninja-$($BuildType.ToLower())$BuildTagSuffix" }

# 在 VS2019 x64 开发环境中执行一段 cmd 命令；失败时抛出异常。
function Invoke-InVsEnv([string]$Command, [string]$StepName) {
    $cmd = @"
@echo off
call "$VsDevCmd" -arch=x64 -host_arch=x64 >nul
if %ERRORLEVEL% NEQ 0 exit /b %ERRORLEVEL%
set "PATH=$QtDir\bin;%PATH%"
$Command
exit /b %ERRORLEVEL%
"@
    $tmpFile = "$env:TEMP\qml-component-salon-$([System.Guid]::NewGuid().ToString('N')).cmd"
    try {
        $cmd | Out-File -FilePath $tmpFile -Encoding ASCII
        cmd /d /c $tmpFile
        if ($LASTEXITCODE -ne 0) { throw "$StepName failed (exit code $LASTEXITCODE)" }
    }
    finally {
        Remove-Item -LiteralPath $tmpFile -ErrorAction SilentlyContinue
    }
}
