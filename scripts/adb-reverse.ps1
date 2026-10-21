# 为 Android 模拟器建立 8080 端口转发（模拟器内 localhost:8080 -> 宿主机 8080）
# 配合 src/frontend/lib/config/app_config.dart 的 apiBase = http://localhost:8080/api 使用。
#
# 为什么需要：Android 模拟器内的 localhost 指向模拟器自己，不是宿主机；本机 pixel6
# 模拟器的 10.0.2.2 虚拟路由又已损坏（Network is unreachable）。
# 唯一可靠方案 = app_config 用 localhost + adb reverse tcp:8080 tcp:8080。
#
# F5 时由 .vscode/tasks.json 的 "adb: 端口转发" 任务自动调用。
# 无论是否检测到设备都 exit 0（不阻塞 F5）：Web/Windows 桌面调试无需桥接。
#
# 编码注意：Write-Host 输出一律用英文。PowerShell 5.1 默认按 GBK 读取无 BOM 的
# UTF-8 脚本，中文进字符串会乱码并破坏语法（注释里的中文不影响执行）。
# 等待时长可用环境变量 ADB_REVERSE_WAIT 覆盖（秒，默认 30）。

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptDir
$sessionMarker = Join-Path $projectRoot ".emulator-session"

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

$adb = Find-Adb
if (-not $adb) {
    Write-Host "[adb-reverse] adb not found, skip port forwarding (Web/desktop debug can ignore)."
    exit 0
}

Write-Host "[adb-reverse] using adb: $adb"

$waitSecs = 30
if ($env:ADB_REVERSE_WAIT) {
    $t = 0
    if ([int]::TryParse($env:ADB_REVERSE_WAIT, [ref]$t)) { $waitSecs = $t }
}

$deadline = (Get-Date).AddSeconds($waitSecs)
$online = $null
while ((Get-Date) -lt $deadline) {
    $online = & $adb devices | Select-String -Pattern "\bdevice\s*$"
    if ($online) { break }
    Start-Sleep -Milliseconds 1000
}

if (-not $online) {
    Write-Host "[adb-reverse] no Android device/emulator detected in $waitSecs s, skip."
    # 本次 F5 没用模拟器（Web/桌面调试）-> 清掉上一次模拟器调试可能残留的会话标记，
    # 否则 postDebugTask 会误判成"刚关模拟器"而把后端杀了。
    if (Test-Path $sessionMarker) {
        Remove-Item $sessionMarker -Force
        Write-Host "[adb-reverse] cleared stale emulator-session marker (not an emulator session)."
    }
    Write-Host "[adb-reverse] Web/desktop debug can ignore; for emulator, start it BEFORE pressing F5."
    exit 0
}

Write-Host "[adb-reverse] connected devices:"
& $adb devices

Write-Host "[adb-reverse] setting reverse tcp:8080 -> tcp:8080"
# adb reverse 对同端口会覆盖旧规则，无需先 remove（--remove 在无规则时写 stderr 会中断脚本）。
# 模拟器刚 boot 完时 adb server 偶发不稳，reverse 可能静默失败（exit 0 但无规则），重试一次。
& $adb reverse tcp:8080 tcp:8080
$rules = & $adb reverse --list
if (-not ($rules | Select-String -Quiet "tcp:8080")) {
    Write-Host "[adb-reverse] first attempt produced no rule, retrying ..."
    Start-Sleep -Seconds 1
    & $adb reverse tcp:8080 tcp:8080
}

Write-Host "[adb-reverse] current reverse rules:"
& $adb reverse --list
$finalRules = & $adb reverse --list
if ($finalRules | Select-String -Quiet "tcp:8080") {
    Write-Host "[adb-reverse] OK: emulator localhost:8080 bridged to host 8080"
} else {
    Write-Host "[adb-reverse] WARNING: reverse rule still missing after retry."
}

# 写会话标记：本次 F5 确实用了模拟器。postDebugTask（post-debug-stop.ps1）据此判断
# "只有模拟器关了才停后端"。设备不在线的分支已在上面清掉标记，Web/桌面调试不受影响。
Set-Content -Path $sessionMarker -Value "emulator session active" -Force -ErrorAction SilentlyContinue
Write-Host "[adb-reverse] wrote emulator-session marker for postDebugTask."
