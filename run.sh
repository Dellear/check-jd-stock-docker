#!/bin/bash
mkdir -p /workspace/logs || exit 1
cd /workspace/scripts || exit 1
LOG_FILE="/workspace/logs/$(date '+%Y-%m-%d_%H-%M-%S').log"

# 日志同时输出到控制台和文件。
exec > >(tee -a "$LOG_FILE") 2>&1

# 随机抖动 0-15 秒，避免每次都在固定时刻发起请求，降低风控概率。
JITTER=$((RANDOM % 16))
echo "随机等待 ${JITTER} 秒..."
sleep "$JITTER"

SCRIPT=${1:-'check-stock.js'}
MACHINE=${2:-''}
exec node "$SCRIPT" "$MACHINE"
