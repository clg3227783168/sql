# MySQL到KWDB数据迁移工具 - 设计文档

## 文档信息

| 项目 | 内容 |
|------|------|
| 文档版本 | v1.0 |
| 创建日期 | 2024-11-17 |
| 最后更新 | 2024-11-17 |
| 文档状态 | 正式版 |
| 编写人员 | 架构团队 |

## 1. 系统架构设计

### 1.1 总体架构

```mermaid
graph TB
    subgraph "用户接口层"
        CLI[命令行接口]
        API[RESTful API]
        WEB[Web界面]
    end
    
    subgraph "业务逻辑层"
        PARSER[解析器模块]
        CONVERTER[转换器模块]
        GENERATOR[生成器模块]
        VALIDATOR[验证器模块]
    end
    
    subgraph "基础设施层"
        STABILITY[稳定性管理]
        PERFORMANCE[性能优化]
        PLUGIN[插件系统]
        CONFIG[配置管理]
    end
    
    subgraph "数据层"
        CACHE[缓存系统]
        LOG[日志系统]
        REPORT[报告系统]
    end
    
    subgraph "外部系统"
        MYSQL[(MySQL数据库)]
        KWDB[(KWDB数据库)]
        FILE[文件系统]
    end
    
    CLI --> PARSER
    API --> PARSER
    WEB --> API
    
    PARSER --> CONVERTER
    CONVERTER --> GENERATOR
    GENERATOR --> VALIDATOR
    
    PARSER -.-> STABILITY
    CONVERTER -.-> PERFORMANCE
    GENERATOR -.-> PLUGIN
    VALIDATOR -.-> CONFIG
    
    STABILITY --> CACHE
    PERFORMANCE --> LOG
    PLUGIN --> REPORT
    
    PARSER --> FILE
    VALIDATOR --> MYSQL
    VALIDATOR --> KWDB
```

### 1.2 架构原则

#### 1.2.1 设计原则

1. **模块化设计**: 各功能模块独立，低耦合高内聚
2. **可扩展性**: 支持插件机制，易于功能扩展
3. **高性能**: 流式处理，内存优化，并发支持
4. **高可靠**: 错误处理，重试机制，数据验证
5. **易维护**: 清晰的代码结构，完善的文档

#### 1.2.2 技术选型

| 技术栈 | 选择 | 理由 |
|--------|------|------|
| 编程语言 | Python 3.7+ | 丰富的数据处理库，易于开发维护 |
| SQL解析 | sqlparse | 成熟的SQL解析库，支持复杂语法 |
| 命令行 | Click | 功能强大的CLI框架 |
| Web框架 | Flask | 轻量级，适合API开发 |
| 配置管理 | YAML | 人类可读，结构化配置 |
| 日志系统 | logging | Python标准库，功能完善 |
| 测试框架 | pytest | 功能强大，插件丰富 |
| 容器化 | Docker | 标准化部署，环境一致性 |

### 1.3 系统边界

#### 1.3.1 系统输入

- MySQL导出的SQL文件（mysqldump格式）
- 配置参数（连接信息、处理选项）
- 用户命令和API请求

#### 1.3.2 系统输出

- KWDB兼容的SQL文件
- 迁移执行结果
- 数据验证报告
- 错误和警告信息
- 性能统计报告

#### 1.3.3 外部依赖

- KWDB数据库服务
- kwbase命令行工具
- 文件系统访问权限
- 网络连接（API模式）

## 2. 详细设计

### 2.1 核心模块设计

#### 2.1.1 解析器模块（Parser）

**职责**: 解析MySQL SQL文件，识别语句类型和结构

**类设计**:
```python
class MySQLParser:
    """MySQL SQL解析器"""
    
    def __init__(self, config: Dict[str, Any]):
        self.config = config
        self.statement_types = {
            'CREATE_DATABASE', 'DROP_DATABASE',
            'CREATE_TABLE', 'DROP_TABLE',
            'INSERT', 'CREATE_INDEX', 'CREATE_SEQUENCE'
        }
    
    def parse_file(self, file_path: str) -> List[ParsedStatement]:
        """解析SQL文件"""
        pass
    
    def _preprocess_content(self, content: str) -> str:
        """预处理SQL内容"""
        pass
    
    def _parse_statement(self, statement: str) -> ParsedStatement:
        """解析单个SQL语句"""
        pass
    
    def _identify_statement_type(self, statement: str) -> str:
        """识别语句类型"""
        pass

class ParsedStatement:
    """解析后的SQL语句"""
    
    def __init__(self):
        self.statement_type: str = ""
        self.original_sql: str = ""
        self.table_names: Optional[List[str]] = None
        self.database_name: Optional[str] = None
        self.columns: List[Dict] = []
        self.indexes: List[Dict] = []
        self.constraints: List[Dict] = []
        self.metadata: Dict[str, Any] = {}
    
    @property
    def all_tables(self) -> List[str]:
        """获取所有相关表名"""
        return self.table_names or []
```

**关键算法**:
1. **流式解析**: 大文件分块读取，避免内存溢出
2. **语法识别**: 基于关键字和模式匹配识别语句类型
3. **结构提取**: 提取表结构、约束、索引等元数据

#### 2.1.2 转换器模块（Converter）

**职责**: 将MySQL语法转换为KWDB兼容语法

**类设计**:
```python
class MySQLToKWDBConverter:
    """MySQL到KWDB语法转换器"""
    
    def __init__(self, config: Dict[str, Any]):
        self.config = config
        self.type_mapping = self._load_type_mapping()
        self.syntax_rules = self._load_syntax_rules()
    
    def convert_statement(self, statement: ParsedStatement) -> ParsedStatement:
        """转换单个语句"""
        pass
    
    def _convert_data_types(self, sql: str) -> str:
        """转换数据类型"""
        pass
    
    def _convert_syntax(self, sql: str) -> str:
        """转换语法结构"""
        pass
    
    def _convert_constraints(self, sql: str) -> str:
        """转换约束条件"""
        pass
    
    def _cleanup_sql(self, sql: str) -> str:
        """清理SQL语句"""
        pass

class ConversionRule:
    """转换规则"""
    
    def __init__(self, pattern: str, replacement: str, 
                 condition: Optional[Callable] = None):
        self.pattern = pattern
        self.replacement = replacement
        self.condition = condition
    
    def apply(self, sql: str) -> str:
        """应用转换规则"""
        pass
```

**转换规则引擎**:
```python
# 数据类型转换规则
TYPE_MAPPING = {
    r'TINYINT(?:\(\d+\))?': 'INT',
    r'SMALLINT(?:\(\d+\))?': 'INT',
    r'MEDIUMINT(?:\(\d+\))?': 'INT',
    r'INT(?:\(\d+\))?\s+AUTO_INCREMENT': 'INT DEFAULT unique_rowid()',
    r'VARCHAR\((\d+)\)': r'STRING(\1)',
    r'CHAR\((\d+)\)': r'STRING(\1)',
    r'TEXT': 'STRING',
    r'DATETIME': 'TIMESTAMP',
    r'TIMESTAMP': 'TIMESTAMP',
    r'ENUM\((.*?)\)': r'STRING CHECK (column_name IN (\1))',
}

# 语法转换规则
SYNTAX_RULES = {
    r'ENGINE\s*=\s*\w+': '',  # 移除存储引擎
    r'DEFAULT\s+CHARSET\s*=\s*\w+': '',  # 移除字符集
    r'COLLATE\s+\w+': '',  # 移除排序规则
    r'AUTO_INCREMENT\s*=\s*\d+': '',  # 移除自增起始值
    r'KEY\s+(\w+)': r'INDEX \1',  # KEY转INDEX
}
```

#### 2.1.3 生成器模块（Generator）

**职责**: 生成KWDB兼容的SQL文件

**类设计**:
```python
class KWDBSQLGenerator:
    """KWDB SQL生成器"""
    
    def __init__(self, config: Dict[str, Any]):
        self.config = config
        self.templates = self._load_templates()
    
    def generate_sql_file(self, statements: List[ParsedStatement], 
                         output_path: str) -> None:
        """生成SQL文件"""
        pass
    
    def _generate_create_database(self, statement: ParsedStatement) -> str:
        """生成CREATE DATABASE语句"""
        pass
    
    def _generate_create_table(self, statement: ParsedStatement) -> str:
        """生成CREATE TABLE语句"""
        pass
    
    def _generate_insert(self, statement: ParsedStatement) -> str:
        """生成INSERT语句"""
        pass
    
    def _format_sql(self, sql: str) -> str:
        """格式化SQL语句"""
        pass

class SQLTemplate:
    """SQL模板"""
    
    CREATE_DATABASE = """
    CREATE DATABASE IF NOT EXISTS {database_name};
    USE {database_name};
    """
    
    CREATE_TABLE = """
    CREATE TABLE IF NOT EXISTS {table_name} (
        {columns}
        {constraints}
    );
    """
    
    CREATE_INDEX = """
    CREATE {unique}INDEX {index_name} ON {table_name} ({columns});
    """
```

#### 2.1.4 验证器模块（Validator）

**职责**: 验证数据一致性和转换正确性

**类设计**:
```python
class DataConsistencyValidator:
    """数据一致性验证器"""
    
    def __init__(self, config: Dict[str, Any]):
        self.config = config
        self.mysql_conn = None
        self.kwdb_conn = None
    
    def validate_migration(self, source_file: str, 
                          target_file: str) -> ValidationReport:
        """验证迁移结果"""
        pass
    
    def validate_structure(self, source_schema: Dict, 
                          target_schema: Dict) -> List[ValidationError]:
        """验证结构一致性"""
        pass
    
    def validate_data_volume(self, source_counts: Dict, 
                           target_counts: Dict) -> List[ValidationError]:
        """验证数据量一致性"""
        pass
    
    def validate_constraints(self, source_constraints: List, 
                           target_constraints: List) -> List[ValidationError]:
        """验证约束一致性"""
        pass

class ValidationReport:
    """验证报告"""
    
    def __init__(self):
        self.validation_time: datetime = datetime.now()
        self.total_checks: int = 0
        self.passed_checks: int = 0
        self.failed_checks: int = 0
        self.warnings: List[ValidationWarning] = []
        self.errors: List[ValidationError] = []
        self.summary: Dict[str, Any] = {}
    
    def add_error(self, error: ValidationError) -> None:
        """添加错误"""
        pass
    
    def add_warning(self, warning: ValidationWarning) -> None:
        """添加警告"""
        pass
    
    def generate_report(self) -> Dict[str, Any]:
        """生成报告"""
        pass
```

### 2.2 基础设施模块设计

#### 2.2.1 稳定性管理（Stability）

**职责**: 提供系统稳定性保障

**类设计**:
```python
class StabilityManager:
    """稳定性管理器"""
    
    def __init__(self, config: Dict[str, Any]):
        self.config = config
        self.resource_monitor = ResourceMonitor()
        self.circuit_breaker = CircuitBreaker()
        self.retry_handler = RetryHandler()
        self.health_checks = {}
    
    def register_health_check(self, name: str, 
                            check_func: Callable) -> None:
        """注册健康检查"""
        pass
    
    def execute_with_stability(self, func: Callable, 
                             *args, **kwargs) -> Any:
        """稳定性执行包装"""
        pass
    
    def get_stability_metrics(self) -> Dict[str, Any]:
        """获取稳定性指标"""
        pass

class CircuitBreaker:
    """熔断器"""
    
    def __init__(self, failure_threshold: int = 5, 
                 recovery_timeout: int = 60):
        self.failure_threshold = failure_threshold
        self.recovery_timeout = recovery_timeout
        self.failure_count = 0
        self.last_failure_time = None
        self.state = 'CLOSED'  # CLOSED, OPEN, HALF_OPEN
    
    def call(self, func: Callable, *args, **kwargs) -> Any:
        """熔断器调用"""
        pass
    
    def _should_attempt_reset(self) -> bool:
        """是否应该尝试重置"""
        pass

class RetryHandler:
    """重试处理器"""
    
    def __init__(self, max_retries: int = 3, 
                 backoff_factor: float = 2.0):
        self.max_retries = max_retries
        self.backoff_factor = backoff_factor
    
    def retry(self, func: Callable, *args, **kwargs) -> Any:
        """重试执行"""
        pass
    
    def _calculate_delay(self, attempt: int) -> float:
        """计算延迟时间"""
        return self.backoff_factor ** attempt
```

#### 2.2.2 性能优化（Performance）

**职责**: 提供性能优化功能

**类设计**:
```python
class PerformanceManager:
    """性能管理器"""
    
    def __init__(self, config: Dict[str, Any]):
        self.config = config
        self.cache = PerformanceCache()
        self.batch_processor = BatchProcessor()
        self.memory_optimizer = MemoryOptimizer()
        self.profiler = PerformanceProfiler()
    
    def optimize_processing(self, data: Any) -> Any:
        """优化处理"""
        pass

class PerformanceCache:
    """性能缓存"""
    
    def __init__(self, max_size: int = 1000):
        self.cache = {}
        self.max_size = max_size
        self.access_order = []
    
    def get(self, key: str) -> Optional[Any]:
        """获取缓存"""
        pass
    
    def set(self, key: str, value: Any) -> None:
        """设置缓存"""
        pass
    
    def _evict_lru(self) -> None:
        """LRU淘汰"""
        pass

class BatchProcessor:
    """批处理器"""
    
    def __init__(self, batch_size: int = 1000, 
                 flush_interval: int = 30):
        self.batch_size = batch_size
        self.flush_interval = flush_interval
        self.current_batch = []
        self.last_flush = time.time()
    
    def add_item(self, item: Any) -> None:
        """添加项目"""
        pass
    
    def should_flush(self) -> bool:
        """是否应该刷新"""
        pass
    
    def flush(self) -> List[Any]:
        """刷新批次"""
        pass
```

#### 2.2.3 插件系统（Plugin）

**职责**: 提供可扩展的插件机制

**类设计**:
```python
class PluginManager:
    """插件管理器"""
    
    def __init__(self, plugin_dir: str = "plugins"):
        self.plugin_dir = plugin_dir
        self.plugins = {}
        self.hooks = defaultdict(list)
    
    def load_plugins(self) -> None:
        """加载插件"""
        pass
    
    def register_hook(self, hook_name: str, plugin: 'BasePlugin') -> None:
        """注册钩子"""
        pass
    
    def execute_hook(self, hook_name: str, *args, **kwargs) -> List[Any]:
        """执行钩子"""
        pass

class BasePlugin:
    """基础插件类"""
    
    def __init__(self):
        self.name = self.__class__.__name__
        self.version = "1.0.0"
        self.description = ""
    
    def initialize(self, config: Dict[str, Any]) -> None:
        """初始化插件"""
        pass
    
    def get_info(self) -> Dict[str, Any]:
        """获取插件信息"""
        return {
            "name": self.name,
            "version": self.version,
            "description": self.description
        }
    
    def process(self, data: Any) -> Any:
        """处理数据"""
        raise NotImplementedError
```

### 2.3 数据模型设计

#### 2.3.1 核心数据结构

```python
@dataclass
class DatabaseSchema:
    """数据库模式"""
    name: str
    charset: str = "utf8mb4"
    collation: str = "utf8mb4_unicode_ci"
    tables: List['TableSchema'] = field(default_factory=list)
    sequences: List['SequenceSchema'] = field(default_factory=list)

@dataclass
class TableSchema:
    """表模式"""
    name: str
    columns: List['ColumnSchema'] = field(default_factory=list)
    indexes: List['IndexSchema'] = field(default_factory=list)
    constraints: List['ConstraintSchema'] = field(default_factory=list)
    engine: str = "InnoDB"
    charset: str = "utf8mb4"

@dataclass
class ColumnSchema:
    """列模式"""
    name: str
    data_type: str
    nullable: bool = True
    default_value: Optional[str] = None
    auto_increment: bool = False
    comment: str = ""

@dataclass
class IndexSchema:
    """索引模式"""
    name: str
    table_name: str
    columns: List[str]
    unique: bool = False
    index_type: str = "BTREE"

@dataclass
class ConstraintSchema:
    """约束模式"""
    name: str
    constraint_type: str  # PRIMARY, FOREIGN, UNIQUE, CHECK
    columns: List[str]
    reference_table: Optional[str] = None
    reference_columns: Optional[List[str]] = None
```

#### 2.3.2 配置数据结构

```python
@dataclass
class MigrationConfig:
    """迁移配置"""
    # 输入输出配置
    input_file: str
    output_file: str
    
    # 数据库连接配置
    mysql_config: Optional['DatabaseConfig'] = None
    kwdb_config: Optional['DatabaseConfig'] = None
    
    # 处理配置
    batch_size: int = 10000
    memory_limit: int = 2048  # MB
    timeout: int = 300  # seconds
    retry_count: int = 3
    
    # 功能开关
    validate: bool = True
    execute: bool = False
    auto_fix: bool = False
    
    # 性能配置
    enable_cache: bool = True
    enable_parallel: bool = True
    max_workers: int = 4

@dataclass
class DatabaseConfig:
    """数据库配置"""
    host: str = "localhost"
    port: int = 26257
    database: str = ""
    user: str = "root"
    password: str = ""
    ssl_mode: str = "disable"
```

## 3. 接口设计

### 3.1 模块间接口

#### 3.1.1 解析器接口

```python
class IParser(ABC):
    """解析器接口"""
    
    @abstractmethod
    def parse_file(self, file_path: str) -> List[ParsedStatement]:
        """解析SQL文件"""
        pass
    
    @abstractmethod
    def parse_statement(self, statement: str) -> ParsedStatement:
        """解析单个语句"""
        pass

class IStatementProcessor(ABC):
    """语句处理器接口"""
    
    @abstractmethod
    def process(self, statement: ParsedStatement) -> ParsedStatement:
        """处理语句"""
        pass
```

#### 3.1.2 转换器接口

```python
class IConverter(ABC):
    """转换器接口"""
    
    @abstractmethod
    def convert_statement(self, statement: ParsedStatement) -> ParsedStatement:
        """转换语句"""
        pass
    
    @abstractmethod
    def convert_data_type(self, mysql_type: str) -> str:
        """转换数据类型"""
        pass

class IConversionRule(ABC):
    """转换规则接口"""
    
    @abstractmethod
    def apply(self, sql: str) -> str:
        """应用规则"""
        pass
    
    @abstractmethod
    def matches(self, sql: str) -> bool:
        """匹配检查"""
        pass
```

#### 3.1.3 验证器接口

```python
class IValidator(ABC):
    """验证器接口"""
    
    @abstractmethod
    def validate(self, source: Any, target: Any) -> ValidationReport:
        """执行验证"""
        pass

class IHealthCheck(ABC):
    """健康检查接口"""
    
    @abstractmethod
    def check(self) -> bool:
        """执行检查"""
        pass
    
    @abstractmethod
    def get_status(self) -> Dict[str, Any]:
        """获取状态"""
        pass
```

### 3.2 外部接口

#### 3.2.1 命令行接口

```python
class CLIInterface:
    """命令行接口"""
    
    def __init__(self):
        self.migration_tool = MigrationTool()
    
    @click.command()
    @click.option('--sql-file', '-f', required=True, help='MySQL SQL文件路径')
    @click.option('--output', '-o', required=True, help='输出文件路径')
    @click.option('--validate', is_flag=True, help='执行数据验证')
    def migrate(self, sql_file: str, output: str, validate: bool):
        """迁移命令"""
        pass
```

#### 3.2.2 RESTful API接口

```python
class APIInterface:
    """API接口"""
    
    def __init__(self, app: Flask):
        self.app = app
        self.migration_tool = MigrationTool()
        self._register_routes()
    
    def _register_routes(self):
        """注册路由"""
        self.app.add_url_rule('/api/v1/migrate', 
                             'migrate', 
                             self.migrate, 
                             methods=['POST'])
    
    def migrate(self):
        """迁移API"""
        pass
```

## 4. 数据流设计

### 4.1 主要数据流

```mermaid
sequenceDiagram
    participant User as 用户
    participant CLI as 命令行接口
    participant Parser as 解析器
    participant Converter as 转换器
    participant Generator as 生成器
    participant Validator as 验证器
    participant KWDB as KWDB数据库
    
    User->>CLI: 执行迁移命令
    CLI->>Parser: 解析SQL文件
    Parser->>Parser: 预处理文件内容
    Parser->>Parser: 识别语句类型
    Parser-->>CLI: 返回解析结果
    
    CLI->>Converter: 转换语法
    Converter->>Converter: 应用转换规则
    Converter->>Converter: 映射数据类型
    Converter-->>CLI: 返回转换结果
    
    CLI->>Generator: 生成KWDB SQL
    Generator->>Generator: 应用SQL模板
    Generator->>Generator: 格式化输出
    Generator-->>CLI: 返回生成结果
    
    CLI->>Validator: 验证一致性
    Validator->>KWDB: 连接数据库
    Validator->>Validator: 执行验证检查
    Validator-->>CLI: 返回验证报告
    
    CLI-->>User: 返回迁移结果
```

### 4.2 错误处理流

```mermaid
graph TD
    A[检测错误] --> B{错误类型}
    
    B -->|解析错误| C[语法修复]
    B -->|转换错误| D[规则调整]
    B -->|验证错误| E[数据检查]
    B -->|系统错误| F[重试机制]
    
    C --> G[自动修复]
    D --> G
    E --> H[用户确认]
    F --> I[熔断处理]
    
    G --> J[继续处理]
    H --> K{确认结果}
    I --> L[降级服务]
    
    K -->|通过| J
    K -->|拒绝| M[跳过处理]
    
    J --> N[记录日志]
    M --> N
    L --> N
    
    N --> O[生成报告]
```

### 4.3 性能优化流

```mermaid
graph LR
    A[原始数据] --> B[缓存检查]
    B -->|命中| C[返回缓存]
    B -->|未命中| D[批处理]
    
    D --> E[内存优化]
    E --> F[并行处理]
    F --> G[结果合并]
    
    G --> H[更新缓存]
    H --> I[返回结果]
    
    C --> I
```

## 5. 安全设计

### 5.1 数据安全

#### 5.1.1 敏感信息保护

```python
class SecurityManager:
    """安全管理器"""
    
    def __init__(self):
        self.encryption_key = self._generate_key()
    
    def encrypt_password(self, password: str) -> str:
        """加密密码"""
        pass
    
    def decrypt_password(self, encrypted_password: str) -> str:
        """解密密码"""
        pass
    
    def mask_sensitive_data(self, data: str) -> str:
        """掩码敏感数据"""
        pass
```

#### 5.1.2 输入验证

```python
class InputValidator:
    """输入验证器"""
    
    def validate_sql_file(self, file_path: str) -> bool:
        """验证SQL文件"""
        # 检查文件存在性
        # 检查文件大小
        # 检查文件格式
        # 检查恶意内容
        pass
    
    def validate_database_config(self, config: DatabaseConfig) -> bool:
        """验证数据库配置"""
        # 检查连接参数
        # 检查权限设置
        pass
```

### 5.2 访问控制

#### 5.2.1 API认证

```python
class APIAuthenticator:
    """API认证器"""
    
    def __init__(self, secret_key: str):
        self.secret_key = secret_key
    
    def generate_token(self, user_id: str) -> str:
        """生成访问令牌"""
        pass
    
    def validate_token(self, token: str) -> bool:
        """验证访问令牌"""
        pass
```

#### 5.2.2 权限控制

```python
class PermissionManager:
    """权限管理器"""
    
    def __init__(self):
        self.permissions = {
            'read': ['parse', 'validate'],
            'write': ['migrate', 'execute'],
            'admin': ['config', 'monitor']
        }
    
    def check_permission(self, user_role: str, action: str) -> bool:
        """检查权限"""
        pass
```

## 6. 部署设计

### 6.1 部署架构

```mermaid
graph TB
    subgraph "负载均衡层"
        LB[负载均衡器]
    end
    
    subgraph "应用层"
        APP1[应用实例1]
        APP2[应用实例2]
        APP3[应用实例3]
    end
    
    subgraph "数据层"
        REDIS[(Redis缓存)]
        MYSQL[(MySQL源库)]
        KWDB[(KWDB目标库)]
    end
    
    subgraph "监控层"
        MONITOR[监控服务]
        LOG[日志服务]
    end
    
    LB --> APP1
    LB --> APP2
    LB --> APP3
    
    APP1 --> REDIS
    APP1 --> MYSQL
    APP1 --> KWDB
    
    APP2 --> REDIS
    APP2 --> MYSQL
    APP2 --> KWDB
    
    APP3 --> REDIS
    APP3 --> MYSQL
    APP3 --> KWDB
    
    MONITOR --> APP1
    MONITOR --> APP2
    MONITOR --> APP3
    
    LOG --> APP1
    LOG --> APP2
    LOG --> APP3
```

### 6.2 容器化部署

#### 6.2.1 Docker配置

```dockerfile
# 多阶段构建
FROM python:3.9-slim as builder
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

FROM python:3.9-slim
WORKDIR /app
COPY --from=builder /usr/local/lib/python3.9/site-packages /usr/local/lib/python3.9/site-packages
COPY src/ ./src/
COPY config/ ./config/
COPY scripts/ ./scripts/

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD python -c "import src.main; print('OK')" || exit 1

ENTRYPOINT ["python", "src/main.py"]
```

#### 6.2.2 Docker Compose配置

```yaml
version: '3.8'

services:
  migrator:
    build: .
    environment:
      - MIGRATION_LOG_LEVEL=INFO
      - MIGRATION_MAX_WORKERS=4
    volumes:
      - ./data:/app/data
      - ./logs:/app/logs
      - ./reports:/app/reports
    depends_on:
      - redis
    
  api:
    build: .
    command: ["api", "--host", "0.0.0.0", "--port", "8080"]
    ports:
      - "8080:8080"
    environment:
      - FLASK_ENV=production
    depends_on:
      - redis
      - migrator
    
  redis:
    image: redis:6-alpine
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data
    
  monitor:
    image: prom/prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./monitoring/prometheus.yml:/etc/prometheus/prometheus.yml

volumes:
  redis_data:
```

### 6.3 扩展性设计

#### 6.3.1 水平扩展

- **无状态设计**: 应用实例无状态，支持水平扩展
- **负载均衡**: 支持多实例负载分发
- **缓存共享**: 使用Redis共享缓存数据
- **任务队列**: 支持异步任务处理

#### 6.3.2 垂直扩展

- **资源配置**: 支持动态调整CPU和内存
- **性能调优**: 支持参数优化和性能监控
- **存储扩展**: 支持分布式存储

## 7. 监控设计

### 7.1 系统监控

#### 7.1.1 关键指标

```python
class MetricsCollector:
    """指标收集器"""
    
    def __init__(self):
        self.metrics = {
            'system': {
                'cpu_usage': 0.0,
                'memory_usage': 0.0,
                'disk_usage': 0.0,
                'network_io': 0.0
            },
            'application': {
                'request_count': 0,
                'error_count': 0,
                'response_time': 0.0,
                'throughput': 0.0
            },
            'business': {
                'migration_count': 0,
                'success_rate': 0.0,
                'data_volume': 0,
                'processing_speed': 0.0
            }
        }
    
    def collect_system_metrics(self) -> Dict[str, float]:
        """收集系统指标"""
        pass
    
    def collect_application_metrics(self) -> Dict[str, float]:
        """收集应用指标"""
        pass
    
    def collect_business_metrics(self) -> Dict[str, float]:
        """收集业务指标"""
        pass
```

#### 7.1.2 告警规则

```yaml
# 告警配置
alerts:
  - name: high_cpu_usage
    condition: cpu_usage > 80
    duration: 5m
    severity: warning
    
  - name: high_memory_usage
    condition: memory_usage > 90
    duration: 2m
    severity: critical
    
  - name: high_error_rate
    condition: error_rate > 5
    duration: 1m
    severity: critical
    
  - name: slow_response
    condition: response_time > 10s
    duration: 3m
    severity: warning
```

### 7.2 日志设计

#### 7.2.1 日志格式

```python
import logging
import json
from datetime import datetime

class StructuredLogger:
    """结构化日志器"""
    
    def __init__(self, name: str):
        self.logger = logging.getLogger(name)
        self._setup_handler()
    
    def _setup_handler(self):
        """设置日志处理器"""
        handler = logging.StreamHandler()
        formatter = logging.Formatter(
            '%(asctime)s - %(name)s - %(levelname)s - %(message)s'
        )
        handler.setFormatter(formatter)
        self.logger.addHandler(handler)
    
    def log_event(self, level: str, event: str, **kwargs):
        """记录事件"""
        log_data = {
            'timestamp': datetime.utcnow().isoformat(),
            'event': event,
            'level': level,
            **kwargs
        }
        
        if level == 'ERROR':
            self.logger.error(json.dumps(log_data))
        elif level == 'WARNING':
            self.logger.warning(json.dumps(log_data))
        else:
            self.logger.info(json.dumps(log_data))
```

#### 7.2.2 日志分类

- **访问日志**: 记录API访问和用户操作
- **错误日志**: 记录系统错误和异常
- **业务日志**: 记录迁移过程和结果
- **性能日志**: 记录性能指标和优化数据
- **安全日志**: 记录安全相关事件

## 8. 测试设计

### 8.1 测试策略

#### 8.1.1 测试金字塔

```
    /\
   /  \  E2E测试 (10%)
  /____\
 /      \ 集成测试 (20%)
/________\
单元测试 (70%)
```

#### 8.1.2 测试分类

1. **单元测试**: 测试单个函数和类
2. **集成测试**: 测试模块间交互
3. **端到端测试**: 测试完整业务流程
4. **性能测试**: 测试系统性能指标
5. **安全测试**: 测试安全漏洞和威胁

### 8.2 测试框架

```python
class TestFramework:
    """测试框架"""
    
    def __init__(self):
        self.test_data_manager = TestDataManager()
        self.mock_manager = MockManager()
        self.assertion_helper = AssertionHelper()
    
    def setup_test_environment(self):
        """设置测试环境"""
        pass
    
    def cleanup_test_environment(self):
        """清理测试环境"""
        pass

class TestDataManager:
    """测试数据管理器"""
    
    def create_test_sql_file(self, size: str = "small") -> str:
        """创建测试SQL文件"""
        pass
    
    def create_test_database(self, schema: DatabaseSchema) -> None:
        """创建测试数据库"""
        pass
```

## 9. 质量保证

### 9.1 代码质量

#### 9.1.1 代码规范

- **PEP 8**: Python代码风格规范
- **类型注解**: 使用类型提示提高代码可读性
- **文档字符串**: 完整的函数和类文档
- **命名规范**: 清晰的变量和函数命名

#### 9.1.2 代码审查

```python
class CodeReviewChecklist:
    """代码审查检查清单"""
    
    CHECKS = [
        "代码符合PEP 8规范",
        "函数和类有完整的文档字符串",
        "使用了适当的类型注解",
        "错误处理完善",
        "测试覆盖率足够",
        "性能考虑合理",
        "安全问题已处理"
    ]
```

### 9.2 性能保证

#### 9.2.1 性能基准

```python
class PerformanceBenchmark:
    """性能基准测试"""
    
    def __init__(self):
        self.benchmarks = {
            'file_parsing': {'target': 100, 'unit': 'MB/min'},
            'syntax_conversion': {'target': 1000, 'unit': 'statements/sec'},
            'memory_usage': {'target': 2, 'unit': 'GB'},
            'response_time': {'target': 5, 'unit': 'seconds'}
        }
    
    def run_benchmark(self, test_name: str) -> Dict[str, Any]:
        """运行基准测试"""
        pass
    
    def validate_performance(self, results: Dict[str, Any]) -> bool:
        """验证性能指标"""
        pass
```

### 9.3 可靠性保证

#### 9.3.1 容错设计

- **优雅降级**: 部分功能失败不影响核心功能
- **故障隔离**: 模块间故障不相互影响
- **自动恢复**: 支持自动故障恢复
- **数据保护**: 防止数据丢失和损坏

#### 9.3.2 灾难恢复

```python
class DisasterRecovery:
    """灾难恢复"""
    
    def __init__(self):
        self.backup_manager = BackupManager()
        self.recovery_manager = RecoveryManager()
    
    def create_backup(self, data_path: str) -> str:
        """创建备份"""
        pass
    
    def restore_from_backup(self, backup_path: str) -> bool:
        """从备份恢复"""
        pass
```

---

**文档状态**: 正式版  
**审核状态**: 已审核  
**批准日期**: 2024-11-17
