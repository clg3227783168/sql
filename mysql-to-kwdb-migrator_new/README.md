# MySQL到KWDB数据迁移工具

这是一个独立的Python工具，用于将MySQL导出的SQL文件迁移到KWDB数据库。

## 功能特性

- 解析MySQL导出的SQL文件（支持mysqldump格式）
- 自动转换MySQL语法到KWDB兼容语法
- 支持数据类型映射和语法适配
- 生成KWDB兼容的SQL文件
- 通过kwbase CLI批量执行导入
- 数据一致性验证和错误处理
- 详细的迁移报告和日志

## 支持的SQL语句类型

- `CREATE DATABASE`
- `DROP DATABASE` 
- `CREATE TABLE`
- `DROP TABLE IF EXISTS`
- `INSERT INTO`
- `CREATE INDEX`
- `CREATE SEQUENCE`
- `COMMENT` 语法

## 安装依赖

```bash
pip install -r requirements.txt
```

## 使用方法

### 基本用法

```bash
# 基本迁移
python migrate.py migrate -i mysql_dump.sql -o kwdb_import.sql

# 仅解析SQL文件
python migrate.py parse -i mysql_dump.sql

# 生成配置文件
python migrate.py init-config -o config.yaml
```

### 完整迁移（包含执行）

```bash
python migrate.py migrate -i mysql_dump.sql -o kwdb_import.sql --execute --host localhost --port 26257
```

### 测试功能

```bash
# 使用示例数据测试
python migrate.py parse -i tests/sample_data/simple_test.sql
python migrate.py migrate -i tests/sample_data/mysql_dump.sql -o output.sql

# 运行单元测试
python -m pytest tests/
```

## 配置选项

参见 `config/config.yaml` 文件中的详细配置说明。

## 数据类型映射

| MySQL类型 | KWDB类型 | 说明 |
|-----------|----------|------|
| VARCHAR(n) | STRING(n) | 字符串类型 |
| INT AUTO_INCREMENT | INT DEFAULT unique_rowid() | 自增主键 |
| DATETIME | TIMESTAMP | 时间戳 |
| TEXT | STRING | 长文本 |
| DECIMAL(m,n) | DECIMAL(m,n) | 精确数值 |
| TINYINT(1) | BOOL | 布尔类型 |

## 注意事项

1. 确保KWDB服务正在运行
2. 建议在测试环境先验证迁移结果
3. 大文件建议分批处理
4. 检查生成的错误报告文件

## 故障排除

参见 `docs/user_guide.md` 中的详细说明。
