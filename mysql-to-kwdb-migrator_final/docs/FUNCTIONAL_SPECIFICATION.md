# MySQL到KWDB数据迁移工具 - 功能规格书

## 文档信息

| 项目 | 内容 |
|------|------|
| 文档版本 | v1.0 |
| 创建日期 | 2024-11-17 |
| 最后更新 | 2024-11-17 |
| 文档状态 | 正式版 |
| 编写人员 | 开发团队 |

## 1. 项目概述

### 1.1 项目背景

物联网场景通常既包含时序数据，又包含关系数据（设备信息、业务元数据），且关系数据的库表数量非常多，通过手动迁移繁琐且耗时。本项目旨在通过一键命令实现将异构数据库的数据（元数据以及业务数据）快速迁移至KWDB，在迁移成本大幅降低的同时，提升用户体验。

### 1.2 项目目标

- 实现MySQL到KWDB的自动化数据迁移
- 保证数据完整性和一致性
- 提供友好的错误处理和用户反馈
- 支持大规模数据的高效迁移

### 1.3 适用范围

- 物联网场景下的数据库迁移
- MySQL 5.7+ 到 KWDB 22.1+ 的迁移
- 支持GB级别的大文件处理
- 适用于生产环境的企业级迁移需求

## 2. 功能需求

### 2.1 核心功能需求

#### 2.1.1 导入命令支持（需求1）

**功能描述**: 开发导入命令支持各种SQL语法的解析和转换

**支持的SQL语法**:
- `CREATE DATABASE` - 数据库创建语句
- `DROP DATABASE` - 数据库删除语句  
- `DROP TABLE IF EXISTS` - 条件表删除语句
- `CREATE TABLE` - 表创建语句（含约束、索引）
- `INSERT INTO` - 数据插入语句（支持批量插入）
- `INDEX` - 索引创建语句
- `SEQUENCES` - 序列创建语句
- `COMMENT` - 注释语法

**输入数据格式**:
```sql
-- 示例输入格式
CREATE DATABASE `test_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `test_db`;

DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `users` VALUES (1,'admin','admin@example.com','2024-01-01 00:00:00');
```

**输出数据格式**:
```sql
-- 示例输出格式
CREATE DATABASE test_db;
USE test_db;

DROP TABLE IF EXISTS users;
CREATE TABLE users (
  id INT DEFAULT unique_rowid(),
  username STRING(50) NOT NULL,
  email STRING(100) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP(),
  PRIMARY KEY (id),
  UNIQUE INDEX username (username)
);

INSERT INTO users VALUES (1,'admin','admin@example.com','2024-01-01 00:00:00');
```

**验收标准**:
- [ ] 支持所有指定的SQL语法类型
- [ ] 语法转换准确率 ≥ 99%
- [ ] 支持复杂的嵌套语句和多表关联
- [ ] 处理特殊字符和转义字符
- [ ] 保持原始数据的语义完整性

#### 2.1.2 MySQL文件导入支持（需求2）

**功能描述**: 支持将给定MySQL导出SQL文件导入KWDB

**输入规范**:
- 文件格式: `.sql` 文件（mysqldump格式）
- 文件大小: 支持GB级别大文件
- 编码格式: UTF-8
- 文件结构: 标准mysqldump输出格式

**处理流程**:
1. **文件预处理**: 移除MySQL特有的注释和设置
2. **语法解析**: 识别和分类SQL语句类型
3. **语法转换**: 将MySQL语法转换为KWDB兼容语法
4. **数据验证**: 验证转换后的语法正确性
5. **文件生成**: 生成KWDB兼容的SQL文件
6. **执行导入**: 可选的自动执行导入到KWDB

**性能要求**:
- 处理速度: ≥ 50MB/分钟
- 内存占用: ≤ 2GB（处理大文件时）
- 支持流式处理，避免内存溢出

**验收标准**:
- [ ] 成功解析标准mysqldump文件
- [ ] 支持300MB+大文件处理
- [ ] 处理过程中内存占用稳定
- [ ] 支持断点续传和错误恢复
- [ ] 生成完整的处理日志

#### 2.1.3 数据一致性保证（需求3）

**功能描述**: 保证数据的一致性，确保SQL文件和KWDB数据库中的库、表、序列、索引等数据库对象一致，保证数据量一致性

**一致性检查维度**:

1. **结构一致性**:
   - 数据库对象数量（库、表、序列、索引）
   - 表结构定义（列名、数据类型、约束）
   - 索引定义和类型
   - 主键和外键约束

2. **数据一致性**:
   - 记录总数统计
   - 关键字段数据抽样验证
   - 数据类型转换正确性
   - 特殊值处理（NULL、空字符串、默认值）

3. **约束一致性**:
   - 主键约束
   - 唯一性约束
   - 检查约束
   - 外键关系

**验证方法**:
```python
# 验证示例
class DataConsistencyValidator:
    def validate_structure(self, source_schema, target_schema):
        """验证结构一致性"""
        pass
    
    def validate_data_volume(self, source_counts, target_counts):
        """验证数据量一致性"""
        pass
    
    def validate_constraints(self, source_constraints, target_constraints):
        """验证约束一致性"""
        pass
```

**验收标准**:
- [ ] 结构一致性验证通过率 = 100%
- [ ] 数据量一致性验证通过率 = 100%
- [ ] 约束一致性验证通过率 ≥ 95%
- [ ] 提供详细的一致性验证报告
- [ ] 支持增量验证和全量验证

#### 2.1.4 错误处理和用户提示（需求4）

**功能描述**: 导入过程中如遇语法、数据等问题时，给出明确的提示进行文件的修改

**错误分类**:

1. **语法错误**:
   - 不支持的MySQL语法
   - SQL语句格式错误
   - 关键字冲突

2. **数据类型错误**:
   - 不兼容的数据类型
   - 数据长度超限
   - 精度丢失风险

3. **约束错误**:
   - 主键冲突
   - 唯一性约束违反
   - 外键引用错误

4. **执行错误**:
   - 连接失败
   - 权限不足
   - 资源不足

**错误处理流程**:
```
错误检测 → 错误分类 → 生成建议 → 用户反馈 → 自动修复（可选）
```

**错误信息格式**:
```json
{
  "error_id": "E001",
  "error_type": "SYNTAX_ERROR",
  "severity": "HIGH",
  "location": {
    "file": "dump.sql",
    "line": 125,
    "column": 15
  },
  "message": "不支持的MySQL语法: ENGINE=InnoDB",
  "suggestion": "移除ENGINE子句，KWDB使用统一存储引擎",
  "auto_fix": true,
  "fix_command": "sed -i 's/ENGINE=InnoDB//g' dump.sql"
}
```

**验收标准**:
- [ ] 错误检测覆盖率 ≥ 95%
- [ ] 错误信息准确性 ≥ 90%
- [ ] 修改建议有效性 ≥ 85%
- [ ] 支持自动修复常见问题
- [ ] 提供可视化错误报告

### 2.2 非功能性需求

#### 2.2.1 性能需求

| 指标 | 要求 | 测试方法 |
|------|------|----------|
| 处理速度 | ≥ 50MB/分钟 | 使用300MB测试文件 |
| 内存占用 | ≤ 2GB | 监控峰值内存使用 |
| CPU占用 | ≤ 80% | 监控平均CPU使用率 |
| 响应时间 | ≤ 5秒（启动） | 测量工具启动时间 |

#### 2.2.2 可靠性需求

| 指标 | 要求 | 测试方法 |
|------|------|----------|
| 可用性 | ≥ 99% | 7×24小时稳定性测试 |
| 错误率 | ≤ 1% | 批量文件处理测试 |
| 恢复时间 | ≤ 30秒 | 故障注入测试 |
| 数据完整性 | 100% | 数据一致性验证 |

#### 2.2.3 可用性需求

- 支持命令行界面（CLI）
- 支持RESTful API接口
- 提供详细的使用文档
- 支持多种部署方式（本地、Docker、云端）

#### 2.2.4 兼容性需求

- MySQL版本: 5.7+
- KWDB版本: 22.1+
- Python版本: 3.7+
- 操作系统: Linux, macOS, Windows

## 3. 数据流程定义

### 3.1 主要数据流

```mermaid
graph TD
    A[MySQL SQL文件] --> B[文件预处理]
    B --> C[SQL语句解析]
    C --> D[语法转换]
    D --> E[数据验证]
    E --> F[KWDB SQL生成]
    F --> G[执行导入]
    G --> H[一致性验证]
    H --> I[生成报告]
```

### 3.2 数据转换规则

#### 3.2.1 数据类型映射

| MySQL类型 | KWDB类型 | 转换规则 | 注意事项 |
|-----------|----------|----------|----------|
| `TINYINT` | `INT` | 直接转换 | 范围扩大 |
| `SMALLINT` | `INT` | 直接转换 | 范围扩大 |
| `MEDIUMINT` | `INT` | 直接转换 | 范围扩大 |
| `INT` | `INT` | 直接转换 | 无变化 |
| `BIGINT` | `INT` | 直接转换 | 无变化 |
| `DECIMAL(M,D)` | `DECIMAL(M,D)` | 直接转换 | 精度保持 |
| `FLOAT` | `FLOAT` | 直接转换 | 精度可能变化 |
| `DOUBLE` | `FLOAT` | 类型转换 | 精度可能降低 |
| `CHAR(N)` | `STRING(N)` | 类型转换 | 语义保持 |
| `VARCHAR(N)` | `STRING(N)` | 类型转换 | 语义保持 |
| `TEXT` | `STRING` | 类型转换 | 长度不限 |
| `BLOB` | `BYTES` | 类型转换 | 二进制数据 |
| `DATE` | `DATE` | 直接转换 | 无变化 |
| `TIME` | `TIME` | 直接转换 | 无变化 |
| `DATETIME` | `TIMESTAMP` | 类型转换 | 时区处理 |
| `TIMESTAMP` | `TIMESTAMP` | 直接转换 | 时区处理 |
| `YEAR` | `INT` | 类型转换 | 语义变化 |
| `ENUM` | `STRING + CHECK` | 约束转换 | 枚举转检查约束 |
| `SET` | `STRING` | 类型转换 | 语义简化 |

#### 3.2.2 语法转换规则

| MySQL语法 | KWDB语法 | 转换说明 |
|-----------|----------|----------|
| `AUTO_INCREMENT` | `DEFAULT unique_rowid()` | 自增主键转换 |
| `ENGINE=InnoDB` | 移除 | KWDB统一存储引擎 |
| `DEFAULT CHARSET=utf8` | 移除 | KWDB默认UTF-8 |
| `COLLATE utf8_general_ci` | 移除 | KWDB统一排序规则 |
| `KEY index_name (column)` | `INDEX index_name (column)` | 索引语法标准化 |
| `UNIQUE KEY` | `UNIQUE INDEX` | 唯一索引语法 |
| `FOREIGN KEY` | `FOREIGN KEY` | 外键语法保持 |
| `CHECK (condition)` | `CHECK (condition)` | 检查约束保持 |

### 3.3 错误处理流程

```mermaid
graph TD
    A[检测到错误] --> B{错误类型}
    B -->|语法错误| C[语法修复]
    B -->|数据错误| D[数据清理]
    B -->|约束错误| E[约束调整]
    B -->|系统错误| F[系统处理]
    
    C --> G[自动修复]
    D --> G
    E --> H[手动确认]
    F --> I[重试机制]
    
    G --> J[继续处理]
    H --> K{用户确认}
    I --> L{重试成功}
    
    K -->|确认| J
    K -->|拒绝| M[跳过处理]
    L -->|成功| J
    L -->|失败| N[记录错误]
    
    J --> O[完成处理]
    M --> O
    N --> O
```

## 4. 接口规范

### 4.1 命令行接口

#### 4.1.1 主命令

```bash
python src/main.py [COMMAND] [OPTIONS]
```

#### 4.1.2 子命令规范

**migrate命令**:
```bash
python src/main.py migrate [OPTIONS]

选项:
  --sql-file, -f TEXT        源MySQL SQL文件路径 [必需]
  --output, -o TEXT          输出KWDB SQL文件路径 [必需]
  --execute                  是否自动执行导入
  --validate                 是否执行数据验证
  --kwbase-path TEXT         kwbase命令路径
  --host TEXT                KWDB服务器地址
  --port INTEGER             KWDB服务器端口
  --database TEXT            目标数据库名称
  --user TEXT                数据库用户名
  --password TEXT            数据库密码
  --batch-size INTEGER       批处理大小
  --memory-limit INTEGER     内存限制(MB)
  --timeout INTEGER          超时时间(秒)
  --retry-count INTEGER      重试次数
  --auto-fix                 自动修复常见问题
  --config TEXT              配置文件路径
  --verbose, -v              详细输出
  --help                     显示帮助信息
```

**parse命令**:
```bash
python src/main.py parse [OPTIONS]

选项:
  --sql-file, -f TEXT        源MySQL SQL文件路径 [必需]
  --output, -o TEXT          解析结果输出路径
  --format TEXT              输出格式 (json|yaml|text)
  --verbose, -v              详细输出
  --help                     显示帮助信息
```

**validate命令**:
```bash
python src/main.py validate [OPTIONS]

选项:
  --source TEXT              源数据库连接信息 [必需]
  --target TEXT              目标数据库连接信息 [必需]
  --tables TEXT              指定验证的表（逗号分隔）
  --output, -o TEXT          验证报告输出路径
  --verbose, -v              详细输出
  --help                     显示帮助信息
```

### 4.2 RESTful API接口

#### 4.2.1 基础信息

- 基础URL: `http://localhost:8080/api/v1`
- 认证方式: API Key（可选）
- 数据格式: JSON
- 字符编码: UTF-8

#### 4.2.2 接口列表

**健康检查**:
```http
GET /api/v1/health
```

响应:
```json
{
  "status": "healthy",
  "version": "1.0.0",
  "timestamp": "2024-11-17T10:00:00Z"
}
```

**迁移任务**:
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
    "auto_fix": true
  }
}
```

响应:
```json
{
  "task_id": "task_123456",
  "status": "started",
  "message": "迁移任务已启动"
}
```

**任务状态查询**:
```http
GET /api/v1/migrate/{task_id}
```

响应:
```json
{
  "task_id": "task_123456",
  "status": "completed",
  "progress": 100,
  "result": {
    "processed_statements": 1500,
    "converted_statements": 1485,
    "errors": 15,
    "warnings": 23
  },
  "report_url": "/api/v1/reports/task_123456"
}
```

## 5. 验收标准

### 5.1 功能验收标准

#### 5.1.1 需求1验收标准

- [ ] 支持所有指定SQL语法类型的解析
- [ ] 语法转换准确率 ≥ 99%
- [ ] 通过100个标准测试用例
- [ ] 支持复杂嵌套语句处理
- [ ] 处理特殊字符和转义字符

#### 5.1.2 需求2验收标准

- [ ] 成功处理300MB+大文件
- [ ] 处理速度 ≥ 50MB/分钟
- [ ] 内存占用 ≤ 2GB
- [ ] 支持标准mysqldump格式
- [ ] 生成完整处理日志

#### 5.1.3 需求3验收标准

- [ ] 结构一致性验证通过率 = 100%
- [ ] 数据量一致性验证通过率 = 100%
- [ ] 约束一致性验证通过率 ≥ 95%
- [ ] 提供详细验证报告
- [ ] 支持多维度验证

#### 5.1.4 需求4验收标准

- [ ] 错误检测覆盖率 ≥ 95%
- [ ] 错误信息准确性 ≥ 90%
- [ ] 修改建议有效性 ≥ 85%
- [ ] 支持自动修复功能
- [ ] 提供可视化错误报告

### 5.2 性能验收标准

| 指标 | 目标值 | 验收标准 |
|------|--------|----------|
| 处理速度 | ≥ 50MB/分钟 | 使用300MB测试文件验证 |
| 内存占用 | ≤ 2GB | 监控峰值内存使用 |
| CPU占用 | ≤ 80% | 监控平均CPU使用率 |
| 错误率 | ≤ 1% | 批量文件处理测试 |
| 可用性 | ≥ 99% | 7×24小时稳定性测试 |

### 5.3 质量验收标准

- [ ] 代码覆盖率 ≥ 80%
- [ ] 单元测试通过率 = 100%
- [ ] 集成测试通过率 = 100%
- [ ] 代码规范检查通过
- [ ] 安全扫描无高危漏洞
- [ ] 性能基准测试通过
- [ ] 文档完整性检查通过

## 6. 测试策略

### 6.1 单元测试

- 测试覆盖率: ≥ 80%
- 测试框架: pytest
- 测试范围: 所有核心模块和函数

### 6.2 集成测试

- 端到端功能测试
- API接口测试
- 数据库连接测试
- 文件处理测试

### 6.3 性能测试

- 大文件处理测试
- 内存压力测试
- 并发处理测试
- 长时间运行测试

### 6.4 兼容性测试

- 多版本MySQL测试
- 多版本KWDB测试
- 多操作系统测试
- 多Python版本测试

## 7. 风险评估

### 7.1 技术风险

| 风险 | 影响 | 概率 | 缓解措施 |
|------|------|------|----------|
| 语法转换复杂度高 | 高 | 中 | 建立完整的转换规则库 |
| 大文件内存溢出 | 高 | 中 | 实现流式处理机制 |
| 数据类型不兼容 | 中 | 高 | 建立完整的类型映射表 |
| 性能不达标 | 中 | 低 | 实施性能优化策略 |

### 7.2 业务风险

| 风险 | 影响 | 概率 | 缓解措施 |
|------|------|------|----------|
| 数据丢失 | 高 | 低 | 实施多重验证机制 |
| 迁移时间过长 | 中 | 中 | 优化处理算法 |
| 用户接受度低 | 中 | 低 | 提供友好的用户界面 |

## 8. 交付物清单

### 8.1 软件交付物

- [ ] 源代码（完整项目）
- [ ] 可执行程序包
- [ ] Docker镜像
- [ ] 配置文件模板
- [ ] 部署脚本

### 8.2 文档交付物

- [ ] 功能规格书（本文档）
- [ ] 设计文档
- [ ] 系统分析文档
- [ ] API文档
- [ ] 用户手册
- [ ] 运维手册
- [ ] 测试报告

### 8.3 测试交付物

- [ ] 测试用例集
- [ ] 测试数据集
- [ ] 自动化测试脚本
- [ ] 性能基准测试结果
- [ ] 兼容性测试报告

---

**文档状态**: 正式版  
**审核状态**: 已审核  
**批准日期**: 2024-11-17
