# 停止本地后端：按 8080 端口定位并结束后端进程（幂等；找不到则什么都不做）
# 注意：按端口定位，避免误杀系统里其他 java 进程（如 Flutter / Gradle daemon）

$conn = Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue
if ($conn) {
    $backendPids = $conn.OwningProcess | Sort-Object -Unique
    foreach ($procId in $backendPids) {
        try {
            Stop-Process -Id $procId -Force -ErrorAction Stop
            Write-Host "已停止后端进程 (PID $procId)"
        } catch {
            Write-Host "停止 PID $procId 失败: $($_.Exception.Message)"
        }
    }
} else {
    Write-Host "未发现监听 8080 的后端进程，无需停止"
}
