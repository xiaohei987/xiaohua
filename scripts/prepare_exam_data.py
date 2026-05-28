#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
语文考试数据预处理脚本（修复版）
1. 过滤"假题目"（知识点解析、无答案的题目）
2. 将PDF提取的题目按新3大题分类（jiyu/reading/recitation）
3. 阅读题短题干合并同卷阅读材料
4. 默写题多空拆分为多个单空题
5. 将填空/简答题转换为选择题（提取已有选项或生成干扰项）
6. 输出处理后的JSON，供generate_chinese_sql.py使用

运行方式:
  cd scripts
  python prepare_exam_data.py
"""

import json
import re
import random
from pathlib import Path
from collections import defaultdict

random.seed(42)

OUTPUT_DIR = Path('C:/Users/xiaohei/Desktop/xiaohua/scripts/output')

# ============ 假题目过滤 ============

# 这些开头表示是知识点/解析，不是真正的题目
FAKE_QUESTION_PREFIXES = [
    '情景交融', '写作特点', '表达技巧', '修辞手法',
    '1比喻', '2拟人', '3排比', '4引用', '5夸张',
    '语言特色', '结构特点', '中心思想', '主题思想',
    '写作手法', '艺术特色', '人物描写', '环境描写',
    '记叙顺序', '叙事线索', '文章结构',
]

# 真正的题目应该包含这些特征之一
REAL_QUESTION_MARKERS = [
    '?', '？', '_________', '下列', '选择', '填空',
    '概括', '分析', '赏析', '简析', '解释', '翻译',
    '比较', '说明', '指出', '写出', '默写',
]


def is_real_question(q: dict) -> bool:
    """判断一道题是否是真正的题目（而非知识点解析）"""
    content = q.get('content', '').strip()
    answer = q.get('correct_answer', '').strip()

    # 1. 答案为空或极短 → 可能是知识点/解析
    if not answer or len(answer) < 2:
        # 但如果 content 包含明确的题目特征，保留
        has_question_marker = any(m in content for m in REAL_QUESTION_MARKERS)
        if not has_question_marker:
            return False

    # 2. 内容以知识点标题开头，且没有明确提问 → 假题目
    first_line = content.split('\n')[0].strip()
    for prefix in FAKE_QUESTION_PREFIXES:
        if first_line.startswith(prefix):
            # 但如果包含明确的提问，保留
            has_question = '?' in content or '？' in content
            has_blank = '_________' in content
            if not has_question and not has_blank:
                return False

    # 3. content 是纯数字列表（如 "1. xxx 2. yyy"）→ 可能是解析
    if re.match(r'^[\d一二三四五六七八九十]+[\.．、]', content) and '?' not in content:
        return False

    return True


# ============ 分类关键词 ============

RECITATION_KEYWORDS = ['默写', '背诵', '补写名句', '补写诗文', '根据课文默写', '按要求默写']

JIYU_STRONG = [
    '翻译下列', '翻译文中', '翻译句子', '将文中画线',
    '解释下列词语', '解释词语', '解释加点', '解释下列加点',
    '字音', '字形', '注音', '拼音', '读音', '根据拼音',
    '选词填空', '词语辨析', '成语', '修辞手法', '修辞',
    '文学常识', '作者简介', '本文作者', '作者介绍',
    '对联', '仿写', '病句', '标点符号', '标点',
    '下列词语', '下列加点', '下列句子中加点',
    '朗读节奏', '划分节奏', '节奏划分',
    '名句赏析', '名句', '炼字',
]

READING_KEYWORDS = [
    '阅读下列文段', '阅读下面文章', '阅读下面的文章',
    '阅读下面文字', '阅读下面的文字', '阅读选文',
    '阅读下面的', '阅读下面', '阅读材料',
    '下列对文章', '下列对选文', '下列对本文',
    '下列对这首诗', '下列对这首词', '下列对这首曲',
    '下列对上文', '下列对本文',
    '根据文章内容', '结合文章内容', '根据选文', '结合选文',
    '文章的主旨', '文章的主题', '文章的中心', '文章的结构',
    '作者的情感', '作者的思想', '写作手法', '表现手法',
    '表达方式', '段落大意', '主要内容',
    '画线句', '画线句子', '划线句', '划线句子',
    '加点词语', '加点的词', '加点的字',
    '人物形象', '人物性格', '人物心理',
    '环境描写', '心理描写', '动作描写', '语言描写',
    '外貌描写', '神态描写', '细节描写',
    '情节', '开端', '发展', '高潮', '结局',
    '插叙', '倒叙', '顺叙', '补叙',
    '对比', '衬托', '烘托', '渲染', '铺垫', '伏笔', '照应',
    '以小见大', '托物言志', '借景抒情', '欲扬先抑',
    '线索', '情感变化', '思想感情',
    '表达效果', '表达作用', '有何作用', '有什么作用',
    '好处', '妙处', '用意', '目的',
    '赏析', '品味', '体会', '感受',
    '概括', '中心思想',
    '说明方法', '论证方法', '中心论点', '论据', '论证',
    '举例子', '列数字', '作比较', '打比方', '下定义',
    '分类别', '作诠释', '摹状貌', '引资料',
    '比喻论证', '举例论证', '对比论证', '道理论证',
    '说明顺序', '逻辑顺序', '时间顺序', '空间顺序',
    '说明对象', '说明语言', '准确性', '严密性',
]

JIYU_EXCLUDE = [
    '阅读下列文段', '阅读下面文章', '阅读下面的文章',
    '阅读下面文字', '阅读下面的文字',
]


def classify_question(q: dict) -> str:
    """将单道题分类为 jiyu / reading / recitation"""
    content = q.get('content', '')
    answer = q.get('correct_answer', '')
    text = content + ' ' + answer
    text_len = len(text)

    # 1. 默写题（最高优先级）
    for kw in RECITATION_KEYWORDS:
        if kw in content:
            if '_________' in content or '填空' in content:
                return 'recitation'

    # 2. 含长阅读文段 → 阅读题
    has_reading_passage = any(kw in content for kw in [
        '阅读下列文段', '阅读下面文章', '阅读下面的文章',
        '阅读下面文字', '阅读下面的文字', '阅读选文',
        '（选自', '有删改', '原文：', '原文:',
    ])
    if has_reading_passage and text_len > 100:
        return 'reading'

    # 3. 积累题判断
    jiyu_hits = sum(1 for kw in JIYU_STRONG if kw in text)
    exclude_hits = sum(1 for kw in JIYU_EXCLUDE if kw in text)

    if jiyu_hits >= 1 and exclude_hits == 0:
        if text_len > 300 and any(kw in text for kw in ['文章', '选文', '本文']):
            return 'reading'
        return 'jiyu'

    # 4. 阅读题判断
    reading_hits = sum(1 for kw in READING_KEYWORDS if kw in text)
    if reading_hits >= 2:
        return 'reading'
    if reading_hits >= 1 and text_len > 150:
        return 'reading'

    # 5. 文本长度启发
    if text_len > 250:
        return 'reading'

    return 'jiyu'


# ============ 选项提取 ============

def extract_options_from_answer(answer: str) -> tuple:
    if not answer:
        return None, None

    m = re.search(r'^\s*([A-D])[\.．、]?\s*\n', answer)
    if m:
        correct_letter = m.group(1)
        rest = answer[m.end():]
        opts = parse_options_block(rest)
        if opts:
            return correct_letter, opts

    m = re.search(r'^\s*([A-D])[\.．、]?\s+', answer)
    if m:
        correct_letter = m.group(1)
        rest = answer[m.end():]
        opts = parse_options_block(rest)
        if opts:
            return correct_letter, opts

    opts = parse_options_block(answer)
    if opts:
        m2 = re.match(r'^\s*([A-D])\b', answer)
        if m2:
            return m2.group(1), opts
        return None, opts

    return None, None


def parse_options_block(text: str) -> list:
    if not text:
        return None

    patterns = [
        r'[AＡ][\.．]\s*(.*?)(?=[BＢ][\.．]|$)',
        r'[BＢ][\.．]\s*(.*?)(?=[CＣ][\.．]|$)',
        r'[CＣ][\.．]\s*(.*?)(?=[DＤ][\.．]|$)',
        r'[DＤ][\.．]\s*(.*?)(?=[\[【（\(\n]|$)',
    ]

    opts = []
    for pat in patterns:
        m = re.search(pat, text, re.DOTALL)
        if m:
            opt = m.group(1).strip()
            opt = re.split(r'[\[【（\(\n]', opt)[0].strip()
            opts.append(opt)
        else:
            opts.append(None)

    if len(opts) == 4 and all(opts):
        return opts

    patterns2 = [
        r'A．\s*(.*?)(?=B．|$)',
        r'B．\s*(.*?)(?=C．|$)',
        r'C．\s*(.*?)(?=D．|$)',
        r'D．\s*(.*?)(?=[\[【（\(]|$)',
    ]
    opts2 = []
    for pat in patterns2:
        m = re.search(pat, text, re.DOTALL)
        if m:
            opt = m.group(1).strip()
            opt = re.split(r'[\[【（\(\n]', opt)[0].strip()
            opts2.append(opt)
        else:
            opts2.append(None)

    if len(opts2) == 4 and all(opts2):
        return opts2

    return None


# ============ 干扰项生成 ============

def is_valid_distractor(text: str) -> bool:
    if not text or len(text) < 5:
        return False
    if re.match(r'^[A-Da-d\s]+$', text):
        return False
    if re.match(r'^[\d\s]+$', text):
        return False
    if re.match(r'^[^\w一-鿿]+$', text):
        return False
    if re.match(r'^[A-D][\.．、]\s*', text):
        return False
    return True


def build_distractor_pool(questions: list) -> dict:
    pool = defaultdict(list)
    for q in questions:
        cat = q.get('category', 'jiyu')
        ans = q.get('correct_answer', '')
        if ans and len(ans) < 200:
            clean = ans.split('\n')[0].strip()
            if re.match(r'^[A-D][\.．]', clean):
                continue
            if is_valid_distractor(clean):
                pool[cat].append(clean)
    return pool


def generate_options(q: dict, distractor_pool: list) -> tuple:
    correct = q.get('correct_answer', '').strip()
    correct = correct.split('\n')[0].strip()
    if not correct:
        correct = '正确'
    if len(correct) > 60:
        correct = correct[:60] + '...'

    candidates = [d for d in distractor_pool if d != correct and is_valid_distractor(d)]
    filtered = []
    for c in candidates:
        shared = sum(1 for ch in c if ch in correct)
        if len(c) > 0 and shared / len(c) < 0.6:
            filtered.append(c)

    if len(filtered) < 3:
        filtered = candidates

    if len(filtered) >= 3:
        distractors = random.sample(filtered, 3)
    else:
        generic = ['以上说法都不正确', '选项内容有误', '与原文不符']
        distractors = filtered + generic[:3 - len(filtered)]

    all_options = [correct] + distractors
    random.shuffle(all_options)
    return correct, all_options


# ============ 阅读题题目增强 ============

def enhance_reading_question(q: dict, all_questions: list) -> dict:
    """
    对于短题干的阅读题，尝试从同卷的其他题目中提取阅读材料
    """
    content = q.get('content', '')
    if len(content) > 100:
        return q  # 已经足够长

    paper_id = q.get('paper_id', '')
    # 找同paper中content最长的题目作为阅读材料
    longest_content = ''
    for other_q in all_questions:
        if other_q.get('paper_id') == paper_id:
            other_content = other_q.get('content', '')
            if len(other_content) > len(longest_content) and len(other_content) > 200:
                longest_content = other_content

    if longest_content and len(longest_content) > 200:
        # 将阅读材料前置到题目content中
        q['content'] = longest_content + '\n\n' + content

    return q


# ============ 默写题拆分 ============

def split_recitation_questions(q: dict, paper_id: str, start_order: int) -> list:
    """
    将多空的默写题拆分为多个单空题
    返回: [question_dict, ...]
    """
    content = q.get('content', '')
    correct_answer = q.get('correct_answer', '').strip()
    answers = [a.strip() for a in correct_answer.split('\n') if a.strip()]

    # 找到所有 _________ 的位置
    blanks = []
    idx = 0
    while True:
        pos = content.find('_________', idx)
        if pos == -1:
            break
        blanks.append(pos)
        idx = pos + 9

    if len(blanks) <= 1:
        # 只有一个空，不需要拆分
        prev = ''
        if blanks:
            before = content[:blanks[0]].strip()
            sentences = re.split(r'[。！？\n]', before)
            if sentences:
                prev = sentences[-1].strip()
                if len(prev) > 100:
                    prev = prev[-100:]
        q['previous_line'] = prev
        return [q]

    # 多个空，需要拆分
    # 先按行分割，记录每行的起始位置
    lines = content.split('\n')
    line_ranges = []
    pos = 0
    for line in lines:
        line_ranges.append((pos, pos + len(line), line))
        pos += len(line) + 1  # +1 for '\n'

    result = []
    blank_idx_in_line = {}  # line_text -> current blank index in this line

    for i, blank_pos in enumerate(blanks):
        # 找到这个空所在的行
        relevant_line = ''
        for start, end, line_text in line_ranges:
            if start <= blank_pos < end:
                relevant_line = line_text
                break

        # 提取这个空前面的文本（作为 previous_line）
        before = content[:blank_pos].strip()
        sentences = re.split(r'[。！？\n]', before)
        prev = sentences[-1].strip() if sentences else ''
        if len(prev) > 100:
            prev = prev[-100:]

        # 提取答案（按顺序对应）
        ans = answers[i] if i < len(answers) else ''

        # 构建新的 content：只保留当前行，且只保留当前这个空
        if relevant_line:
            # 统计当前行中这是第几个 blank
            line_blank_idx = blank_idx_in_line.get(relevant_line, 0)
            blank_idx_in_line[relevant_line] = line_blank_idx + 1

            # 将该行中的 blank 逐个替换，只保留当前这个
            parts = relevant_line.split('_________')
            if len(parts) > 1:
                new_parts = []
                for j, part in enumerate(parts):
                    new_parts.append(part)
                    if j < len(parts) - 1:
                        if j == line_blank_idx:
                            new_parts.append('_________')
                        else:
                            new_parts.append('（略）')
                new_content = ''.join(new_parts)
            else:
                new_content = relevant_line
        else:
            new_content = prev + '_________'

        # 生成新题目
        new_q = dict(q)
        new_q['question_id'] = f"{q['question_id']}-sub{i+1}"
        new_q['question_order'] = start_order + i
        new_q['content'] = new_content
        new_q['correct_answer'] = ans
        new_q['previous_line'] = prev
        new_q['options'] = None
        new_q['question_type'] = 2
        result.append(new_q)

    return result


def is_single_part_question(q: dict) -> bool:
    """
    检查非默写题是否为单一问题（不含 (1)(2) 等多小题编号）。
    多小题的选择题/填空简答题无法直接转为标准单问选择题，直接过滤。
    """
    content = q.get('content', '')
    # 匹配 (1) (2) （1）（2）等编号
    parts = re.findall(r'[\(（](\d+)[\)）]', content)
    return len(parts) < 2


# ============ 题目转换 ============

def convert_to_choice(q: dict, distractor_pool: list) -> dict:
    correct_letter, opts = extract_options_from_answer(q.get('correct_answer', ''))

    if opts and len(opts) == 4:
        q['options'] = opts
        q['question_type'] = 1
        if correct_letter:
            letter_idx = ord(correct_letter) - ord('A')
            if 0 <= letter_idx < 4:
                q['correct_answer'] = opts[letter_idx]
        else:
            q['correct_answer'] = opts[0]
        return q

    correct_text, all_options = generate_options(q, distractor_pool)
    q['options'] = all_options
    q['correct_answer'] = correct_text
    q['question_type'] = 1
    return q


# ============ 主流程 ============

def process_paper(paper: dict, all_questions: list) -> dict:
    questions = paper.get('questions', [])

    # 1. 先过滤假题目
    real_questions = [q for q in questions if is_real_question(q)]
    removed = len(questions) - len(real_questions)
    if removed > 0:
        print(f"  过滤了 {removed} 道假题目")

    # 2. 分类
    for q in real_questions:
        q['category'] = classify_question(q)

    # 3. 增强阅读题（短题干合并阅读材料）
    for q in real_questions:
        if q.get('category') == 'reading' and len(q.get('content', '')) < 100:
            enhance_reading_question(q, real_questions)

    # 4. 拆分默写题
    final_questions = []
    recitation_count = sum(1 for q in real_questions if q.get('category') == 'recitation')
    if recitation_count > 0:
        print(f"  发现 {recitation_count} 道默写题，开始拆分...")

    order = 1
    for q in real_questions:
        if q.get('category') == 'recitation':
            split = split_recitation_questions(q, paper['paper_id'], order)
            final_questions.extend(split)
            order += len(split)
        else:
            q['question_order'] = order
            final_questions.append(q)
            order += 1

    # 5. 过滤包含多小题编号的非默写题（保证一题一问）
    valid_questions = []
    removed_multi = 0
    for q in final_questions:
        if q.get('category') == 'recitation':
            valid_questions.append(q)
        else:
            if is_single_part_question(q):
                valid_questions.append(q)
            else:
                removed_multi += 1
    if removed_multi > 0:
        print(f"  过滤了 {removed_multi} 道多小题题目")
    final_questions = valid_questions

    # 6. 构建干扰项池
    distractor_pools = build_distractor_pool(final_questions)

    # 7. 转换题型
    for q in final_questions:
        cat = q.get('category', 'jiyu')
        if cat == 'recitation':
            # 默写题保持填空
            pass
        else:
            pool = distractor_pools.get(cat, [])
            if len(pool) < 10:
                pool = list(distractor_pools.get('jiyu', [])) + list(distractor_pools.get('reading', []))
            convert_to_choice(q, pool)

    paper['questions'] = final_questions
    return paper


def main():
    print("=" * 60)
    print("语文考试数据预处理（修复版）")
    print("=" * 60)

    for name, semester in [('chinese_7a_repaired.json', '上册'), ('chinese_7b_repaired.json', '下册')]:
        input_path = OUTPUT_DIR / name
        output_path = OUTPUT_DIR / name.replace('_repaired.json', '_prepared.json')

        print(f"\n处理: {name}")
        with open(input_path, 'r', encoding='utf-8') as f:
            data = json.load(f)

        papers = data.get('papers', [])
        all_questions = []
        for p in papers:
            all_questions.extend(p.get('questions', []))

        print(f"  原始数据: {len(papers)}份试卷, {len(all_questions)}道题")

        for p in papers:
            process_paper(p, all_questions)

        # 统计
        stats = defaultdict(lambda: {'count': 0, 'choice': 0, 'fill': 0})
        total_after = 0
        for p in papers:
            for q in p.get('questions', []):
                total_after += 1
                cat = q.get('category', 'unknown')
                stats[cat]['count'] += 1
                if q.get('question_type') == 1:
                    stats[cat]['choice'] += 1
                else:
                    stats[cat]['fill'] += 1

        print(f"  处理后: {len(papers)}份试卷, {total_after}道题")
        print(f"  分类结果:")
        for cat in ['jiyu', 'reading', 'recitation']:
            if cat in stats:
                info = stats[cat]
                print(f"    {cat}: {info['count']}题 (选择题{info['choice']}, 填空{info['fill']})")

        with open(output_path, 'w', encoding='utf-8') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
        print(f"  输出: {output_path}")

    print("\n" + "=" * 60)
    print("处理完成！")
    print("=" * 60)


if __name__ == '__main__':
    main()
