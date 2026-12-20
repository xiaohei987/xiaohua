# -*- coding: utf-8 -*-
"""把存量字幕转写 JSON 中的繁体统一转为简体（一次性数据修复）。

背景：Whisper 中文识别经常输出繁体（数学转写时甚至没加 initial_prompt），
导致 math_videos / chinese_videos 的 subtitle_json 与 transcript 混有繁体字。

处理对象：
  1. scripts/transcripts/mv*.json        —— 数学：transcript + segments[].text
  2. reference/语文资料/subtitles/P*.json —— 语文：lines[].text（仅字幕文本）

转换后需重跑生成 SQL：
  python scripts/generate_math_videos_sql.py
  python reference/语文资料/scripts/build_seed.py

用法: python scripts/fix_traditional_subtitles.py [--dry-run]
"""
import argparse
import glob
import json
import os

from opencc import OpenCC

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MATH_DIR = os.path.join(ROOT, "scripts", "transcripts")
CHINESE_DIR = os.path.join(ROOT, "reference", "语文资料", "subtitles")

# 是否含繁体直接用 OpenCC 判断（convert 后文本变化即含），不用抽样字表，
# 避免“負”这类不在字表里的繁体字漏检。
_cc = None


def has_traditional(text):
    return _cc.convert(text) != text


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dry-run", action="store_true", help="只统计受影响文件，不写入")
    args = parser.parse_args()

    global _cc
    _cc = OpenCC("t2s")
    cc = _cc
    changed_math = changed_chinese = 0

    for path in sorted(glob.glob(os.path.join(MATH_DIR, "mv*.json"))):
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
        segs = data.get("segments") or []
        if not has_traditional(data.get("transcript", "")) and not any(
            has_traditional(s.get("text", "")) for s in segs
        ):
            continue
        changed_math += 1
        if args.dry_run:
            continue
        data["transcript"] = cc.convert(data.get("transcript", ""))
        for s in segs:
            s["text"] = cc.convert(s.get("text", ""))
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False, indent=2)

    for path in sorted(glob.glob(os.path.join(CHINESE_DIR, "P*.json"))):
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
        lines = data.get("lines") or []
        if not any(has_traditional(l.get("text", "")) for l in lines):
            continue
        changed_chinese += 1
        if args.dry_run:
            continue
        for l in lines:
            l["text"] = cc.convert(l.get("text", ""))
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False, indent=1)

    mode = "（dry-run）" if args.dry_run else ""
    print(f"数学转写受影响并{'将' if args.dry_run else '已'}转换: {changed_math} 个{mode}")
    print(f"语文字幕受影响并{'将' if args.dry_run else '已'}转换: {changed_chinese} 个{mode}")


if __name__ == "__main__":
    main()
