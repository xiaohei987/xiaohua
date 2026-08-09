# Keep this file ASCII-only so Windows PowerShell 5.1 can parse it without a UTF-8 BOM.
# This process is detached from VS Code and stops the backend after qemu exits.

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptDir
$sessionMarker = Join-Path $projectRoot ".emulator-session"

# Only one detached watcher is needed, even when the launch task is clicked twice.
$watchMutex = New-Object -TypeName System.Threading.Mutex -ArgumentList @($false, "XiaohuaEmulatorBackendWatcher")
$watchMutexAcquired = $false

try {
    try {
        $watchMutexAcquired = $watchMutex.WaitOne(0)
    } catch [System.Threading.AbandonedMutexException] {
        $watchMutexAcquired = $true
    }

    if (-not $watchMutexAcquired) {
        Write-Host "[watch] another watcher is already active, exit."
        exit 0
    }

    Write-Host "[watch] watcher armed."

    function Get-QemuRunning {
        (& tasklist.exe 2>$null | Select-String -Pattern 'qemu-system-x86_64\.exe') -ne $null
    }

    # The watcher may start before the emulator while the APK is still building.
    $appearDeadline = (Get-Date).AddSeconds(300)
    while ((Get-Date) -lt $appearDeadline) {
        if (Get-QemuRunning) { break }
        Start-Sleep -Seconds 2
    }

    if (-not (Get-QemuRunning)) {
        Write-Host "[watch] no qemu process within 300s, backend untouched."
        exit 0
    }

    Write-Host "[watch] emulator detected."

    while (Get-QemuRunning) {
        Start-Sleep -Seconds 2
    }

    Write-Host "[watch] emulator closed, stopping backend on port 8080."

    # Handle the race where qemu closes while Spring Boot is still starting.
    $stopDeadline = (Get-Date).AddSeconds(20)
    while ((Get-Date) -lt $stopDeadline) {
        $connections = Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue
        if ($connections) {
            foreach ($procId in ($connections.OwningProcess | Sort-Object -Unique)) {
                try {
                    Stop-Process -Id $procId -Force -ErrorAction Stop
                    Write-Host "[watch] stopped backend PID $procId"
                } catch {
                    Write-Host "[watch] failed to stop PID ${procId}: $($_.Exception.Message)"
                }
            }
            break
        }
        Start-Sleep -Seconds 1
    }

    Remove-Item -Path $sessionMarker -Force -ErrorAction SilentlyContinue
    Write-Host "[watch] session marker cleared."
} finally {
    if ($watchMutexAcquired) {
        $watchMutex.ReleaseMutex()
    }
    if ($watchMutex) {
        $watchMutex.Dispose()
    }
}
