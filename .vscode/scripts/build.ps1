# ============================================================
# 构建脚本
#   -Mode Full        全量构建：删除构建目录 -> 重新配置 -> 编译 -> 安装 + Qt 部署
#   -Mode Incremental 增量构建：(首次自动配置) -> 编译 -> 安装 + Qt 增量部署
# ============================================================
param(
    [ValidateSet("Full", "Incremental")]
    [string]$Mode = "Incremental",

    [ValidateSet("Debug", "Release", "RelWithDebInfo")]
    [string]$BuildType = "Release",

    [int]$MaxParallel = 0
)

$ErrorActionPreference = "Stop"
. "$PSScriptRoot\env.ps1"

$buildDir   = Get-BuildDir $BuildType
$installDir = Get-InstallDir $BuildType
if ($MaxParallel -le 0) { $MaxParallel = [Math]::Max(2, [Environment]::ProcessorCount - 1) }

$sw = [System.Diagnostics.Stopwatch]::StartNew()
Write-Host "=== $AppName $Mode Build ($BuildType) ===" -ForegroundColor Cyan
Write-Host "Source  : $Workspace"
Write-Host "Build   : $buildDir"
Write-Host "Install : $installDir"
Write-Host "Qt      : $QtDir"
Write-Host ""

# ---------- 1. 全量构建（或工程文件夹移动/改名后缓存路径不一致）先清理构建目录 ----------
$needFullClean = ($Mode -eq "Full")
if (-not $needFullClean -and (Test-Path "$buildDir\CMakeCache.txt")) {
    $homeLine = Select-String -LiteralPath "$buildDir\CMakeCache.txt" -Pattern "^CMAKE_HOME_DIRECTORY:INTERNAL=(.+)$" | Select-Object -First 1
    if ($homeLine) {
        $cachedSrc = ($homeLine.Matches[0].Groups[1].Value -replace "/", "\").TrimEnd("\")
        $currentSrc = ($Workspace -replace "/", "\").TrimEnd("\")
        if ($cachedSrc -ine $currentSrc) {
            Write-Host "Workspace path changed ($cachedSrc -> $currentSrc), resetting CMake cache..." -ForegroundColor Yellow
            $needFullClean = $true
        }
    }
}
if ($needFullClean) {
    foreach ($dir in @($buildDir, $installDir)) {
        if (Test-Path $dir) {
            Write-Host "Removing: $dir"
            Remove-Item -LiteralPath $dir -Recurse -Force
        }
    }
}

# ---------- 2. 配置（全量构建或尚未配置时） ----------
if ($needFullClean -or -not (Test-Path "$buildDir\build.ninja")) {
    Write-Host "=== CMake Configure ===" -ForegroundColor Cyan
    $configure = "`"$Cmake`" -S `"$Workspace`" -B `"$buildDir`" -G Ninja " +
                 "-DCMAKE_BUILD_TYPE=$BuildType -DCMAKE_MAKE_PROGRAM=`"$Ninja`" " +
                 "-DCMAKE_PREFIX_PATH=`"$QtDir`" -DCMAKE_INSTALL_PREFIX=`"$installDir`" " +
                 "-DCMAKE_C_COMPILER=`"$ClExe`" -DCMAKE_CXX_COMPILER=`"$ClExe`" " +
                 "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON"
    Invoke-InVsEnv $configure "CMake configure"
}

# ---------- 3. 编译 ----------
Write-Host "=== CMake Build (parallel $MaxParallel) ===" -ForegroundColor Cyan
Invoke-InVsEnv "`"$Cmake`" --build `"$buildDir`" --parallel $MaxParallel" "CMake build"

# ---------- 4. 安装 + 部署 ----------
& "$PSScriptRoot\install.ps1" -BuildType $BuildType -Force:($Mode -eq "Full")
if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { throw "Install failed" }

$sw.Stop()
Write-Host ""
Write-Host ("=== {0} build finished in {1:N1}s ===" -f $Mode, $sw.Elapsed.TotalSeconds) -ForegroundColor Green
Write-Host "Run: $installDir\bin\$AppName.exe"
