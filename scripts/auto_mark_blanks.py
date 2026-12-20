#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
对比填空版和完整版docx，自动标注{答案}
"""
import sys
import io
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

from pathlib import Path
from docx import Document
import re
import difflib

def extract_paragraphs(docx_path):
    """提取文档的所有段落"""
    doc = Document(docx_path)
    paragraphs = []
    for para in doc.paragraphs:
        text = para.text.strip()
        if text and len(text) > 10:
            paragraphs.append(text)
    return paragraphs

def find_blanks_in_text(blank_text):
    """在填空版文本中找到所有下划线位置"""
    # 查找所有下划线区域
    blanks = []
    for match in re.finditer(r'_{2,}', blank_text):
        blanks.append({
            'start': match.start(),
            'end': match.end(),
            'length': match.end() - match.start()
        })
    return blanks

def compare_and_mark(blank_text, full_text):
    """对比填空版和完整版，标注{答案}"""
    if not blank_text or not full_text:
        return blank_text

    # 如果没有下划线，直接返回
    if '_' not in blank_text:
        return blank_text

    # 查找所有下划线
    blanks = find_blanks_in_text(blank_text)
    if not blanks:
        return blank_text

    # 使用difflib对比
    result = blank_text

    # 尝试简单替换：从完整版提取对应位置的文字
    # 移除填空版的所有下划线，得到骨架
    skeleton = re.sub(r'_{2,}', '▓', blank_text)

    # 尝试从完整版匹配
    # 分割骨架文本
    parts = skeleton.split('▓')

    # 在完整版中查找这些部分
    answers = []
    pos = 0
    for i, part in enumerate(parts):
        if not part:
            continue

        # 在完整版中找到这个部分
        idx = full_text.find(part, pos)
        if idx == -1:
            continue

        # 如果不是最后一部分，提取答案
        if i < len(parts) - 1:
            start = idx + len(part)
            # 找到下一个部分的位置
            next_part = parts[i + 1] if i + 1 < len(parts) else None
            if next_part:
                end = full_text.find(next_part, start)
                if end > start:
                    answer = full_text[start:end].strip()
                    # 清理答案
                    answer = answer.strip('，。、；：！？')
                    if answer and len(answer) < 50:
                        answers.append(answer)
                    else:
                        answers.append('')
                else:
                    answers.append('')
            else:
                answers.append('')

        pos = idx + len(part)

    # 替换下划线为{答案}
    result = blank_text
    for answer in answers:
        if answer:
            # 替换第一个下划线区域
            result = re.sub(r'_{2,}', '{' + answer + '}', result, count=1)
        else:
            # 如果没找到答案，保留下划线
            result = re.sub(r'_{2,}', '{___}', result, count=1)

    return result

def process_subject(subject_name, blank_docx, full_docx):
    """处理一个科目"""
    print(f"\n{'='*60}")
    print(f"处理 {subject_name}")
    print(f"{'='*60}")

    if not blank_docx.exists():
        print(f"填空版不存在: {blank_docx}")
        return []

    if not full_docx.exists():
        print(f"完整版不存在: {full_docx}")
        return []

    print(f"读取填空版: {blank_docx.name}")
    blank_paras = extract_paragraphs(blank_docx)
    print(f"  共 {len(blank_paras)} 段")

    print(f"读取完整版: {full_docx.name}")
    full_paras = extract_paragraphs(full_docx)
    print(f"  共 {len(full_paras)} 段")

    # 对比并标注
    points = []
    seq = 1
    current_chapter = "未分类"

    for i, blank_para in enumerate(blank_paras):
        # 检测章节
        if re.match(r'^第[一二三四五六七八九十\d]+[单元课章节]', blank_para):
            current_chapter = blank_para
            print(f"\n章节: {current_chapter}")
            continue

        # 查找最匹配的完整版段落
        best_match = None
        best_ratio = 0

        for full_para in full_paras:
            # 移除填空版的下划线进行对比
            blank_clean = re.sub(r'_{2,}', '', blank_para)
            ratio = difflib.SequenceMatcher(None, blank_clean, full_para).ratio()
            if ratio > best_ratio:
                best_ratio = ratio
                best_match = full_para

        # 如果找到匹配（相似度>0.6），进行标注
        if best_match and best_ratio > 0.6:
            marked = compare_and_mark(blank_para, best_match)

            # 提取标题
            title = blank_para[:40].strip('REDACTED_TEST_PASSWORD90.、 ')

            point = {
                'seq': seq,
                'chapter': current_chapter,
                'title': title,
                'content': marked,
                'is_table': 0
            }
            points.append(point)

            if seq <= 5:
                print(f"  {seq}. {title[:20]}: {marked[:50]}...")

            seq += 1

    print(f"\n共生成 {len(points)} 个知识点")
    return points

def generate_sql(points, table_name, output_path):
    """生成SQL"""
    sql = f"""-- {table_name} 背诵知识点（自动标注填空）
SET NAMES utf8mb4;

DELETE FROM {table_name};

"""
    for p in points:
        chapter = p['chapter'].replace("'", "''").replace('\\', '\\\\')
        title = p['title'].replace("'", "''").replace('\\', '\\\\')
        content = p['content'].replace("'", "''").replace('\\', '\\\\')
        content = re.sub(r'\s+', ' ', content).strip()

        sql += f"INSERT INTO {table_name} (seq, chapter, title, content, is_table) VALUES "
        sql += f"({p['seq']}, '{chapter}', '{title}', '{content}', {p['is_table']});\n"

    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(sql)

    print(f"\n[OK] 生成SQL: {output_path}")

def main():
    base_dir = Path(r"C:\Users\xiaohei\Desktop\xiaohua")
    ref_dir = base_dir / "reference"

    # 生物
    bio_blank = ref_dir / "生物资料" / "【填空】初中生物学核心知识点2025 填空版(1).docx"
    bio_full = ref_dir / "生物资料" / "初中生物学核心知识点2025 B站分享版(1).docx"
    bio_points = process_subject("生物", bio_blank, bio_full)
    if bio_points:
        generate_sql(bio_points, "biology_recite_points",
                     base_dir / "database" / "biology_recite_marked.sql")

    # 地理
    geo_blank = ref_dir / "地理资料" / "【填空】人教地理 全套2025(3).docx"
    geo_full = ref_dir / "地理资料" / "旧版（24年前）人教地理2025 最终整合(3).docx"
    geo_points = process_subject("地理", geo_blank, geo_full)
    if geo_points:
        generate_sql(geo_points, "geography_recite_points",
                     base_dir / "database" / "geography_recite_marked.sql")

    print("\n" + "="*60)
    print("[OK] 完成！")
    print("="*60)
    print("\n下一步：")
    print("1. 检查生成的SQL文件")
    print("2. 导入数据库测试")
    print("3. 验证填空功能是否正常")

if __name__ == "__main__":
    main()
