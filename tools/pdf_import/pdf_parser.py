#!/usr/bin/env python3
"""PDF试卷文本提取器 - 基础版"""

import fitz  # pymupdf
import os
import re
import json
from pathlib import Path
from typing import List, Dict, Optional, Tuple
from dataclasses import dataclass, asdict


@dataclass
class ExtractedQuestion:
    question_order: int
    content: str
    options: Optional[List[str]]
    correct_answer: str
    explanation: Optional[str]
    question_type: int  # 1-选择 2-填空 3-简答 4-判断 5-计算
    score: int
    has_image: bool
    image_refs: List[str]

    def to_dict(self):
        return asdict(self)


class PdfQuestionExtractor:
    """PDF题目提取器 - 支持多种格式"""

    TYPE_PATTERNS = {
        'choice': r'[（(][ABCD][)）]',
        'true_false': r'[（(][√×对错][)）]',
        'fill_blank': r'[_]{2,}|（\s*）',
    }

    ANSWER_PATTERNS = [
        r'答案[：:]\s*([^\n]+)',
        r'【答案】\s*([^\n]+)',
        r'参考答案[：:]\s*([^\n]+)',
    ]

    def __init__(self, pdf_path: str, output_dir: str):
        self.pdf_path = pdf_path
        self.output_dir = Path(output_dir)
        self.output_dir.mkdir(parents=True, exist_ok=True)
        self.doc = fitz.open(pdf_path)
        self.images_extracted = []

    def extract_all(self) -> Tuple[List[ExtractedQuestion], Dict]:
        questions = []
        metadata = {
            'total_pages': len(self.doc),
            'pdf_name': Path(self.pdf_path).name,
        }

        full_text = ""
        for page_num in range(len(self.doc)):
            page = self.doc[page_num]
            full_text += page.get_text() + "\n"

        question_blocks = self._split_questions(full_text)

        for idx, block in enumerate(question_blocks, 1):
            q = self._parse_question_block(block, idx)
            if q:
                questions.append(q)

        metadata['question_count'] = len(questions)
        return questions, metadata

    def _split_questions(self, text: str) -> List[str]:
        pattern = r'(?:^|\n)\s*(?:\d+[\.．、]|[一二三四五六七八九十]+[\.．、])'
        parts = re.split(pattern, text)
        return [p.strip() for p in parts if p.strip()]

    def _parse_question_block(self, block: str, order: int) -> Optional[ExtractedQuestion]:
        q_type = self._detect_type(block)
        options = None
        if q_type == 1:
            options = self._extract_options(block)
        answer = self._extract_answer(block) or ""
        explanation = self._extract_explanation(block)
        content = self._clean_content(block)
        has_image = '[图]' in block or '【图】' in block

        return ExtractedQuestion(
            question_order=order,
            content=content,
            options=options,
            correct_answer=answer,
            explanation=explanation,
            question_type=q_type,
            score=1,
            has_image=has_image,
            image_refs=[]
        )

    def _detect_type(self, text: str) -> int:
        if re.search(self.TYPE_PATTERNS['true_false'], text):
            return 4
        if re.search(self.TYPE_PATTERNS['choice'], text):
            return 1
        if re.search(self.TYPE_PATTERNS['fill_blank'], text):
            return 2
        if any(kw in text for kw in ['计算', '解', '证明']):
            return 5
        return 3

    def _extract_options(self, text: str) -> Optional[List[str]]:
        options = []
        for letter in ['A', 'B', 'C', 'D']:
            pattern = rf'{letter}[\.．、]\s*([^\n]+)'
            match = re.search(pattern, text)
            if match:
                options.append(match.group(1).strip())
        return options if options else None

    def _extract_answer(self, text: str) -> Optional[str]:
        for pattern in self.ANSWER_PATTERNS:
            match = re.search(pattern, text)
            if match:
                return match.group(1).strip()
        return None

    def _extract_explanation(self, text: str) -> Optional[str]:
        patterns = [
            r'解析[：:]\s*([^\n]+(?:\n(?!\d+[\.．]|[一二三四五六七八九十]+[\.．])[^\n]+)*)',
            r'【解析】\s*([^\n]+(?:\n(?!\d+[\.．])[^\n]+)*)',
        ]
        for pattern in patterns:
            match = re.search(pattern, text)
            if match:
                return match.group(1).strip()
        return None

    def _clean_content(self, text: str) -> str:
        for pattern in self.ANSWER_PATTERNS:
            text = re.sub(pattern + r'(?:\n|$)', '', text)
        text = re.sub(r'解析[：:].*?(?=\n|$)', '', text, flags=re.DOTALL)
        text = re.sub(r'【解析】.*?(?=\n|$)', '', text, flags=re.DOTALL)
        text = re.sub(r'\n{3,}', '\n\n', text)
        return text.strip()

    def extract_images(self, paper_id: str, output_base: str) -> List[Dict]:
        image_dir = Path(output_base) / 'exam_images' / paper_id
        image_dir.mkdir(parents=True, exist_ok=True)

        images = []
        for page_num in range(len(self.doc)):
            page = self.doc[page_num]
            image_list = page.get_images(full=True)

            for img_index, img in enumerate(image_list):
                xref = img[0]
                try:
                    base_image = self.doc.extract_image(xref)
                    image_bytes = base_image["image"]
                    image_ext = base_image["ext"]

                    if len(image_bytes) < 1024:
                        continue

                    filename = f"{paper_id}_p{page_num+1}_img{img_index+1}.{image_ext}"
                    filepath = image_dir / filename

                    with open(filepath, "wb") as f:
                        f.write(image_bytes)

                    images.append({
                        'filename': filename,
                        'page': page_num + 1,
                        'size': len(image_bytes),
                        'path': str(filepath),
                    })
                except Exception as e:
                    print(f"  提取图片失败 (page {page_num}, img {img_index}): {e}")

        self.images_extracted = images
        return images

    def close(self):
        self.doc.close()


def generate_sql(metadata: dict, questions: list, images: list) -> str:
    lines = []
    category = metadata.get('category')
    category_sql = f"'{category}'" if category else 'NULL'

    lines.append(f"""INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, total_questions, total_score, status)
VALUES ('{metadata['paper_id']}', '{metadata['subject_id']}', '{metadata['grade_id']}', '{metadata['semester']}', {metadata['paper_type']}, '{metadata['title']}', '{metadata['source_pdf']}', {len(questions)}, {len(questions)}, 1)
ON DUPLICATE KEY UPDATE title = VALUES(title), total_questions = VALUES(total_questions);""")

    for q in questions:
        options_json = 'NULL' if q.options is None else f"'{json.dumps(q.options, ensure_ascii=False)}'"
        explanation = (q.explanation or '').replace("'", "''")
        content = q.content.replace("'", "''")
        answer = q.correct_answer.replace("'", "''")
        image_urls = 'NULL' if not q.image_refs else f"'{json.dumps(q.image_refs, ensure_ascii=False)}'"

        lines.append(f"""INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image, image_urls, category, is_classified)
VALUES ('{metadata['paper_id']}-q{q.question_order:02d}', '{metadata['paper_id']}', {q.question_type}, {q.question_order}, '{content}', {options_json}, '{answer}', '{explanation}', {q.score}, {1 if q.has_image else 0}, {image_urls}, {category_sql}, {1 if category else 0})
ON DUPLICATE KEY UPDATE content = VALUES(content), correct_answer = VALUES(correct_answer), category = VALUES(category);""")

    return '\n\n'.join(lines)
