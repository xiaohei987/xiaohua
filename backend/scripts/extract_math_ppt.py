#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
上册PPT格式数学题目提取（专用于PPT课件汇总PDF）

用法:
    python extract_math_ppt.py --pdf "../试卷/数学/七年级上册/七年级上册数学PPT题目答案汇总_完整版.pdf" --start-page 280 --end-page 385 --chapter "几何图形初步"
"""

import argparse
import json
import re
import unicodedata
from pathlib import Path
from typing import List, Dict, Optional

import fitz
import pdfplumber
import pymysql

DB_HOST = "localhost"
DB_USER = "root"
DB_PASSWORD = "13117782796a-z"
DB_NAME = "xiaohua_class"
DB_CHARSET = "utf8mb4"

UPLOAD_DIR = Path(__file__).parent.parent / "uploads" / "math_figures"
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

# 噪声模式
NOISE_PATTERNS = [
    re.compile(r'^第\s*\d+\s*页$'),
    re.compile(r'^第[一二三四五六七八九十]+课时$'),
    re.compile(r'^(基础巩固|能力提升|综合拓展|针对训练|知识梳理|课前自测|素养达标|导练|导学|导析|温故|巩固训练)$'),
    re.compile(r'^(思路点拨|方法指导|答案|解|证明|目标素养|导航|新知预习|重点直击|归纳总结)[：:]'),
    re.compile(r'^(解|证明)[：:]'),
    re.compile(r'^\d+\s*\.$'),  # 纯数字加.
    re.compile(r'^\d+\s*[\.．]\s*\d+\s*课时'),  # 6.1.1 (2课时)
    re.compile(r'^\d+\s*[\.．]\s*\d+\s*[\.．]\s*'),  # 6.1.1
    re.compile(r'^(知识点|方法指导|判定|定义|性质|概念|规律|结论)[：:]'),
    re.compile(r'^(建议完成时间|满分|附加题|选择题|填空题|解答题)[：:]'),
    re.compile(r'^（建议完成时间.*分钟.*分）$'),
]

RE_FILL = re.compile(r'_{2,}|□+|（[^）]{2,}）|\([^)]{2,}\)')
RE_OPTS = re.compile(r'[A-D][\.．]')
RE_CHOICE_END = re.compile(r'[（(]\s*[）)]\s*[\.．。]?\s*$')  # 以( ).结尾的是选择题
RE_FIGURE = re.compile(r'如图\s*\d*|图\s*\d+')
RE_ANSWER_LINE = re.compile(r'^[①②③④⑤⑥⑦⑧⑨⑩]+|^[\d,\s]+$|^答案[：:]\s*[A-D]$')  # 答案行


def normalize_text(text: str) -> str:
    """Unicode NFKC 规范化，将兼容字符转为标准汉字"""
    return unicodedata.normalize('NFKC', text)


def clean_lines(lines: List[str]) -> List[str]:
    """清理行中的噪声"""
    result = []
    for line in lines:
        line = line.strip()
        if not line or len(line) < 2:
            continue
        norm_line = normalize_text(line)
        # 遇到方法指导/思路点拨/答案/归纳总结 等行时截断（删除该行及之后所有内容）
        # 注意：这些词后面可能是冒号、空格或直接跟内容
        if re.search(r'^(方法指导|思路点拨|答案|归纳总结|知识点[一二三四五]|新知预习|重点直击|温故知新)[：:;；\s]', norm_line):
            break
        # 严格匹配：整行就是这些词（无后续内容）
        if re.match(r'^(方法指导|思路点拨|答案|归纳总结|新知预习|重点直击|温故知新)$', norm_line):
            break
        # 跳过噪声行
        is_noise = False
        for pat in NOISE_PATTERNS:
            if pat.search(norm_line):
                is_noise = True
                break
        if is_noise:
            continue
        # 跳过单行答案字母
        if re.match(r'^[A-D]$', norm_line):
            continue
        # 跳过长串无意义的数字组合（如①③⑤⑥）
        if re.match(r'^[①②③④⑤⑥⑦⑧⑨⑩\d\s,]+$', norm_line) and len(norm_line) < 20:
            continue
        result.append(line)
    return result


def is_title_slide(lines: List[str]) -> bool:
    """判断是否为标题幻灯片"""
    text = normalize_text('\n'.join(lines))
    # 标题幻灯片特征：包含章节标题，且没有具体问题
    if re.search(r'^\d+\s*[\.．]\s*\d+\s*[\.．]', text):
        # 包含类似 "6.1 几何图形" 的标题
        has_question = bool(re.search(r'[?？_＿（(]\s*[)）]|如图', text))
        if not has_question and len(text) < 100:
            return True
    if '课时' in text and len(text) < 80:
        return True
    # 导航/目录页（无条件过滤）
    if '目标素养' in text or '新知预习' in text or '归纳总结' in text:
        return True
    # 纯方法指导页（没有问号、没有下划线、没有选项）
    if '方法指导' in text and not re.search(r'[?？]', text):
        return True
    if '思路点拨' in text and not re.search(r'[?？]', text):
        return True
    # 纯知识点梳理页（如 "1.我们把从实物中...是______图形" 后面紧跟答案）
    if re.search(r'^(目标素养|新知预习|重点直击|归纳总结)', text):
        return True
    return False


def classify_type(text: str) -> int:
    text = text.strip()
    # 1. 有选项 或 以( ).结尾 → 选择题
    opts = RE_OPTS.findall(text)
    if len(opts) >= 2 or RE_CHOICE_END.search(text):
        return 1
    if RE_FILL.search(text):
        return 2
    if re.search(r'^(计算|化简|求值|证明|求证|解方程)', text):
        return 5
    return 3


def has_figure(text: str) -> bool:
    return bool(RE_FIGURE.search(text))


def render_page(doc: fitz.Document, page_num: int) -> Optional[str]:
    filename = f"math_7a_p{page_num}.png"
    out_path = UPLOAD_DIR / filename
    if not out_path.exists():
        try:
            page = doc[page_num]
            pix = page.get_pixmap(matrix=fitz.Matrix(2, 2))
            pix.save(str(out_path))
        except Exception as e:
            print(f"  渲染失败 p{page_num}: {e}")
            return None
    return f"/api/file/download/math_figures/{filename}"


def split_questions(lines: List[str]) -> List[List[str]]:
    """按题目编号（如 1. 2. 3.）把行列表分割成多组"""
    # 匹配题目开头：数字+点/顿号，后面紧跟非数字内容
    q_start_pat = re.compile(r'^\d+\s*[\.．、]\s*[^\d]')

    groups = []
    current = []
    for line in lines:
        if q_start_pat.match(line):
            if current:
                groups.append(current)
            current = [line]
        else:
            current.append(line)
    if current:
        groups.append(current)
    return groups


def extract_ppt_questions(pdf_path: str, start_page: int, end_page: int, chapter: str) -> List[Dict]:
    questions = []
    rendered_pages = set()

    with pdfplumber.open(pdf_path) as pdf, fitz.open(pdf_path) as doc:
        for i in range(start_page, end_page + 1):
            text = pdf.pages[i].extract_text() or ""
            lines = text.split('\n')
            lines = clean_lines(lines)

            if not lines:
                continue
            if is_title_slide(lines):
                continue

            # 按题目编号分割页面内的多道小题
            q_groups = split_questions(lines)
            if not q_groups:
                continue

            # 判断整页是否需要截图（多小题共用同一页图片）
            page_has_fig = any(bool(RE_FIGURE.search(l)) for l in lines)
            page_image_url = None
            if page_has_fig:
                page_image_url = render_page(doc, i)
                if page_image_url:
                    rendered_pages.add(i)

            for q_lines in q_groups:
                q_text = '\n'.join(q_lines)
                if len(q_text) < 20:
                    continue

                # 质量过滤：跳过垃圾内容
                chinese_chars = len(re.findall(r'[一-鿿]', q_text))
                if chinese_chars < 5 and len(q_text) < 60:
                    continue

                has_qmark = bool(re.search(r'[?？]', q_text))
                has_paren = bool(re.search(r'[\(\)（）]', q_text))
                has_blank = bool(RE_FILL.search(q_text))
                has_opts = len(RE_OPTS.findall(q_text)) >= 2
                has_fig = bool(RE_FIGURE.search(q_text))
                has_directive = bool(re.search(r'^(计算|化简|求值|证明|求证|解方程)', q_text))

                # 真正的题目必须有问号、下划线、选项、图形标记或计算指令
                # 但如果只是纯知识点（没有问号、没有指令），需要更严格的过滤
                if not (has_qmark or has_blank or has_opts or has_fig or has_directive):
                    # 没有上述特征时，只有足够长且有括号的才保留（可能是含答案的填空题）
                    if not (has_paren and len(q_text) >= 50):
                        continue

                # 额外过滤：如果内容大部分是噪声模式，跳过
                noise_lines = sum(1 for line in q_lines if any(p.search(normalize_text(line)) for p in NOISE_PATTERNS))
                if noise_lines > len(q_lines) // 2:
                    continue

                q_type = classify_type(q_text)

                # 如果小题自身不含图标记但整页有图，也视为含图（共用页面截图）
                image_url = page_image_url if (page_image_url and (has_fig or q_type == 1)) else None

                questions.append({
                    "content": q_text,
                    "question_type": q_type,
                    "chapter": chapter,
                    "page": i,
                    "has_figure": has_fig or image_url is not None,
                    "image_url": image_url,
                })

    return questions


def to_exam_questions(questions: List[Dict], paper_id: str) -> List[Dict]:
    result = []
    cat_map = {1: "math_choice", 2: "math_fill", 3: "math_answer", 5: "math_calc"}
    for idx, q in enumerate(questions, 1):
        options = None
        if q["question_type"] == 1:
            options = extract_options(q["content"])

        result.append({
            "question_id": f"{paper_id}-q{idx:03d}",
            "paper_id": paper_id,
            "question_type": q["question_type"],
            "question_order": idx,
            "content": q["content"],
            "options": json.dumps(options, ensure_ascii=False) if options else None,
            "correct_answer": "",
            "explanation": "",
            "score": 1,
            "knowledge_point": q["chapter"],
            "has_image": 1 if q["has_figure"] else 0,
            "image_urls": json.dumps([q["image_url"]], ensure_ascii=False) if q["image_url"] else None,
            "parent_id": None,
            "category": cat_map.get(q["question_type"], "math_choice"),
            "previous_line": None,
            "figure": None,
            "is_classified": 1,
        })
    return result


def extract_options(text: str) -> Optional[List[str]]:
    # 截断选项后的噪声（页码、章节标题等）
    # 使用 Unicode-aware 模式匹配变体字符
    truncation_patterns = [
        r'第\s*\d+\s*[⻚页]',  # 匹配 "第 X 页"（含变体字符 ⻚）
        r'知识点[一二三四五六七八九十]',
        r'方法指导',
        r'思路点拨',
        r'答案',
        r'归纳总结',
        r'素养达标',
        r'基础巩固',
        r'能力提升',
        r'综合拓展',
    ]
    for pat in truncation_patterns:
        match = re.search(pat, text)
        if match:
            text = text[:match.start()]
            break
    # 额外清理：移除末尾的 "第 X 页" 等噪声（变体字符版）
    text = re.sub(r'\s*第\s*\d+\s*[⻚页]\s*$', '', text)
    text = re.sub(r'\s*第[一二三四五六七八九十]+课时\s*$', '', text)

    pattern = re.compile(r'([A-D])[\.．]\s*(.*?)(?=\s*[A-D][\.．]|\s*$)', re.DOTALL)
    matches = pattern.findall(text)
    if len(matches) >= 2:
        opts = []
        for letter, content in matches:
            content = content.strip().replace('\n', ' ')
            if not content or content in ['', ' ']:
                content = "[图片选项]"
            opts.append(f"{letter}. {content}")
        return opts
    return None


def insert_questions(questions: List[Dict]):
    if not questions:
        print("没有题目需要插入")
        return
    conn = pymysql.connect(
        host=DB_HOST, user=DB_USER, password=DB_PASSWORD,
        database=DB_NAME, charset=DB_CHARSET,
        cursorclass=pymysql.cursors.DictCursor
    )
    try:
        with conn.cursor() as cur:
            paper_id = questions[0]["paper_id"]
            cur.execute("DELETE FROM exam_questions WHERE paper_id = %s", (paper_id,))
            print(f"已删除旧数据: {cur.rowcount} 条")

            sql = """
                INSERT INTO exam_questions
                (question_id, paper_id, question_type, question_order, content,
                 options, correct_answer, explanation, score, knowledge_point,
                 has_image, image_urls, parent_id, category, previous_line, figure, is_classified)
                VALUES
                (%(question_id)s, %(paper_id)s, %(question_type)s, %(question_order)s, %(content)s,
                 %(options)s, %(correct_answer)s, %(explanation)s, %(score)s, %(knowledge_point)s,
                 %(has_image)s, %(image_urls)s, %(parent_id)s, %(category)s, %(previous_line)s, %(figure)s, %(is_classified)s)
            """
            cur.executemany(sql, questions)
            conn.commit()
            print(f"成功插入 {cur.rowcount} 道题目")
    except Exception as e:
        conn.rollback()
        print(f"插入失败: {e}")
        raise
    finally:
        conn.close()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--pdf", required=True)
    parser.add_argument("--start-page", type=int, required=True)
    parser.add_argument("--end-page", type=int, required=True)
    parser.add_argument("--chapter", default="几何图形初步")
    parser.add_argument("--paper-id", default="pdf-math-7a-geometry-bank")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    questions = extract_ppt_questions(args.pdf, args.start_page, args.end_page, args.chapter)
    eqs = to_exam_questions(questions, args.paper_id)

    print(f"提取统计: 总{len(eqs)}题")
    type_names = {1: "选择题", 2: "填空题", 3: "简答题", 5: "计算题"}
    for t, name in type_names.items():
        cnt = len([q for q in eqs if q["question_type"] == t])
        print(f"  {name}: {cnt}")
    print(f"  含图题: {len([q for q in eqs if q['has_image']])}")

    # 保存预览
    preview_path = Path(__file__).parent / f"preview_7a_geo.json"
    with open(preview_path, 'w', encoding='utf-8') as f:
        json.dump(eqs[:20], f, ensure_ascii=False, indent=2)
    print(f"预览已保存到 {preview_path}")

    if not args.dry_run:
        print("写入数据库...")
        insert_questions(eqs)
    else:
        print("[预览模式]")


if __name__ == "__main__":
    main()
