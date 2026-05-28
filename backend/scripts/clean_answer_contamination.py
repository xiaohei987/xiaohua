#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
清理数据库中PDF提取题目的答案污染

用法:
    python clean_answer_contamination.py --dry-run   # 预览
    python clean_answer_contamination.py              # 执行清理
"""

import argparse
import json
import re
import pymysql

DB_HOST = "localhost"
DB_USER = "root"
DB_PASSWORD = "13117782796a-z"
DB_NAME = "xiaohua_class"
DB_CHARSET = "utf8mb4"

# 答案截断模式（匹配到即截断该行及之后所有内容）
ANSWER_CUT_PATTERNS = [
    re.compile(r'^[\s]*解[\s]*[：:]'),           # 解： 或 解:
    re.compile(r'^[\s]*证明[\s]*[：:]'),         # 证明： 或 证明:
    re.compile(r'^[\s]*解析[\s]*[：:]'),         # 解析：
    re.compile(r'^[\s]*答[\s]*[：:]'),           # 答：
    re.compile(r'答案[\s]*[：:]'),                # 答案：
    re.compile(r'答案不唯一'),                     # 答案不唯一
    re.compile(r'^[\s]*[（(][①②③④⑤⑥⑦⑧⑨⑩\d]+[）)]\s*解[\s]*[：:]'),  # (1)解：
]

# 噪声行模式（整行移除）
NOISE_LINE_PATTERNS = [
    re.compile(r'^第\s*\d+\s*[⻚页]$'),           # 第 X 页
    re.compile(r'^第.{1,3}课时'),  # 第X课时（兼容各种数字写法）
    re.compile(r'^(基础巩固|能力提升|综合拓展|针对训练|知识梳理|课前自测|素养达标|导练|导学|导析|温故|巩固训练)$'),
    re.compile(r'^(思路点拨|方法指导|答案|解|证明|目标素养|导航|新知预习|重点直击|归纳总结)[：:]'),
    re.compile(r'^\d+\s*课时$'),
    re.compile(r'^[\s]*[（(]建议完成时间.*分钟.*分[）)][\s]*$'),
    re.compile(r'^[\s]*[（(]教材第.*页.*[）)][\s]*$'),  # (教材第152页练习第2题变式)
]

# 选项后截断模式（用于截断选项后的噪声）
OPTION_TRAIL_CUT = [
    re.compile(r'第\s*\d+\s*[⻚页]'),
    re.compile(r'第[一二三四五六七八九十]+课时'),
    re.compile(r'知识点[一二三四五六七八九十]'),
    re.compile(r'方法指导|思路点拨|答案|归纳总结|素养达标|基础巩固|能力提升|综合拓展'),
]


def truncate_at_answer(content: str) -> tuple[str, bool]:
    """截断答案部分，返回(清理后内容, 是否被修改)"""
    lines = content.split('\n')
    cut_index = len(lines)

    for i, line in enumerate(lines):
        for pat in ANSWER_CUT_PATTERNS:
            if pat.search(line):
                cut_index = i
                break
        if cut_index < len(lines):
            break

    if cut_index < len(lines):
        lines = lines[:cut_index]
        new_content = '\n'.join(lines).strip()
        if len(new_content) < 15:
            return content, False
        return new_content, True

    return content, False


def remove_noise_lines(content: str) -> tuple[str, bool]:
    """移除噪声行"""
    lines = content.split('\n')
    cleaned = []
    modified = False
    for line in lines:
        stripped = line.strip()
        is_noise = False
        for pat in NOISE_LINE_PATTERNS:
            if pat.search(stripped):
                is_noise = True
                modified = True
                break
        if not is_noise:
            cleaned.append(line)

    return '\n'.join(cleaned).strip(), modified


def truncate_fill_blank_tail(content: str) -> tuple[str, bool]:
    """截断填空题末尾的孤立答案行"""
    lines = content.split('\n')
    if len(lines) < 2:
        return content, False

    # 检查是否是填空题
    is_fill_blank = bool(re.search(r'_{2,}|□+|（[^）]{2,}）|\([^)]{2,}\)', content))
    has_fill_instruction = '填' in content or '填写' in content
    if not is_fill_blank and not has_fill_instruction:
        return content, False

    # 噪声行模式
    noise_patterns = [
        re.compile(r'^第\s*\d+\s*[⻚页]$'),
        re.compile(r'^第.{1,3}课时'),
        re.compile(r'^(基础巩固|能力提升|综合拓展|针对训练|知识梳理|课前自测|素养达标|巩固训练)$'),
        re.compile(r'^(思路点拨|方法指导|答案|归纳总结|新知预习|重点直击|温故知新)[：:]'),
    ]

    def is_noise_line(line):
        for pat in noise_patterns:
            if pat.search(line.strip()):
                return True
        return False

    def is_figure_ref(line):
        return bool(re.match(r'^[\s]*(?:见|如)?图\s*\d+[\.。]?[\s]*$', line.strip()))

    # 从后向前找第一个非噪声、非图形引用的行作为"有效最后一行"
    effective_last_idx = len(lines) - 1
    while effective_last_idx >= 0:
        if is_noise_line(lines[effective_last_idx]) or is_figure_ref(lines[effective_last_idx]):
            effective_last_idx -= 1
        else:
            break

    if effective_last_idx < 1:
        return content, False

    last_line = lines[effective_last_idx].strip()
    # 规则: 有效最后一行很短（<=10字），不含问号、括号、选项标记、填空标记，不是纯数字，不是"图X"
    if 0 < len(last_line) <= 10:
        # 如果最后一行本身包含填空标记，说明是题目的一部分
        if re.search(r'_{2,}|□+', last_line):
            return content, False
        if not re.search(r'[?？\(\)（）]', last_line):
            if not re.match(r'^[A-D][\.．]', last_line):
                if not re.match(r'^\d+\.?\d*$', last_line):
                    # 倒数第二行（也跳过噪声）包含填空标记或"填"字样 -> 确定是答案
                    effective_second_idx = effective_last_idx - 1
                    while effective_second_idx >= 0 and (is_noise_line(lines[effective_second_idx]) or is_figure_ref(lines[effective_second_idx])):
                        effective_second_idx -= 1
                    if effective_second_idx >= 0:
                        second_last = lines[effective_second_idx].strip()
                        if re.search(r'_{2,}|□+', second_last) or '填' in second_last:
                            return '\n'.join(lines[:effective_last_idx]).strip(), True
                    # 额外规则: 如果最后一行 <= 6 字且内容中有"填"字样 -> 也视为答案
                    if len(last_line) <= 6 and has_fill_instruction:
                        return '\n'.join(lines[:effective_last_idx]).strip(), True

    return content, False

def truncate_short_answer_tail(content: str) -> tuple[str, bool]:
    """截断简答题末尾的答案解析（以①/数字+顿号/分号开头）"""
    lines = content.split('\n')
    if len(lines) < 3:
        return content, False

    # 不是选择题、不是填空题
    opts = re.findall(r'[A-D][\.．]\s*', content)
    if len(opts) >= 2:
        return content, False
    if re.search(r'_{2,}|□+', content):
        return content, False

    # 检查是否有一行以①②③等开头，且前面是题目
    for i in range(1, len(lines)):
        line = lines[i].strip()
        if re.match(r'^[①②③④⑤⑥⑦⑧⑨⑩]', line):
            prev = lines[i-1].strip()
            if re.search(r'[?？。\.\s]$', prev):
                return '\n'.join(lines[:i]).strip(), True

    return content, False


def truncate_figure_reference_tail(content: str) -> tuple[str, bool]:
    """截断末尾的独立'见图X.'行"""
    lines = content.split('\n')
    if len(lines) < 2:
        return content, False

    last_line = lines[-1].strip()
    # 最后一行是 "见图X." 或 "如图X." 或 "图X"
    m = re.match(r'^[\s]*(?:见|如)?图\s*(\d+)[\.。]?[\s]*$', last_line)
    if m:
        fig_num = m.group(1)
        # 避免误伤：如果倒数第二行已经包含 "图X"，说明是题目的一部分
        second_last = lines[-2].strip() if len(lines) >= 2 else ''
        if re.search(rf'图\s*{fig_num}', second_last):
            return content, False
        return '\n'.join(lines[:-1]).strip(), True

    return content, False


def clean_options_trail(content: str) -> tuple[str, bool]:
    """清理选择题选项后面的噪声（如页码、课时等）"""
    opts = re.findall(r'[A-D][\.．]\s*', content)
    if len(opts) < 2:
        return content, False

    last_opt_match = None
    for m in re.finditer(r'([A-D])[\.．]\s*(.*?)(?=\s*[A-D][\.．]|\s*$)', content, re.DOTALL):
        last_opt_match = m

    if not last_opt_match:
        return content, False

    tail_start = last_opt_match.end()
    tail = content[tail_start:]
    if not tail:
        return content, False

    for pat in OPTION_TRAIL_CUT:
        match = pat.search(tail)
        if match:
            new_content = content[:tail_start + match.start()].strip()
            return new_content, True

    return content, False


def clean_single_question(qid: str, content: str) -> tuple[str, bool, list[str]]:
    """清理单道题目，返回(新内容, 是否修改, 修改原因列表)"""
    original = content
    reasons = []
    modified = False

    # 步骤1：截断明确答案标记（解：/证明：等）
    content, was_truncated = truncate_at_answer(content)
    if was_truncated:
        reasons.append('截断答案')
        modified = True

    # 步骤2：截断填空题末尾孤立答案（在移除噪声前执行，避免噪声改变行结构）
    content, was_fill_truncated = truncate_fill_blank_tail(content)
    if was_fill_truncated:
        reasons.append('截断填空题末尾答案')
        modified = True

    # 步骤3：截断简答题末尾解析（在移除噪声前执行）
    content, was_answer_truncated = truncate_short_answer_tail(content)
    if was_answer_truncated:
        reasons.append('截断简答题末尾解析')
        modified = True

    # 步骤4：移除噪声行
    content, was_noise_removed = remove_noise_lines(content)
    if was_noise_removed:
        reasons.append('移除噪声行')
        modified = True

    # 步骤5：清理选择题选项尾部噪声
    content, was_option_cleaned = clean_options_trail(content)
    if was_option_cleaned:
        reasons.append('清理选项尾部噪声')
        modified = True

    # 步骤6：截断末尾见图引用
    content, was_fig_truncated = truncate_figure_reference_tail(content)
    if was_fig_truncated:
        reasons.append('截断末尾见图引用')
        modified = True

    if len(content) < 15:
        return original, False, []

    return content, modified, reasons


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dry-run", action="store_true", help="仅预览不修改")
    parser.add_argument("--paper-id", help="仅清理指定paper_id")
    args = parser.parse_args()

    conn = pymysql.connect(
        host=DB_HOST, user=DB_USER, password=DB_PASSWORD,
        database=DB_NAME, charset=DB_CHARSET,
        cursorclass=pymysql.cursors.DictCursor
    )

    try:
        with conn.cursor() as cur:
            if args.paper_id:
                cur.execute(
                    "SELECT question_id, content, paper_id FROM exam_questions WHERE paper_id = %s",
                    (args.paper_id,)
                )
            else:
                cur.execute(
                    "SELECT question_id, content, paper_id FROM exam_questions WHERE paper_id LIKE %s",
                    ('%bank',)
                )

            rows = cur.fetchall()
            print(f"共查询到 {len(rows)} 道题目")

            modified_count = 0
            preview = []

            for row in rows:
                qid = row['question_id']
                content = row['content']
                paper_id = row['paper_id']

                # 跳过 AI 生成的题目（非 PDF 提取）
                if paper_id.startswith('ai-'):
                    continue

                new_content, modified, reasons = clean_single_question(qid, content)

                if modified:
                    modified_count += 1
                    if len(preview) < 10:
                        preview.append({
                            'qid': qid,
                            'paper_id': row['paper_id'],
                            'reasons': reasons,
                            'before': content,
                            'after': new_content,
                        })

                    if not args.dry_run:
                        cur.execute(
                            "UPDATE exam_questions SET content = %s WHERE question_id = %s",
                            (new_content, qid)
                        )

            if not args.dry_run:
                conn.commit()

            print(f"\n清理完成: {modified_count} 道题目被修改")

            preview_path = __file__.replace('.py', '_preview.json')
            with open(preview_path, 'w', encoding='utf-8') as f:
                json.dump(preview, f, ensure_ascii=False, indent=2)
            print(f"预览已保存到: {preview_path}")

            for item in preview[:5]:
                print(f"\n--- {item['qid']} ({', '.join(item['reasons'])}) ---")
                print(f"BEFORE:\n{item['before'][:300]}")
                print(f"AFTER:\n{item['after'][:300]}")

    finally:
        conn.close()


if __name__ == "__main__":
    main()
