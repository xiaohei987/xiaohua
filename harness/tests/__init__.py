# tests 包被 unittest discover 导入时，把 harness 根目录加入 sys.path，
# 使测试模块可以用 `from xharness import ...` 导入脚手架（无论从哪个 cwd 启动）。
import os
import sys

_HARNESS_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
if _HARNESS_ROOT not in sys.path:
    sys.path.insert(0, _HARNESS_ROOT)
