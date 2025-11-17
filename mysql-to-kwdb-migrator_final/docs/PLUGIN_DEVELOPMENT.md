# 插件开发指南

## 概述

MySQL到KWDB迁移工具提供了强大的插件系统，允许开发者扩展工具的功能。通过插件，您可以：

- 添加自定义数据类型转换规则
- 实现特定的验证逻辑
- 自定义报告格式
- 添加预处理和后处理步骤

## 插件架构

### 钩子系统

插件系统基于钩子（Hook）机制，在迁移过程的关键节点提供扩展点：

```
SQL文件 → [pre_parse] → 解析 → [post_parse] → 转换 → [post_convert] → 验证 → [custom_validation] → 报告 → [custom_report]
```

### 可用钩子

| 钩子名称 | 调用时机 | 参数 | 返回值 |
|---------|---------|------|--------|
| `pre_parse` | SQL解析前 | `sql_content: str` | `str` |
| `post_parse` | SQL解析后 | `parsed_statements: List[Any]` | `List[Any]` |
| `pre_convert` | 语法转换前 | `statements: List[Any]` | `List[Any]` |
| `post_convert` | 语法转换后 | `converted_statements: List[Any]` | `List[Any]` |
| `custom_validation` | 自定义验证 | `original_statements, converted_statements` | `List[Dict]` |
| `custom_report` | 自定义报告 | `migration_data: Dict[str, Any]` | `Dict[str, Any]` |

## 创建插件

### 1. 基本插件结构

```python
class MyPlugin:
    def __init__(self):
        self.name = "my_plugin"
        self.version = "1.0.0"
        self.description = "我的自定义插件"
    
    def get_info(self) -> Dict[str, Any]:
        """返回插件信息"""
        return {
            'name': self.name,
            'version': self.version,
            'description': self.description,
            'hooks': ['pre_parse', 'post_convert']  # 支持的钩子
        }
    
    def pre_parse(self, sql_content: str) -> str:
        """解析前处理"""
        # 在这里添加自定义逻辑
        return sql_content
    
    def post_convert(self, converted_statements: List[Any]) -> List[Any]:
        """转换后处理"""
        # 在这里添加自定义逻辑
        return converted_statements
```

### 2. 插件注册

在插件文件末尾添加注册函数：

```python
def register_plugins():
    """注册插件"""
    return [MyPlugin()]
```

### 3. 插件配置

插件可以通过配置文件进行配置：

```yaml
plugins:
  my_plugin:
    enabled: true
    config:
      option1: value1
      option2: value2
```

## 插件类型

### 1. 数据类型转换插件

```python
class DataTypePlugin:
    def get_custom_type_mappings(self) -> Dict[str, str]:
        """提供自定义数据类型映射"""
        return {
            'MYSQL_TYPE': 'KWDB_TYPE'
        }
    
    def convert_custom_type(self, mysql_type: str, length: Optional[str] = None) -> str:
        """转换自定义数据类型"""
        # 实现转换逻辑
        pass
```

### 2. 验证插件

```python
class ValidationPlugin:
    def custom_validation(self, original_statements: List[Any], 
                         converted_statements: List[Any]) -> List[Dict[str, Any]]:
        """自定义验证规则"""
        results = []
        
        # 实现验证逻辑
        results.append({
            'rule': 'my_validation_rule',
            'status': 'passed',  # 或 'failed'
            'message': '验证通过',
            'severity': 'info',  # 'info', 'warning', 'error'
            'plugin': self.name
        })
        
        return results
```

### 3. 报告插件

```python
class ReportPlugin:
    def custom_report(self, migration_data: Dict[str, Any]) -> Dict[str, Any]:
        """生成自定义报告"""
        return {
            'plugin_name': self.name,
            'report_sections': {
                'summary': {
                    'title': '自定义摘要',
                    'content': '报告内容'
                }
            }
        }
```

## 插件开发最佳实践

### 1. 错误处理

```python
def pre_parse(self, sql_content: str) -> str:
    try:
        # 插件逻辑
        return processed_content
    except Exception as e:
        logger.error(f"插件 {self.name} 处理失败: {e}")
        return sql_content  # 返回原始内容，不中断流程
```

### 2. 日志记录

```python
import logging

logger = logging.getLogger(__name__)

class MyPlugin:
    def pre_parse(self, sql_content: str) -> str:
        logger.info(f"[{self.name}] 开始处理SQL内容")
        # 处理逻辑
        logger.info(f"[{self.name}] 处理完成")
        return sql_content
```

### 3. 配置管理

```python
class ConfigurablePlugin:
    def __init__(self, config: Dict[str, Any] = None):
        self.config = config or {}
        self.enabled = self.config.get('enabled', True)
    
    def pre_parse(self, sql_content: str) -> str:
        if not self.enabled:
            return sql_content
        
        # 使用配置
        option_value = self.config.get('my_option', 'default_value')
        # 处理逻辑
        return sql_content
```

### 4. 性能考虑

```python
class PerformantPlugin:
    def __init__(self):
        self._cache = {}  # 使用缓存
    
    def pre_parse(self, sql_content: str) -> str:
        # 检查缓存
        cache_key = hash(sql_content)
        if cache_key in self._cache:
            return self._cache[cache_key]
        
        # 处理逻辑
        result = self._process(sql_content)
        
        # 缓存结果
        self._cache[cache_key] = result
        return result
```

## 插件安装和使用

### 1. 插件目录结构

```
plugins/
├── __init__.py
├── my_plugin.py
├── data_type_plugin.py
└── validation_plugin.py
```

### 2. 插件加载

插件管理器会自动扫描 `plugins/` 目录并加载插件：

```python
from src.api import plugin_manager

# 加载插件
plugin_manager.load_plugins_from_directory('plugins/')

# 列出已加载的插件
plugins = plugin_manager.list_plugins()
print(f"已加载插件: {plugins}")
```

### 3. 通过API管理插件

```bash
# 获取插件列表
curl http://localhost:8080/api/v1/plugins

# 获取特定插件信息
curl http://localhost:8080/api/v1/plugins/my_plugin
```

## 示例插件

### 完整示例：Oracle兼容性插件

```python
class OracleCompatibilityPlugin:
    """Oracle兼容性插件"""
    
    def __init__(self):
        self.name = "oracle_compatibility"
        self.version = "1.0.0"
    
    def pre_parse(self, sql_content: str) -> str:
        """处理Oracle特有语法"""
        # 替换Oracle的DUAL表
        sql_content = sql_content.replace('FROM DUAL', '')
        
        # 处理Oracle的日期格式
        import re
        sql_content = re.sub(
            r"TO_DATE\('([^']+)',\s*'([^']+)'\)",
            r"'\1'::TIMESTAMP",
            sql_content
        )
        
        return sql_content
    
    def get_custom_type_mappings(self) -> Dict[str, str]:
        """Oracle数据类型映射"""
        return {
            'NUMBER': 'DECIMAL',
            'VARCHAR2': 'STRING',
            'CLOB': 'TEXT',
            'BLOB': 'BYTES'
        }
    
    def custom_validation(self, original_statements, converted_statements):
        """验证Oracle特有功能的转换"""
        results = []
        
        # 检查是否有未处理的Oracle函数
        oracle_functions = ['SYSDATE', 'ROWNUM', 'NEXTVAL']
        
        for stmt in converted_statements:
            sql = stmt.original_sql.upper()
            for func in oracle_functions:
                if func in sql:
                    results.append({
                        'rule': 'oracle_function_check',
                        'status': 'warning',
                        'message': f'检测到Oracle函数 {func}，可能需要手动处理',
                        'severity': 'warning',
                        'plugin': self.name
                    })
        
        return results

def register_plugins():
    return [OracleCompatibilityPlugin()]
```

## 调试插件

### 1. 启用调试日志

```python
import logging
logging.basicConfig(level=logging.DEBUG)
```

### 2. 单独测试插件

```python
if __name__ == '__main__':
    plugin = MyPlugin()
    
    # 测试pre_parse
    test_sql = "SELECT * FROM test_table;"
    result = plugin.pre_parse(test_sql)
    print(f"处理结果: {result}")
```

### 3. 使用断点调试

```python
def pre_parse(self, sql_content: str) -> str:
    import pdb; pdb.set_trace()  # 设置断点
    # 插件逻辑
    return sql_content
```

## 插件发布

### 1. 插件打包

创建 `setup.py`：

```python
from setuptools import setup, find_packages

setup(
    name="my-migration-plugin",
    version="1.0.0",
    packages=find_packages(),
    install_requires=[
        "mysql-to-kwdb-migrator>=1.0.0"
    ],
    entry_points={
        'migration_plugins': [
            'my_plugin = my_plugin:register_plugins'
        ]
    }
)
```

### 2. 插件分发

```bash
# 构建插件包
python setup.py sdist bdist_wheel

# 安装插件
pip install my-migration-plugin
```

## 常见问题

### Q: 插件如何访问迁移工具的内部状态？

A: 插件通过钩子参数接收必要的数据。如果需要访问更多状态，可以通过插件管理器的上下文对象。

### Q: 插件之间如何通信？

A: 插件可以通过插件管理器的共享状态或事件系统进行通信。

### Q: 如何处理插件依赖？

A: 在插件的 `get_info()` 方法中声明依赖，插件管理器会按依赖顺序加载插件。

### Q: 插件出错会影响主流程吗？

A: 插件系统设计为容错的，单个插件出错不会中断主流程，但会记录错误日志。

## 更多资源

- [API参考文档](API_REFERENCE.md)
- [示例插件代码](../plugins/example_plugin.py)
- [插件测试指南](PLUGIN_TESTING.md)
- [社区插件库](https://github.com/mysql-to-kwdb/plugins)
