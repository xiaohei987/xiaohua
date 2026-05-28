#!/usr/bin/env python3
"""
PDF试卷导入工具

用法:
    python import_cli.py --subject math --grade 7 --semester 下册 \
        --pdf "/path/to/试卷.pdf" --type paper \
        --title "七年级数学期中试卷"

    python import_cli.py --batch-dir "/path/to/试卷目录" --output-dir ./output
"""

import argparse
import json
import os
import sys
import re
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

from pdf_parser import PdfQuestionExtractor, generate_sql


SUBJECT_MAP = {
    '语文': 'chinese',
    '数学': 'math',
    '历史': 'history',
    '地理': 'geography',
    '政治': 'politics',
    '生物': 'biology',
}


def generate_paper_id(subject: str, grade: int, semester: str, index: int) -> str:
    sem_code = 'a' if semester == '上册' else 'b'
    return f"exam-{subject}-{grade}{sem_code}-{index:03d}"


def is_question_bank(filename: str) -> bool:
    keywords = ['汇总', '汇编', '习题集', 'PPT题目答案汇总', '题目与答案']
    return any(kw in filename for kw in keywords)


def import_single_pdf(args):
    extractor = PdfQuestionExtractor(args.pdf, args.output_dir)

    paper_id = generate_paper_id(
        args.subject, args.grade, args.semester, args.index or 1
    )

    metadata = {
        'paper_id': paper_id,
        'subject_id': args.subject,
        'grade_id': str(args.grade),
        'semester': args.semester,
        'paper_type': 2 if args.type == 'question_bank' else 1,
        'title': args.title or Path(args.pdf).stem,
        'source_pdf': Path(args.pdf).name,
        'category': getattr(args, 'category', None),
    }

    try:
        questions, info = extractor.extract_all()
        images = extractor.extract_images(paper_id, args.output_dir)

        # 关联图片
        for q in questions:
            if q.has_image:
                # 简化：所有图片关联到所有带图题目
                q.image_refs = [f"/exam_images/{paper_id}/{img['filename']}" for img in images]

        print(f"提取完成:")
        print(f"  - 题目数: {len(questions)}")
        print(f"  - 图片数: {len(images)}")
        print(f"  - 页数: {info['total_pages']}")

        sql = generate_sql(metadata, questions, images)
        sql_path = Path(args.output_dir) / f"{paper_id}.sql"
        with open(sql_path, 'w', encoding='utf-8') as f:
            f.write(sql)
        print(f"  - SQL已保存: {sql_path}")

        json_path = Path(args.output_dir) / f"{paper_id}.json"
        with open(json_path, 'w', encoding='utf-8') as f:
            json.dump({
                'metadata': metadata,
                'questions': [q.to_dict() for q in questions],
                'images': images,
            }, f, ensure_ascii=False, indent=2)
        print(f"  - JSON已保存: {json_path}")

    finally:
        extractor.close()


def batch_import(args):
    base_dir = Path(args.batch_dir)

    for subject_dir in base_dir.iterdir():
        if not subject_dir.is_dir():
            continue

        subject_name = subject_dir.name
        subject_id = SUBJECT_MAP.get(subject_name, subject_name)

        for grade_dir in subject_dir.iterdir():
            if not grade_dir.is_dir():
                continue

            grade_match = re.search(r'(\d+)年级([上下])册', grade_dir.name)
            if not grade_match:
                continue

            grade = int(grade_match.group(1))
            semester = '上册' if grade_match.group(2) == '上' else '下册'

            pdf_files = list(grade_dir.glob('*.pdf'))
            for idx, pdf_file in enumerate(pdf_files, 1):
                print(f"\n处理: {pdf_file}")

                paper_type = 'question_bank' if is_question_bank(pdf_file.name) else 'paper'

                class Args:
                    pass
                a = Args()
                a.pdf = str(pdf_file)
                a.subject = subject_id
                a.grade = grade
                a.semester = semester
                a.type = paper_type
                a.title = pdf_file.stem
                a.index = idx
                a.output_dir = args.output_dir

                try:
                    import_single_pdf(a)
                except Exception as e:
                    print(f"  错误: {e}")


def main():
    parser = argparse.ArgumentParser(description='PDF试卷导入工具')
    parser.add_argument('--pdf', help='单个PDF文件路径')
    parser.add_argument('--batch-dir', help='批量导入目录')
    parser.add_argument('--subject', help='学科ID')
    parser.add_argument('--grade', type=int, help='年级')
    parser.add_argument('--semester', help='学期')
    parser.add_argument('--type', choices=['paper', 'question_bank'], default='paper')
    parser.add_argument('--title', help='试卷标题')
    parser.add_argument('--index', type=int, help='序号')
    parser.add_argument('--category', help='题目分类（如 math_rational, math_polynomial 等）')
    parser.add_argument('--output-dir', default='./import_output', help='输出目录')

    args = parser.parse_args()

    if args.batch_dir:
        batch_import(args)
    elif args.pdf:
        import_single_pdf(args)
    else:
        parser.print_help()


if __name__ == '__main__':
    main()
