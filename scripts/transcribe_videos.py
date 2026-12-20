"""批量转写数学视频（faster-whisper, GPU 加速）。

用法:
  uv run --with-requirements scripts/requirements-whisper.txt python scripts/transcribe_videos.py --grade 7
  uv run --with-requirements scripts/requirements-whisper.txt python scripts/transcribe_videos.py --grade 8 --check-only
已转写（输出 JSON 已存在）的文件自动跳过，可断点续跑。
输出含 transcript（纯文本，AI 出题原料）与 segments（[{start,end,text}] 字幕时间轴）；
旧版输出无 segments，需删除对应 JSON 重新转写才能得到字幕数据。
"""
import argparse
import json
import re
import sys
from pathlib import Path

from opencc import OpenCC

# Whisper 中文识别经常无征兆地输出繁体（即使语言标注 zh），统一用 OpenCC 繁转简兜底
cc = OpenCC("t2s")

GRADE_DIRS = {
    7: r"C:\Users\xiaohei\Desktop\xiaohua\reference\数学视频\全466集【初中数学动画】（七年级）初中数学三年知识点，难题轻松解决",
    8: r"C:\Users\xiaohei\Desktop\xiaohua\reference\数学视频\全466集【初中数学动画】（八年级）初中数学三年知识点，难题轻松解决",
    9: r"C:\Users\xiaohei\Desktop\xiaohua\reference\数学视频\全466集【初中数学动画】（九年级）初中数学三年知识点，难题轻松解决",
}
OUT_DIR = Path(__file__).parent / "transcripts"
MODEL_SIZE = "small"
DEVICE = "cuda"  # RTX 4060；无 GPU 改 "cpu"

FILENAME_RE = re.compile(r"^(\d+)\.(\d+)\.\d+\s*(.+?)\s*\(Av")


def parse_filename(name: str):
    m = FILENAME_RE.match(name)
    if not m:
        return None
    order = int(m.group(1))
    raw_chapter = int(m.group(2))
    title = m.group(3).strip()
    return order, raw_chapter, title


def video_id_for(grade: int, order: int) -> str:
    # 七年级保持 mv{order:03d} 兼容线上数据，八/九年级用年级前缀
    if grade == 7:
        return f"mv{order:03d}"
    return f"mv{grade}_{order:03d}"


def chapter_for(grade: int, raw_chapter: int) -> int:
    # 合集跨年级连续编号（七年级 1~10、八年级 11~20、九年级 21~29），年级内归一化
    return raw_chapter - (grade - 7) * 10


def main():
    parser = argparse.ArgumentParser(description="批量转写数学视频")
    parser.add_argument("--grade", type=int, choices=[7, 8, 9], default=7, help="年级")
    parser.add_argument("--check-only", action="store_true", help="仅枚举并解析文件名，不转写")
    args = parser.parse_args()

    video_dir = Path(GRADE_DIRS[args.grade])
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    videos = sorted(video_dir.glob("*.mp4"))
    if not videos:
        print("未找到视频文件:", video_dir)
        sys.exit(1)
    print(f"共 {len(videos)} 个视频")

    if args.check_only:
        bad = 0
        for path in videos:
            meta = parse_filename(path.stem)
            if meta is None:
                print(f"跳过（无法解析文件名）: {path.name}")
                bad += 1
                continue
            order, raw_chapter, title = meta
            print(f"{video_id_for(args.grade, order)}: 第{chapter_for(args.grade, raw_chapter)}章 {title}")
        print(f"解析完成：{len(videos) - bad} 个可转写，{bad} 个无法解析")
        return

    # 惰性导入：--check-only 不需要 GPU 依赖，普通 python 即可运行
    from faster_whisper import WhisperModel

    model = WhisperModel(MODEL_SIZE, device=DEVICE, compute_type="auto")

    for path in videos:
        meta = parse_filename(path.stem)
        if meta is None:
            print(f"跳过（无法解析文件名）: {path.name}")
            continue
        order, raw_chapter, title = meta
        chapter = chapter_for(args.grade, raw_chapter)
        video_id = video_id_for(args.grade, order)
        out_file = OUT_DIR / f"{video_id}.json"
        if out_file.exists():
            print(f"跳过（已转写）: {video_id}")
            continue

        print(f"转写 {video_id} [{chapter}] {title} ...")
        segments, info = model.transcribe(
            str(path),
            language="zh",
            vad_filter=True,
            initial_prompt="以下是初中数学课程的普通话讲解，请使用简体中文。",
        )
        lines = []
        timeline = []
        for seg in segments:
            text = cc.convert(seg.text.strip())
            if not text:
                continue
            lines.append(text)
            timeline.append(
                {"start": round(seg.start, 2), "end": round(seg.end, 2), "text": text}
            )
        text = "\n".join(lines)
        result = {
            "video_id": video_id,
            "title": title,
            "chapter_no": chapter,
            "order_no": order,
            "duration_sec": round(info.duration or 0),
            "grade": args.grade,
            "transcript": text,
            "segments": timeline,
        }
        out_file.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
        print(f"完成 {video_id}: {(info.duration or 0):.0f}s, {len(text)} 字, {len(timeline)} 段字幕")

    print("全部完成")


if __name__ == "__main__":
    main()
