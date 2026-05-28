#!/usr/bin/env python3
"""
从人教版数学教材 PDF 中提取计算题并生成 SQL INSERT 语句。

用法:
  python extract_math_calc.py "reference/课本/数学/人教版·数学七年级上册.pdf" --grade-semester 7a -o database/seed_math_calc_7a.sql
  python extract_math_calc.py "reference/课本/数学/人教版·数学七年级下册.pdf" --grade-semester 7b -o database/seed_math_calc_7b.sql

依赖: pip install PyMuPDF
"""

import sys
import re
import argparse
from pathlib import Path
from datetime import datetime

# 修复 PDF 提取中常见的中文/数学符号乱码
CHAR_FIX_MAP = {
    # 数学变量乱码修复
    '犪': 'a', '犫': 'b', '犮': 'c', '犱': 'd', '犲': 'e', '犳': 'f',
    '犵': 'g', '犺': 'h', '犻': 'i', '犼': 'j', '犽': 'k', '犾': 'l',
    '犿': 'm', '狀': 'n', '狅': 'o', '狆': 'p', '狇': 'q', '狉': 'r',
    '狊': 's', '狋': 't', '狌': 'u', '狏': 'v', '狑': 'w', '狓': 'x',
    '狔': 'y', '狕': 'z',
    '犃': 'A', '犅': 'B', '犆': 'C', '犇': 'D', '犈': 'E', '犉': 'F',
    '犌': 'G', '犎': 'H', '犐': 'I', '犑': 'J', '犒': 'K', '犔': 'L',
    '犕': 'M', '犖': 'N', '犗': 'O', '犘': 'P', '犙': 'Q', '犚': 'R',
    '犛': 'S', '犜': 'T', '犝': 'U', '犞': 'V', '犠': 'W', '犡': 'X',
    '犢': 'Y', '犣': 'Z',
    # 其他常见乱码
    '＝': '=',
    '＋': '+',
    '－': '-',
    '×': '×',
    '÷': '÷',
    '＜': '<',
    '＞': '>',
    '≤': '≤',
    '≥': '≥',
    '≈': '≈',
    '≠': '≠',
    '²': '²',
    '³': '³',
    '¹': '¹',
    '½': '½',
    '¼': '¼',
    '¾': '¾',
    '→': '→',
    '⇒': '⇒',
    '…': '...',
    '．': '.',
    '，': '，',
    '；': '；',
    '：': '：',
    '（': '（',
    '）': '）',
    '【': '【',
    '】': '】',
    '｛': '｛',
    '｝': '｝',
    '％': '%',
    '℃': '℃',
    # 全角数字 -> 半角
    '０': '0', '１': '1', '２': '2', '３': '3', '４': '4',
    '５': '5', '６': '6', '７': '7', '８': '8', '９': '9',
    # 下标数字
    '₀': '₀', '₁': '₁', '₂': '₂', '₃': '₃', '₄': '₄',
    '₅': '₅', '₆': '₆', '₇': '₇', '₈': '₈', '₉': '₉',
}


def fix_garbled(text: str) -> str:
    """修复 PDF 提取中的乱码字符"""
    for old, new in CHAR_FIX_MAP.items():
        text = text.replace(old, new)
    return text


def clean_text(text: str) -> str:
    """清理文本：去除多余空格和空行"""
    text = fix_garbled(text)
    # 合并连续空行
    text = re.sub(r'\n{3,}', '\n\n', text)
    # 去除行首行尾多余空格
    lines = [line.strip() for line in text.split('\n')]
    return '\n'.join(lines)


def extract_problems_from_text(text: str, grade_semester: str) -> list[dict]:
    """
    从文本中提取计算题。

    策略：
    1. 在"练习""习题""复习巩固""综合运用"等标题后寻找题目
    2. 匹配编号题目（如"1．""（1）""①"等）
    3. 识别包含计算、化简、求值、解方程等关键字的题目
    """
    problems = []
    problem_id_counter = 1

    # 查找练习/习题区块
    # 标记章节标题
    section_patterns = [
        r'(练习|习题\s*[\d.]+|复习巩固|综合运用|拓广探索)',
        r'(复习题\s*\d+)',
        r'(数学活动)',
    ]

    # 题目编号模式
    problem_number_pattern = re.compile(
        r'(?:^|\n)\s*(\d{1,2})\s*[.．、]\s*', re.MULTILINE
    )

    # 子题编号模式
    sub_problem_pattern = re.compile(
        r'[（(](\d{1,2})[）)]'
    )

    # 计算类题目关键词
    calc_keywords = [
        '计算', '化简', '求值', '解方程', '解下列方程',
        '合并同类项', '去括号', '求下列', '算一算',
        '用简便方法计算', '求代数式', '当.*时.*求',
        '比较.*大小', '绝对值', '相反数',
    ]

    # 按行处理
    lines = text.split('\n')
    in_exercise_section = False
    current_problem = None
    collecting_content = False

    for i, line in enumerate(lines):
        line = line.strip()
        if not line:
            if collecting_content and current_problem:
                # 空行可能表示题目结束
                if current_problem.get('content'):
                    collecting_content = False
            continue

        # 检测是否进入练习/习题区块
        for pat in section_patterns:
            if re.search(pat, line):
                in_exercise_section = True
                break

        # 检测是否离开练习区块（进入新章节或正文）
        if in_exercise_section and re.search(r'第[一二三四五六七八九十]章', line):
            # 确保不是习题内容中的文字
            if any(kw in line for kw in ['小结', '数学活动', '综合与实践']):
                in_exercise_section = False
                collecting_content = False
                continue

        if not in_exercise_section:
            continue

        # 匹配题目编号
        m = problem_number_pattern.match(line)
        if m:
            # 保存上一条题目
            if current_problem and current_problem.get('content'):
                current_problem['content'] = current_problem['content'].strip()
                problems.append(current_problem)

            problem_num = m.group(1)
            content_start = m.end()
            problem_content = line[content_start:].strip()

            current_problem = {
                'problem_id': f"mc-{grade_semester}-{len(problems)+1:03d}",
                'content': problem_content,
                'answer': '',
                'explanation': '',
                'difficulty': 1,
            }
            collecting_content = True
            continue

        # 继续收集当前题目的内容
        if collecting_content and current_problem:
            # 跳过页码行（纯数字行）
            if re.match(r'^\d{1,3}$', line) and len(line) <= 3:
                continue
            # 跳过图表标注
            if re.match(r'^[（(]第\d+题[）)]$', line):
                continue
            if re.match(r'^图[\d.]+', line):
                continue

            # 检查是否是下一道题
            if problem_number_pattern.match(line):
                # 保存当前题目
                if current_problem.get('content'):
                    current_problem['content'] = current_problem['content'].strip()
                    problems.append(current_problem)
                # 重新开始
                m2 = problem_number_pattern.match(line)
                content_start = m2.end()
                current_problem = {
                    'problem_id': f"mc-{grade_semester}-{len(problems)+1:03d}",
                    'content': line[content_start:].strip(),
                    'answer': '',
                    'explanation': '',
                    'difficulty': 1,
                }
                continue

            # 追加内容到当前题目
            if len(current_problem['content']) < 500:
                current_problem['content'] += '\n' + line

    # 保存最后一条题目
    if current_problem and current_problem.get('content'):
        current_problem['content'] = current_problem['content'].strip()
        problems.append(current_problem)

    # 重新分配ID并过滤
    filtered = []
    for i, p in enumerate(problems):
        content = p['content'].strip()
        # 只保留有意义的计算题
        if len(content) < 5:
            continue
        # 检查是否包含计算关键词或数学表达式
        has_math = any(kw in content for kw in calc_keywords)
        has_expression = bool(re.search(r'[+\-×÷=<>]', content))
        has_numbers = bool(re.search(r'\d', content))

        if has_math or (has_expression and has_numbers):
            p['problem_id'] = f"mc-{grade_semester}-{i+1:03d}"
            filtered.append(p)

    return filtered


def extract_from_pdf(pdf_path: str, grade_semester: str) -> list[dict]:
    """从 PDF 文件提取计算题"""
    import fitz

    doc = fitz.open(pdf_path)
    all_problems = []

    print(f"PDF 总页数: {doc.page_count}")

    for page_num in range(doc.page_count):
        page = doc[page_num]
        text = page.get_text()
        text = clean_text(text)

        problems = extract_problems_from_text(text, grade_semester)
        if problems:
            print(f"  第 {page_num+1} 页: 提取到 {len(problems)} 道题")
            all_problems.extend(problems)

    doc.close()

    # 去重（按内容）
    seen = set()
    unique = []
    for p in all_problems:
        key = p['content'][:80]
        if key not in seen:
            seen.add(key)
            unique.append(p)

    # 重新编号
    for i, p in enumerate(unique):
        p['problem_id'] = f"mc-{grade_semester}-{i+1:03d}"

    return unique


def try_extract_answer(problem: dict) -> str:
    """尝试从题目中推断答案格式"""
    content = problem.get('content', '')

    # 这些模式表示题目可能需要数值答案
    if re.search(r'[=＝]', content):
        return '[待计算]'
    if '比较' in content and '大小' in content:
        return '[待比较]'
    if '化简' in content:
        return '[待化简]'
    if '求值' in content:
        return '[待求值]'
    if '解方程' in content:
        return '[待解]'

    return '[待填写]'


def generate_sql(problems: list[dict], grade_semester: str) -> str:
    """生成 SQL INSERT 语句"""
    display_names = {
        '7a': '七年级上册', '7b': '七年级下册',
        '8a': '八年级上册', '8b': '八年级下册',
        '9a': '九年级上册', '9b': '九年级下册',
    }
    display_name = display_names.get(grade_semester, grade_semester)

    lines = [
        f"-- ==========================================================",
        f"-- 数学计算题种子数据 — {display_name}",
        f"-- 自动提取自 PDF 教材",
        f"-- 生成时间: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}",
        f"-- 题目数量: {len(problems)} 道",
        f"-- ==========================================================",
        f"",
        f"USE xiaohua_class;",
        f"",
        f"-- 清除旧数据",
        f"DELETE FROM math_calc_problems WHERE grade_semester = '{grade_semester}';",
        f"",
        f"INSERT INTO math_calc_problems (problem_id, grade_semester, problem_type, content, correct_answer, explanation, difficulty, source) VALUES",
    ]

    for i, p in enumerate(problems):
        pid = p.get('problem_id', f"mc-{grade_semester}-{i+1:03d}")
        content = p['content'].replace("'", "''").replace('\\', '\\\\')
        answer = p.get('answer', '').replace("'", "''")
        if not answer:
            answer = try_extract_answer(p)
        explanation = p.get('explanation', '').replace("'", "''")
        difficulty = p.get('difficulty', 1)
        source = p.get('source', '')

        line = f"('{pid}', '{grade_semester}', 'calculation', '{content}', '{answer}', "
        if explanation:
            line += f"'{explanation}', "
        else:
            line += "NULL, "
        line += f"{difficulty}, "
        if source:
            line += f"'{source}'"
        else:
            line += "NULL"
        line += "),"

        # 添加注释
        lines.append(f"-- 题目 {i+1}")
        lines.append(line)

    # 最后一行去掉逗号加分号
    if lines:
        # 找到最后一个以逗号结尾的 INSERT 行
        for i in range(len(lines)-1, -1, -1):
            if lines[i].endswith('),'):
                lines[i] = lines[i][:-1] + ';'
                break

    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(
        description='从人教版数学教材 PDF 提取计算题并生成 SQL'
    )
    parser.add_argument('pdf_path', help='PDF 文件路径')
    parser.add_argument('--grade-semester', required=True,
                        choices=['7a', '7b', '8a', '8b', '9a', '9b'],
                        help='年级学期标识')
    parser.add_argument('--output', '-o', help='输出 SQL 文件路径')
    parser.add_argument('--max-pages', type=int, default=0,
                        help='最大处理页数（0=全部）')
    args = parser.parse_args()

    pdf_path = Path(args.pdf_path)
    if not pdf_path.exists():
        print(f"错误：找不到 PDF 文件 {args.pdf_path}")
        sys.exit(1)

    print(f"正在从 {pdf_path.name} 提取计算题...")
    problems = extract_from_pdf(str(pdf_path), args.grade_semester)

    if not problems:
        print("未提取到任何计算题。")
        sys.exit(0)

    print(f"\n共提取到 {len(problems)} 道计算题")

    sql = generate_sql(problems, args.grade_semester)

    if args.output:
        output_path = Path(args.output)
        output_path.parent.mkdir(parents=True, exist_ok=True)
        output_path.write_text(sql, encoding='utf-8')
        print(f"SQL 已保存到 {args.output}")
    else:
        print(sql[:5000])
        if len(sql) > 5000:
            print(f"\n... (共 {len(sql)} 字符，请使用 -o 参数保存到文件)")


if __name__ == '__main__':
    main()
