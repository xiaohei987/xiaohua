#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Repair Chinese exam JSON data:
1. Delete pure pronunciation questions (注音/拼音/读音 without reading passage)
2. Preserve full passages for reading comprehension questions
3. Standardize all underscore sequences to exactly 9 underscores (_________)
4. Remove answer text that leaked into question content (non-passage only)
5. Clean up contaminated correct_answer fields
6. Convert fill-blank questions with no blanks to short-answer (type 3)
"""

import json
import re


def is_pure_pronunciation_question(content):
    """Check if this is a pure pronunciation question (no reading passage)."""
    has_passage = '阅读下列' in content or '阅读文段' in content or '阅读材料' in content
    if has_passage:
        return False
    # Pure pronunciation: contains 注音/拼音/读音 keywords
    has_pron = '注音' in content or '拼音' in content or ('读音' in content and '选择正确的读音' in content)
    return has_pron


def is_passage_question(content):
    """Check if this is a reading passage question."""
    return '阅读下列' in content or '阅读文段' in content or '阅读材料' in content


def normalize_underscores(text):
    """Replace any sequence of 4+ underscores with exactly 9 underscores."""
    return re.sub(r'_{4,}', '_________', text)


def clean_content_trailing_answers(content, answer, is_passage=False):
    """Remove answer text that leaked into content after blanks."""
    lines = content.split('\n')
    cleaned_lines = []
    for line in lines:
        # If line has blanks, check for trailing text after the last blank
        if '_________' in line:
            last_idx = line.rfind('_________')
            tail = line[last_idx + 9:].strip()
            # For passage questions, NEVER truncate after blanks - the text is part of the passage
            if not is_passage and tail and len(tail) < 40 and not tail.startswith('(') and not tail.startswith('（'):
                # Also check: if tail is in the answer, it's definitely contamination
                if tail in answer:
                    line = line[:last_idx + 9]
                elif not any(kw in tail for kw in ['阅读', '辨析', '分析', '概括', '描述', '填写', '选择']):
                    # Heuristic: short text after blank is likely answer contamination
                    line = line[:last_idx + 9]
        cleaned_lines.append(line)

    # Remove lines that are ONLY a blank (_________) when the previous line also ends with a blank
    # This happens when a long underscore line in PDF was split across lines
    merged = []
    for line in cleaned_lines:
        stripped = line.strip()
        if stripped == '_________':
            # If previous line also contains a blank at the end, this is a continuation - skip it
            if merged and '_________' in merged[-1]:
                continue
        merged.append(line)

    # Remove trailing lines after the last blank that look like answer snippets
    # For passage questions, skip this entirely - all text after blanks is part of the passage
    if not is_passage:
        last_blank_idx = -1
        for i, line in enumerate(merged):
            if '_________' in line:
                last_blank_idx = i

        if last_blank_idx >= 0:
            trailing = merged[last_blank_idx + 1:]
            keep_trailing = []
            for line in trailing:
                stripped = line.strip()
                if not stripped:
                    continue
                # If this trailing text is in the answer, it's contamination
                if stripped in answer:
                    continue
                # If it's a short snippet (<30 chars) and looks like an answer, skip it
                if len(stripped) < 30 and not stripped.startswith('(') and not stripped.startswith('（'):
                    if not any(kw in stripped for kw in ['阅读', '辨析', '分析', '概括', '描述', '填写', '选择', '解释', '结合', '根据']):
                        continue
                keep_trailing.append(line)
            merged = merged[:last_blank_idx + 1] + keep_trailing

    return '\n'.join(merged)


def clean_content_sections(content, is_passage=False):
    """Remove next-question contamination from content."""
    # Cut at section markers that indicate next question/content block
    cut_markers = [
        '重点直击',
        '能力提升',
        '综合拓展',
        '基础巩固',
        '阅读综合实践',
        '专题提升',
        '导析',
        '二、',
        '三、',
        '四、',
        '五、',
        '二、古诗',
        '二、古诗词',
        '二、阅读',
        '（一）',
        '（二）',
    ]
    for marker in cut_markers:
        idx = content.find(marker)
        if idx > 20:
            content = content[:idx].rstrip()

    # Cut at poem author lines like "[唐]李 白" (common in next-section poetry)
    pattern = r'\n\s*\[[唐宋元明清]\][^\n]{2,15}\n'
    m = re.search(pattern, content)
    if m and m.start() > 50:
        content = content[:m.start()].rstrip()

    # Cut at another 【xxx】 block that appears after content (next question)
    pattern = r'(_________\s*)\n?\s*【[^】]+】'
    m = re.search(pattern, content)
    if m and m.start() > 50:
        content = content[:m.start() + len(m.group(1))].rstrip()

    # Cut at "辨析" block that starts a new question
    pattern = r'(_________\s*)\n?\s*(?:【[^】]+】\s*)?辨析'
    m = re.search(pattern, content)
    if m and m.start() > 50:
        content = content[:m.start() + len(m.group(1))].rstrip()

    # For passage questions, DO NOT remove long paragraphs - they are the reading material
    if not is_passage:
        # Remove extremely long passages (likely reading material leaked in)
        lines = content.split('\n')
        filtered = []
        for line in lines:
            if len(line) > 80 and '_________' not in line:
                if filtered and '_________' in filtered[-1]:
                    continue
            filtered.append(line)
        content = '\n'.join(filtered)

        # Remove short orphaned lines that look like answer snippets after the last blank
        lines = content.split('\n')
        filtered = []
        found_blank = False
        for i, line in enumerate(lines):
            if '_________' in line:
                found_blank = True
                filtered.append(line)
            elif found_blank and line.strip() and len(line.strip()) < 12:
                stripped = line.strip()
                if not (stripped.startswith('(') or stripped.startswith('（') or
                        stripped.startswith('"') or stripped.startswith('"') or
                        re.match(r'^\d+[\.、]', stripped)):
                    continue
                filtered.append(line)
            else:
                filtered.append(line)
        content = '\n'.join(filtered)

    return content


def clean_answer(answer):
    """Remove next-question contamination from correct_answer."""
    cut_markers = [
        '重点直击',
        '能力提升',
        '综合拓展',
        '基础巩固',
        '阅读综合实践',
        '专题提升',
        '导析',
        '课文题目',
        '二、',
        '三、',
        '四、',
        '五、',
    ]
    for marker in cut_markers:
        idx = answer.find(marker)
        if idx > 0:
            answer = answer[:idx].rstrip()

    pattern = r'\n\s*\d+\s+[^\n]{2,20}\n'
    m = re.search(pattern, answer)
    if m and m.start() > 10:
        answer = answer[:m.start()].rstrip()

    idx = answer.find('【答案】')
    if idx > 0:
        answer = answer[:idx].rstrip()

    pattern = r'\n\s*\(\s*\d+\s*分\s*\)'
    m = re.search(pattern, answer)
    if m and m.start() > 10:
        answer = answer[:m.start()].rstrip()

    lines = answer.split('\n')
    for i, line in enumerate(lines):
        if '?' in line and i < len(lines) - 1:
            remaining = '\n'.join(lines[i+1:]).strip()
            if len(remaining) > 50 and ('描写' in remaining or '分析' in remaining or '表现' in remaining or '通过' in remaining):
                answer = '\n'.join(lines[:i]).rstrip()
                break

    for i, line in enumerate(lines):
        stripped = line.strip()
        if i > 0 and re.match(r'^(为什么|怎样|如何|什么|请|结合|根据|谈谈|说说)', stripped) and len(stripped) > 15:
            answer = '\n'.join(lines[:i]).rstrip()
            break

    return answer.strip()


def split_multi_answer(answer):
    """If answer contains multiple numbered sub-answers, keep only the relevant parts."""
    lines = answer.split('\n')
    cleaned_lines = []
    for line in lines:
        line = line.strip()
        if not line:
            continue
        if line in ['重点直击', '能力提升', '综合拓展', '基础巩固', '导析']:
            break
        if re.match(r'^\d+\s+[^【\(（]+$', line):
            break
        cleaned_lines.append(line)
    return '\n'.join(cleaned_lines)


def repair_question(q):
    """Repair a single question. Returns None if question should be deleted."""
    content = q.get('content', '')
    answer = str(q.get('correct_answer', '') or '')

    # Delete pure pronunciation questions
    if is_pure_pronunciation_question(content):
        return None

    q_type = q.get('question_type', 3)
    passage = is_passage_question(content)

    # Step 1: Normalize underscores in content
    content = normalize_underscores(content)

    # Step 2: Clean content contamination (preserve passages)
    content = clean_content_sections(content, is_passage=passage)
    content = clean_content_trailing_answers(content, answer, is_passage=passage)

    # Step 3: Clean answer contamination
    answer = clean_answer(answer)
    answer = split_multi_answer(answer)

    # Step 4: If it's fill-blank but has no blanks after cleaning, convert to short-answer
    blank_count = content.count('_________')
    if q_type == 2 and blank_count == 0:
        q_type = 3

    # Step 5: If it's short-answer but has blanks, convert to fill-blank
    if q_type == 3 and blank_count > 0:
        q_type = 2

    q['content'] = content.strip()
    q['correct_answer'] = answer.strip()
    q['question_type'] = q_type
    return q


def repair_paper(paper):
    """Repair all questions in a paper, deleting pure pronunciation questions."""
    original_count = len(paper.get('questions', []))
    paper['questions'] = [q for q in paper.get('questions', []) if repair_question(q) is not None]
    deleted = original_count - len(paper['questions'])
    if deleted > 0:
        # Re-number remaining questions
        for i, q in enumerate(paper['questions'], 1):
            q['question_order'] = i
    return paper, deleted


def repair_data(data):
    """Repair all papers in data."""
    total_deleted = 0
    for paper in data.get('papers', []):
        _, deleted = repair_paper(paper)
        total_deleted += deleted
    return data, total_deleted


def analyze(data, label):
    """Print statistics about fill-blank questions."""
    fb = [q for p in data['papers'] for q in p['questions'] if q.get('question_type') == 2]
    print(f"{label}: {len(fb)} fill-blank questions")

    counts = {}
    no_blank = 0
    too_many = 0
    for q in fb:
        c = q.get('content', '')
        cnt = c.count('_________')
        counts[cnt] = counts.get(cnt, 0) + 1
        if cnt == 0:
            no_blank += 1
        if cnt > 10:
            too_many += 1

    print(f"  No blanks: {no_blank}")
    print(f"  Too many blanks (>10): {too_many}")
    print(f"  Blank count distribution: {dict(sorted(counts.items()))}")


def main():
    output_dir = 'C:/Users/xiaohei/Desktop/xiaohua/scripts/output'

    # Load 7A
    with open(f'{output_dir}/chinese_7a.json', 'r', encoding='utf-8') as f:
        data_7a = json.load(f)

    # Load 7B
    with open(f'{output_dir}/chinese_7b.json', 'r', encoding='utf-8') as f:
        data_7b = json.load(f)

    print("=== BEFORE repair ===")
    total_before = sum(len(p['questions']) for p in data_7a['papers']) + sum(len(p['questions']) for p in data_7b['papers'])
    print(f"Total questions: {total_before}")
    analyze(data_7a, "7A")
    analyze(data_7b, "7B")

    # Repair
    data_7a, deleted_7a = repair_data(data_7a)
    data_7b, deleted_7b = repair_data(data_7b)

    print(f"\n=== AFTER repair ===")
    total_after = sum(len(p['questions']) for p in data_7a['papers']) + sum(len(p['questions']) for p in data_7b['papers'])
    print(f"Total questions: {total_after} (deleted {deleted_7a + deleted_7b})")
    analyze(data_7a, "7A")
    analyze(data_7b, "7B")

    # Save repaired data
    with open(f'{output_dir}/chinese_7a_repaired.json', 'w', encoding='utf-8') as f:
        json.dump(data_7a, f, ensure_ascii=False, indent=2)

    with open(f'{output_dir}/chinese_7b_repaired.json', 'w', encoding='utf-8') as f:
        json.dump(data_7b, f, ensure_ascii=False, indent=2)

    print("\nSaved to chinese_7a_repaired.json and chinese_7b_repaired.json")


if __name__ == '__main__':
    main()
