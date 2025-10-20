#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MySQL到KWDB迁移工具入口脚本

这个脚本解决了直接运行时的导入问题。
"""

import os
import sys

# 添加src目录到Python路径
current_dir = os.path.dirname(os.path.abspath(__file__))
src_dir = os.path.join(current_dir, 'src')
sys.path.insert(0, src_dir)

# 导入主程序
from main import cli

if __name__ == '__main__':
    cli()
