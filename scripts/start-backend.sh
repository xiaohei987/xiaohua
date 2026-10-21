#!/usr/bin/env bash
# 启动本地后端，自动加载项目根目录的 .env 文件

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ENV_FILE="$PROJECT_ROOT/.env"

if [ -f "$ENV_FILE" ]; then
    echo "Loading $ENV_FILE"
    set -a
    # shellcheck source=/dev/null
    . "$ENV_FILE"
    set +a
else
    echo "Warning: $ENV_FILE not found"
fi

cd "$PROJECT_ROOT/src/backend"
./mvnw spring-boot:run
