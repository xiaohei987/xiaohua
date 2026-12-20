# -*- coding: utf-8 -*-
"""生成数学/语文视频繁简修复 SQL（subtitle_json + transcript 一并回填）。

用法: python scripts/generate_simplified_fix_sql.py
输出: scripts/fix_traditional_subtitles.sql（math_videos + chinese_videos 的 UPDATE）
依赖: scripts/transcripts/*.json 与 reference/语文资料/subtitles/*.json 已完成繁转简。
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = Path(__file__).parent / "fix_traditional_subtitles.sql"
CHINESE_SUB = ROOT / "reference" / "语文资料" / "subtitles"


def esc(s: str) -> str:
    return (s or "").replace("\\", "\\\\").replace("'", "''")


def main():
    statements = ["SET NAMES utf8mb4;"]

    for f in sorted((Path(__file__).parent / "transcripts").glob("mv*.json")):
        data = json.loads(f.read_text(encoding="utf-8"))
        segments = data.get("segments") or []
        if not segments:
            continue
        subtitle = esc(json.dumps(segments, ensure_ascii=False, separators=(",", ":")))
        transcript = esc(data.get("transcript", ""))
        statements.append(
            f"UPDATE math_videos SET subtitle_json = '{subtitle}', transcript = '{transcript}' "
            f"WHERE video_id = '{esc(data['video_id'])}';"
        )

    for f in sorted(CHINESE_SUB.glob("P*.json")):
        data = json.loads(f.read_text(encoding="utf-8"))
        lines = data.get("lines") or []
        if not lines:
            continue
        subtitle = esc(json.dumps(lines, ensure_ascii=False, separators=(",", ":")))
        transcript = esc("\n".join(l["text"] for l in lines))
        statements.append(
            f"UPDATE chinese_videos SET subtitle_json = '{subtitle}', transcript = '{transcript}' "
            f"WHERE video_id = 'ch-zh-{data['p']:02d}';"
        )

    OUT.write_text("\n".join(statements) + "\n", encoding="utf-8")
    math_n = sum(1 for s in statements if "math_videos" in s)
    ch_n = sum(1 for s in statements if "chinese_videos" in s)
    print(f"生成 {OUT}（数学 {math_n} 条，语文 {ch_n} 条）")


if __name__ == "__main__":
    main()
