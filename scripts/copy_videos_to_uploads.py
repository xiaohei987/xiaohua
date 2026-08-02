"""本地开发辅助：把 reference/数学视频 下的 mp4 拷贝到 backend/uploads/math_videos/。

用法: python scripts/copy_videos_to_uploads.py --grade 8
仅本地使用（不上传服务器），文件名中文路径由本脚本 UTF-8 处理，规避 bash 编码问题。
"""
import argparse
import re
import shutil
import sys
from pathlib import Path

GRADE_SRCS = {
    7: r"C:\Users\xiaohei\Desktop\xiaohua\reference\数学视频\全466集【初中数学动画】（七年级）初中数学三年知识点，难题轻松解决",
    8: r"C:\Users\xiaohei\Desktop\xiaohua\reference\数学视频\全466集【初中数学动画】（八年级）初中数学三年知识点，难题轻松解决",
    9: r"C:\Users\xiaohei\Desktop\xiaohua\reference\数学视频\全466集【初中数学动画】（九年级）初中数学三年知识点，难题轻松解决",
}
DST = Path(r"C:\Users\xiaohei\Desktop\xiaohua\backend\uploads\math_videos")


def main():
    parser = argparse.ArgumentParser(description="拷贝数学视频到 backend/uploads/math_videos/")
    parser.add_argument("--grade", type=int, choices=[7, 8, 9], default=7, help="年级")
    args = parser.parse_args()

    src = Path(GRADE_SRCS[args.grade])
    DST.mkdir(parents=True, exist_ok=True)
    files = sorted(src.glob("*.mp4"))
    if not files:
        print("未找到视频文件:", src)
        sys.exit(1)
    for f in files:
        m = re.match(r"^(\d+)", f.stem)
        if not m:
            print("跳过（无法解析序号）:", f.name)
            continue
        order = int(m.group(1))
        dest_name = f"mv{order:03d}.mp4" if args.grade == 7 else f"mv{args.grade}_{order:03d}.mp4"
        shutil.copy2(f, DST / dest_name)
    print("拷贝完成: %d 个 -> %s" % (len(files), DST))


if __name__ == "__main__":
    main()
