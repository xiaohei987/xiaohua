#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Parse 7B Chinese exam PDF - different structure from 7A.
"""

import json
import re
import os
import sys
import unicodedata
import pdfplumber
from dataclasses import dataclass, field
from typing import Optional


LOG_FILE = 'C:/Users/xiaohei/Desktop/xiaohua/scripts/output/parse_7b_log.txt'
os.makedirs(os.path.dirname(LOG_FILE), exist_ok=True)
log_fh = open(LOG_FILE, 'w', encoding='utf-8')

def log(msg):
    print(msg, file=log_fh)
    log_fh.flush()


def normalize_cjk(text: str) -> str:
    if not text:
        return text
    return unicodedata.normalize('NFKC', text)


@dataclass
class Question:
    question_id: str
    paper_id: str
    question_order: int
    question_type: int
    content: str
    options: Optional[list] = None
    correct_answer: str = ""
    explanation: str = ""
    score: int = 2
    page: int = 0
    has_image: int = 0
    image_urls: list = field(default_factory=list)


@dataclass
class Paper:
    paper_id: str
    title: str
    grade_id: str
    semester: str
    subject_id: str = "chinese"
    paper_type: int = 1
    source_pdf: str = ""
    description: str = ""
    total_questions: int = 0
    total_score: int = 0
    time_limit: int = 45
    difficulty: int = 2
    status: int = 1
    questions: list = field(default_factory=list)


def detect_question_type(text: str, options: list | None) -> int:
    if options and len(options) >= 2:
        return 1
    if '________' in text or '_____' in text or '______' in text:
        return 2
    return 3


def extract_options(text: str) -> tuple[str, list[str] | None]:
    lines = text.split('\n')
    option_lines = []
    content_lines = []
    in_options = False

    for line in lines:
        stripped = line.strip()
        if re.match(r'^[A-Da-d][\.．、\s]', stripped):
            in_options = True
            option_lines.append(stripped)
        elif in_options and not stripped:
            option_lines.append(stripped)
        elif in_options:
            in_options = False
            content_lines.append(line)
        else:
            content_lines.append(line)

    if len(option_lines) >= 2:
        options = []
        for opt_line in option_lines:
            m = re.match(r'^([A-Da-d])[\.．、\s]+(.+)', opt_line.strip())
            if m:
                options.append(m.group(2).strip())
        if len(options) >= 2:
            return '\n'.join(content_lines).strip(), options

    return text, None


def parse_7b_page(text: str, page_num: int) -> list[dict]:
    """Parse 7B page text into questions."""
    if not text:
        return []

    text = normalize_cjk(text)
    # Remove page number at end
    text = re.sub(r'\n\d+\s*$', '', text.strip())

    questions = []

    # 7B uses "题目X：" format or numbered questions
    # Try to find "题目X：" or "题⽬X：" patterns
    q_patterns = [
        r'(?:^|\n)\s*题[目目]\s*(\d+)\s*[：:]\s*',
        r'(?:^|\n)\s*(\d+)[\.．、]\s*',
    ]

    for pattern in q_patterns:
        q_starts = list(re.finditer(pattern, text))
        if q_starts:
            break

    if not q_starts:
        return questions

    for i, start_match in enumerate(q_starts):
        q_num = int(start_match.group(1))
        start_pos = start_match.start()

        if i + 1 < len(q_starts):
            end_pos = q_starts[i + 1].start()
        else:
            end_pos = len(text)

        block = text[start_pos:end_pos].strip()

        # Split by answer marker
        # 7B uses "答案：" or "答案：X 【解析】..."
        answer_match = re.search(r'(?:^|\n)\s*答案\s*[：:]\s*(.+?)(?=\n\s*(?:题[目目]|\d+[\.．、])|$)', block, re.DOTALL)

        if answer_match:
            answer_text = answer_match.group(1).strip()
            q_content = block[:answer_match.start()].strip()
            # Remove question number prefix
            q_content = re.sub(r'^题[目目]\s*\d+\s*[：:]\s*', '', q_content)
            q_content = re.sub(r'^\d+[\.．、]\s*', '', q_content)

            questions.append({
                'number': q_num,
                'content': q_content,
                'answer': answer_text,
                'page': page_num
            })

    return questions


def identify_7b_sections(all_pages: list[dict]) -> list[dict]:
    """Identify sections in 7B PDF using TOC-like patterns."""
    sections = []
    current_section = None

    for page_data in all_pages:
        text = page_data['text']
        page_num = page_data['page_num']

        if not text:
            continue

        text = normalize_cjk(text)
        lines = text.strip().split('\n')

        # Look for section headers in the first few lines
        for line in lines[:10]:
            stripped = line.strip()
            # Match patterns like "1 邓稼先", "2 说和做", etc.
            m = re.match(r'^(\d+)\s+(.+)$', stripped)
            if m:
                num = m.group(1)
                title = m.group(2).strip()
                if 1 <= int(num) <= 50 and len(title) >= 2:
                    if current_section:
                        current_section['end_page'] = page_num - 1
                        sections.append(current_section)
                    current_section = {
                        'start_page': page_num,
                        'lesson_num': num,
                        'lesson_title': title,
                        'pages': []
                    }
                    break

        if current_section:
            current_section['pages'].append(page_data)

    if current_section:
        current_section['end_page'] = all_pages[-1]['page_num']
        sections.append(current_section)

    return sections


def process_7b_pdf(pdf_path: str) -> list[Paper]:
    papers = []
    img_dir = 'C:/Users/xiaohei/Desktop/xiaohua/backend/src/main/resources/static/chinese_pages'

    with pdfplumber.open(pdf_path) as pdf:
        all_pages = []
        for i, page in enumerate(pdf.pages):
            text = page.extract_text() or ""
            text = normalize_cjk(text)
            all_pages.append({
                'page_num': i + 1,
                'text': text
            })

    sections = identify_7b_sections(all_pages)
    log(f"Found {len(sections)} sections in 7B")
    for s in sections:
        log(f"  {s['lesson_num']}. {s['lesson_title']} (p{s['start_page']}-p{s.get('end_page', '?')})")

    for idx, section in enumerate(sections):
        paper_id = f"exam-chinese-7b-s{idx+1:03d}"
        title = f"七年级语文下册·{section['lesson_num']} {section['lesson_title']}"

        paper = Paper(
            paper_id=paper_id,
            title=title,
            grade_id='7',
            semester='下册',
            source_pdf='七年级语文下册题目与答案.pdf',
            description=f"{section['lesson_num']} {section['lesson_title']}"
        )

        all_questions = []
        for page_data in section.get('pages', []):
            page_questions = parse_7b_page(page_data['text'], page_data['page_num'])
            all_questions.extend(page_questions)

        # Deduplicate
        seen = set()
        unique_questions = []
        for q in all_questions:
            key = q['content'][:80]
            if key not in seen and len(q['content']) > 5:
                seen.add(key)
                unique_questions.append(q)

        unique_questions.sort(key=lambda x: (x['page'], x['number']))
        for i, q in enumerate(unique_questions):
            q['number'] = i + 1

        for q in unique_questions:
            content, options = extract_options(q['content'])
            q_type = detect_question_type(content, options)

            has_image = 0
            image_urls = []
            img_prefix = f"7b-chinese_p{q['page']:03d}"
            if os.path.exists(img_dir):
                for img_file in os.listdir(img_dir):
                    if img_file.startswith(img_prefix):
                        has_image = 1
                        image_urls.append(f"http://localhost:8080/chinese_pages/{img_file}")

            question = Question(
                question_id=f"{paper.paper_id}-q{q['number']:03d}",
                paper_id=paper.paper_id,
                question_order=q['number'],
                question_type=q_type,
                content=content,
                options=options,
                correct_answer=q['answer'],
                explanation="",
                score=2 if q_type in [1, 2] else 3,
                page=q['page'],
                has_image=has_image,
                image_urls=image_urls
            )
            paper.questions.append(question)

        paper.total_questions = len(paper.questions)
        paper.total_score = sum(q.score for q in paper.questions)

        if paper.questions:
            papers.append(paper)

    return papers


def papers_to_json(papers: list[Paper]) -> dict:
    result = []
    for paper in papers:
        p = {
            'paper_id': paper.paper_id,
            'title': paper.title,
            'grade_id': paper.grade_id,
            'semester': paper.semester,
            'subject_id': paper.subject_id,
            'paper_type': paper.paper_type,
            'source_pdf': paper.source_pdf,
            'description': paper.description,
            'total_questions': paper.total_questions,
            'total_score': paper.total_score,
            'time_limit': paper.time_limit,
            'difficulty': paper.difficulty,
            'status': paper.status,
            'questions': []
        }
        for q in paper.questions:
            p['questions'].append({
                'question_id': q.question_id,
                'paper_id': q.paper_id,
                'question_order': q.question_order,
                'question_type': q.question_type,
                'content': q.content,
                'options': q.options,
                'correct_answer': q.correct_answer,
                'explanation': q.explanation,
                'score': q.score,
                'page': q.page,
                'has_image': q.has_image,
                'image_urls': q.image_urls
            })
        result.append(p)
    return {"papers": result}


def main():
    output_dir = 'C:/Users/xiaohei/Desktop/xiaohua/scripts/output'
    os.makedirs(output_dir, exist_ok=True)

    log("Processing 7B PDF...")
    pdf_7b = 'C:/Users/xiaohei/Desktop/xiaohua/试卷/语文/七年级下册/七年级语文下册题目与答案.pdf'
    papers_7b = process_7b_pdf(pdf_7b)

    with open(f'{output_dir}/chinese_7b.json', 'w', encoding='utf-8') as f:
        json.dump(papers_to_json(papers_7b), f, ensure_ascii=False, indent=2)

    total_q_7b = sum(len(p.questions) for p in papers_7b)
    log(f"\n7B: {len(papers_7b)} papers, {total_q_7b} questions")
    log("Done!")
    log_fh.close()


if __name__ == '__main__':
    main()
