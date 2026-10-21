# 启动本地后端，自动加载项目根目录的 .env 文件

$ErrorActionPreference = "Stop"

# 统一 UTF-8 输出，解决 VS Code 终端中文日志乱码
# （JVM 默认按 UTF-8 输出，但 Windows 控制台代码页默认 GBK/936，两端不对齐就花。
#   chcp 65001 把控制台切到 UTF-8；JAVA_TOOL_OPTIONS 让 JVM 的 stdout/stderr 也显式 UTF-8。）
chcp 65001 > $null
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$env:JAVA_TOOL_OPTIONS = "-Dfile.encoding=UTF-8 -Dsun.stdout.encoding=UTF-8 -Dsun.stderr.encoding=UTF-8"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectRoot = Split-Path -Parent $scriptDir
$envFile = Join-Path $projectRoot ".env"

if (Test-Path $envFile) {
    Write-Host "Loading $envFile"
    Get-Content $envFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
            $idx = $line.IndexOf("=")
            $key = $line.Substring(0, $idx).Trim()
            $val = $line.Substring($idx + 1).Trim()
            [Environment]::SetEnvironmentVariable($key, $val, "Process")
        }
    }
} else {
    Write-Host "Warning: $envFile not found"
}

Set-Location (Join-Path $projectRoot "src\backend")

# 幂等：删了 launch.json 的 postDebugTask 后后端会常驻，反复 F5 时若 8080 已在监听
# 说明上次起的后端还活着，直接跳过（输出 endsPattern 让 VS Code 认为启动完成），
# 避免再 mvn spring-boot:run 起第二个、抢 8080 端口冲突。
$running = $false
try {
    $client = New-Object System.Net.Sockets.TcpClient
    $ar = $client.BeginConnect("localhost", 8080, $null, $null)
    if ($ar.AsyncWaitHandle.WaitOne(800) -and $client.Connected) { $running = $true }
    $client.Close()
} catch { }
if ($running) {
    Write-Host "[INFO] Building xiaohua-class-backend (already running check)"
    Write-Host "[backend] 8080 already listening, backend already running, skip mvn spring-boot:run"
    Write-Host "Started XiaohuaClassApplication (already running, skipped)"
    exit 0
}

$cwd = (Get-Location).Path -replace '\\', '/'
cmd /c "java -Dmaven.multiModuleProjectDirectory=$cwd -cp .mvn/wrapper/maven-wrapper.jar org.apache.maven.wrapper.MavenWrapperMain spring-boot:run"
