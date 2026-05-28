#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
数学PDF题目全自动提取脚本

用法:
    python extract_math_pdf.py --semester 7b --pdf "../试卷/数学/七年级下册/数学七年级下册_习题集_含图_最终版.pdf"
    python extract_math_pdf.py --semester 7a --pdf "../试卷/数学/七年级上册/七年级上册数学PPT题目答案汇总_完整版.pdf" --chapter 几何图形初步
"""

import argparse
import json
import os
import re
from pathlib import Path
from typing import List, Dict, Optional, Tuple

import fitz
import pdfplumber
import pymysql

# ========== 配置 ==========
DB_HOST = "localhost"
DB_USER = "root"
DB_PASSWORD = "13117782796a-z"
DB_NAME = "xiaohua_class"
DB_CHARSET = "utf8mb4"

UPLOAD_DIR = Path(__file__).parent.parent / "uploads" / "math_figures"
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

CHAPTERS_7B = {
    "第七章": "相交线与平行线",
    "第八章": "实数",
    "第九章": "平面直角坐标系",
    "第十章": "二元一次方程组",
    "第十一章": "二元一次方程组与不等式组",
    "第十二章": "数据的收集、整理与描述",
}
CHAPTERS_7A = {
    "第一章": "有理数",
    "第二章": "整式的加减",
    "第三章": "一元一次方程",
    "第四章": "几何图形初步",
}

# 正则
RE_CHOICE_OPTS = re.compile(r'[A-D][\.．]')  # A. B. C. D.
RE_FILL = re.compile(r'_{2,}|□+|（[^）]{2,}）|\([^)]{2,}\)')  # 下划线、方框、有内容的括号
RE_CHOICE_END = re.compile(r'[（(]\s*[）)]\s*[\.．。]?\s*$')  # 以( ).结尾的是选择题
RE_FIGURE = re.compile(r'如图\s*\d*[，,\.\s]|图\s*\d+')
RE_ANSWER_START = re.compile(r'^解[：:]')
RE_NON_QUESTION = re.compile(r'^类型[一二三]|^阅读材料|^【|^前轮|^碳排放')
RE_EXPLANATION_ONLY = re.compile(r'^[（(]\d+[）)]\s*(理解|掌握|了解|知道|通常所说|一般地|归纳|总结)')  # 纯解释性文字

SKIP_SECTIONS = {"知识梳理", "课前自测"}
DESIRED_SECTIONS = {"针对训练", "基础巩固", "能力提升", "综合拓展", "拓展探究", "例题"}


def classify_type(text: str) -> int:
    text = text.strip()
    # 1. 有选项 或 以( ).结尾 → 选择题
    opts = RE_CHOICE_OPTS.findall(text)
    if len(opts) >= 2 or RE_CHOICE_END.search(text):
        return 1
    # 2. 有下划线/有内容的括号 → 填空题
    if RE_FILL.search(text):
        return 2
    # 3. 明确的计算/证明指令 → 计算题
    if re.search(r'^(计算|化简|求值|解方程|证明|求证)', text):
        return 5
    # 4. 综合题
    return 3


def has_figure(text: str) -> bool:
    return bool(RE_FIGURE.search(text))


def clean_text(text: str) -> str:
    lines = text.split('\n')
    cleaned = []
    for line in lines:
        line = line.strip()
        if not line:
            continue
        # 跳过纯页码
        if re.match(r'^\d+$', line) and len(line) <= 3:
            continue
        # 跳过尾部孤立答案（很短、无标点、非选项）
        if len(line) < 12 and not re.search(r'[?？\(\（\)）\.。!！]', line):
            if not re.match(r'^[A-D][\.．]', line):
                continue
        cleaned.append(line)
    return '\n'.join(cleaned)


def render_page(doc: fitz.Document, page_num: int, out_path: Path) -> bool:
    try:
        page = doc[page_num]
        pix = page.get_pixmap(matrix=fitz.Matrix(2, 2))
        pix.save(str(out_path))
        return True
    except Exception as e:
        print(f"  渲染页面 {page_num} 失败: {e}")
        return False


def get_db():
    return pymysql.connect(
        host=DB_HOST, user=DB_USER, password=DB_PASSWORD,
        database=DB_NAME, charset=DB_CHARSET,
        cursorclass=pymysql.cursors.DictCursor
    )


def gen_qid(paper_id: str, idx: int) -> str:
    return f"{paper_id}-q{idx:03d}"


class Extractor:
    def __init__(self, pdf_path: str, semester: str, grade: str = "7",
                 chapter_filter: Optional[str] = None,
                 answer_start_page: Optional[int] = None):
        self.pdf_path = pdf_path
        self.semester = semester
        self.grade = grade
        self.chapter_filter = chapter_filter
        self.answer_start_page = answer_start_page
        self.questions: List[Dict] = []
        self.rendered_pages: set = set()
        self.chapters = CHAPTERS_7B if semester == "7b" else CHAPTERS_7A

    def detect_chapter(self, text: str) -> Optional[str]:
        for prefix, name in self.chapters.items():
            if prefix in text:
                return name
        return None

    def detect_section(self, text: str) -> Optional[str]:
        for skip in SKIP_SECTIONS:
            if skip in text:
                return skip
        for sec in DESIRED_SECTIONS:
            if sec in text:
                return sec
        return None

    def extract(self):
        print(f"开始提取: {self.pdf_path}")
        with pdfplumber.open(self.pdf_path) as pdf, fitz.open(self.pdf_path) as doc:
            total = len(pdf.pages)
            start = 2
            end = self.answer_start_page or self._find_answer_start(pdf)
            print(f"总页数: {total}, 题目页: {start}-{end-1}")

            # 逐页扫描，记录每页的章节和小节
            page_meta = []  # [(page_num, text, chapter, section), ...]
            current_chapter = None
            current_section = None

            for i in range(start, end):
                text = pdf.pages[i].extract_text() or ""
                ch = self.detect_chapter(text)
                if ch:
                    current_chapter = ch
                    print(f"  章节: {ch} (页 {i})")
                sec = self.detect_section(text)
                if sec:
                    current_section = sec
                page_meta.append((i, text, current_chapter, current_section))

            # 逐页解析题目
            print("解析题目...")
            for page_num, text, chapter, section in page_meta:
                if section in SKIP_SECTIONS:
                    continue
                if not chapter:
                    chapter = "未知章节"
                if self.chapter_filter and self.chapter_filter not in chapter:
                    continue
                self._parse_page(page_num, text, chapter, section, doc)

        print(f"共提取 {len(self.questions)} 道有效题目")

    def _find_answer_start(self, pdf) -> int:
        for i in range(len(pdf.pages) - 1, -1, -1):
            text = pdf.pages[i].extract_text() or ""
            if "参考答案" in text or "第二部分" in text:
                return i
        return len(pdf.pages)

    def _parse_page(self, page_num: int, text: str, chapter: str, section: str, doc: fitz.Document):
        """从单页文本中解析题目"""
        if not text:
            return

        # 按 "题 N" 或 "N." 分割，保留题目编号
        pattern = re.compile(r'(?:^|\n)\s*(?:题\s*(\d+)|(\d+)\s*[\.．]\s*[^\d])')
        matches = list(pattern.finditer(text))

        if not matches:
            return

        for i, match in enumerate(matches):
            q_num = int(match.group(1) or match.group(2))
            start = match.end()
            end = matches[i + 1].start() if i + 1 < len(matches) else len(text)

            q_text = text[start:end].strip()
            if len(q_text) < 15:
                continue

            # 清理
            q_text = clean_text(q_text)
            if len(q_text) < 20:
                continue

            # 过滤非题目内容
            if RE_NON_QUESTION.search(q_text):
                continue
            # 纯解释性文字
            if RE_EXPLANATION_ONLY.search(q_text):
                continue
            # 以"解："开头的是答案/解析，不是题目
            if RE_ANSWER_START.search(q_text):
                continue
            # 纯说明文字（无问号、无括号、无下划线、无选项）
            has_qmark = bool(re.search(r'[?？]', q_text))
            has_paren = bool(re.search(r'[\(\)（）]', q_text))
            has_blank = bool(RE_FILL.search(q_text))
            has_opts = len(RE_CHOICE_OPTS.findall(q_text)) >= 2 or bool(RE_CHOICE_END.search(q_text))
            if not (has_qmark or has_paren or has_blank or has_opts):
                # 但保留有明确指令的长文本
                if not re.search(r'^(计算|化简|求值|证明|求证|解方程)', q_text):
                    continue

            # 分类
            q_type = classify_type(q_text)

            # 图片
            has_fig = has_figure(q_text)
            image_url = None
            if has_fig:
                image_url = self._ensure_image(doc, page_num)

            self.questions.append({
                "question_num": q_num,
                "content": q_text,
                "question_type": q_type,
                "chapter": chapter,
                "section": section,
                "page": page_num,
                "has_figure": has_fig,
                "image_url": image_url,
            })

    def _ensure_image(self, doc: fitz.Document, page_num: int) -> Optional[str]:
        if page_num in self.rendered_pages:
            for q in self.questions:
                if q.get("page") == page_num and q.get("image_url"):
                    return q["image_url"]
            return None

        filename = f"math_{self.semester}_p{page_num}.png"
        out_path = UPLOAD_DIR / filename
        if not out_path.exists():
            if not render_page(doc, page_num, out_path):
                return None
        self.rendered_pages.add(page_num)
        return f"/api/file/download/math_figures/{filename}"

    def to_exam_questions(self, paper_id: str) -> List[Dict]:
        result = []
        for idx, q in enumerate(self.questions, 1):
            options = None
            if q["question_type"] == 1:
                options = self._extract_options(q["content"])

            cat_map = {1: "math_choice", 2: "math_fill", 3: "math_answer", 5: "math_calc"}

            result.append({
                "question_id": gen_qid(paper_id, idx),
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

    def _extract_options(self, text: str) -> Optional[List[str]]:
        # 尝试匹配多行选项 A. xxx B. xxx ...
        # 也处理 A．xxx（中文句号）
        pattern = re.compile(r'([A-D])[\.．]\s*(.*?)(?=\s*[A-D][\.．]|\s*$)', re.DOTALL)
        matches = pattern.findall(text)
        if len(matches) >= 2:
            opts = []
            for letter, content in matches:
                content = content.strip().replace('\n', ' ')
                opts.append(f"{letter}. {content}")
            return opts
        return None


def insert_questions(questions: List[Dict]):
    if not questions:
        print("没有题目需要插入")
        return
    conn = get_db()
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
    parser = argparse.ArgumentParser(description="数学PDF题目提取")
    parser.add_argument("--pdf", required=True, help="PDF文件路径")
    parser.add_argument("--semester", required=True, choices=["7a", "7b"])
    parser.add_argument("--chapter", help="仅提取指定章节")
    parser.add_argument("--paper-id", help="自定义paper_id")
    parser.add_argument("--answer-page", type=int, help="参考答案起始页码")
    parser.add_argument("--dry-run", action="store_true", help="仅预览")
    args = parser.parse_args()

    paper_id = args.paper_id or f"pdf-math-{args.semester}-bank"

    ex = Extractor(
        pdf_path=args.pdf,
        semester=args.semester,
        chapter_filter=args.chapter,
        answer_start_page=args.answer_page
    )
    ex.extract()
    questions = ex.to_exam_questions(paper_id)

    print(f"\n提取统计: 总{len(questions)}题")
    type_names = {1: "选择题", 2: "填空题", 3: "简答题", 5: "计算题"}
    for t, name in type_names.items():
        cnt = len([q for q in questions if q["question_type"] == t])
        print(f"  {name}: {cnt}")
    print(f"  含图题: {len([q for q in questions if q['has_image']])}")

    # 章节分布
    from collections import Counter
    ch_counter = Counter(q["knowledge_point"] for q in questions)
    print("\n章节分布:")
    for ch, cnt in ch_counter.most_common():
        print(f"  {ch}: {cnt}")

    if not args.dry_run:
        print("\n写入数据库...")
        insert_questions(questions)
    else:
        # 保存预览到JSON
        preview_path = Path(__file__).parent / f"preview_{args.semester}.json"
        with open(preview_path, 'w', encoding='utf-8') as f:
            json.dump(questions[:20], f, ensure_ascii=False, indent=2)
        print(f"\n[预览模式] 前20题已保存到 {preview_path}")


if __name__ == "__main__":
    main()
