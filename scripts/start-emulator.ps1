# 启动 Android 模拟器（默认 pixel6）并等待 boot 完成。
# F5 时由 tasks.json 的 "emulator: 启动模拟器" 任务调用，作为 "adb: 端口转发" 的前置依赖。
#
# 行为：
#   - 已有设备在线 -> 直接跳过（重复 F5 不会重启模拟器）。
#   - 无设备 -> 用 Start-Process 异步启动 emulator.exe -avd <id>，再等 sys.boot_completed=1。
#   - 任何情况都 exit 0（不阻塞 F5，仅警告）。
#
# 为什么直接调 emulator.exe 而不是 flutter emulators --launch：
#   实测在 PowerShell 5.1 下经 flutter.bat 启动模拟器不稳定（子进程未起来就返回，
#   没有 qemu 进程）。直接 Start-Process emulator.exe 更可靠。
#
# 环境变量：
#   EMULATOR_ID            模拟器 AVD 名（默认 pixel6）
#   EMULATOR_BOOT_TIMEOUT  等 boot 完成的总超时秒数（默认 120）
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

$emulatorId = "pixel6"
if ($env:EMULATOR_ID) { $emulatorId = $env:EMULATOR_ID }

$timeout = 120
if ($env:EMULATOR_BOOT_TIMEOUT) {
    $t = 0
    if ([int]::TryParse($env:EMULATOR_BOOT_TIMEOUT, [ref]$t) -and $t -gt 0) { $timeout = $t }
}

# 已有设备在线则跳过
$online = & $adb devices | Select-String -Pattern "\bdevice\s*$"
if ($online) {
    Write-Host "[emulator] device already online, skip launch."
    & $adb devices
    exit 0
}

Write-Host "[emulator] no device online, launching AVD '$emulatorId' via $emulatorExe ..."
# Start-Process 异步启动 emulator（不阻塞脚本），最小化窗口；emulator 作为独立进程持续运行
Start-Process -FilePath $emulatorExe -ArgumentList @("-avd", $emulatorId) -WindowStyle Minimized | Out-Null

$deadline = (Get-Date).AddSeconds($timeout)

# 1) 等设备出现在 adb
Write-Host "[emulator] waiting for device to attach (up to $timeout s) ..."
$attached = $false
while ((Get-Date) -lt $deadline) {
    $online = & $adb devices | Select-String -Pattern "\bdevice\s*$"
    if ($online) { $attached = $true; break }
    Start-Sleep -Seconds 2
}

if (-not $attached) {
    Write-Host "[emulator] device did not attach within $timeout s, give up (will not block F5)."
    exit 0
}

# 2) 等 boot 完成（设备出现但没 boot 完时部署 app 会失败）
Write-Host "[emulator] device attached, waiting for sys.boot_completed=1 ..."
$booted = $false
while ((Get-Date) -lt $deadline) {
    $bc = (& $adb shell getprop sys.boot_completed 2>$null).Trim()
    if ($bc -eq "1") { $booted = $true; break }
    Start-Sleep -Seconds 2
}

if ($booted) {
    Write-Host "[emulator] boot completed, device ready."
} else {
    Write-Host "[emulator] attached but boot_completed not set within timeout; continuing anyway."
}
& $adb devices
