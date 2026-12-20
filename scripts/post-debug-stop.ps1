# postDebugTask 专用：debug 会话结束后，仅在"模拟器已关闭"时才停后端。
#
# 为什么不能直接无脑杀后端：
#   1) 用户主动 Shift+F5 停 debug 改前端代码时，模拟器还开着，此时不应杀后端（否则每次
#      重启 app 都要等 Spring Boot 重新启动十几秒）。所以要先判断模拟器在不在。
#   2) 关模拟器时 qemu-system-x86_64.exe 进程退出有 2-5s 延迟，而 postDebugTask 几乎在
#      debug 会话断开的瞬间触发，单次检测会误判"模拟器还在"而漏杀 -> 循环等几秒确认。
#   3) Web/Windows 桌面调试根本没模拟器，不能因为"没检测到 qemu"就把后端杀了。用项目根的
#      .emulator-session 标记文件区分：标记存在 = 本次 F5 确实用过模拟器（由 adb-reverse.ps1
#      在建桥成功时写入；检测不到设备时删除）。
#
# 编码注意：Write-Host 输出一律英文。PS 5.1 按 GBK 读无 BOM 的 UTF-8 脚本，
# 中文进字符串会乱码并破坏语法（注释里的中文不影响执行）。

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptDir
$marker = Join-Path $projectRoot ".emulator-session"

# 没有 marker = 本次 F5 没经过模拟器（Web/桌面调试），后端原样保留。
if (-not (Test-Path $marker)) {
    Write-Host "[post-debug] no emulator-session marker -> web/desktop debug, keep backend alive."
    exit 0
}

Write-Host "[post-debug] marker found, waiting up to 6s to see if emulator closed ..."

# 循环检测 qemu 进程：消失 = 模拟器已关 -> 杀后端；一直都在 = 只是停 debug 改代码 -> 保留。
$deadline = (Get-Date).AddSeconds(6)
$stopped = $false
while ((Get-Date) -lt $deadline) {
    $alive = & tasklist.exe 2>$null | Select-String -Pattern 'qemu-system-x86_64\.exe'
    if (-not $alive) {
        Write-Host "[post-debug] emulator process gone -> stop backend on port 8080."
        $conn = Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue
        if ($conn) {
            foreach ($procId in ($conn.OwningProcess | Sort-Object -Unique)) {
                try {
                    Stop-Process -Id $procId -Force -ErrorAction Stop
                    Write-Host "[post-debug] stopped backend PID $procId"
                } catch {
                    Write-Host "[post-debug] stop PID $procId failed: $($_.Exception.Message)"
                }
            }
        } else {
            Write-Host "[post-debug] nothing listening on 8080, no backend to stop."
        }
        Remove-Item -Path $marker -Force -ErrorAction SilentlyContinue
        Write-Host "[post-debug] removed emulator-session marker."
        $stopped = $true
        break
    }
    Start-Sleep -Seconds 1
}

if (-not $stopped) {
    Write-Host "[post-debug] emulator still running after 6s -> treat as 'stop debug to edit', keep backend alive."
}
