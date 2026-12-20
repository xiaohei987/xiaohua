# -*- coding: utf-8 -*-
"""拷贝语文视频到 src/backend/uploads/chinese_videos/，统一重命名为 p{N}.mp4"""
import argparse
import os
import re
import shutil

VIDEO_DIR = os.path.join(os.path.dirname(__file__), "..", "reference", "语文资料", "视频")
OUT_DIR = os.path.join(os.path.dirname(__file__), "..", "src", "backend", "uploads", "chinese_videos")


def main():
    parser = argparse.ArgumentParser(description="拷贝语文视频到 src/backend/uploads/chinese_videos/")
    parser.add_argument("--force", action="store_true", help="覆盖已存在文件")
    args = parser.parse_args()

    os.makedirs(OUT_DIR, exist_ok=True)
    count = 0
    for fn in sorted(os.listdir(VIDEO_DIR)):
        m = re.search(r"P(\d+)\)", fn)
        if not m or not fn.lower().endswith(".mp4"):
            continue
        target = os.path.join(OUT_DIR, f"p{int(m.group(1))}.mp4")
        if os.path.exists(target) and not args.force:
            continue
        shutil.copy2(os.path.join(VIDEO_DIR, fn), target)
        count += 1
        print(f"{fn} -> p{int(m.group(1))}.mp4")
    print(f"完成，本次拷贝 {count} 个文件")


if __name__ == "__main__":
    main()
