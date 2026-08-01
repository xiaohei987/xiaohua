"""本地开发辅助：把 reference/数学视频 下的 mp4 拷贝到 backend/uploads/math_videos/ 并重命名为 mv{序号:03d}.mp4。

仅本地使用（不上传服务器），文件名中文路径由本脚本 UTF-8 处理，规避 bash 编码问题。
路径读取方式与 transcribe_videos.py 一致（pathlib，已在转写中验证可用）。
"""
import re
import shutil
import sys
from pathlib import Path

SRC = Path(r"C:\Users\xiaohei\Desktop\xiaohua\reference\数学视频\全466集【初中数学动画】（七年级）初中数学三年知识点，难题轻松解决")
DST = Path(r"C:\Users\xiaohei\Desktop\xiaohua\backend\uploads\math_videos")


def main():
    DST.mkdir(parents=True, exist_ok=True)
    files = sorted(SRC.glob("*.mp4"))
    if not files:
        print("未找到视频文件:", SRC)
        sys.exit(1)
    for f in files:
        m = re.match(r"^(\d+)", f.stem)
        if not m:
            print("跳过（无法解析序号）:", f.name)
            continue
        dest = DST / ("mv%03d.mp4" % int(m.group(1)))
        shutil.copy2(f, dest)
    print("拷贝完成: %d 个 -> %s" % (len(files), DST))


if __name__ == "__main__":
    main()
