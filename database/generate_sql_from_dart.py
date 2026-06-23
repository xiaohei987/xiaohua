#!/usr/bin/env python3
"""从前端Dart数据文件生成SQL插入语句"""

import re
import json
import os

def extract_field(text, field_name):
    """从Dart对象文本中提取字段值（优先单引号，再尝试双引号）"""
    # 先匹配单引号：fieldName: 'value'
    pattern = rf"{field_name}:\s*'(.*?)'"
    match = re.search(pattern, text)
    if match:
        return match.group(1)
    # 再匹配双引号：fieldName: "value"
    pattern = rf'{field_name}:\s*"(.*?)"'
    match = re.search(pattern, text)
    if match:
        return match.group(1)
    return None

def extract_field_raw(text, field_name):
    """提取非字符串字段，如数字或枚举"""
    pattern = rf"{field_name}:\s*([^,\n\]]+)"
    match = re.search(pattern, text)
    if match:
        return match.group(1).strip()
    return None

def extract_list(text, field_name):
    """提取字符串列表，如 options: ['a', 'b', 'c']"""
    pattern = rf"{field_name}:\s*\[(.*?)\]"
    match = re.search(pattern, text, re.DOTALL)
    if not match:
        return None
    list_text = match.group(1)
    # 提取每个字符串元素
    items = re.findall(r"['\"](.*?)['\"]", list_text)
    return items

def parse_questions(text):
    """从lessons的questions数组中提取所有Question对象"""
    questions = []
    # 匹配 Question(...) 直到对应的闭合括号
    # 使用简单的计数方法
    pos = 0
    while True:
        start = text.find('Question(', pos)
        if start == -1:
            break
        start += len('Question(')
        depth = 1
        end = start
        while depth > 0 and end < len(text):
            if text[end] == '(':
                depth += 1
            elif text[end] == ')':
                depth -= 1
            end += 1
        qtext = text[start:end-1]
        pos = end

        q = {}
        q['id'] = extract_field(qtext, 'id')
        type_raw = extract_field_raw(qtext, 'type')
        # 映射QuestionType枚举到整数
        type_map = {
            'QuestionType.choice': 1,
            'QuestionType.fillBlank': 2,
            'QuestionType.shortAnswer': 3,
            'QuestionType.recitation': 4,
        }
        q['type'] = type_map.get(type_raw, 1)
        q['content'] = extract_field(qtext, 'content')
        q['options'] = extract_list(qtext, 'options')
        q['correct_answer'] = extract_field(qtext, 'correctAnswer')
        q['explanation'] = extract_field(qtext, 'explanation')
        q['hint'] = extract_field(qtext, 'hint')
        score_raw = extract_field_raw(qtext, 'score')
        q['score'] = int(score_raw) if score_raw and score_raw.isdigit() else 10
        q['previous_line'] = extract_field(qtext, 'previousLine')
        q['next_line'] = extract_field(qtext, 'nextLine')
        questions.append(q)
    return questions

def parse_lessons(text):
    """从unit的lessons数组中提取所有Lesson对象"""
    lessons = []
    pos = 0
    while True:
        start = text.find('Lesson(', pos)
        if start == -1:
            break
        start += len('Lesson(')
        # 需要找到Lesson的结束位置，但要跳过内部的Question(
        depth = 1
        end = start
        while depth > 0 and end < len(text):
            if text[end] == '(':
                depth += 1
            elif text[end] == ')':
                depth -= 1
            end += 1
        ltext = text[start:end-1]
        pos = end

        l = {}
        l['id'] = extract_field(ltext, 'id')
        l['title'] = extract_field(ltext, 'title')
        l['author'] = extract_field(ltext, 'author')
        type_raw = extract_field_raw(ltext, 'type')
        type_map = {
            'LessonType.modern': 1,
            'LessonType.classical': 2,
        }
        l['lesson_type'] = type_map.get(type_raw, 1)
        l['unit_id'] = extract_field(ltext, 'unitId')
        l['book_id'] = extract_field(ltext, 'bookId')
        l['description'] = extract_field(ltext, 'description')

        # 提取questions
        q_start = ltext.find('questions: [')
        if q_start != -1:
            q_text = ltext[q_start:]
            questions = parse_questions(q_text)
            for q in questions:
                q['lesson_id'] = l['id']
            l['questions'] = questions
        else:
            l['questions'] = []

        lessons.append(l)
    return lessons

def parse_units(text):
    """从textbook的units数组中提取所有Unit对象"""
    units = []
    pos = 0
    while True:
        start = text.find('Unit(', pos)
        if start == -1:
            break
        start += len('Unit(')
        depth = 1
        end = start
        while depth > 0 and end < len(text):
            if text[end] == '(':
                depth += 1
            elif text[end] == ')':
                depth -= 1
            end += 1
        utext = text[start:end-1]
        pos = end

        u = {}
        u['id'] = extract_field(utext, 'id')
        u['name'] = extract_field(utext, 'name')
        order_raw = extract_field_raw(utext, 'order')
        u['unit_order'] = int(order_raw) if order_raw and order_raw.isdigit() else 1

        # 提取lessons
        l_start = utext.find('lessons: [')
        if l_start != -1:
            l_text = utext[l_start:]
            u['lessons'] = parse_lessons(l_text)
        else:
            u['lessons'] = []

        units.append(u)
    return units

def parse_textbook(filepath, book_id):
    """解析单个Dart教科书文件"""
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    tb = {}
    tb['book_id'] = book_id
    tb['name'] = extract_field(content, 'name')
    tb['grade_id'] = extract_field(content, 'gradeId')
    tb['subject_id'] = extract_field(content, 'subjectId')
    tb['publisher'] = extract_field(content, 'publisher')
    tb['semester'] = extract_field(content, 'semester')

    # 提取units
    u_start = content.find('units: [')
    if u_start != -1:
        u_text = content[u_start:]
        tb['units'] = parse_units(u_text)
    else:
        tb['units'] = []

    return tb

def escape_sql(s):
    """转义SQL字符串"""
    if s is None:
        return 'NULL'
    s = s.replace("'", "''")
    s = s.replace("\\", "\\\\")
    return f"'{s}'"

def generate_sql(textbooks):
    lines = []
    lines.append("-- 学习闯关数据初始化脚本")
    lines.append("-- 生成时间: auto-generated from Dart files")
    lines.append("")
    lines.append("USE xiaohua_class;")
    lines.append("")
    lines.append("-- 清空旧数据")
    lines.append("DELETE FROM questions;")
    lines.append("DELETE FROM lessons;")
    lines.append("DELETE FROM units;")
    lines.append("DELETE FROM textbooks;")
    lines.append("")

    # Textbooks
    lines.append("-- 插入课本")
    lines.append("INSERT INTO textbooks (book_id, name, grade_id, subject_id, publisher, semester) VALUES")
    tb_values = []
    for tb in textbooks:
        tb_values.append(f"    ({escape_sql(tb['book_id'])}, {escape_sql(tb['name'])}, {escape_sql(tb['grade_id'])}, {escape_sql(tb['subject_id'])}, {escape_sql(tb['publisher'])}, {escape_sql(tb['semester'])})")
    lines.append(",\n".join(tb_values) + ";")
    lines.append("")

    # Units
    lines.append("-- 插入单元")
    lines.append("INSERT INTO units (unit_id, book_id, name, unit_order) VALUES")
    unit_values = []
    for tb in textbooks:
        for u in tb['units']:
            unit_values.append(f"    ({escape_sql(u['id'])}, {escape_sql(tb['book_id'])}, {escape_sql(u['name'])}, {u['unit_order']})")
    lines.append(",\n".join(unit_values) + ";")
    lines.append("")

    # Lessons
    lines.append("-- 插入课文")
    lines.append("INSERT INTO lessons (lesson_id, title, author, lesson_type, unit_id, book_id, description) VALUES")
    lesson_values = []
    for tb in textbooks:
        for u in tb['units']:
            for l in u['lessons']:
                lesson_values.append(f"    ({escape_sql(l['id'])}, {escape_sql(l['title'])}, {escape_sql(l['author'])}, {l['lesson_type']}, {escape_sql(l['unit_id'])}, {escape_sql(l['book_id'])}, {escape_sql(l['description'])})")
    lines.append(",\n".join(lesson_values) + ";")
    lines.append("")

    # Questions
    lines.append("-- 插入题目")
    lines.append("INSERT INTO questions (question_id, lesson_id, question_type, content, options, correct_answer, explanation, hint, score, previous_line, next_line) VALUES")
    q_values = []
    for tb in textbooks:
        for u in tb['units']:
            for l in u['lessons']:
                for q in l['questions']:
                    options = json.dumps(q['options'], ensure_ascii=False) if q['options'] else 'NULL'
                    if options != 'NULL':
                        options = escape_sql(options)
                    q_values.append(f"    ({escape_sql(q['id'])}, {escape_sql(q['lesson_id'])}, {q['type']}, {escape_sql(q['content'])}, {options}, {escape_sql(q['correct_answer'])}, {escape_sql(q['explanation'])}, {escape_sql(q['hint'])}, {q['score']}, {escape_sql(q['previous_line'])}, {escape_sql(q['next_line'])})")
    lines.append(",\n".join(q_values) + ";")
    lines.append("")

    return "\n".join(lines)

def main():
    base_dir = os.path.dirname(os.path.abspath(__file__))
    frontend_dir = os.path.join(base_dir, '..', 'frontend', 'lib', 'data', 'grade_7')

    tb7a = parse_textbook(os.path.join(frontend_dir, 'textbook_7a.dart'), '7a')
    tb7b = parse_textbook(os.path.join(frontend_dir, 'textbook_7b.dart'), '7b')

    print(f"Parsed textbook 7a: {len(tb7a['units'])} units")
    for u in tb7a['units']:
        print(f"  Unit {u['id']}: {len(u['lessons'])} lessons")
        for l in u['lessons']:
            print(f"    Lesson {l['id']}: {l['title']} - {len(l['questions'])} questions")

    print(f"Parsed textbook 7b: {len(tb7b['units'])} units")
    for u in tb7b['units']:
        print(f"  Unit {u['id']}: {len(u['lessons'])} lessons")
        for l in u['lessons']:
            print(f"    Lesson {l['id']}: {l['title']} - {len(l['questions'])} questions")

    sql = generate_sql([tb7a, tb7b])

    output_path = os.path.join(base_dir, 'data.sql')
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(sql)

    print(f"\nSQL generated successfully: {output_path}")

if __name__ == '__main__':
    main()
