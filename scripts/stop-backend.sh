#!/usr/bin/env bash
# 停止本地后端：按 8080 端口定位并结束进程（幂等；找不到则什么都不做）
# 注意：按端口定位，避免误杀系统里其他 java 进程（如 Flutter / Gradle daemon）

PIDS=$(lsof -ti tcp:8080 2>/dev/null || true)
if [ -n "$PIDS" ]; then
    for PID in $PIDS; do
        kill -9 "$PID" 2>/dev/null || true
        echo "已停止后端进程 (PID $PID)"
    done
else
    echo "未发现监听 8080 的后端进程，无需停止"
fi
