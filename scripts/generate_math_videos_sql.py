"""读取 scripts/transcripts/*.json 生成 math_videos_seed.sql。

用法: python scripts/generate_math_videos_sql.py
输出:
  - scripts/math_videos_seed.sql（INSERT INTO math_videos ...，含 subtitle_json）
  - scripts/math_videos_subtitles.sql（线上库已有数据时回填字幕的 UPDATE 语句，
    仅包含带 segments 时间轴的视频）
"""
import json
from pathlib import Path

TRANSCRIPTS_DIR = Path(__file__).parent / "transcripts"
OUT_FILE = Path(__file__).parent / "math_videos_seed.sql"
OUT_SUBTITLE_FILE = Path(__file__).parent / "math_videos_subtitles.sql"


def esc(s: str) -> str:
    return (s or "").replace("\\", "\\\\").replace("'", "''")


def main():
    rows = []
    subtitle_updates = []
    for f in sorted(TRANSCRIPTS_DIR.glob("mv*.json")):
        data = json.loads(f.read_text(encoding="utf-8"))
        grade = data.get("grade", 7)  # 七年级旧 JSON 无 grade 字段
        segments = data.get("segments") or []
        subtitle = esc(json.dumps(segments, ensure_ascii=False, separators=(",", ":"))) if segments else None
        rows.append(
            "('{video_id}', '{title}', {chapter_no}, {order_no}, "
            "'/api/file/download/math_videos/{video_id}.mp4', "
            "'{transcript}', {subtitle}, {duration_sec}, {grade}, 1)".format(
                video_id=esc(data["video_id"]),
                title=esc(data["title"]),
                chapter_no=data["chapter_no"],
                order_no=data["order_no"],
                transcript=esc(data["transcript"]),
                subtitle=subtitle if subtitle else "NULL",
                duration_sec=data["duration_sec"],
                grade=grade,
            )
        )
        if segments:
            subtitle_updates.append(
                "UPDATE math_videos SET subtitle_json = '{subtitle}' WHERE video_id = '{video_id}';".format(
                    subtitle=subtitle,
                    video_id=esc(data["video_id"]),
                )
            )
    if not rows:
        print("警告：未找到任何 mv*.json 文件，跳过生成")
        return
    sql = (
        "INSERT INTO math_videos "
        "(video_id, title, chapter_no, order_no, video_url, transcript, subtitle_json, duration_sec, grade, status) VALUES\n"
        + ",\n".join(rows)
        + ";\n"
    )
    OUT_FILE.write_text(sql, encoding="utf-8")
    print(f"生成 {OUT_FILE}（{len(rows)} 行）")
    if subtitle_updates:
        OUT_SUBTITLE_FILE.write_text("\n".join(subtitle_updates) + "\n", encoding="utf-8")
        print(f"生成 {OUT_SUBTITLE_FILE}（{len(subtitle_updates)} 行 UPDATE）")
    else:
        print("警告：transcripts 中无 segments 时间轴数据，未生成字幕回填 SQL（需重新转写）")


if __name__ == "__main__":
    main()
