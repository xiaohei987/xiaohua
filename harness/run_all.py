#!/usr/bin/env python3
"""harness 入口：先探测后端存活，再递归运行 tests/ 下全部联调测试。

用法：
    python harness/run_all.py
    python harness/run_all.py --base-url http://127.0.0.1:8080
    # 或用环境变量 HARNESS_BASE_URL 指定地址
"""

import argparse
import os
import sys
import unittest

HARNESS_DIR = os.path.dirname(os.path.abspath(__file__))


def main():
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8")
        except Exception:
            pass

    parser = argparse.ArgumentParser(description="小桦补习班后端 HTTP API 联调测试")
    parser.add_argument(
        "--base-url",
        default=os.environ.get("HARNESS_BASE_URL", "http://127.0.0.1:8080"),
        help="后端地址（默认 http://127.0.0.1:8080，可用环境变量 HARNESS_BASE_URL 覆盖）",
    )
    args = parser.parse_args()
    os.environ["HARNESS_BASE_URL"] = args.base_url
    sys.path.insert(0, HARNESS_DIR)

    from xharness.client import ApiClient

    probe = ApiClient(args.base_url).get("/api/config/practice-thresholds")
    if probe.status != 200 or probe.code != 200:
        print(f"[harness] 无法连接后端 {args.base_url}")
        print(f"[harness] 探测 /api/config/practice-thresholds 失败: {probe!r}")
        print("[harness] 请先启动后端（scripts/start-backend.ps1），或用 --base-url 指定地址。")
        return 2

    loader = unittest.TestLoader()
    suite = loader.discover(os.path.join(HARNESS_DIR, "tests"), top_level_dir=HARNESS_DIR)
    result = unittest.TextTestRunner(verbosity=2).run(suite)
    passed = result.testsRun - len(result.failures) - len(result.errors) - len(result.skipped)
    print(
        f"\n[harness] 共 {result.testsRun} 条：通过 {passed}，"
        f"跳过 {len(result.skipped)}，失败 {len(result.failures)}，错误 {len(result.errors)}"
    )
    return 0 if result.wasSuccessful() else 1


if __name__ == "__main__":
    sys.exit(main())
