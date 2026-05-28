#!/usr/bin/env python3
"""
改进版：从人教版数学教材 PDF 提取计算题。
采用逐页扫描，匹配题目编号模式，不依赖章节标题。

用法:
  python extract_math_calc_v2.py --grade-semester 7a -o seed_math_calc_7a.sql
"""

import sys
import re
import argparse
from pathlib import Path
from datetime import datetime

# PDF 路径映射
PDF_PATHS = {
    '7a': 'reference/课本/数学/人教版·数学七年级上册.pdf',
    '7b': 'reference/课本/数学/人教版·数学七年级下册.pdf',
    '8a': 'reference/课本/数学/人教版·数学八年级上册.pdf',
    '9a': 'reference/课本/数学/人教版·数学九年级上册.pdf',
    '9b': 'reference/课本/数学/人教版·数学九年级下册.pdf',
}

# 修复 PDF 提取中常见的数学符号乱码
CHAR_FIX = {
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
    # 全角符号
    '＝': '=', '＋': '+', '－': '-', '＜': '<', '＞': '>',
    '（': '(', '）': ')', '［': '[', '］': ']',
    # 全角数字
    '０': '0', '１': '1', '２': '2', '３': '3', '４': '4',
    '５': '5', '６': '6', '７': '7', '８': '8', '９': '9',
}

# 这些是常见的干扰行（页码、图表编号等）
NOISE_PATTERNS = [
    re.compile(r'^\d{1,3}$'),                    # 纯页码
    re.compile(r'^图[\d.]+'),                     # 图编号
    re.compile(r'^[（(]第\d+题[）)]$'),           # 题注
    re.compile(r'^第[一二三四五六七八九十\d]+章'),  # 章节标题
    re.compile(r'^\d{1,2}\s*[)）]'),              # 子编号
]

def fix_chars(text):
    for old, new in CHAR_FIX.items():
        text = text.replace(old, new)
    return text

def is_noise(line):
    for pat in NOISE_PATTERNS:
        if pat.match(line):
            return True
    return False

def extract_from_pdf(pdf_path, grade_semester):
    """逐页扫描 PDF，提取所有看起来像计算题的内容"""
    import fitz

    doc = fitz.open(pdf_path)
    all_items = []

    # 题目编号正则 - 匹配 "1．", "2.", "3．" 等开头
    problem_start = re.compile(r'^\s*(\d{1,2})\s*[.．、]\s*')

    for page_num in range(doc.page_count):
        page = doc[page_num]
        text = page.get_text()
        text = fix_chars(text)

        lines = text.split('\n')
        clean_lines = []
        for line in lines:
            line = line.strip()
            if not line:
                clean_lines.append('')
                continue
            if is_noise(line):
                continue
            clean_lines.append(line)

        # 在清理后的文本中找题目
        i = 0
        while i < len(clean_lines):
            line = clean_lines[i]
            m = problem_start.match(line)
            if not m:
                i += 1
                continue

            # 收集题目内容
            content_parts = [line[m.end():].strip()]
            j = i + 1
            while j < len(clean_lines) and j < i + 8:  # 最多收集后续8行
                next_line = clean_lines[j]
                if not next_line:
                    j += 1
                    continue
                # 如果遇到下一个编号，停止
                if problem_start.match(next_line):
                    break
                # 如果遇到明显的干扰行，停止
                if is_noise(next_line):
                    j += 1
                    continue
                content_parts.append(next_line)
                j += 1

            full_content = ' '.join(content_parts).strip()

            # 判断是否可能是计算题
            if len(full_content) >= 8 and len(full_content) <= 600:
                has_math = bool(re.search(r'[+\-×÷=<>]|\d', full_content))
                # 排除纯文本的非数学内容
                is_math_prob = has_math or any(
                    kw in full_content for kw in [
                        '计算', '化简', '求值', '解方程', '比较', '合并',
                        '去括号', '求', '算', '绝对值', '相反数',
                        '正数', '负数', '有理数', '整式', '单项式', '多项式',
                        '系数', '次数', '方程', '代数式',
                    ]
                )
                if is_math_prob:
                    all_items.append({
                        'page': page_num + 1,
                        'content': full_content,
                    })

            i = j
            continue

        i += 1

    doc.close()
    return all_items


def generate_sql(items, grade_semester):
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
        f"-- 题目数量: {len(items)} 道",
        f"-- ==========================================================",
        f"",
        f"USE xiaohua_class;",
        f"",
        f"DELETE FROM math_calc_problems WHERE grade_semester = '{grade_semester}';",
        f"",
        f"INSERT INTO math_calc_problems (problem_id, grade_semester, problem_type, content, correct_answer, explanation, difficulty, source) VALUES",
    ]

    for i, item in enumerate(items):
        pid = f"mc-{grade_semester}-{i+1:03d}"
        content = item['content'].replace("\\", "\\\\").replace("'", "''")
        page = item.get('page', 0)
        source = f"P{page}" if page else None

        line = f"('{pid}', '{grade_semester}', 'calculation', '{content}', '[待填写]', NULL, 1, "
        line += f"'{source}'" if source else "NULL"
        line += "),"
        lines.append(line)

    if lines:
        for i in range(len(lines)-1, -1, -1):
            if lines[i].endswith('),'):
                lines[i] = lines[i][:-1] + ';'
                break

    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(description='提取数学教材 PDF 中的计算题')
    parser.add_argument('--grade-semester', required=True,
                        choices=['7a', '7b', '8a', '8b', '9a', '9b'])
    parser.add_argument('--output', '-o', help='输出 SQL 文件')
    args = parser.parse_args()

    # 项目根目录
    script_dir = Path(__file__).resolve().parent.parent
    pdf_rel = PDF_PATHS.get(args.grade_semester)
    if not pdf_rel:
        print(f"错误：未找到 {args.grade_semester} 的 PDF 路径")
        sys.exit(1)

    pdf_path = script_dir / pdf_rel
    if not pdf_path.exists():
        print(f"错误：找不到 PDF 文件 {pdf_path}")
        sys.exit(1)

    print(f"正在处理: {pdf_path.name}")
    items = extract_from_pdf(str(pdf_path), args.grade_semester)
    print(f"共提取到 {len(items)} 个候选项")

    if not items:
        sys.exit(0)

    sql = generate_sql(items, args.grade_semester)

    if args.output:
        out_path = script_dir / 'database' / args.output
        out_path.write_text(sql, encoding='utf-8')
        print(f"SQL 已保存到 {out_path}")
    else:
        print(sql[:3000])


if __name__ == '__main__':
    main()
