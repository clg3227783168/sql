#!/bin/bash
# 自动化部署脚本

set -e

echo "🚀 开始自动化部署 MySQL到KWDB迁移工具..."

# 配置变量
PROJECT_NAME="mysql-to-kwdb-migrator"
DOCKER_IMAGE="mysql-kwdb-migrator:latest"
BACKUP_DIR="./backups/$(date +%Y%m%d_%H%M%S)"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查依赖
check_dependencies() {
    log_info "检查部署依赖..."
    
    if ! command -v docker &> /dev/null; then
        log_error "Docker未安装，请先安装Docker"
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        log_error "Docker Compose未安装，请先安装Docker Compose"
        exit 1
    fi
    
    log_info "依赖检查通过"
}

# 备份现有数据
backup_data() {
    if [ -d "./data" ] || [ -d "./output" ] || [ -d "./logs" ]; then
        log_info "备份现有数据到 $BACKUP_DIR"
        mkdir -p "$BACKUP_DIR"
        
        [ -d "./data" ] && cp -r ./data "$BACKUP_DIR/"
        [ -d "./output" ] && cp -r ./output "$BACKUP_DIR/"
        [ -d "./logs" ] && cp -r ./logs "$BACKUP_DIR/"
        
        log_info "数据备份完成"
    fi
}

# 停止现有服务
stop_services() {
    log_info "停止现有服务..."
    docker-compose down --remove-orphans || true
    
    # 清理悬空镜像
    docker image prune -f || true
}

# 构建镜像
build_image() {
    log_info "构建Docker镜像..."
    docker build -t "$DOCKER_IMAGE" .
    
    if [ $? -eq 0 ]; then
        log_info "镜像构建成功"
    else
        log_error "镜像构建失败"
        exit 1
    fi
}

# 创建必要目录
create_directories() {
    log_info "创建必要目录..."
    mkdir -p data output logs config
    
    # 设置权限
    chmod 755 data output logs config
}

# 启动服务
start_services() {
    log_info "启动服务..."
    docker-compose up -d
    
    # 等待服务启动
    sleep 10
    
    # 检查服务状态
    if docker-compose ps | grep -q "Up"; then
        log_info "服务启动成功"
    else
        log_error "服务启动失败"
        docker-compose logs
        exit 1
    fi
}

# 运行健康检查
health_check() {
    log_info "运行健康检查..."
    
    # 检查容器状态
    if docker-compose exec -T mysql-to-kwdb-migrator python -c "import src.main; print('健康检查通过')" &> /dev/null; then
        log_info "健康检查通过"
    else
        log_warn "健康检查失败，查看日志："
        docker-compose logs mysql-to-kwdb-migrator
    fi
}

# 显示部署信息
show_deployment_info() {
    log_info "部署完成！"
    echo ""
    echo "📋 部署信息："
    echo "  - 项目名称: $PROJECT_NAME"
    echo "  - Docker镜像: $DOCKER_IMAGE"
    echo "  - 数据目录: ./data"
    echo "  - 输出目录: ./output"
    echo "  - 日志目录: ./logs"
    echo ""
    echo "🔧 常用命令："
    echo "  - 查看服务状态: docker-compose ps"
    echo "  - 查看日志: docker-compose logs -f"
    echo "  - 进入容器: docker-compose exec mysql-to-kwdb-migrator bash"
    echo "  - 停止服务: docker-compose down"
    echo ""
    echo "📖 使用示例："
    echo "  docker-compose exec mysql-to-kwdb-migrator python migrate.py migrate -i /app/data/input.sql -o /app/output/output.sql"
}

# 清理函数
cleanup() {
    if [ $? -ne 0 ]; then
        log_error "部署失败，正在清理..."
        docker-compose down --remove-orphans || true
    fi
}

# 设置清理陷阱
trap cleanup EXIT

# 主部署流程
main() {
    log_info "开始部署流程..."
    
    check_dependencies
    backup_data
    stop_services
    build_image
    create_directories
    start_services
    health_check
    show_deployment_info
    
    log_info "部署完成！🎉"
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        --skip-backup)
            SKIP_BACKUP=true
            shift
            ;;
        --skip-build)
            SKIP_BUILD=true
            shift
            ;;
        --help)
            echo "用法: $0 [选项]"
            echo "选项:"
            echo "  --skip-backup  跳过数据备份"
            echo "  --skip-build   跳过镜像构建"
            echo "  --help         显示帮助信息"
            exit 0
            ;;
        *)
            log_error "未知选项: $1"
            exit 1
            ;;
    esac
done

# 执行主函数
main

