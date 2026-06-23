# -*- coding: utf-8 -*-
"""
Generate Chinese exam papers - V2 with corrected parsing.
Extracts all questions from Dart files by their unique IDs.
"""
import re
import json
import os

def read_file(path):
    with open(path, 'r', encoding='utf-8') as f:
        return f.read()

def extract_field(text, field_name):
    """Extract a single-quoted string field value."""
    m = re.search(rf"{field_name}:\s*'((?:[^'\\]|\\.)*)'", text)
    if m:
        return m.group(1).replace("\\'", "'").replace('\\n', '\n')
    return None

def extract_field_raw(text, field_name):
    """Extract a field without quotes."""
    pattern = field_name + ':\\s*([^,\\n}]+)'
    m = re.search(pattern, text)
    if m:
        return m.group(1).strip()
    return None

def extract_options(text):
    """Extract options array from text."""
    m = re.search(r"options:\s*\[(.*?)\]", text, re.DOTALL)
    if m:
        opts_block = m.group(1)
        opts = re.findall(r"'((?:[^'\\]|\\.)*)'", opts_block)
        if opts:
            return [o.replace("\\'", "'") for o in opts]
    return None

def parse_question_block(block):
    """Parse a single const Question( ... ) block."""
    block = block.strip()
    qid = extract_field(block, 'id')
    qtype_str = extract_field_raw(block, 'type').replace('QuestionType.', '')
    content = extract_field(block, 'content')
    correct = extract_field(block, 'correctAnswer')
    explanation = extract_field(block, 'explanation')
    options = extract_options(block)
    previous_line = extract_field(block, 'previousLine')
    next_line = extract_field(block, 'nextLine')
    
    if not all([qid, qtype_str, content, correct]):
        return None
    
    type_map = {
        'choice': 1, 'fillBlank': 2, 'shortAnswer': 3,
        'trueFalse': 4, 'calculation': 5, 'material': 6, 'recitation': 3,
    }
    qtype = type_map.get(qtype_str, 1)
    
    score = 2 if qtype == 1 else (3 if qtype == 3 else 2)
    
    # For recitation questions (默写题), include the previousLine as context
    if qtype_str == 'recitation' and previous_line:
        # Format: show the previous line as context, then the instruction
        if content == '请默写下句':
            content = previous_line + '\n\n请默写下句（写出上句后面的句子）：'
        elif content == '请默写上句':
            content = next_line + '\n\n请默写上句（写出下句前面的句子）：'
        else:
            content = previous_line + '\n' + content
    
    return {
        'question_id': qid,
        'type': qtype,
        'content': content,
        'options': options,
        'correct_answer': correct,
        'explanation': explanation or '',
        'score': score,
    }

def extract_all_questions(content, book_id):
    """Extract ALL questions with their unit context from the Dart file."""
    # First extract unit info
    units = {}
    unit_matches = re.finditer(
        r'// =+\s*\n\s*//\s*(.*?)\s*\n\s*Unit\(\s*id:\s*\'(\w+)\'',
        content
    )
    
    # Alternative: get units by ID
    unit_id_matches = re.findall(
        r"Unit\(\s*id:\s*'(\w+)'", content
    )
    unit_name_matches = re.findall(
        r"name:\s*'([^']+)'", content
    )
    
    # Extract unit names that appear after Unit(
    # Find Unit( blocks and extract the id and name
    unit_pattern = re.compile(
        r"Unit\(\s*id:\s*'(\w+)',\s*\n\s*name:\s*'([^']+)'"
    )
    for m in unit_pattern.finditer(content):
        units[m.group(1)] = m.group(2)
    
    # Now extract all const Question( blocks
    # Since they can span multiple lines with nested parens, 
    # we need to handle balanced parentheses
    questions_by_unit = {uid: [] for uid in units}
    unused_questions = []
    
    # Find all Question blocks by finding their positions
    # Each Question starts with "const Question(" and we need to match balanced parens
    q_blocks = []
    start_pos = 0
    while True:
        q_start = content.find('const Question(', start_pos)
        if q_start == -1:
            break
        
        # Find the matching closing paren
        depth = 0
        q_end = q_start + len('const Question(')
        for i in range(q_end, len(content)):
            if content[i] == '(':
                depth += 1
            elif content[i] == ')':
                if depth == 0:
                    q_end = i + 1
                    break
                depth -= 1
        
        q_block = content[q_start:q_end]
        q_blocks.append(q_block)
        start_pos = q_end
    
    print(f"  Found {len(q_blocks)} question blocks")
    
    # Parse each question
    for q_block in q_blocks:
        q = parse_question_block(q_block)
        if q:
            # Determine which unit this question belongs to by its ID
            qid = q['question_id']
            # ID format: 7a-u1-1-q1 -> unit is u1
            unit_match = re.search(rf'{book_id}-(u\d+)', qid)
            if unit_match:
                uid = unit_match.group(1)
                if uid in questions_by_unit:
                    questions_by_unit[uid].append(q)
                else:
                    unused_questions.append(q)
            else:
                unused_questions.append(q)
    
    return units, questions_by_unit, unused_questions

def build_papers(questions_by_unit, book_id, semester_label):
    """Build exam papers from unit-organized questions."""
    paper_designs = get_paper_designs(book_id)
    
    papers = []
    
    for pd in paper_designs:
        paper_id = pd['paper_id']
        unit_ids = pd['unit_ids']
        
        # For unit-specific papers, take all questions from that unit
        # For comprehensive papers (midterm/final), take a subset from each unit
        is_comprehensive = len(unit_ids) > 1
        
        if is_comprehensive:
            # Take a balanced subset from each unit
            paper_qs = []
            qs_per_unit = max(3, 25 // len(unit_ids))  # aim for ~25 questions total
            
            for uid in unit_ids:
                unit_qs = questions_by_unit.get(uid, [])
                # Shuffle to get variety
                import random
                random.seed(42)
                selected = random.sample(unit_qs, min(qs_per_unit, len(unit_qs)))
                paper_qs.extend(selected)
            
            # If we have too few, add more from first units
            if len(paper_qs) < 20:
                for uid in unit_ids:
                    remaining = [q for q in questions_by_unit.get(uid, []) 
                                if q not in paper_qs]
                    for q in remaining:
                        if len(paper_qs) >= 25:
                            break
                        paper_qs.append(q)
        else:
            # For unit paper, take all questions from the single unit
            paper_qs = list(questions_by_unit.get(unit_ids[0], []))
        
        if not paper_qs:
            continue
        
        # Cap at 30 questions
        if len(paper_qs) > 30:
            paper_qs = paper_qs[:30]
        
        total_score = sum(q['score'] for q in paper_qs)
        
        # Assign order numbers
        for i, q in enumerate(paper_qs):
            q['order'] = i + 1
        
        papers.append({
            'paper_id': paper_id,
            'subject_id': 'chinese',
            'grade_id': '7',
            'semester': semester_label,
            'paper_type': 1,
            'title': pd['title'],
            'source_pdf': pd['source_pdf'],
            'description': pd.get('description', ''),
            'total_questions': len(paper_qs),
            'total_score': total_score,
            'time_limit': pd['time_limit'],
            'difficulty': pd['difficulty'],
            'questions': paper_qs,
        })
    
    return papers

def get_paper_designs(book_id):
    """Design exam paper structure."""
    is_7a = '7a' in book_id
    prefix = 'exam-chinese-'
    grade = '7'
    
    if is_7a:
        source = '七年级上册语文_题目与答案汇总.pdf'
        sem = '上册'
        return [
            {'paper_id': f'{prefix}7a-001', 'title': f'七年级语文上册第一单元测试卷', 'description': '第一单元：四季美景', 'unit_ids': ['u1'], 'difficulty': 2, 'time_limit': 45, 'source_pdf': source},
            {'paper_id': f'{prefix}7a-002', 'title': f'七年级语文上册第二单元测试卷', 'description': '第二单元：至爱亲情', 'unit_ids': ['u2'], 'difficulty': 2, 'time_limit': 45, 'source_pdf': source},
            {'paper_id': f'{prefix}7a-003', 'title': f'七年级语文上册第三单元测试卷', 'description': '第三单元：学习生活', 'unit_ids': ['u3'], 'difficulty': 2, 'time_limit': 45, 'source_pdf': source},
            {'paper_id': f'{prefix}7a-004', 'title': f'七年级语文上册期中测试卷', 'description': '期中测试（第一至三单元）', 'unit_ids': ['u1', 'u2', 'u3'], 'difficulty': 2, 'time_limit': 60, 'source_pdf': source},
            {'paper_id': f'{prefix}7a-005', 'title': f'七年级语文上册第四单元测试卷', 'description': '第四单元：人生之舟', 'unit_ids': ['u4'], 'difficulty': 2, 'time_limit': 45, 'source_pdf': source},
            {'paper_id': f'{prefix}7a-006', 'title': f'七年级语文上册第五单元测试卷', 'description': '第五单元：人与动物', 'unit_ids': ['u5'], 'difficulty': 2, 'time_limit': 45, 'source_pdf': source},
            {'paper_id': f'{prefix}7a-007', 'title': f'七年级语文上册第六单元测试卷', 'description': '第六单元：想象之翼', 'unit_ids': ['u6'], 'difficulty': 2, 'time_limit': 45, 'source_pdf': source},
            {'paper_id': f'{prefix}7a-008', 'title': f'七年级语文上册期末测试卷', 'description': '期末测试（全部六单元）', 'unit_ids': ['u1', 'u2', 'u3', 'u4', 'u5', 'u6'], 'difficulty': 3, 'time_limit': 90, 'source_pdf': source},
        ]
    else:
        source = '七年级语文下册题目集.pdf'
        return [
            {'paper_id': f'{prefix}7b-001', 'title': f'七年级语文下册第一单元测试卷', 'description': '第一单元：杰出人物', 'unit_ids': ['u1'], 'difficulty': 2, 'time_limit': 45, 'source_pdf': source},
            {'paper_id': f'{prefix}7b-002', 'title': f'七年级语文下册第二单元测试卷', 'description': '第二单元：家国情怀', 'unit_ids': ['u2'], 'difficulty': 2, 'time_limit': 45, 'source_pdf': source},
            {'paper_id': f'{prefix}7b-003', 'title': f'七年级语文下册第三单元测试卷', 'description': '第三单元：凡人小事', 'unit_ids': ['u3'], 'difficulty': 2, 'time_limit': 45, 'source_pdf': source},
            {'paper_id': f'{prefix}7b-004', 'title': f'七年级语文下册期中测试卷', 'description': '期中测试（第一至三单元）', 'unit_ids': ['u1', 'u2', 'u3'], 'difficulty': 2, 'time_limit': 60, 'source_pdf': source},
            {'paper_id': f'{prefix}7b-005', 'title': f'七年级语文下册第四单元测试卷', 'description': '第四单元：中华美德', 'unit_ids': ['u4'], 'difficulty': 2, 'time_limit': 45, 'source_pdf': source},
            {'paper_id': f'{prefix}7b-006', 'title': f'七年级语文下册第五单元测试卷', 'description': '第五单元：哲理之思', 'unit_ids': ['u5'], 'difficulty': 2, 'time_limit': 45, 'source_pdf': source},
            {'paper_id': f'{prefix}7b-007', 'title': f'七年级语文下册第六单元测试卷', 'description': '第六单元：科幻探险', 'unit_ids': ['u6'], 'difficulty': 2, 'time_limit': 45, 'source_pdf': source},
            {'paper_id': f'{prefix}7b-008', 'title': f'七年级语文下册期末测试卷', 'description': '期末测试（全部六单元）', 'unit_ids': ['u1', 'u2', 'u3', 'u4', 'u5', 'u6'], 'difficulty': 3, 'time_limit': 90, 'source_pdf': source},
        ]

def generate_sql(papers, label):
    """Generate SQL INSERT statements."""
    lines = []
    lines.append(f'-- ==========================================================')
    lines.append(f'-- 考试试炼 — {label}')
    lines.append(f'-- Generated: {__import__("datetime").datetime.now().strftime("%Y-%m-%d %H:%M:%S")}')
    lines.append(f'-- ==========================================================')
    lines.append('')
    lines.append('USE xiaohua_class;')
    lines.append('')
    
    for paper in papers:
        lines.append(f'-- Paper: {paper["title"]}')
        
        # Delete existing
        lines.append(f"DELETE FROM exam_user_answers WHERE result_id IN (SELECT x.result_id FROM (SELECT result_id FROM exam_user_results WHERE paper_id = '{paper['paper_id']}') x);")
        lines.append(f"DELETE FROM exam_user_results WHERE paper_id = '{paper['paper_id']}';")
        lines.append(f"DELETE FROM exam_questions WHERE paper_id = '{paper['paper_id']}';")
        lines.append(f"DELETE FROM exam_papers WHERE paper_id = '{paper['paper_id']}';")
        lines.append('')
        
        # Insert paper
        safe_title = paper['title'].replace("'", "''")
        safe_desc = (paper.get('description') or '').replace("'", "''")
        safe_source = paper['source_pdf'].replace("'", "''")
        
        lines.append(f"INSERT INTO exam_papers (paper_id, subject_id, grade_id, semester, paper_type, title, source_pdf, description, total_questions, total_score, time_limit, difficulty, status)")
        lines.append(f"VALUES (")
        lines.append(f"  '{paper['paper_id']}',")
        lines.append(f"  '{paper['subject_id']}',")
        lines.append(f"  '{paper['grade_id']}',")
        lines.append(f"  '{paper['semester']}',")
        lines.append(f"  {paper['paper_type']},")
        lines.append(f"  '{safe_title}',")
        lines.append(f"  '{safe_source}',")
        lines.append(f"  '{safe_desc}',")
        lines.append(f"  {paper['total_questions']},")
        lines.append(f"  {paper['total_score']},")
        lines.append(f"  {paper['time_limit']},")
        lines.append(f"  {paper['difficulty']},")
        lines.append(f"  1")
        lines.append(f");")
        lines.append('')
        
        # Insert questions
        if paper['questions']:
            lines.append(f"INSERT INTO exam_questions (question_id, paper_id, question_type, question_order, content, options, correct_answer, explanation, score, has_image)")
            lines.append(f"VALUES")
            
            val_lines = []
            for i, q in enumerate(paper['questions']):
                qid = f"{paper['paper_id']}-q{i+1:02d}"
                content_safe = q['content'].replace("'", "''").replace('\\', '\\\\')
                answer_safe = q['correct_answer'].replace("'", "''").replace('\\', '\\\\')
                expl_safe = (q.get('explanation') or '').replace("'", "''").replace('\\', '\\\\')
                
                opts_str = 'NULL'
                if q.get('options'):
                    opts_json = json.dumps(q['options'], ensure_ascii=False)
                    # MySQL treats \ as escape in SQL strings by default.
                    # json.dumps produces \" which MySQL interprets as unescaped ".
                    # So we must double the backslashes: \" → \\" in the SQL literal.
                    opts_json_safe = opts_json.replace('\\', '\\\\')
                    opts_str = f"'{opts_json_safe}'"
                
                val_lines.append(
                    f"('{qid}', '{paper['paper_id']}', {q['type']}, {i+1}, "
                    f"'{content_safe}', {opts_str}, "
                    f"'{answer_safe}', '{expl_safe}', {q['score']}, 0)"
                )
            
            lines.append(',\n'.join(val_lines))
            lines.append(';')
            lines.append('')
    
    return '\n'.join(lines)

def main():
    print("=" * 60)
    print("Generating Chinese Exam Papers for 考试试炼")
    print("=" * 60)
    
    for book_id, dart_file, label, semester_label in [
        ('7a', 'textbook_7a.dart', '七年级上册', '上册'),
        ('7b', 'textbook_7b.dart', '七年级下册', '下册'),
    ]:
        print(f"\n{'='*60}")
        print(f"Processing {label}...")
        
        fpath = f'C:/Users/xiaohei/Desktop/xiaohua/frontend/lib/data/grade_7/{dart_file}'
        content = read_file(fpath)
        print(f"  File size: {len(content)} chars")
        
        units, questions_by_unit, unused = extract_all_questions(content, book_id)
        
        print(f"  Units: {list(units.keys())}")
        for uid, uname in units.items():
            qc = len(questions_by_unit.get(uid, []))
            print(f"    {uid}: {uname} - {qc} questions")
        print(f"  Unused questions: {len(unused)}")
        
        papers = build_papers(questions_by_unit, book_id, semester_label)
        
        print(f"\n  Papers generated:")
        for p in papers:
            print(f"    {p['paper_id']}: {p['title']} ({p['total_questions']} questions, {p['total_score']} pts)")
        
        # Generate SQL
        sql = generate_sql(papers, label)
        
        output_dir = 'C:/Users/xiaohei/Desktop/xiaohua/database'
        sql_path = os.path.join(output_dir, f'chinese_exam_papers_{book_id}.sql')
        with open(sql_path, 'w', encoding='utf-8') as f:
            f.write(sql)
        print(f"\n  SQL written to: {sql_path} ({os.path.getsize(sql_path)} bytes)")
    
    print(f"\n{'='*60}")
    print("DONE!")
    print(f"{'='*60}")

if __name__ == '__main__':
    main()
