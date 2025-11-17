# MySQL到KWDB迁移工具 Docker镜像
FROM python:3.8-slim

# 设置工作目录
WORKDIR /app

# 安装系统依赖
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    curl \
    wget \
    && rm -rf /var/lib/apt/lists/*

# 复制依赖文件
COPY requirements.txt .
COPY setup.py .

# 安装Python依赖
RUN pip install --no-cache-dir -r requirements.txt
RUN pip install --no-cache-dir -e .

# 复制应用代码
COPY src/ ./src/
COPY config/ ./config/
COPY scripts/ ./scripts/
COPY migrate.py .
COPY README.md .

# 创建必要目录
RUN mkdir -p /app/logs /app/data /app/output

# 设置权限
RUN chmod +x scripts/*.sh

# 创建非root用户
RUN useradd -m -u 1000 migrator && \
    chown -R migrator:migrator /app
USER migrator

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD python -c "import src.main; print('OK')" || exit 1

# 暴露端口（如果需要Web界面）
EXPOSE 8080

# 默认命令
CMD ["python", "migrate.py", "--help"]

