"""读取 scripts/transcripts/*.json 生成 math_videos_seed.sql。

用法: python scripts/generate_math_videos_sql.py
输出: scripts/math_videos_seed.sql（INSERT INTO math_videos ...）
"""
import json
from pathlib import Path

TRANSCRIPTS_DIR = Path(__file__).parent / "transcripts"
OUT_FILE = Path(__file__).parent / "math_videos_seed.sql"


def esc(s: str) -> str:
    return (s or "").replace("\\", "\\\\").replace("'", "''")


def main():
    rows = []
    for f in sorted(TRANSCRIPTS_DIR.glob("mv*.json")):
        data = json.loads(f.read_text(encoding="utf-8"))
        grade = data.get("grade", 7)  # 七年级旧 JSON 无 grade 字段
        rows.append(
            "('{video_id}', '{title}', {chapter_no}, {order_no}, "
            "'/api/file/download/math_videos/{video_id}.mp4', "
            "'{transcript}', {duration_sec}, {grade}, 1)".format(
                video_id=esc(data["video_id"]),
                title=esc(data["title"]),
                chapter_no=data["chapter_no"],
                order_no=data["order_no"],
                transcript=esc(data["transcript"]),
                duration_sec=data["duration_sec"],
                grade=grade,
            )
        )
    sql = (
        "INSERT INTO math_videos "
        "(video_id, title, chapter_no, order_no, video_url, transcript, duration_sec, grade, status) VALUES\n"
        + ",\n".join(rows)
        + ";\n"
    )
    if not rows:
        print("警告：未找到任何 mv*.json 文件，跳过生成")
        return
    OUT_FILE.write_text(sql, encoding="utf-8")
    print(f"生成 {OUT_FILE}（{len(rows)} 行）")


if __name__ == "__main__":
    main()
