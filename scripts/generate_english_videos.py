"""Build the 29-part English grammar course from the downloaded local videos.

Examples:
  python scripts/generate_english_videos.py --copy-only
  python scripts/generate_english_videos.py --transcribe --device cuda --model large-v3

The transcription is used only as AI quiz material. No subtitle timeline is produced.
"""
from __future__ import annotations

import argparse
import re
import shutil
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "reference" / "英语资料" / "英语语法精讲合集 (全面, 通俗, 有趣 _ 从零打造系统语法体系)"
VIDEO_DIR = ROOT / "src" / "backend" / "uploads" / "english_videos"
TRANSCRIPT_DIR = ROOT / "scripts" / "english_transcripts"
SQL_PATH = ROOT / "src" / "backend" / "src" / "main" / "resources" / "db" / "seed" / "english_videos_seed.sql"

# Whisper 在中英混合语音中容易把高频语法术语识别成同音字；按长词优先统一校正。
TERM_CORRECTIONS = {
    "语法中术": "语法综述", "语法宗述": "语法综述", "不极无动词": "不及物动词",
    "不极物动词": "不及物动词", "极无动词": "及物动词", "极物动词": "及物动词",
    "非卫语动词": "非谓语动词", "非位语动词": "非谓语动词", "十一动词": "实义动词",
    "十逆动词": "实义动词", "细动词": "系动词", "连细动词": "连系动词",
    "未语动词": "谓语动词", "卫语动词": "谓语动词", "位语动词": "谓语动词",
    "冰语补语": "宾语补语", "兵语补语": "宾语补语", "冰语": "宾语", "兵语": "宾语",
    "边语": "宾语", "过去识": "过去式", "现在识": "现在式", "巨型": "句型",
    "实体气": "时体气", "调语": "表语", "联词": "连词", "贯词": "冠词",
    "鲜酒": "新旧", "识物尺寸": "事物尺寸", "不定识": "不定式",
    "专语": "短语", "语法综书": "语法综述", "主语不语": "主语补语",
    "非位语": "非谓语", "非卫语": "非谓语", "修是词": "修饰词", "修是": "修饰",
    "b 动词": "be 动词", "b加过去分词": "be加过去分词", "b 加过去分词": "be 加过去分词",
    "所宾语补语": "所以是宾语补语", "所状语": "所以是状语",
    "位语动词": "谓语动词", "位移动词": "谓语动词", "微动词": "谓语动词",
    "未语动词": "谓语动词", "卫语动词": "谓语动词", "位语": "谓语",
    "未语": "谓语", "卫语": "谓语", "如语": "主语", "诸语": "主语",
    "竹语": "主语", "冰语": "宾语", "兵语": "宾语", "边语": "宾语",
    "主位一致": "主谓一致", "诸位一致": "主谓一致",
    "语法中术": "语法综述", "语法宗书": "语法综述", "语法数语": "语法术语",
    "巨型": "句型", "剧中": "句中", "撞语": "状语",
    "贯词": "冠词", "管词": "冠词", "管字": "冠词",
    "定管词": "定冠词", "零管词": "零冠词",
    "不定管词": "不定冠词", "特质": "特指", "范质": "泛指",
    "叙数词": "序数词", "许数词": "序数词", "蓄数词": "序数词",
    "技术词": "基数词", "拼携": "拼写",
    "复词": "副词", "联词": "连词", "从剧": "从句", "主剧": "主句",
    "名字性从句": "名词性从句", "副字性从句": "副词性从句",
    "探词": "叹词", "道装句": "倒装句", "盗装句": "倒装句",
    "道装具": "倒装句", "道装": "倒装", "盗装": "倒装",
    "陈数句": "陈述句", "移问句": "疑问句", "歧视句": "祈使句",
    "时台": "时态", "实体气": "时体气", "比较极": "比较级",
    "符合形容词": "复合形容词", "不可属名词": "不可数名词",
    "公明思义": "顾名思义", "乱输于心": "烂熟于心",
    "非谓与动词": "非谓语动词", "非语语动词": "非谓语动词",
    "非位于动词": "非谓语动词", "唯一的位于动词": "唯一的谓语动词",
    "一个位于动词": "一个谓语动词", "核心的位于动词": "核心的谓语动词",
    "位于动词和最接近": "谓语动词和最接近",
    "识态": "时态", "借词": "介词", "动词自足有": "动词词组有",
    "后家": "后加", "饿晚探戏": "扼腕叹息", "学费了吗": "学会了吗",
    "英语2": "英语兔", "英语图": "英语兔", "用语图": "英语兔", "英语座": "英语兔",
    "坐地也坐": "做题也做",
    "英语托": "英语兔", "词会": "词汇", "座题": "做题",
    "死计应备": "死记硬背", "绝窍": "诀窍", "词词": "实词",
    "注词": "助词", "派一声词": "派生词", "前坠": "前缀",
    "锦埃": "紧挨", "介子": "介词", "箱林": "相邻", "随道": "隧道",
    "passed表示经过": "past表示经过", "测重": "侧重", "堕者": "多者",
    "量量比较": "两两比较", "够成": "构成", "推倒": "推导",
    "隐身液": "引申义", "隐身意": "引申义", "脚进脑汁": "绞尽脑汁",
    "字面一字": "字面意思", "前至此": "前置词", "最大无缺": "最大误区",
    "使出找一一对应": "试图找一一对应", "四维方式": "思维方式",
    "有即可寻": "有迹可循", "变息一意相似": "辨析意义相似",
    "freeze of verbs": "phrasal verbs",
    "英语语法课 are arguably": "English prepositions are arguably",
    "勿拥坠述": "毋庸赘述", "意义头误水": "一头雾水", "公平上": "公屏上",
    "伪动词": "谓语动词", "supporting it close": "subordinate clause",
    "part of speech": "parts of speech", "数语": "术语", "语法宗术": "语法综述",
    "同谓语从句": "同位语从句", "同文与从句": "同位语从句",
    "同文与": "同位语", "同谓语": "同位语", "宾语不语": "宾语补语",
    "主语不语": "主语补语", "冰与不语": "宾语补语", "竹与不语": "主语补语",
    "冰与从句": "宾语从句", "竹与从句": "主语从句", "冰与": "宾语", "竹与": "主语",
    "联系动词": "连系动词", "系动词\nM": "系动词\nam", "必动词": "be动词",
    "形式主义": "形式主语", "滴滴确确": "的的确确", "逗好": "逗号",
    "修释": "修饰", "抽象的名字": "抽象的名词", "往事和英文": "往往和英文",
    "引扰在": "萦绕在", "从句类形": "从句类型", "无重基本动词": "五种基本动词",
    "原因壮与从句": "原因状语从句", "目的复杂从句": "目的状语从句",
    "结果复杂从句": "结果状语从句", "结果状于从句": "结果状语从句",
    "语势的区别": "语序的区别", "are since": "as、since",
    "复何剧": "复合句", "compound sense": "compound sentence",
    "复杂剧": "复杂句", "complex sense": "complex sentence",
    "复字重剧": "副词从句", "巨手": "句首", "情态著词": "情态动词",
    "糊结冰": "湖结冰", "糊面": "湖面", "无尽让我": "不禁让我",
    "借名字": "接名词", "借形容词": "接形容词", "冲剧": "从句",
    "吐我": "英语兔", "英语透": "英语兔",
}


def polish_terms(text: str) -> str:
    for wrong, correct in TERM_CORRECTIONS.items():
        text = text.replace(wrong, correct)
    return text


def mp4_duration_seconds(path: Path) -> int:
    """Read the MP4 mvhd atom without requiring ffprobe or another system tool."""
    with path.open("rb") as stream:
        while True:
            header = stream.read(8)
            if len(header) < 8:
                break
            size = int.from_bytes(header[:4], "big")
            atom_type = header[4:8]
            header_size = 8
            if size == 1:
                size = int.from_bytes(stream.read(8), "big")
                header_size = 16
            if size < header_size:
                break
            if atom_type == b"moov":
                data = stream.read(size - header_size)
                offset = 0
                while offset + 8 <= len(data):
                    child_size = int.from_bytes(data[offset:offset + 4], "big")
                    child_type = data[offset + 4:offset + 8]
                    if child_size < 8:
                        break
                    if child_type == b"mvhd":
                        payload = data[offset + 8:offset + child_size]
                        version = payload[0]
                        if version == 0:
                            timescale = int.from_bytes(payload[12:16], "big")
                            duration = int.from_bytes(payload[16:20], "big")
                        else:
                            timescale = int.from_bytes(payload[20:24], "big")
                            duration = int.from_bytes(payload[24:32], "big")
                        if timescale <= 0:
                            raise RuntimeError(f"MP4 timescale无效：{path.name}")
                        return round(duration / timescale)
                    offset += child_size
                break
            stream.seek(size - header_size, 1)
    raise RuntimeError(f"无法从MP4读取时长：{path.name}")


def section_for(order_no: int) -> tuple[str, int]:
    if order_no <= 2:
        return "先导篇", 1
    if order_no <= 10:
        return "动词篇", 2
    if order_no == 11:
        return "从句篇", 3
    if order_no <= 22:
        return "词类篇", 4
    return "句法篇", 5


def discover() -> list[tuple[int, str, Path]]:
    found: dict[int, tuple[str, Path]] = {}
    for path in SOURCE.glob("*.mp4"):
        match = re.search(r" - (\d+)\.(.+?)\(Av", path.name)
        if not match:
            continue
        order_no = int(match.group(1))
        found[order_no] = (match.group(2).strip(), path)
    if sorted(found) != list(range(1, 30)):
        raise RuntimeError(f"必须恰好找到连续的 P1-P29，实际为：{sorted(found)}")
    return [(n, *found[n]) for n in range(1, 30)]


def validate_metadata(videos: list[tuple[int, str, Path]]) -> None:
    if len(videos) != 29 or [item[0] for item in videos] != list(range(1, 30)):
        raise RuntimeError("课程必须恰好29集且P序连续")
    expected_sections = [2, 8, 1, 11, 7]
    actual_sections = [sum(section_for(n)[1] == section_no for n, _, _ in videos)
                       for section_no in range(1, 6)]
    if actual_sections != expected_sections:
        raise RuntimeError(f"篇章映射错误：{actual_sections}")
    if [n > 2 for n, _, _ in videos].count(False) != 2:
        raise RuntimeError("仅P1/P2可以是不需要测验的先导视频")


def copy_videos(videos: list[tuple[int, str, Path]]) -> None:
    VIDEO_DIR.mkdir(parents=True, exist_ok=True)
    for order_no, _, source in videos:
        target = VIDEO_DIR / f"en-grammar-{order_no:02d}.mp4"
        if not target.exists() or target.stat().st_size != source.stat().st_size:
            shutil.copy2(source, target)
        print(f"video {order_no:02d}: {target.name}")


def transcribe(videos: list[tuple[int, str, Path]], model_name: str,
               device: str, compute_type: str, cpu_threads: int) -> None:
    from faster_whisper import WhisperModel

    TRANSCRIPT_DIR.mkdir(parents=True, exist_ok=True)
    model = WhisperModel(model_name, device=device, compute_type=compute_type,
                         cpu_threads=cpu_threads)
    for order_no, title, source in videos:
        if order_no <= 2:
            continue
        target = TRANSCRIPT_DIR / f"en-grammar-{order_no:02d}.txt"
        if target.exists() and target.read_text(encoding="utf-8").strip():
            print(f"transcript {order_no:02d}: exists")
            continue
        segments, _ = model.transcribe(
            str(source), language="zh", beam_size=5, vad_filter=True,
            initial_prompt=(
                "英语语法课程。准确保留英文术语、英语例句、时态、标点和中文讲解，"
                "例如 verb, tense, clause, subject, predicate, infinitive。"
            ),
        )
        text = polish_terms("\n".join(
            segment.text.strip() for segment in segments if segment.text.strip()))
        if not text.strip():
            raise RuntimeError(f"P{order_no} 转写结果为空：{title}")
        target.write_text(text + "\n", encoding="utf-8")
        print(f"transcript {order_no:02d}: {len(text)} chars")


def sql_escape(value: str) -> str:
    return value.replace("\\", "\\\\").replace("'", "''").replace("\x00", "")


def write_sql(videos: list[tuple[int, str, Path]]) -> None:
    rows = []
    for order_no, title, source in videos:
        transcript_path = TRANSCRIPT_DIR / f"en-grammar-{order_no:02d}.txt"
        transcript = "" if order_no <= 2 else (
            transcript_path.read_text(encoding="utf-8").strip()
            if transcript_path.exists() else ""
        )
        transcript = polish_terms(transcript)
        if transcript and transcript_path.read_text(encoding="utf-8").strip() != transcript:
            transcript_path.write_text(transcript + "\n", encoding="utf-8")
        if order_no > 2 and not transcript:
            raise RuntimeError(f"P{order_no} 缺少完整文字稿，拒绝生成不可出题的种子数据")
        duration_sec = mp4_duration_seconds(source)
        if order_no > 2 and len(transcript) < duration_sec // 2:
            raise RuntimeError(
                f"P{order_no} 文字稿疑似截断：{len(transcript)}字 / {duration_sec}秒")
        section, section_no = section_for(order_no)
        rows.append(
            "(" + ", ".join([
                f"'en-grammar-{order_no:02d}'", f"'{sql_escape(title)}'",
                f"'{section}'", str(section_no), str(order_no),
                "0" if order_no <= 2 else "1",
                f"'/api/file/download/english_videos/en-grammar-{order_no:02d}.mp4'",
                f"'{sql_escape(transcript)}'", str(duration_sec), "1",
            ]) + ")"
        )
    if len(rows) != 29:
        raise RuntimeError("种子数据必须恰好为29条")
    sql = (
        "-- Generated by scripts/generate_english_videos.py; safe to run repeatedly.\n"
        "INSERT INTO english_videos\n"
        "(video_id,title,section,section_no,order_no,quiz_required,video_url,transcript,duration_sec,status) VALUES\n"
        + ",\n".join(rows)
        + "\nON DUPLICATE KEY UPDATE title=VALUES(title),section=VALUES(section),"
          "section_no=VALUES(section_no),order_no=VALUES(order_no),"
          "quiz_required=VALUES(quiz_required),video_url=VALUES(video_url),"
          "transcript=VALUES(transcript),duration_sec=VALUES(duration_sec),status=VALUES(status);\n"
    )
    SQL_PATH.parent.mkdir(parents=True, exist_ok=True)
    SQL_PATH.write_text(sql, encoding="utf-8")
    print(f"seed: {SQL_PATH}")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--copy-only", action="store_true")
    parser.add_argument("--transcribe", action="store_true")
    parser.add_argument("--model", default="large-v3")
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--compute-type", default="int8")
    parser.add_argument("--from-part", type=int, default=3)
    parser.add_argument("--to-part", type=int, default=29)
    parser.add_argument("--cpu-threads", type=int, default=4)
    parser.add_argument("--no-sql", action="store_true")
    args = parser.parse_args()
    videos = discover()
    validate_metadata(videos)
    copy_videos(videos)
    if args.copy_only:
        return
    if args.transcribe:
        selected = [item for item in videos
                    if args.from_part <= item[0] <= args.to_part]
        transcribe(selected, args.model, args.device, args.compute_type,
                   args.cpu_threads)
    if not args.no_sql:
        write_sql(videos)


if __name__ == "__main__":
    main()
