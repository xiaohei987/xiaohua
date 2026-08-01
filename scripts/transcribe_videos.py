"""批量转写数学视频（faster-whisper, GPU 加速）。

用法: uv run --with-requirements scripts/requirements-whisper.txt python scripts/transcribe_videos.py
已转写（输出 JSON 已存在）的文件自动跳过，可断点续跑。
"""
import json
import os
import re
import sys
from pathlib import Path

from faster_whisper import WhisperModel

VIDEO_DIR = Path(r"C:\Users\xiaohei\Desktop\xiaohua\reference\数学视频\全466集【初中数学动画】（七年级）初中数学三年知识点，难题轻松解决")
OUT_DIR = Path(__file__).parent / "transcripts"
MODEL_SIZE = "small"
DEVICE = "cuda"  # RTX 4060；无 GPU 改 "cpu"

FILENAME_RE = re.compile(r"^(\d+)\.(\d+)\.\d+\s*(.+?)\s*\(Av")


def parse_filename(name: str):
    m = FILENAME_RE.match(name)
    if not m:
        return None
    order = int(m.group(1))
    chapter = int(m.group(2))
    title = m.group(3).strip()
    return order, chapter, title


def main():
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    videos = sorted(VIDEO_DIR.glob("*.mp4"))
    if not videos:
        print("未找到视频文件:", VIDEO_DIR)
        sys.exit(1)
    print(f"共 {len(videos)} 个视频")

    model = WhisperModel(MODEL_SIZE, device=DEVICE, compute_type="auto")

    for path in videos:
        meta = parse_filename(path.stem)
        if meta is None:
            print(f"跳过（无法解析文件名）: {path.name}")
            continue
        order, chapter, title = meta
        video_id = f"mv{order:03d}"
        out_file = OUT_DIR / f"{video_id}.json"
        if out_file.exists():
            print(f"跳过（已转写）: {video_id}")
            continue

        print(f"转写 {video_id} [{chapter}] {title} ...")
        segments, info = model.transcribe(
            str(path),
            language="zh",
            vad_filter=True,
        )
        text = "\n".join(seg.text.strip() for seg in segments if seg.text and seg.text.strip())
        result = {
            "video_id": video_id,
            "title": title,
            "chapter_no": chapter,
            "order_no": order,
            "duration_sec": round(info.duration or 0),
            "transcript": text,
        }
        out_file.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
        print(f"完成 {video_id}: {info.duration:.0f}s, {len(text)} 字")

    print("全部完成")


if __name__ == "__main__":
    main()
