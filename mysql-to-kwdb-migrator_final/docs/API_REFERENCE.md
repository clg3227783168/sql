# MySQL到KWDB数据迁移工具 - API参考文档

## 文档信息

| 项目 | 内容 |
|------|------|
| 文档版本 | v1.0 |
| API版本 | v1 |
| 创建日期 | 2024-11-17 |
| 最后更新 | 2024-11-17 |
| 文档状态 | 正式版 |

## 1. API概述

### 1.1 基础信息

- **基础URL**: `http://localhost:8080/api/v1`
- **协议**: HTTP/HTTPS
- **数据格式**: JSON
- **字符编码**: UTF-8
- **认证方式**: API Key (可选)

### 1.2 通用响应格式

#### 成功响应
```json
{
  "success": true,
  "data": {
    // 具体数据内容
  },
  "message": "操作成功",
  "timestamp": "2024-11-17T10:00:00Z"
}
```

#### 错误响应
```json
{
  "success": false,
  "error": {
    "code": "ERROR_CODE",
    "message": "错误描述",
    "details": "详细错误信息"
  },
  "timestamp": "2024-11-17T10:00:00Z"
}
```

### 1.3 HTTP状态码

| 状态码 | 含义 | 说明 |
|--------|------|------|
| 200 | OK | 请求成功 |
| 201 | Created | 资源创建成功 |
| 400 | Bad Request | 请求参数错误 |
| 401 | Unauthorized | 未授权访问 |
| 403 | Forbidden | 禁止访问 |
| 404 | Not Found | 资源不存在 |
| 409 | Conflict | 资源冲突 |
| 422 | Unprocessable Entity | 请求格式正确但语义错误 |
| 429 | Too Many Requests | 请求频率超限 |
| 500 | Internal Server Error | 服务器内部错误 |
| 503 | Service Unavailable | 服务不可用 |

## 2. 认证和授权

### 2.1 API Key认证

在请求头中包含API Key：

```http
Authorization: Bearer YOUR_API_KEY
```

### 2.2 获取API Key

```http
POST /api/v1/auth/token
Content-Type: application/json

{
  "username": "admin",
  "password": "password"
}
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expires_in": 3600,
    "token_type": "Bearer"
  }
}
```

## 3. 核心API接口

### 3.1 健康检查

#### 获取系统健康状态

```http
GET /api/v1/health
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "status": "healthy",
    "version": "1.0.0",
    "uptime": 86400,
    "components": {
      "database": {
        "status": "healthy",
        "response_time_ms": 5
      },
      "file_system": {
        "status": "healthy",
        "available_space_gb": 100
      },
      "memory": {
        "status": "healthy",
        "usage_percent": 45
      }
    }
  },
  "timestamp": "2024-11-17T10:00:00Z"
}
```

### 3.2 迁移管理

#### 创建迁移任务

```http
POST /api/v1/migrate
Content-Type: application/json

{
  "sql_file": "/path/to/mysql_dump.sql",
  "output": "/path/to/kwdb_output.sql",
  "options": {
    "validate": true,
    "execute": false,
    "batch_size": 10000,
    "memory_limit": 2048,
    "auto_fix": true,
    "timeout": 3600
  },
  "database_config": {
    "kwdb": {
      "host": "localhost",
      "port": 26257,
      "database": "test_db",
      "user": "root",
      "password": ""
    }
  }
}
```

**请求参数说明**:

| 参数 | 类型 | 必需 | 说明 |
|------|------|------|------|
| `sql_file` | string | 是 | MySQL SQL文件路径 |
| `output` | string | 是 | 输出KWDB SQL文件路径 |
| `options.validate` | boolean | 否 | 是否执行数据验证 (默认: true) |
| `options.execute` | boolean | 否 | 是否自动执行导入 (默认: false) |
| `options.batch_size` | integer | 否 | 批处理大小 (默认: 10000) |
| `options.memory_limit` | integer | 否 | 内存限制(MB) (默认: 2048) |
| `options.auto_fix` | boolean | 否 | 是否自动修复 (默认: false) |
| `options.timeout` | integer | 否 | 超时时间(秒) (默认: 3600) |

**响应示例**:
```json
{
  "success": true,
  "data": {
    "task_id": "task_20241117_100000_abc123",
    "status": "started",
    "created_at": "2024-11-17T10:00:00Z",
    "estimated_duration": 300
  },
  "message": "迁移任务已启动"
}
```

#### 查询迁移任务状态

```http
GET /api/v1/migrate/{task_id}
```

**路径参数**:
- `task_id`: 任务ID

**响应示例**:
```json
{
  "success": true,
  "data": {
    "task_id": "task_20241117_100000_abc123",
    "status": "running",
    "progress": {
      "percentage": 65,
      "current_step": "converting",
      "processed_statements": 6500,
      "total_statements": 10000
    },
    "created_at": "2024-11-17T10:00:00Z",
    "updated_at": "2024-11-17T10:03:15Z",
    "estimated_remaining": 120,
    "result": null
  }
}
```

**任务状态说明**:
- `pending`: 等待执行
- `started`: 已启动
- `running`: 执行中
- `completed`: 已完成
- `failed`: 执行失败
- `cancelled`: 已取消

#### 获取迁移任务结果

```http
GET /api/v1/migrate/{task_id}/result
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "task_id": "task_20241117_100000_abc123",
    "status": "completed",
    "result": {
      "processed_statements": 10000,
      "converted_statements": 9850,
      "skipped_statements": 150,
      "errors": 0,
      "warnings": 25,
      "execution_time": 285,
      "output_file": "/path/to/kwdb_output.sql",
      "report_file": "/path/to/migration_report.json"
    },
    "statistics": {
      "tables_processed": 50,
      "records_migrated": 500000,
      "data_size_mb": 150,
      "processing_speed_mbps": 0.53
    }
  }
}
```

#### 取消迁移任务

```http
DELETE /api/v1/migrate/{task_id}
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "task_id": "task_20241117_100000_abc123",
    "status": "cancelled",
    "cancelled_at": "2024-11-17T10:05:00Z"
  },
  "message": "任务已取消"
}
```

#### 获取迁移任务列表

```http
GET /api/v1/migrate?status={status}&limit={limit}&offset={offset}
```

**查询参数**:
- `status`: 任务状态过滤 (可选)
- `limit`: 返回数量限制 (默认: 20, 最大: 100)
- `offset`: 偏移量 (默认: 0)

**响应示例**:
```json
{
  "success": true,
  "data": {
    "tasks": [
      {
        "task_id": "task_20241117_100000_abc123",
        "status": "completed",
        "created_at": "2024-11-17T10:00:00Z",
        "completed_at": "2024-11-17T10:04:45Z",
        "sql_file": "/path/to/mysql_dump.sql",
        "progress": 100
      }
    ],
    "total": 1,
    "limit": 20,
    "offset": 0
  }
}
```

### 3.3 文件管理

#### 上传SQL文件

```http
POST /api/v1/files/upload
Content-Type: multipart/form-data

file: [SQL文件]
description: "MySQL导出文件"
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "file_id": "file_20241117_100000_xyz789",
    "filename": "mysql_dump.sql",
    "size": 104857600,
    "path": "/uploads/file_20241117_100000_xyz789.sql",
    "uploaded_at": "2024-11-17T10:00:00Z"
  }
}
```

#### 获取文件信息

```http
GET /api/v1/files/{file_id}
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "file_id": "file_20241117_100000_xyz789",
    "filename": "mysql_dump.sql",
    "size": 104857600,
    "mime_type": "application/sql",
    "path": "/uploads/file_20241117_100000_xyz789.sql",
    "uploaded_at": "2024-11-17T10:00:00Z",
    "metadata": {
      "tables_count": 50,
      "estimated_records": 500000
    }
  }
}
```

#### 下载文件

```http
GET /api/v1/files/{file_id}/download
```

**响应**: 文件二进制流

#### 删除文件

```http
DELETE /api/v1/files/{file_id}
```

**响应示例**:
```json
{
  "success": true,
  "message": "文件已删除"
}
```

### 3.4 验证管理

#### 创建验证任务

```http
POST /api/v1/validate
Content-Type: application/json

{
  "source": {
    "type": "mysql",
    "host": "localhost",
    "port": 3306,
    "database": "source_db",
    "user": "root",
    "password": "password"
  },
  "target": {
    "type": "kwdb",
    "host": "localhost",
    "port": 26257,
    "database": "target_db",
    "user": "root",
    "password": ""
  },
  "options": {
    "check_structure": true,
    "check_data_volume": true,
    "check_constraints": true,
    "sample_size": 1000
  }
}
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "validation_id": "validate_20241117_100000_def456",
    "status": "started",
    "created_at": "2024-11-17T10:00:00Z"
  }
}
```

#### 获取验证结果

```http
GET /api/v1/validate/{validation_id}
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "validation_id": "validate_20241117_100000_def456",
    "status": "completed",
    "result": {
      "overall_status": "passed",
      "checks_performed": 150,
      "checks_passed": 148,
      "checks_failed": 2,
      "structure_consistency": {
        "status": "passed",
        "tables_checked": 50,
        "tables_matched": 50,
        "differences": []
      },
      "data_volume_consistency": {
        "status": "warning",
        "tables_checked": 50,
        "volume_differences": [
          {
            "table": "users",
            "source_count": 10000,
            "target_count": 9999,
            "difference": 1
          }
        ]
      },
      "constraint_consistency": {
        "status": "passed",
        "constraints_checked": 25,
        "constraints_matched": 25
      }
    },
    "report_url": "/api/v1/validate/validate_20241117_100000_def456/report"
  }
}
```

### 3.5 系统监控

#### 获取系统指标

```http
GET /api/v1/metrics
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "system": {
      "cpu_usage_percent": 45.2,
      "memory_usage_percent": 62.8,
      "disk_usage_percent": 35.1,
      "load_average": [1.2, 1.1, 0.9]
    },
    "application": {
      "active_tasks": 3,
      "completed_tasks": 127,
      "failed_tasks": 2,
      "average_processing_speed_mbps": 0.85,
      "uptime_seconds": 86400
    },
    "database": {
      "mysql_connections": 5,
      "kwdb_connections": 3,
      "connection_pool_usage": 0.4
    }
  },
  "timestamp": "2024-11-17T10:00:00Z"
}
```

#### 获取性能统计

```http
GET /api/v1/metrics/performance?period={period}
```

**查询参数**:
- `period`: 统计周期 (`hour`, `day`, `week`, `month`)

**响应示例**:
```json
{
  "success": true,
  "data": {
    "period": "day",
    "start_time": "2024-11-16T10:00:00Z",
    "end_time": "2024-11-17T10:00:00Z",
    "statistics": {
      "total_tasks": 45,
      "successful_tasks": 43,
      "failed_tasks": 2,
      "success_rate": 95.6,
      "average_processing_time": 285,
      "total_data_processed_mb": 2150,
      "average_speed_mbps": 0.75
    },
    "hourly_breakdown": [
      {
        "hour": "2024-11-17T09:00:00Z",
        "tasks": 5,
        "success_rate": 100,
        "avg_speed_mbps": 0.82
      }
    ]
  }
}
```

### 3.6 配置管理

#### 获取系统配置

```http
GET /api/v1/config
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "version": "1.0.0",
    "environment": "production",
    "features": {
      "auto_fix": true,
      "validation": true,
      "api_rate_limiting": true,
      "file_upload": true
    },
    "limits": {
      "max_file_size_mb": 1024,
      "max_concurrent_tasks": 10,
      "api_rate_limit": 100,
      "session_timeout": 3600
    },
    "database": {
      "supported_mysql_versions": ["5.7", "8.0"],
      "supported_kwdb_versions": ["22.1", "22.2", "23.1"]
    }
  }
}
```

#### 更新系统配置

```http
PUT /api/v1/config
Content-Type: application/json
Authorization: Bearer ADMIN_TOKEN

{
  "limits": {
    "max_concurrent_tasks": 15,
    "api_rate_limit": 150
  }
}
```

**响应示例**:
```json
{
  "success": true,
  "message": "配置已更新",
  "data": {
    "updated_fields": ["limits.max_concurrent_tasks", "limits.api_rate_limit"],
    "updated_at": "2024-11-17T10:00:00Z"
  }
}
```

## 4. 错误处理

### 4.1 错误代码

| 错误代码 | HTTP状态码 | 描述 |
|----------|------------|------|
| `INVALID_REQUEST` | 400 | 请求参数无效 |
| `UNAUTHORIZED` | 401 | 未授权访问 |
| `FORBIDDEN` | 403 | 禁止访问 |
| `RESOURCE_NOT_FOUND` | 404 | 资源不存在 |
| `CONFLICT` | 409 | 资源冲突 |
| `VALIDATION_ERROR` | 422 | 数据验证失败 |
| `RATE_LIMIT_EXCEEDED` | 429 | 请求频率超限 |
| `INTERNAL_ERROR` | 500 | 服务器内部错误 |
| `SERVICE_UNAVAILABLE` | 503 | 服务不可用 |
| `FILE_TOO_LARGE` | 413 | 文件过大 |
| `UNSUPPORTED_FORMAT` | 415 | 不支持的文件格式 |
| `TASK_FAILED` | 422 | 任务执行失败 |
| `DATABASE_ERROR` | 500 | 数据库错误 |

### 4.2 错误响应示例

#### 参数验证错误
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "请求参数验证失败",
    "details": {
      "sql_file": ["文件路径不能为空"],
      "options.batch_size": ["批处理大小必须大于0"]
    }
  },
  "timestamp": "2024-11-17T10:00:00Z"
}
```

#### 任务执行错误
```json
{
  "success": false,
  "error": {
    "code": "TASK_FAILED",
    "message": "迁移任务执行失败",
    "details": {
      "task_id": "task_20241117_100000_abc123",
      "failure_reason": "SQL语法错误",
      "error_location": "line 125, column 15",
      "suggestion": "请检查CREATE TABLE语句的语法"
    }
  },
  "timestamp": "2024-11-17T10:00:00Z"
}
```

## 5. SDK和示例代码

### 5.1 Python SDK

#### 安装
```bash
pip install mysql-kwdb-migrator-sdk
```

#### 基本使用
```python
from mysql_kwdb_migrator import MigrationClient

# 创建客户端
client = MigrationClient(
    base_url="http://localhost:8080/api/v1",
    api_key="your_api_key"
)

# 创建迁移任务
task = client.migrate.create(
    sql_file="/path/to/mysql_dump.sql",
    output="/path/to/kwdb_output.sql",
    options={
        "validate": True,
        "batch_size": 10000
    }
)

print(f"任务ID: {task.task_id}")

# 等待任务完成
result = client.migrate.wait_for_completion(task.task_id)
print(f"任务状态: {result.status}")
print(f"处理结果: {result.result}")
```

#### 高级用法
```python
# 文件上传
with open("/path/to/mysql_dump.sql", "rb") as f:
    file_info = client.files.upload(f, description="MySQL导出文件")

# 创建迁移任务（使用上传的文件）
task = client.migrate.create(
    sql_file=file_info.path,
    output="/path/to/kwdb_output.sql"
)

# 监控任务进度
for progress in client.migrate.monitor_progress(task.task_id):
    print(f"进度: {progress.percentage}%")
    if progress.status in ["completed", "failed"]:
        break

# 获取验证报告
if task.options.get("validate"):
    validation = client.validate.get_result(task.validation_id)
    print(f"验证结果: {validation.overall_status}")
```

### 5.2 JavaScript SDK

#### 安装
```bash
npm install mysql-kwdb-migrator-sdk
```

#### 基本使用
```javascript
const { MigrationClient } = require('mysql-kwdb-migrator-sdk');

// 创建客户端
const client = new MigrationClient({
  baseURL: 'http://localhost:8080/api/v1',
  apiKey: 'your_api_key'
});

// 创建迁移任务
async function runMigration() {
  try {
    const task = await client.migrate.create({
      sqlFile: '/path/to/mysql_dump.sql',
      output: '/path/to/kwdb_output.sql',
      options: {
        validate: true,
        batchSize: 10000
      }
    });

    console.log(`任务ID: ${task.taskId}`);

    // 等待任务完成
    const result = await client.migrate.waitForCompletion(task.taskId);
    console.log(`任务状态: ${result.status}`);
    console.log(`处理结果:`, result.result);

  } catch (error) {
    console.error('迁移失败:', error.message);
  }
}

runMigration();
```

### 5.3 cURL示例

#### 创建迁移任务
```bash
curl -X POST http://localhost:8080/api/v1/migrate \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -d '{
    "sql_file": "/path/to/mysql_dump.sql",
    "output": "/path/to/kwdb_output.sql",
    "options": {
      "validate": true,
      "batch_size": 10000
    }
  }'
```

#### 查询任务状态
```bash
curl -X GET http://localhost:8080/api/v1/migrate/task_20241117_100000_abc123 \
  -H "Authorization: Bearer YOUR_API_KEY"
```

#### 上传文件
```bash
curl -X POST http://localhost:8080/api/v1/files/upload \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -F "file=@/path/to/mysql_dump.sql" \
  -F "description=MySQL导出文件"
```

## 6. 最佳实践

### 6.1 性能优化

#### 大文件处理
```python
# 对于大文件，建议使用较小的批处理大小
client.migrate.create(
    sql_file="/path/to/large_dump.sql",
    output="/path/to/kwdb_output.sql",
    options={
        "batch_size": 5000,  # 减小批处理大小
        "memory_limit": 1024,  # 限制内存使用
        "timeout": 7200  # 增加超时时间
    }
)
```

#### 并发处理
```python
import asyncio

async def process_multiple_files(files):
    tasks = []
    for file_path in files:
        task = client.migrate.create_async(
            sql_file=file_path,
            output=f"{file_path}.kwdb.sql"
        )
        tasks.append(task)
    
    results = await asyncio.gather(*tasks)
    return results
```

### 6.2 错误处理

#### 重试机制
```python
import time
from mysql_kwdb_migrator.exceptions import MigrationError

def migrate_with_retry(client, sql_file, max_retries=3):
    for attempt in range(max_retries):
        try:
            task = client.migrate.create(
                sql_file=sql_file,
                output=f"{sql_file}.kwdb.sql"
            )
            return client.migrate.wait_for_completion(task.task_id)
        
        except MigrationError as e:
            if attempt == max_retries - 1:
                raise
            
            print(f"迁移失败，第{attempt + 1}次重试: {e}")
            time.sleep(2 ** attempt)  # 指数退避
```

#### 错误分析
```python
def analyze_migration_errors(client, task_id):
    result = client.migrate.get_result(task_id)
    
    if result.status == "failed":
        error_details = result.error_details
        
        # 分析常见错误类型
        if "syntax" in error_details.get("message", "").lower():
            print("语法错误，建议检查SQL语句格式")
        elif "connection" in error_details.get("message", "").lower():
            print("连接错误，建议检查数据库配置")
        else:
            print(f"其他错误: {error_details.get('message')}")
```

### 6.3 监控和日志

#### 任务监控
```python
def monitor_migration_task(client, task_id):
    while True:
        status = client.migrate.get_status(task_id)
        
        print(f"任务状态: {status.status}")
        print(f"进度: {status.progress.percentage}%")
        
        if status.status in ["completed", "failed", "cancelled"]:
            break
        
        time.sleep(5)  # 每5秒检查一次
```

#### 性能监控
```python
def monitor_system_performance(client):
    metrics = client.metrics.get_current()
    
    # 检查系统资源使用
    if metrics.system.cpu_usage_percent > 80:
        print("警告: CPU使用率过高")
    
    if metrics.system.memory_usage_percent > 85:
        print("警告: 内存使用率过高")
    
    # 检查应用性能
    if metrics.application.average_processing_speed_mbps < 0.5:
        print("警告: 处理速度较慢")
```

## 7. 版本更新

### 7.1 API版本控制

API使用URL路径进行版本控制：
- v1: `/api/v1/`
- v2: `/api/v2/` (未来版本)

### 7.2 向后兼容性

- v1 API将持续支持至少12个月
- 新功能优先在最新版本中提供
- 废弃功能将提前3个月通知

### 7.3 更新日志

#### v1.0.0 (2024-11-17)
- 初始版本发布
- 支持基本迁移功能
- 提供RESTful API接口
- 支持文件上传和下载
- 提供验证和监控功能

---

**文档状态**: 正式版  
**审核状态**: 已审核  
**批准日期**: 2024-11-17
