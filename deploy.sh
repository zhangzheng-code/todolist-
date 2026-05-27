#!/bin/bash
set -e

echo "=== Todolist 部署脚本 ==="

# 检测并安装 Docker
if ! command -v docker &> /dev/null; then
    echo "Docker 未安装，正在安装..."
    curl -fsSL https://get.docker.com | sh
    systemctl start docker
    systemctl enable docker
    echo "Docker 安装完成"
else
    echo "Docker 已安装"
fi

# 检测并安装 Docker Compose
if ! docker compose version &> /dev/null; then
    echo "Docker Compose 未安装，正在安装..."
    apt-get update && apt-get install -y docker-compose-plugin || \
    yum install -y docker-compose-plugin
    echo "Docker Compose 安装完成"
else
    echo "Docker Compose 已安装"
fi

# 配置阿里云镜像加速器
mkdir -p /etc/docker
cat > /etc/docker/daemon.json <<EOF
{
  "registry-mirrors": ["https://registry.cn-hangzhou.aliyuncs.com"]
}
EOF
systemctl daemon-reload
systemctl restart docker
echo "Docker 镜像加速器已配置"

# 克隆或更新代码
PROJECT_DIR="/opt/todolist"
if [ ! -d "$PROJECT_DIR" ]; then
    echo "请手动克隆项目到 $PROJECT_DIR"
    echo "git clone <your-repo-url> $PROJECT_DIR"
    exit 1
fi

cd "$PROJECT_DIR"

# 检查 .env 文件
if [ ! -f .env ]; then
    cp .env.example .env
    echo "请编辑 $PROJECT_DIR/.env 文件填入实际配置"
    echo "然后重新运行此脚本"
    exit 1
fi

# 拉取最新代码
git pull origin main

# 构建并启动容器
echo "正在构建并启动容器..."
docker compose up -d --build

# 清理旧镜像
docker image prune -f

# 等待服务启动
echo "等待服务启动..."
sleep 10

# 健康检查
if curl -s http://localhost/api/todos > /dev/null; then
    echo "=== 部署成功！==="
    echo "访问 http://$(curl -s ifconfig.me) 查看应用"
else
    echo "=== 服务可能未完全启动，请稍后重试 ==="
    echo "查看日志：docker compose logs -f"
fi
