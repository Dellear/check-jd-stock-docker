#!/bin/bash
set -e

TOTAL_STEPS=5
CURRENT_STEP=0
# 打印步骤标题，例如：==== [1/5] 更新代码 ====
step() {
  CURRENT_STEP=$((CURRENT_STEP + 1))
  echo -e "\n==== [${CURRENT_STEP}/${TOTAL_STEPS}] $1 ===="
}

# 启动时先更新代码，失败不影响容器启动
step "更新代码"
echo -e "仓库地址：${REPO_URL}"
cd /workspace
git remote set-url origin "${REPO_URL}"
BRANCH=$(git rev-parse --abbrev-ref HEAD)
# 拉取远程代码后强制重置，丢弃容器内对已跟踪文件的修改（未跟踪的 config、node_modules 不受影响）
if git fetch origin "${BRANCH}" && git reset --hard "origin/${BRANCH}"; then
  echo -e "代码已更新到 $(git log -1 --format='%h %s')"
else
  echo -e "代码更新失败，继续使用现有代码"
fi

step "安装 npm 依赖"
(cd /workspace/scripts && npm install && npm cache clean --force) || echo -e "npm install 失败"

step "初始化配置文件"
# 确保 config 目录存在
mkdir -p /workspace/config

# 如果 config 目录为空，从 config-example 复制示例文件
if [ -z "$(ls -A /workspace/config)" ] && [ -d /workspace/config-example ]; then
  echo -e "检测到 config 目录为空，复制示例文件..."
  cp /workspace/config-example/* /workspace/config/
  echo -e "已复制示例文件到 config 目录"
fi

# 检查并初始化 .env 文件
if [ ! -f /workspace/config/.env ]; then
  if [ -f /workspace/config-example/.env.example ]; then
    echo -e "检测到 .env.example 但不存在 .env 文件，自动创建 .env"
    cp /workspace/config-example/.env.example /workspace/config/.env
    echo -e "已创建 .env 文件，请修改其中的配置"
  else
    echo -e "警告：未找到 .env 配置文件，通知功能可能无法正常工作"
  fi
fi

# 检查并初始化 crontab.list 文件
if [ ! -f /workspace/config/crontab.list ]; then
  if [ -f /workspace/config-example/crontab.list ]; then
    echo -e "检测到 crontab.list 示例但不存在 crontab.list 文件，自动创建"
    cp /workspace/config-example/crontab.list /workspace/config/crontab.list
    echo -e "已创建 crontab.list 文件（默认已注释，需手动启用）"
  fi
fi
echo -e "配置文件检查完成"

step "加载定时任务"
if [ -f /workspace/config/crontab.list ]; then
  echo -e "存在crontab.list，使用crontab.list添加定时任务"
  crontab /workspace/config/crontab.list
  echo -e "当前的定时任务如下：\n"
  crontab -l
else
  echo -e "没有检测到crontab.list文件，暂无定时任务"
fi

step "启动 crond"
crond -f
