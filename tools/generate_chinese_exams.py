# -*- coding: utf-8 -*-
"""
Generate Chinese exam papers for 考试试炼 module.
Extracts questions from textbook_7a.dart and textbook_7b.dart,
groups them into exam papers, and generates SQL.
"""
import re
import json
import os
import random

# =========================================================
# STEP 1: Extract questions from Dart files
# =========================================================

def read_file(path):
    with open(path, 'r', encoding='utf-8') as f:
        return f.read()

def extract_7a_questions():
    """Extract all questions from textbook_7a.dart organized by unit."""
    content = read_file('C:/Users/xiaohei/Desktop/xiaohua/frontend/lib/data/grade_7/textbook_7a.dart')
    return _parse_textbook(content, '7a')

def extract_7b_questions():
    """Extract all questions from textbook_7b.dart organized by unit."""
    content = read_file('C:/Users/xiaohei/Desktop/xiaohua/frontend/lib/data/grade_7/textbook_7b.dart')
    return _parse_textbook(content, '7b')

def _parse_textbook(content, book_id):
    """Parse a textbook dart file to extract units, lessons, and questions."""
    # Extract unit blocks
    unit_pattern = re.compile(
        r'Unit\(\s*id:\s*\'([^\']+)\'(.*?)\)\s*\)',
        re.DOTALL
    )
    
    lesson_pattern = re.compile(
        r'Lesson\(\s*id:\s*\'([^\']+)\'(.*?)\)\)',
        re.DOTALL
    )
    
    question_pattern = re.compile(
        r'const Question\(\s*'
        r'id:\s*\'([^\']+)\'.*?'
        r'type:\s*QuestionType\.(\w+).*?'
        r'content:\s*\'((?:[^\'\\]|\\.)*+)\'.*?'
        r'(?:options:\s*\[(.*?)\])?.*?'
        r'correctAnswer:\s*\'((?:[^\'\\]|\\.)*+)\'',
        re.DOTALL
    )
    
    # Find all units
    units = []
    unit_starts = [m.start() for m in re.finditer(r'// =+ \w+单元', content)]
    unit_headers = re.findall(r'// =+ (.*?)\n', content)
    
    # Extract unit IDs and names
    unit_id_names = re.findall(
        r'Unit\(\s*id:\s*\'([^\']+)\',\s*\n\s*name:\s*\'([^\']+)\'',
        content
    )
    
    result = []
    for uid, uname in unit_id_names:
        result.append({
            'unit_id': uid,
            'unit_name': uname,
            'lessons': []
        })
    
    # Find all lessons with their questions
    # Extract complete lesson blocks
    raw_lessons = re.findall(
        r'Lesson\(\s*id:\s*\'([^\']+)\'.*?questions:\s*\[(.*?)\]\)\)\)\s*[,\)]',
        content,
        re.DOTALL
    )
    
    for lesson_id, questions_text in raw_lessons:
        # Extract lesson metadata
        title_m = re.search(r"title:\s*'([^']*)'", questions_text[:500])
        author_m = re.search(r"author:\s*'([^']*)'", questions_text[:500])
        desc_m = re.search(r"description:\s*'([^']*)'", questions_text[:500])
        
        title = title_m.group(1) if title_m else ''
        author = author_m.group(1) if author_m else ''
        description = desc_m.group(1) if desc_m else ''
        
        # Parse questions
        questions = _parse_questions(questions_text, book_id)
        
        result.append({
            'lesson_id': lesson_id,
            'title': title,
            'author': author,
            'description': description,
            'questions': questions
        })
    
    return result

def _parse_questions(text, book_id):
    """Parse Question objects from text block."""
    questions = []
    
    # Find each Question
    q_blocks = re.finditer(
        r'const Question\(([^)]*?)\)\s*[,;]',
        text,
        re.DOTALL
    )
    
    for m in q_blocks:
        block = m.group(1)
        
        qid = _extract_field(block, 'id')
        qtype = _extract_field(block, 'type')
        content = _extract_field(block, 'content')
        correct = _extract_field(block, 'correctAnswer')
        explanation = _extract_field(block, 'explanation')
        hint = _extract_field(block, 'hint')
        previous = _extract_field(block, 'previousLine')
        next_line = _extract_field(block, 'nextLine')
        
        # Extract options
        options = None
        opts_m = re.search(r'options:\s*\[(.*?)\]', block, re.DOTALL)
        if opts_m:
            raw_opts = opts_m.group(1)
            opts = re.findall(r"'((?:[^'\\]|\\.)*)'", raw_opts)
            if opts:
                options = opts
        
        # Map Dart QuestionType to exam question type
        type_map = {
            'choice': 1,
            'fillBlank': 2,
            'shortAnswer': 3,
            'trueFalse': 4,
            'calculation': 5,
            'material': 6,
            'recitation': 3,  # map to shortAnswer
        }
        
        q_type = type_map.get(qtype, 1)
        
        if qid and content and correct:
            questions.append({
                'question_id': qid,
                'type': q_type,
                'content': content,
                'options': options,
                'correct_answer': correct,
                'explanation': explanation,
                'score': 2 if q_type == 1 else 3,
            })
    
    return questions

def _extract_field(block, field_name):
    """Extract a field value from a Dart const constructor block."""
    # Try with ' around string
    m = re.search(
        r'' + field_name + r':\s*\'((?:[^\'\\]|\\.)*)\'',
        block
    )
    if m:
        return m.group(1).replace("\\'", "'").replace('\\n', '\n')
    
    # Try without quotes (for enum values)
    m = re.search(
        r'' + field_name + r':\s*([a-zA-Z.]+)',
        block
    )
    if m:
        return m.group(1)
    
    return None

# =========================================================
# STEP 2: Design exam papers
# =========================================================

def get_7a_paper_design():
    """Design 7A exam papers - 8 papers total."""
    return [
        {
            'paper_id': 'exam-chinese-7a-001',
            'title': '七年级语文上册第一单元测试卷',
            'description': '第一单元：四季美景 - 包含《春》《济南的冬天》《雨的四季》《古代诗歌四首》',
            'unit_ids': ['u1'],
            'difficulty': 2,
            'time_limit': 45,
        },
        {
            'paper_id': 'exam-chinese-7a-002',
            'title': '七年级语文上册第二单元测试卷',
            'description': '第二单元：至爱亲情 - 包含《秋天的怀念》《散步》《散文诗二首》《世说新语二则》',
            'unit_ids': ['u2'],
            'difficulty': 2,
            'time_limit': 45,
        },
        {
            'paper_id': 'exam-chinese-7a-003',
            'title': '七年级语文上册第三单元测试卷',
            'description': '第三单元：学习生活 - 包含《从百草园到三味书屋》《往事依依》《再塑生命的人》《论语十二章》',
            'unit_ids': ['u3'],
            'difficulty': 2,
            'time_limit': 45,
        },
        {
            'paper_id': 'exam-chinese-7a-004',
            'title': '七年级语文上册期中测试卷',
            'description': '期中测试 - 覆盖第一至三单元',
            'unit_ids': ['u1', 'u2', 'u3'],
            'difficulty': 2,
            'time_limit': 60,
        },
        {
            'paper_id': 'exam-chinese-7a-005',
            'title': '七年级语文上册第四单元测试卷',
            'description': '第四单元：人生之舟 - 包含《纪念白求恩》《回忆我的母亲》《梅岭三章》《诫子书》',
            'unit_ids': ['u4'],
            'difficulty': 2,
            'time_limit': 45,
        },
        {
            'paper_id': 'exam-chinese-7a-006',
            'title': '七年级语文上册第五单元测试卷',
            'description': '第五单元：人与动物 - 包含《猫》《我的白鸽》《大雁归来》《狼》',
            'unit_ids': ['u5'],
            'difficulty': 2,
            'time_limit': 45,
        },
        {
            'paper_id': 'exam-chinese-7a-007',
            'title': '七年级语文上册第六单元测试卷',
            'description': '第六单元：想象之翼 - 包含《小圣施威降大圣》《皇帝的新装》《女娲造人》《寓言四则》',
            'unit_ids': ['u6'],
            'difficulty': 2,
            'time_limit': 45,
        },
        {
            'paper_id': 'exam-chinese-7a-008',
            'title': '七年级语文上册期末测试卷',
            'description': '期末测试 - 覆盖全部六个单元',
            'unit_ids': ['u1', 'u2', 'u3', 'u4', 'u5', 'u6'],
            'difficulty': 3,
            'time_limit': 90,
        },
    ]

def get_7b_paper_design():
    """Design 7B exam papers - 8 papers total."""
    return [
        {
            'paper_id': 'exam-chinese-7b-001',
            'title': '七年级语文下册第一单元测试卷',
            'description': '第一单元：杰出人物 - 包含《邓稼先》《说和做》《回忆鲁迅先生》《孙权劝学》',
            'unit_ids': ['u1'],
            'difficulty': 2,
            'time_limit': 45,
        },
        {
            'paper_id': 'exam-chinese-7b-002',
            'title': '七年级语文下册第二单元测试卷',
            'description': '第二单元：家国情怀 - 包含《黄河颂》《最后一课》《土地的誓言》《木兰诗》',
            'unit_ids': ['u2'],
            'difficulty': 2,
            'time_limit': 45,
        },
        {
            'paper_id': 'exam-chinese-7b-003',
            'title': '七年级语文下册第三单元测试卷',
            'description': '第三单元：凡人小事 - 包含《阿长与山海经》《老王》《台阶》《卖油翁》',
            'unit_ids': ['u3'],
            'difficulty': 2,
            'time_limit': 45,
        },
        {
            'paper_id': 'exam-chinese-7b-004',
            'title': '七年级语文下册期中测试卷',
            'description': '期中测试 - 覆盖第一至三单元',
            'unit_ids': ['u1', 'u2', 'u3'],
            'difficulty': 2,
            'time_limit': 60,
        },
        {
            'paper_id': 'exam-chinese-7b-005',
            'title': '七年级语文下册第四单元测试卷',
            'description': '第四单元：中华美德 - 包含《叶圣陶先生二三事》《驿路梨花》《最苦与最乐》《陋室铭》《爱莲说》',
            'unit_ids': ['u4'],
            'difficulty': 2,
            'time_limit': 45,
        },
        {
            'paper_id': 'exam-chinese-7b-006',
            'title': '七年级语文下册第五单元测试卷',
            'description': '第五单元：哲理之思 - 包含《紫藤萝瀑布》《一棵小桃树》《外国诗二首》《古代诗歌五首》',
            'unit_ids': ['u5'],
            'difficulty': 2,
            'time_limit': 45,
        },
        {
            'paper_id': 'exam-chinese-7b-007',
            'title': '七年级语文下册第六单元测试卷',
            'description': '第六单元：科幻探险 - 包含《伟大的悲剧》《太空一日》《带上她的眼睛》《河中石兽》',
            'unit_ids': ['u6'],
            'difficulty': 2,
            'time_limit': 45,
        },
        {
            'paper_id': 'exam-chinese-7b-008',
            'title': '七年级语文下册期末测试卷',
            'description': '期末测试 - 覆盖全部六个单元',
            'unit_ids': ['u1', 'u2', 'u3', 'u4', 'u5', 'u6'],
            'difficulty': 3,
            'time_limit': 90,
        },
    ]

# =========================================================
# STEP 3: Organize questions into papers
# =========================================================

def organize_into_papers(data, book_id, paper_designs):
    """
    Organize extracted textbook questions into exam papers.
    data: list of unit/lesson/question dicts
    paper_designs: list of paper config dicts
    """
    # Build a map: lesson_id -> {title, author, questions}
    lesson_map = {}
    current_unit = None
    unit_lessons = {}  # unit_id -> [lesson_id1, lesson_id2, ...]
    
    for item in data:
        if 'unit_id' in item:
            current_unit = item['unit_id']
            unit_lessons[current_unit] = []
        elif 'lesson_id' in item:
            lesson_id = item['lesson_id']
            lesson_map[lesson_id] = item['questions']
            if current_unit:
                unit_lessons.setdefault(current_unit, []).append(lesson_id)
    
    # Build a map: unit_id -> [all questions from this unit]
    unit_questions = {}
    for uid, lids in unit_lessons.items():
        qs = []
        for lid in lids:
            qs.extend(lesson_map.get(lid, []))
        unit_questions[uid] = qs
    
    # Generate papers
    papers = []
    used_qids = set()
    
    for paper_design in paper_designs:
        paper_id = paper_design['paper_id']
        
        # Collect questions from all required units
        paper_questions = []
        for uid in paper_design['unit_ids']:
            for q in unit_questions.get(uid, []):
                if q['question_id'] not in used_qids:
                    paper_questions.append(q)
                    used_qids.add(q['question_id'])
        
        # If this is a comprehensive exam (midterm/final), also add unused questions
        if len(paper_design['unit_ids']) > 1:
            # Already collected above
            pass
        
        # Limit paper to max 30 questions for practical exam
        if len(paper_questions) > 30:
            paper_questions = paper_questions[:30]
        
        total_score = sum(q['score'] for q in paper_questions)
        
        papers.append({
            'paper_id': paper_id,
            'subject_id': 'chinese',
            'grade_id': '7',
            'semester': '上册' if '7a' in book_id else '下册',
            'paper_type': 1,
            'title': paper_design['title'],
            'source_pdf': '七年级上册语文_题目与答案汇总.pdf' if '7a' in book_id else '七年级语文下册题目集.pdf',
            'description': paper_design.get('description', ''),
            'total_questions': len(paper_questions),
            'total_score': total_score,
            'time_limit': paper_design['time_limit'],
            'difficulty': paper_design['difficulty'],
            'status': 1,
            'questions': paper_questions,
        })
    
    return papers

# =========================================================
# STEP 4: Supplement with PDF extracted questions
# =========================================================

def extract_pdf_questions_7a():
    """Extract additional questions from the 7A PDF for supplementary use."""
    # Parse the PDF text we extracted to find additional question/answer pairs
    pdf_text_path = 'C:/Users/xiaohei/Desktop/xiaohua/tools/pdf_content.txt'
    if not os.path.exists(pdf_text_path):
        return []
    
    with open(pdf_text_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Only parse the 7A section
    # The file has been truncated, so just extract what we can
    return []

def extract_pdf_questions_7b():
    """Extract additional questions from 7B PDFs."""
    return []

# =========================================================
# STEP 5: Generate SQL
# =========================================================

def generate_sql(papers, book_label):
    """Generate SQL INSERT statements for exam_papers and exam_questions."""
    lines = []
    lines.append(f'-- ==========================================================')
    lines.append(f'-- 考试试炼 — 语文{book_label}')
    lines.append(f'-- 自动生成于 {__import__("datetime").datetime.now().strftime("%Y-%m-%d %H:%M:%S")}')
    lines.append(f'-- ==========================================================')
    lines.append('')
    lines.append('USE xiaohua_class;')
    lines.append('')
    
    for paper in papers:
        # Delete existing data for this paper
        lines.append(f"-- Paper: {paper['title']}")
        lines.append(f"DELETE FROM exam_questions WHERE paper_id = '{paper['paper_id']}';")
        lines.append(f"DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id = '{paper['paper_id']}');")
        lines.append(f"DELETE FROM exam_user_results WHERE paper_id = '{paper['paper_id']}';")
        lines.append(f"DELETE FROM exam_papers WHERE paper_id = '{paper['paper_id']}';")
        lines.append('')
        
        # Insert paper
        source_pdf_escaped = paper['source_pdf'].replace("'", "''")
        desc_escaped = paper.get('description', '').replace("'", "''")
        
        lines.append(f"INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)")
        lines.append(f"VALUES (")
        lines.append(f"  '{paper['paper_id']}',")
        lines.append(f"  '{paper['subject_id']}',")
        lines.append(f"  '{paper['grade_id']}',")
        lines.append(f"  '{paper['semester']}',")
        lines.append(f"  {paper['paper_type']},")
        safe_title = paper['title'].replace("'", "''")
        lines.append(f"  '{safe_title}',")
        lines.append(f"  '{source_pdf_escaped}',")
        if desc_escaped:
            lines.append(f"  '{desc_escaped}',")
        else:
            lines.append(f"  NULL,")
        lines.append(f"  {paper['total_questions']},")
        lines.append(f"  {paper['total_score']},")
        lines.append(f"  {paper['time_limit']},")
        lines.append(f"  {paper['difficulty']},")
        lines.append(f"  {paper['status']}")
        lines.append(f");")
        lines.append('')
        
        # Insert questions
        if paper['questions']:
            lines.append(f"INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)")
            lines.append(f"VALUES")
            
            val_lines = []
            for i, q in enumerate(paper['questions']):
                # Generate a unique question ID for this paper
                qid = f"{paper['paper_id']}-q{i+1:02d}"
                content_escaped = q['content'].replace("'", "''")
                answer_escaped = q['correct_answer'].replace("'", "''")
                expl_escaped = (q.get('explanation') or '').replace("'", "''")
                
                # Format options as JSON array string
                opts_str = 'NULL'
                if q.get('options'):
                    opts_json = json.dumps(q['options'], ensure_ascii=False)
                    opts_str = f"'{opts_json}'"
                
                val_lines.append(
                    f"('{qid}', '{paper['paper_id']}', {q['type']}, {i+1}, "
                    f"'{content_escaped}', {opts_str}, "
                    f"'{answer_escaped}', '{expl_escaped}', {q['score']}, 0)"
                )
            
            lines.append(',\n'.join(val_lines))
            lines.append(';')
            lines.append('')
    
    return '\n'.join(lines)

# =========================================================
# MAIN
# =========================================================

def main():
    print("=" * 60)
    print("Generating Chinese Exam Papers for 考试试炼")
    print("=" * 60)
    
    # Step 1: Extract questions from textbook data files
    print("\n[1/4] Extracting questions from textbook_7a.dart...")
    data_7a = extract_7a_questions()
    print(f"  Found {len(data_7a)} items (units + lessons)")
    
    print("\n[1/4] Extracting questions from textbook_7b.dart...")
    data_7b = extract_7b_questions()
    print(f"  Found {len(data_7b)} items (units + lessons)")
    
    # Step 2: Design exam papers
    print("\n[2/4] Designing exam paper structure...")
    papers_7a_design = get_7a_paper_design()
    papers_7b_design = get_7b_paper_design()
    print(f"  7A: {len(papers_7a_design)} papers")
    print(f"  7B: {len(papers_7b_design)} papers")
    
    # Step 3: Organize questions into papers
    print("\n[3/4] Organizing questions into exam papers...")
    papers_7a = organize_into_papers(data_7a, '7a', papers_7a_design)
    papers_7b = organize_into_papers(data_7b, '7b', papers_7b_design)
    
    for p in papers_7a:
        print(f"  7A: {p['paper_id']} - {p['title']} ({p['total_questions']} questions, {p['total_score']} pts)")
    for p in papers_7b:
        print(f"  7B: {p['paper_id']} - {p['title']} ({p['total_questions']} questions, {p['total_score']} pts)")
    
    # Step 4: Generate SQL
    print("\n[4/4] Generating SQL...")
    sql_7a = generate_sql(papers_7a, '七年级上册')
    sql_7b = generate_sql(papers_7b, '七年级下册')
    
    # Combine
    full_sql = sql_7a + '\n' + sql_7b
    
    # Write SQL file
    output_dir = 'C:/Users/xiaohei/Desktop/xiaohua/database'
    os.makedirs(output_dir, exist_ok=True)
    
    sql_path = os.path.join(output_dir, 'chinese_exam_papers.sql')
    with open(sql_path, 'w', encoding='utf-8') as f:
        f.write(full_sql)
    
    print(f"\nSQL written to: {sql_path}")
    print(f"Total size: {os.path.getsize(sql_path)} bytes")
    
    # Also save JSON for debugging
    json_path = os.path.join(output_dir, 'chinese_exam_papers.json')
    all_papers = {'7a': papers_7a, '7b': papers_7b}
    with open(json_path, 'w', encoding='utf-8') as f:
        json.dump(all_papers, f, ensure_ascii=False, indent=2)
    
    print(f"JSON written to: {json_path}")
    
    # Summary
    total_7a_qs = sum(p['total_questions'] for p in papers_7a)
    total_7b_qs = sum(p['total_questions'] for p in papers_7b)
    print(f"\n{'='*60}")
    print(f"SUMMARY:")
    print(f"  7A: {len(papers_7a)} papers, {total_7a_qs} total questions")
    print(f"  7B: {len(papers_7b)} papers, {total_7b_qs} total questions")
    print(f"  Total: {len(papers_7a) + len(papers_7b)} papers, {total_7a_qs + total_7b_qs} questions")
    print(f"{'='*60}")

if __name__ == '__main__':
    main()
