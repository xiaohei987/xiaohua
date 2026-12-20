# 安装最新 debug APK 到已在线模拟器并自动启动 app。
# 由 .vscode/tasks.json 的 "apk: 安装并打开到模拟器" 任务调用，
# 前置条件（任务依赖已保证）：最新 APK 已构建、模拟器已 boot、adb reverse 已建好。
#
# 流程：
#   1. 找 adb，确认 app-debug.apk 存在
#   2. 防御性等待设备在线（前置任务已保证，这里兜底）
#   3. adb install -r 覆盖安装最新 debug APK
#   4. adb shell am start 自动打开 app
#
# 编码注意：Write-Host 输出一律英文。PowerShell 5.1 按 GBK 读无 BOM 的 UTF-8 脚本，
# 中文进字符串会乱码并破坏语法（注释里的中文不影响）。

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptDir

$pkg = "com.example.frontend"
$activity = "com.example.frontend.MainActivity"
$apk = Join-Path $projectRoot "src\frontend\build\app\outputs\flutter-apk\app-debug.apk"

function Find-Adb {
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @(
        "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe",
        "$env:ANDROID_HOME\platform-tools\adb.exe",
        "$env:ANDROID_SDK_ROOT\platform-tools\adb.exe",
        "C:\Users\xiaohei\android-sdk\platform-tools\adb.exe"
    )
    foreach ($p in $candidates) {
        if ($p -and (Test-Path $p)) { return $p }
    }
    return $null
}

# 准确判定模拟器安装的 APK 是否就是本地这份构建产物。
# dumpsys 的 lastUpdateTime 是日期文本，不是毫秒时间戳，不能拿来直接比较数字；
# 这里比较本地 APK 与设备 base.apk 的 SHA-256，并确认应用进程仍在运行。
function Test-SameBuildInstalled {
    param($Adb, $Pkg, $ApkPath)

    $running = (& $Adb shell pidof $Pkg 2>$null | Out-String).Trim()
    if ($running -eq "") { return $false }

    $pathLine = (& $Adb shell pm path $Pkg 2>$null | Select-Object -First 1 | Out-String).Trim()
    if (-not $pathLine.StartsWith("package:")) { return $false }
    $remoteApk = $pathLine.Substring("package:".Length)

    $remoteHashLine = (& $Adb shell sha256sum $remoteApk 2>$null | Out-String).Trim()
    if ($remoteHashLine -notmatch '^([0-9a-fA-F]{64})\s') { return $false }

    $localHash = (Get-FileHash -Path $ApkPath -Algorithm SHA256).Hash
    return ($localHash -eq $Matches[1])
}

function Start-DetachedEmulatorWatcher {
    $watcher = Join-Path $scriptDir "watch-emulator.ps1"
    if (-not (Test-Path $watcher)) {
        Write-Host "[apk] watcher script not found: $watcher"
        return
    }

    $watcherArgs = "-NoProfile -ExecutionPolicy Bypass -File `"$watcher`""
    Start-Process -FilePath "powershell.exe" -ArgumentList $watcherArgs -WindowStyle Hidden
    Write-Host "[apk] detached emulator watcher started."
}

# 两次点击可能产生两条独立的 VS Code 任务链。用系统互斥锁串行化最终的
# "检查 -> 安装 -> 打开"区间；后一条链拿到锁后会通过 SHA-256 判断并直接退出。
$launchMutex = [System.Threading.Mutex]::new($false, "XiaohuaDebugApkInstallLaunch")
$mutexAcquired = $false
try {
    Write-Host "[apk] waiting for the single-launch lock ..."
    $mutexAcquired = $launchMutex.WaitOne([TimeSpan]::FromMinutes(10))
    if (-not $mutexAcquired) {
        Write-Host "[apk] timed out waiting for the single-launch lock."
        exit 1
    }

$adb = Find-Adb
if (-not $adb) {
    Write-Host "[apk] adb not found, abort."
    exit 1
}

if (-not (Test-Path $apk)) {
    Write-Host "[apk] APK not found: $apk"
    Write-Host "[apk] Run 'flutter build apk --debug' first (or use the 'apk: 一键构建最新APK并打开' VS Code task, see tasks.json)."
    exit 1
}

# 1) 防御性等待设备在线（30s 兜底）
Write-Host "[apk] waiting for device online (up to 30 s) ..."
$deadline = (Get-Date).AddSeconds(30)
$online = $null
while ((Get-Date) -lt $deadline) {
    $online = & $adb devices | Select-String -Pattern "\bdevice\s*$"
    if ($online) { break }
    Start-Sleep -Seconds 2
}
if (-not $online) {
    Write-Host "[apk] no Android device/emulator online, abort."
    exit 1
}

# 独立于 VS Code 调试会话运行。即使占位 Dart 程序已经退出，关闭模拟器后仍会
# 自动停止后端。watch-emulator.ps1 内的互斥锁保证重复点击只保留一个监视器。
Start-DetachedEmulatorWatcher

# 幂等保护：同一份 APK 已装且 app 正在运行 -> 跳过安装+启动（任务链被触发两次时，
# 第二次不做任何事，app 不会被杀回桌面再开一次）
if (Test-SameBuildInstalled -Adb $adb -Pkg $pkg -ApkPath $apk) {
    Write-Host "[apk] same APK already installed and app running, skip install & launch."
    exit 0
}

# 2) 覆盖安装最新 debug APK
Write-Host "[apk] installing: $apk"
& $adb install -r $apk
if ($LASTEXITCODE -ne 0) {
    Write-Host "[apk] install FAILED (exit $LASTEXITCODE)."
    exit 1
}
Write-Host "[apk] install OK."

# 3) 自动打开 app
Write-Host "[apk] launching $pkg/$activity ..."
& $adb shell am start -W -n "$pkg/$activity"
if ($LASTEXITCODE -ne 0) {
    Write-Host "[apk] launch FAILED (exit $LASTEXITCODE)."
    exit 1
}
Write-Host "[apk] done: latest debug APK installed and opened on the emulator."
} finally {
    if ($mutexAcquired) { $launchMutex.ReleaseMutex() }
    $launchMutex.Dispose()
}
