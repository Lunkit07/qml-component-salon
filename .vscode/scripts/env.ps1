# ============================================================
# qml-component-salon 构建环境配置（Qt 6.6.2 MSVC2019 x64 统一环境配置）
# Qt 6.6.2 msvc2019_64 + VS2019 v142 + Ninja + QtCreator 自带 CMake
# 换机器时只需要修改本文件中的路径。
# ============================================================

$Workspace   = (Resolve-Path "$PSScriptRoot\..\..").Path

$Cmake       = "E:\soft\QtCreator\Tools\CMake_64\bin\cmake.exe"
$Ninja       = "E:\soft\QtCreator\Tools\Ninja\ninja.exe"
$QtDir       = "E:\soft\QtCreator\6.6.2\msvc2019_64"
$VsDevCmd    = "E:\soft\VisualStudio\2019\Professional\Common7\Tools\VsDevCmd.bat"
$ClExe       = "E:\soft\VisualStudio\2019\Professional\VC\Tools\MSVC\14.29.30133\bin\Hostx64\x64\cl.exe"
$Vs2019CrtDir = "E:\soft\VisualStudio\2019\Professional\VC\Redist\MSVC\14.29.30133\x64\Microsoft.VC142.CRT"
$Vs2019CrtNames = @(
    "concrt140.dll", "msvcp140_1.dll", "msvcp140_2.dll",
    "msvcp140_atomic_wait.dll", "msvcp140_codecvt_ids.dll", "msvcp140.dll",
    "vccorlib140.dll", "vcruntime140_1.dll", "vcruntime140.dll"
)

$AppName     = "qml-component-salon"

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
