#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Generate SQL from prepared JSON data (after categorization and conversion).
"""

import json
import os
import re


def escape_sql(value):
    """Escape a string for SQL insertion."""
    if value is None:
        return 'NULL'
    if isinstance(value, list):
        return escape_sql(json.dumps(value, ensure_ascii=False))
    text = str(value).replace('\\', '\\\\').replace("'", "''")
    return f"'{text}'"


def generate_sql(data_7a: dict, data_7b: dict, output_path: str):
    """Generate SQL file from parsed JSON data."""

    lines = []
    lines.append("-- ==========================================================")
    lines.append("-- 考试试炼 — 语文（七年级上册+下册）随机组卷题库")
    lines.append("-- Generated from PDF extraction -> prepare_exam_data.py")
    lines.append("-- ==========================================================")
    lines.append("")
    lines.append("USE xiaohua_class;")
    lines.append("")

    # Collect all paper IDs
    all_papers = data_7a.get('papers', []) + data_7b.get('papers', [])
    paper_ids = [p['paper_id'] for p in all_papers]

    # Delete existing data for these papers
    lines.append("-- 清空现有语文考试数据")
    for paper_id in paper_ids:
        lines.append(f"DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = '{paper_id}') x);")
        lines.append(f"DELETE FROM exam_user_results WHERE paper_id = '{paper_id}';")
        lines.append(f"DELETE FROM exam_questions WHERE paper_id = '{paper_id}';")
        lines.append(f"DELETE FROM exam_papers WHERE paper_id = '{paper_id}';")
    lines.append("")

    # Delete any other chinese papers (cleanup)
    lines.append("-- 清理其他旧语文数据")
    lines.append("DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id LIKE 'exam-chinese-%') x);")
    lines.append("DELETE FROM exam_user_results WHERE paper_id LIKE 'exam-chinese-%';")
    lines.append("DELETE FROM exam_questions WHERE paper_id LIKE 'exam-chinese-%';")
    lines.append("DELETE FROM exam_papers WHERE subject_id = 'chinese';")
    lines.append("")

    # Insert papers
    lines.append("-- 插入试卷数据")
    for paper in all_papers:
        total_questions = len(paper.get('questions', []))
        total_score = sum(q.get('score', 2) for q in paper.get('questions', []))

        sql = f"""INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)
VALUES (
  {escape_sql(paper['paper_id'])},
  {escape_sql(paper.get('subject_id', 'chinese'))},
  {escape_sql(paper['grade_id'])},
  {escape_sql(paper['semester'])},
  {paper.get('paper_type', 2)},
  {escape_sql(paper['title'])},
  {escape_sql(paper.get('source_pdf', ''))},
  {escape_sql(paper.get('description', ''))},
  {total_questions},
  {total_score},
  {paper.get('time_limit', 45)},
  {paper.get('difficulty', 2)},
  {paper.get('status', 1)}
);"""
        lines.append(sql)
        lines.append("")

    # Insert questions
    lines.append("-- 插入题目数据")
    for paper in all_papers:
        questions = paper.get('questions', [])
        if not questions:
            continue

        lines.append(f"-- Paper: {paper['title']} ({len(questions)} questions)")

        values_lines = []
        for q in questions:
            options = q.get('options')
            options_sql = escape_sql(options) if options else 'NULL'

            image_urls = q.get('image_urls', [])
            image_urls_sql = escape_sql(image_urls) if image_urls else 'NULL'

            category = q.get('category', 'jiyu')
            previous_line = q.get('previous_line')
            previous_line_sql = escape_sql(previous_line) if previous_line else 'NULL'

            val = f"({escape_sql(q['question_id'])}, {escape_sql(q['paper_id'])}, {q.get('question_type', 1)}, {q.get('question_order', 1)}, {escape_sql(q['content'])}, {options_sql}, {escape_sql(q.get('correct_answer', ''))}, {escape_sql(q.get('explanation', '') or '')}, {q.get('score', 2)}, {escape_sql(q.get('knowledge_point', ''))}, {q.get('has_image', 0)}, {image_urls_sql}, {escape_sql(q.get('parent_id')) if q.get('parent_id') else 'NULL'}, {escape_sql(category)}, {previous_line_sql})"
            values_lines.append(val)

        sql = "INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, knowledge_point, has_image, image_urls, parent_id, category, previous_line)\nVALUES\n" + ",\n".join(values_lines) + ";"
        lines.append(sql)
        lines.append("")

    # Write output
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines))

    print(f"SQL generated: {output_path}")
    print(f"Total papers: {len(all_papers)}")
    total_q = sum(len(p.get('questions', [])) for p in all_papers)
    print(f"Total questions: {total_q}")


def main():
    output_dir = 'C:/Users/xiaohei/Desktop/xiaohua/scripts/output'

    # Load prepared data (after categorization and conversion)
    with open(f'{output_dir}/chinese_7a_prepared.json', 'r', encoding='utf-8') as f:
        data_7a = json.load(f)

    with open(f'{output_dir}/chinese_7b_prepared.json', 'r', encoding='utf-8') as f:
        data_7b = json.load(f)

    output_path = 'C:/Users/xiaohei/Desktop/xiaohua/database/chinese_exam_full.sql'
    generate_sql(data_7a, data_7b, output_path)


if __name__ == '__main__':
    main()
