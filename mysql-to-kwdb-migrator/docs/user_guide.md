# MySQL到KWDB迁移工具用户手册

## 目录

1. [概述](#概述)
2. [安装和配置](#安装和配置)
3. [基本使用](#基本使用)
4. [高级功能](#高级功能)
5. [配置文件详解](#配置文件详解)
6. [数据类型映射](#数据类型映射)
7. [故障排除](#故障排除)
8. [最佳实践](#最佳实践)

## 概述

MySQL到KWDB迁移工具是一个专门用于将MySQL数据库导出的SQL文件转换为KWDB兼容格式的Python工具。该工具支持：

- 自动解析MySQL导出的SQL文件
- 智能转换MySQL语法到KWDB兼容语法
- 数据类型自动映射
- 批量执行和验证
- 详细的迁移报告和错误处理

## 安装和配置

### 系统要求

- Python 3.7+
- KWDB服务器（用于执行转换后的SQL）
- kwbase CLI工具（用于连接KWDB）

### 安装依赖

```bash
cd mysql-to-kwdb-migrator
pip install -r requirements.txt
```

### 验证安装

```bash
python src/main.py --help
```

## 基本使用

### 1. 简单转换（不执行）

将MySQL SQL文件转换为KWDB兼容格式：

```bash
python src/main.py migrate -i mysql_dump.sql -o kwdb_import.sql
```

### 2. 转换并执行

转换并自动执行到KWDB：

```bash
python src/main.py migrate -i mysql_dump.sql -o kwdb_import.sql --execute --host localhost --port 26257
```

### 3. 使用配置文件

```bash
# 生成配置文件模板
python src/main.py init-config -o my_config.yaml

# 使用配置文件执行迁移
python src/main.py migrate -i mysql_dump.sql -o kwdb_import.sql -c my_config.yaml
```

### 4. 仅解析（不转换）

查看MySQL文件的结构信息：

```bash
python src/main.py parse -i mysql_dump.sql
```

### 5. 执行已有的SQL文件

```bash
python src/main.py execute -f kwdb_import.sql --host localhost --port 26257
```

## 高级功能

### 命令行选项详解

#### migrate命令

```bash
python src/main.py migrate [OPTIONS]
```

**选项说明：**

- `-i, --input`: 输入的MySQL SQL文件路径（必需）
- `-o, --output`: 输出的KWDB SQL文件路径（必需）
- `-c, --config`: 配置文件路径
- `--execute/--no-execute`: 是否自动执行生成的SQL（默认：false）
- `--validate/--no-validate`: 是否进行验证（默认：true）
- `--reports/--no-reports`: 是否生成报告（默认：true）
- `--kwbase-path`: kwbase CLI工具路径（默认：kwbase）
- `--host`: KWDB服务器地址（默认：localhost）
- `--port`: KWDB端口（默认：26257）
- `--database`: 目标数据库名
- `--insecure/--secure`: 是否使用非安全连接（默认：true）

#### parse命令

```bash
python src/main.py parse -i mysql_dump.sql
```

用于分析MySQL文件结构，显示：
- 语句类型统计
- 涉及的表名
- 涉及的数据库名

#### execute命令

```bash
python src/main.py execute -f kwdb_import.sql [OPTIONS]
```

直接执行SQL文件到KWDB。

#### init-config命令

```bash
python src/main.py init-config -t [basic|advanced] -o config.yaml
```

生成配置文件模板。

### 批量处理

对于大型数据库，建议：

1. **分批处理表结构和数据**：
   ```bash
   # 先处理表结构
   python src/main.py migrate -i schema_only.sql -o kwdb_schema.sql --execute
   
   # 再处理数据
   python src/main.py migrate -i data_only.sql -o kwdb_data.sql --execute
   ```

2. **使用配置文件控制批量大小**：
   ```yaml
   migration:
     batch_size: 1000  # 每批处理1000条INSERT语句
   ```

## 配置文件详解

### 基本配置结构

```yaml
# 输入输出配置
input:
  file: "mysql_dump.sql"
  encoding: "utf-8"

output:
  file: "kwdb_import.sql"
  encoding: "utf-8"

# KWDB连接配置
kwdb:
  kwbase_path: "kwbase"
  host: "localhost"
  port: 26257
  database: ""
  insecure: true

# 迁移选项
migration:
  execute: false
  batch_size: 1000
  skip_errors: false
  validate: true

# 日志配置
logging:
  level: "INFO"
  file: "migration.log"
  console: true

# 错误处理
error_handling:
  continue_on_error: false
  max_errors: 10
  error_log: "errors.log"
```

### 自定义数据类型映射

```yaml
type_mapping:
  # 自定义映射规则
  "LONGTEXT": "STRING"
  "MEDIUMTEXT": "STRING"
  "TINYTEXT": "STRING"
  "BIGINT": "INT"
  "SMALLINT": "INT"
  "TINYINT": "INT"
  "DOUBLE": "FLOAT"
  "REAL": "FLOAT"
  "BOOLEAN": "BOOL"
  "TINYINT(1)": "BOOL"
```

### 自定义语法转换规则

```yaml
syntax_rules:
  # MySQL语法 -> KWDB语法
  "AUTO_INCREMENT": "DEFAULT unique_rowid()"
  "ENGINE=InnoDB": ""
  "DEFAULT CHARSET=utf8": ""
  "COLLATE=utf8_general_ci": ""
  "`": ""  # 移除反引号
  "UNSIGNED": ""
  "ZEROFILL": ""
```

## 数据类型映射

### 数值类型

| MySQL类型 | KWDB类型 | 说明 |
|-----------|----------|------|
| TINYINT | INT | 小整数 |
| SMALLINT | INT | 短整数 |
| MEDIUMINT | INT | 中等整数 |
| INT/INTEGER | INT | 整数 |
| BIGINT | INT | 大整数 |
| DECIMAL(M,D) | DECIMAL(M,D) | 精确数值 |
| NUMERIC(M,D) | DECIMAL(M,D) | 精确数值 |
| FLOAT | FLOAT | 单精度浮点 |
| DOUBLE | FLOAT | 双精度浮点 |
| REAL | FLOAT | 实数 |
| BIT | BOOL | 位类型 |
| BOOLEAN/BOOL | BOOL | 布尔类型 |
| TINYINT(1) | BOOL | 布尔类型 |

### 字符串类型

| MySQL类型 | KWDB类型 | 说明 |
|-----------|----------|------|
| CHAR(M) | STRING(M) | 定长字符串 |
| VARCHAR(M) | STRING(M) | 变长字符串 |
| BINARY(M) | BYTES(M) | 定长二进制 |
| VARBINARY(M) | BYTES(M) | 变长二进制 |
| TINYBLOB | BYTES | 小二进制对象 |
| BLOB | BYTES | 二进制对象 |
| MEDIUMBLOB | BYTES | 中等二进制对象 |
| LONGBLOB | BYTES | 大二进制对象 |
| TINYTEXT | STRING | 小文本 |
| TEXT | STRING | 文本 |
| MEDIUMTEXT | STRING | 中等文本 |
| LONGTEXT | STRING | 大文本 |
| ENUM | STRING | 枚举（转为字符串） |
| SET | STRING | 集合（转为字符串） |

### 日期时间类型

| MySQL类型 | KWDB类型 | 说明 |
|-----------|----------|------|
| DATE | DATE | 日期 |
| TIME | TIME | 时间 |
| DATETIME | TIMESTAMP | 日期时间 |
| TIMESTAMP | TIMESTAMP | 时间戳 |
| YEAR | INT | 年份（转为整数） |

### JSON类型

| MySQL类型 | KWDB类型 | 说明 |
|-----------|----------|------|
| JSON | JSONB | JSON数据 |

## 故障排除

### 常见问题

#### 1. 解析错误

**问题**：`解析第X个语句时出错`

**解决方案**：
- 检查SQL文件编码是否正确
- 查看是否有不支持的MySQL特有语法
- 使用`parse`命令先分析文件结构

#### 2. 数据类型转换问题

**问题**：`发现可能有问题的数据类型转换`

**解决方案**：
- 检查验证报告中的详细信息
- 在配置文件中自定义类型映射
- 手动修改生成的SQL文件

#### 3. 连接KWDB失败

**问题**：`无法连接到KWDB`

**解决方案**：
- 确认KWDB服务正在运行
- 检查主机地址和端口是否正确
- 验证kwbase CLI工具路径
- 检查网络连接和防火墙设置

#### 4. 执行SQL失败

**问题**：`SQL文件执行失败`

**解决方案**：
- 查看错误日志了解具体错误
- 检查生成的SQL文件语法
- 确认目标数据库是否存在
- 检查权限设置

#### 5. 外键约束问题

**问题**：`外键约束创建失败`

**解决方案**：
- KWDB对外键支持可能有限制
- 考虑先创建表，后添加约束
- 或者移除外键约束，使用应用层控制

### 调试技巧

#### 1. 启用详细日志

```yaml
logging:
  level: "DEBUG"
  file: "debug.log"
  console: true
```

#### 2. 分步执行

```bash
# 第1步：仅解析
python src/main.py parse -i mysql_dump.sql

# 第2步：转换但不执行
python src/main.py migrate -i mysql_dump.sql -o kwdb_import.sql --no-execute

# 第3步：检查生成的SQL文件
cat kwdb_import.sql

# 第4步：手动执行
python src/main.py execute -f kwdb_import.sql
```

#### 3. 使用测试数据

先用小量测试数据验证转换逻辑：

```bash
# 创建测试用的小SQL文件
head -n 100 large_dump.sql > test_dump.sql

# 测试转换
python src/main.py migrate -i test_dump.sql -o test_output.sql --execute
```

## 最佳实践

### 1. 迁移前准备

- **备份数据**：始终备份源数据库和目标数据库
- **环境测试**：先在测试环境验证迁移流程
- **分析结构**：使用`parse`命令了解数据库结构
- **制定计划**：对于大型数据库，制定分批迁移计划

### 2. 配置优化

- **自定义映射**：根据实际需求调整数据类型映射
- **批量大小**：根据数据量和服务器性能调整批量大小
- **错误处理**：设置合适的错误处理策略

### 3. 执行策略

- **分离结构和数据**：先迁移表结构，再迁移数据
- **分批处理**：大量数据分批处理，避免长时间锁定
- **监控进度**：关注日志和进度信息
- **验证结果**：迁移后进行数据一致性验证

### 4. 性能优化

- **索引策略**：考虑先导入数据，后创建索引
- **事务控制**：合理控制事务大小
- **并发控制**：避免在高峰期执行迁移
- **资源监控**：监控CPU、内存和磁盘使用情况

### 5. 错误处理

- **日志记录**：保留详细的迁移日志
- **回滚准备**：准备回滚脚本和策略
- **问题跟踪**：记录和跟踪迁移过程中的问题
- **文档更新**：更新相关文档和配置

### 6. 迁移后验证

- **数据完整性**：验证表数量、行数、数据类型
- **功能测试**：测试应用程序功能
- **性能测试**：对比迁移前后的性能
- **监控设置**：设置监控和告警

## 示例场景

### 场景1：小型数据库完整迁移

```bash
# 1. 生成配置文件
python src/main.py init-config -o small_db_config.yaml

# 2. 修改配置文件中的连接信息

# 3. 执行完整迁移
python src/main.py migrate \
  -i small_database_dump.sql \
  -o small_database_kwdb.sql \
  -c small_db_config.yaml \
  --execute \
  --validate
```

### 场景2：大型数据库分批迁移

```bash
# 1. 先迁移表结构
python src/main.py migrate \
  -i schema_only.sql \
  -o schema_kwdb.sql \
  --execute

# 2. 分批迁移数据
python src/main.py migrate \
  -i data_batch_1.sql \
  -o data_batch_1_kwdb.sql \
  --execute

python src/main.py migrate \
  -i data_batch_2.sql \
  -o data_batch_2_kwdb.sql \
  --execute

# 3. 最后创建索引
python src/main.py migrate \
  -i indexes_only.sql \
  -o indexes_kwdb.sql \
  --execute
```

### 场景3：自定义转换规则

```yaml
# custom_config.yaml
type_mapping:
  "LONGTEXT": "STRING"
  "ENUM": "STRING"
  
syntax_rules:
  "AUTO_INCREMENT": "DEFAULT unique_rowid()"
  "ENGINE=MyISAM": ""
  
migration:
  batch_size: 500
  validate: true
```

```bash
python src/main.py migrate \
  -i custom_dump.sql \
  -o custom_kwdb.sql \
  -c custom_config.yaml \
  --execute
```

## 支持和反馈

如果在使用过程中遇到问题或有改进建议，请：

1. 查看日志文件了解详细错误信息
2. 参考本手册的故障排除部分
3. 检查生成的验证报告
4. 提供详细的错误信息和复现步骤

工具会生成详细的迁移报告和验证报告，这些文件对于问题诊断非常有帮助。
