#!/bin/bash
set -e

# 确保 config 目录存在
mkdir -p /workspace/config

# 如果 config 目录为空，从 config-example 复制示例文件
if [ -z "$(ls -A /workspace/config)" ] && [ -d /workspace/config-example ]; then
  echo -e "检测到 config 目录为空，复制示例文件..."
  cp /workspace/config-example/* /workspace/config/
  echo -e "已复制示例文件到 config 目录\n"
fi

# 检查并初始化 .env 文件
if [ ! -f /workspace/config/.env ]; then
  if [ -f /workspace/config/.env.example ]; then
    echo -e "检测到 .env.example 但不存在 .env 文件，自动创建 .env"
    cp /workspace/config/.env.example /workspace/config/.env
    echo -e "已创建 .env 文件，请修改其中的配置\n"
  else
    echo -e "警告：未找到 .env 配置文件，通知功能可能无法正常工作\n"
  fi
fi

# 检查并初始化 crontab.list 文件
if [ ! -f /workspace/config/crontab.list ]; then
  if [ -f /workspace/config-example/crontab.list ]; then
    echo -e "检测到 crontab.list 示例但不存在 crontab.list 文件，自动创建"
    cp /workspace/config-example/crontab.list /workspace/config/crontab.list
    echo -e "已创建 crontab.list 文件（默认已注释，需手动启用）\n"
  fi
fi

if [ -f /workspace/config/crontab.list ]; then
  echo -e "存在crontab.list，使用crontab.list添加定时任务"
  crontab /workspace/config/crontab.list
  echo -e "当前的定时任务如下：\n"
  crontab -l
else
  echo -e "没有检测到crontab.list文件，暂无定时任务"
fi

crond -f