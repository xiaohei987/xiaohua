@echo off
chcp 65001 >nul
title 小桦补习班 - 启动中...
setlocal enabledelayedexpansion

:: ========================================
:: 小桦补习班 - 一键启动/停止
:: 双击即启动，按 Ctrl+C 后选择是否退出
:: ========================================

set "PROJECT_DIR=%~dp0"
set "PROJECT_DIR=%PROJECT_DIR:~0,-1%"
set "BACKEND_DIR=%PROJECT_DIR%\backend"
set "FRONTEND_DIR=%PROJECT_DIR%\frontend"
set "DB_SCRIPT=%PROJECT_DIR%\database\schema.sql"
set "DATA_SCRIPT=%PROJECT_DIR%\database\data.sql"
set "HISTORY_SCRIPT=%PROJECT_DIR%\database\history_data.sql"
set "EXAM_DATA_SCRIPT=%PROJECT_DIR%\database\exam_seed_data.sql"
set "MAVEN=%PROJECT_DIR%\.tools\apache-maven-3.9.15\bin\mvn.cmd"
set "FLUTTER=C:\Users\xiaohei\flutter\bin\flutter.bat"

set "MYSQL_USER=root"
set "MYSQL_PASS=13117782796a-z"
set "MYSQL_DB=xiaohua_class"

:: ========================================
:: 1. 清理已有进程
:: ========================================
echo [1/4] 正在清理已有进程...

:: 强制关闭所有相关进程
taskkill /F /FI "WINDOWTITLE eq 后端服务*" >nul 2>&1
taskkill /T /F /IM java.exe >nul 2>&1
taskkill /T /F /IM javaw.exe >nul 2>&1
taskkill /T /F /IM dart.exe >nul 2>&1
taskkill /T /F /IM flutter.exe >nul 2>&1

:: 等 3 秒让端口释放
timeout /t 3 /nobreak >nul

echo        完成
echo.

:: ========================================
:: 2. 检查 MySQL
:: ========================================
echo [2/4] 检查 MySQL...

:: 用 PowerShell 检查服务状态（比 sc query + find 更可靠）
powershell -Command "try { $s=Get-Service MySQL80 -ErrorAction Stop; if($s.Status -eq 'Running'){exit 0}else{exit 1} } catch { exit 1 }" >nul 2>&1
if errorlevel 1 (
    echo        MySQL 未运行，正在启动...
    net start MySQL80 >nul 2>&1
    if errorlevel 1 (
        echo        [错误] 无法启动 MySQL，请检查服务名称是否为 MySQL80
        pause
        exit /b 1
    )
    timeout /t 3 /nobreak >nul
    echo        MySQL 已启动
) else (
    echo        MySQL 正在运行
)
echo.

:: ========================================
:: 3. 检查数据库
:: ========================================
echo [3/4] 检查数据库...

:: 测试数据库连接（注意：-p 和密码之间不能有空格时，密码不能加引号）
mysql -u%MYSQL_USER% -p%MYSQL_PASS% -e "USE %MYSQL_DB%" >nul 2>&1
if errorlevel 1 (
    echo        数据库不存在，正在初始化...
    mysql -u%MYSQL_USER% -p%MYSQL_PASS% < "%DB_SCRIPT%" >nul 2>&1
    if errorlevel 1 (
        echo        [错误] 数据库初始化失败
        pause
        exit /b 1
    )
    echo        正在导入初始数据...
    mysql -u%MYSQL_USER% -p%MYSQL_PASS% < "%DATA_SCRIPT%" >nul 2>&1
    mysql -u%MYSQL_USER% -p%MYSQL_PASS% < "%HISTORY_SCRIPT%" >nul 2>&1
    mysql -u%MYSQL_USER% -p%MYSQL_PASS% < "%EXAM_DATA_SCRIPT%" >nul 2>&1
    echo        数据库初始化完成
) else (
    echo        数据库已就绪
)
echo.

:: ========================================
:: 4. 启动后端
:: ========================================
echo [4/4] 启动后端服务...

:: 启动后端（独立最小化窗口，通过 cmd /c 间接执行 .cmd 脚本）
cd /d "%BACKEND_DIR%"
start "后端服务" /min cmd /c call "%MAVEN%" -s settings-aliyun.xml spring-boot:run

:: 等待 Java 进程出现，记录 PID（用于退出时精准关闭）
timeout /t 4 /nobreak >nul
powershell -Command "$p = Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*xiaohua-class-backend*' } | Select-Object -First 1; if ($p) { $p.ProcessId | Out-File -FilePath '%PROJECT_DIR%\.backend_pid' -Encoding ASCII }" >nul 2>&1

:: 等待后端就绪
echo        等待后端就绪（约 15-30 秒）...
set /a wait_count=0
:wait_backend
timeout /t 2 /nobreak >nul
set /a wait_count+=1

:: 用 PowerShell 检测 8080 端口
powershell -Command "$c=New-Object Net.Sockets.TcpClient; try { $c.Connect('127.0.0.1',8080); exit 0 } catch { exit 1 }" >nul 2>&1
if errorlevel 1 (
    if !wait_count! gtr 30 (
        echo.
        echo [错误] 后端启动超时（60秒）
        echo.
        echo 可能原因：
        echo   1. 8080 端口被其他程序占用
        echo   2. Maven 依赖下载较慢
        echo   3. 数据库连接失败
        echo.
        echo 请检查弹出的【后端服务】窗口中的错误日志。
        pause
        exit /b 1
    )
    goto wait_backend
)
echo        后端启动成功！
echo.

:: ========================================
:: 启动前端
:: ========================================
echo ========================================
echo 项目已启动
echo.
echo   前端: http://localhost:9100
echo   后端: http://localhost:8080
echo.
echo   账号: admin / teacher1 / student1
echo   密码: 123456
echo ========================================
echo.
echo 按 q 可停止前端并选择是否退出
echo.

cd /d "%FRONTEND_DIR%"
call "%FLUTTER%" run -d web-server --web-port 9100

:: ========================================
:: 退出清理
:: ========================================
echo.
echo ----------------------------------------
set /p confirm="是否退出并关闭所有服务？(Y/N) "

if /i "%confirm%"=="Y" (
    echo.
    echo 正在关闭所有服务...

    :: 用 PID 精准关闭后端 Java 进程（之前启动时记录的）
    if exist "%PROJECT_DIR%\.backend_pid" (
        set /p BACKEND_PID=<"%PROJECT_DIR%\.backend_pid"
        if not "!BACKEND_PID!"=="" (
            taskkill /F /PID !BACKEND_PID! >nul 2>&1
        )
        del "%PROJECT_DIR%\.backend_pid" >nul 2>&1
    )
    :: Fallback：强制关闭所有相关进程
    taskkill /T /F /IM java.exe >nul 2>&1
    taskkill /T /F /IM javaw.exe >nul 2>&1
    taskkill /T /F /IM dart.exe >nul 2>&1
    taskkill /T /F /IM flutter.exe >nul 2>&1
    echo        后端已关闭

    :: 关闭 MySQL
    net stop MySQL80 >nul 2>&1
    if errorlevel 1 (
        echo        MySQL 关闭失败（可能需要管理员权限）
    ) else (
        echo        MySQL 已关闭
    )

    echo.
    echo 所有服务已关闭，再见！
    timeout /t 2 >nul
    exit 0
) else (
    echo.
    echo 服务保持运行，脚本退出。
    timeout /t 2 >nul
    exit 0
)
