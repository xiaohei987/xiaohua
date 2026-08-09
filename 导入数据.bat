@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"

echo ========================================
echo   导入 2025 生物、地理、政治背诵数据
echo ========================================
echo.
echo [警告] 修正版题目已重新分组，导入时会清空这三科现有背诵进度，
echo        避免旧 point_id 错误映射到新的知识点。
echo.
choice /C YN /N /M "确认已经备份数据库并继续导入？[Y/N]: "
if errorlevel 2 (
    echo 已取消，未修改数据库。
    exit /b 0
)

where mysql >nul 2>nul
if errorlevel 1 (
    echo [失败] 未找到 mysql 命令，请先安装 MySQL 客户端并加入 PATH。
    exit /b 1
)

if not defined DB_HOST set "DB_HOST=localhost"
if not defined DB_PORT set "DB_PORT=3306"
if not defined DB_NAME set "DB_NAME=xiaohua_class"
if not defined DB_USER set "DB_USER=root"
if not defined DB_PASS set /p "DB_PASS=请输入数据库密码: "

for %%F in (
    "database\biology_recite_seed_2025.sql"
    "database\geography_recite_seed_2025.sql"
    "database\politics_recite_seed_2025.sql"
) do (
    if not exist "%%~F" (
        echo [失败] 找不到 %%~F
        exit /b 1
    )
)

echo.
echo [1/3] 导入生物数据...
mysql -h "%DB_HOST%" -P "%DB_PORT%" -u "%DB_USER%" "-p%DB_PASS%" "%DB_NAME%" < "database\biology_recite_seed_2025.sql"
if errorlevel 1 goto :failed

echo [2/3] 导入地理数据...
mysql -h "%DB_HOST%" -P "%DB_PORT%" -u "%DB_USER%" "-p%DB_PASS%" "%DB_NAME%" < "database\geography_recite_seed_2025.sql"
if errorlevel 1 goto :failed

echo [3/3] 导入政治数据...
mysql -h "%DB_HOST%" -P "%DB_PORT%" -u "%DB_USER%" "-p%DB_PASS%" "%DB_NAME%" < "database\politics_recite_seed_2025.sql"
if errorlevel 1 goto :failed

echo.
echo [成功] 三科修正版数据全部导入完成。
exit /b 0

:failed
echo.
echo [失败] 数据导入中断，请检查上方 MySQL 错误；尚未执行的科目不会继续导入。
exit /b 1