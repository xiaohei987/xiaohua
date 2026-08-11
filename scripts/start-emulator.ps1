# 启动 Android 模拟器（默认 pixel6）并等待 boot 完成。
# F5 时由 tasks.json 的 "emulator: 启动模拟器" 任务调用，作为 "adb: 端口转发" 的前置依赖。
#
# 行为：
#   - 已有设备在线 -> 直接跳过（重复 F5 不会重启模拟器）。
#   - 无设备 -> 启动 AVD，清除快照恢复的旧 App 前台状态，再等 sys.boot_completed=1。
#   - 任何情况都 exit 0（不阻塞 F5，仅警告）。
#
# 为什么直接调 emulator.exe 而不是 flutter emulators --launch：
#   实测在 PowerShell 5.1 下经 flutter.bat 启动模拟器不稳定（子进程未起来就返回，
#   没有 qemu 进程）。直接 Start-Process emulator.exe 更可靠。
#
# 环境变量：
#   EMULATOR_ID            模拟器 AVD 名（默认 pixel6）
#   EMULATOR_BOOT_TIMEOUT  等 boot 完成的总超时秒数（默认 60）
#
# 编码注意：Write-Host 输出一律英文。PS 5.1 按 GBK 读无 BOM 的 UTF-8 脚本，
# 中文进字符串会乱码并破坏语法（注释里的中文不影响）。

$ErrorActionPreference = "Stop"

function Find-Adb {
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @(
        "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe",
        "$env:ANDROID_HOME\platform-tools\adb.exe",
        "C:\Users\xiaohei\android-sdk\platform-tools\adb.exe"
    )
    foreach ($p in $candidates) { if ($p -and (Test-Path $p)) { return $p } }
    return $null
}

function Find-Emulator {
    $roots = @($env:ANDROID_SDK_ROOT, $env:ANDROID_HOME, "C:\Users\xiaohei\android-sdk")
    foreach ($r in $roots) {
        if ($r) {
            $exe = Join-Path $r "emulator\emulator.exe"
            if (Test-Path $exe) { return $exe }
        }
    }
    $cmd = Get-Command emulator -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}

$adb = Find-Adb
$emulatorExe = Find-Emulator
if (-not $adb -or -not $emulatorExe) {
    Write-Host "[emulator] adb or emulator.exe not found, skip emulator launch."
    exit 0
}

$startupMutex = New-Object -TypeName System.Threading.Mutex -ArgumentList @($false, "XiaohuaEmulatorStartup")
$startupMutexAcquired = $false
try {
$startupMutexAcquired = $startupMutex.WaitOne([TimeSpan]::FromMinutes(2))
if (-not $startupMutexAcquired) {
    Write-Host "[emulator] another emulator startup is already in progress, skip."
    exit 0
}

# Starting the ADB server before qemu avoids paying the server cold-start cost
# while the emulator is already trying to register its transport.
& $adb start-server | Out-Null

$emulatorId = "pixel6"
if ($env:EMULATOR_ID) { $emulatorId = $env:EMULATOR_ID }

$timeout = 60
if ($env:EMULATOR_BOOT_TIMEOUT) {
    $t = 0
    if ([int]::TryParse($env:EMULATOR_BOOT_TIMEOUT, [ref]$t) -and $t -gt 0) { $timeout = $t }
}

# Guard against duplicate emulators. Old check only matched adb "device" state, so while
# an emulator was booting/offline (adb shows offline, not device) it looked like "no device"
# and each F5 launched another. Detect any running qemu via tasklist (external command,
# immune to the PowerShell ErrorActionPreference=Stop quirk that made Get-Process empty here).
$running = & tasklist.exe 2>$null | Select-String -Pattern 'qemu-system-x86_64\.exe'
if ($running) {
    $online = & $adb devices | Select-String -Pattern "\bdevice\s*$"
    if ($online) {
        # F5 will launch the app exactly once after this task. Stop any stale
        # instance left by a previous debug session before Flutter attaches.
        & $adb shell am force-stop com.example.frontend 2>$null | Out-Null
        & $adb shell input keyevent KEYCODE_HOME 2>$null | Out-Null
        Write-Host "[emulator] emulator already running and online, skip launch."
    } else {
        Write-Host "[emulator] qemu process running but adb shows no 'device' (offline / booting)."
        Write-Host "[emulator] NOT starting another (that is what piles up duplicate windows)."
        Write-Host "[emulator] If stuck: end qemu-system-x86_64 & emulator in Task Manager, then F5."
    }
    & $adb devices
    exit 0
}

Write-Host "[emulator] no device online, launching AVD '$emulatorId' via $emulatorExe ..."
# Do not restore the Quick Boot snapshot. A snapshot can contain the app in the
# foreground, so restoring it makes the emulator show one app before Flutter
# starts the current debug session. That looks like a double launch and can
# leave the old Flutter engine wedged underneath the new session. A full boot
# is slower, but it gives F5 exactly one app owner.
# This AVD has hw.gpu.enabled=no in config.ini. The explicit host GPU override
# was measured on this machine: ADB attached in about 3s instead of timing out
# after 120s. Disabling the boot animation also shortens readiness time.
Start-Process -FilePath $emulatorExe -ArgumentList @(
    "-avd", $emulatorId,
    "-gpu", "host",
    "-no-boot-anim",
    "-no-snapshot-load",
    "-no-snapshot-save"
) -WindowStyle Minimized | Out-Null

$deadline = (Get-Date).AddSeconds($timeout)

# 1) 等设备出现在 adb
Write-Host "[emulator] waiting for device (normally 5-15 s, max $timeout s) ..."
$attached = $false
while ((Get-Date) -lt $deadline) {
    $online = & $adb devices | Select-String -Pattern "\bdevice\s*$"
    if ($online) { $attached = $true; break }
    Start-Sleep -Milliseconds 500
}

if (-not $attached) {
    Write-Host "[emulator] device did not attach within $timeout s, give up (will not block F5)."
    exit 0
}

# default_boot 可能把上次关闭前位于前台的 App 一并恢复。若不先清掉，用户会先
# 看到旧实例恢复，安装完成后又看到新实例启动，表现为“打开两次”。
$targetPackage = "com.example.frontend"
Write-Host "[emulator] clearing app state restored by the Quick Boot snapshot ..."
$oldPreference = $ErrorActionPreference
$ErrorActionPreference = "Continue"
& $adb shell am force-stop $targetPackage 2>$null | Out-Null
& $adb shell input keyevent KEYCODE_HOME 2>$null | Out-Null
$ErrorActionPreference = $oldPreference

# 2) 等 boot 完成（设备出现但没 boot 完时部署 app 会失败）
Write-Host "[emulator] device attached, waiting for sys.boot_completed=1 ..."
$booted = $false
while ((Get-Date) -lt $deadline) {
    $bc = (& $adb shell getprop sys.boot_completed 2>$null).Trim()
    if ($bc -eq "1") { $booted = $true; break }
    Start-Sleep -Milliseconds 500
}

if ($booted) {
    Write-Host "[emulator] boot completed, device ready."
} else {
    Write-Host "[emulator] attached but boot_completed not set within timeout; continuing anyway."
}
& $adb devices
} finally {
    if ($startupMutexAcquired) { $startupMutex.ReleaseMutex() }
    $startupMutex.Dispose()
}
