#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
从docx文档提取背诵知识点 - 使用填空版docx
"""
import sys
import io
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

from pathlib import Path
from docx import Document
import re

def extract_blanks_from_docx(docx_path):
    """从填空版docx提取知识点（已经标注好填空）"""
    doc = Document(docx_path)
    points = []
    seq = 1
    current_chapter = ""

    for para in doc.paragraphs:
        text = para.text.strip()
        if not text or len(text) < 5:
            continue

        # 检测章节标题
        if re.match(r'^第[一二三四五六七八九十\d]+[单元课章节]', text) or re.match(r'^\d+\s*[、.]', text):
            # 可能是章节标题
            if len(text) < 50 and ('单元' in text or '课' in text or '章' in text):
                current_chapter = text
                print(f"章节: {current_chapter}")
                continue

        # 检查是否包含下划线（填空标记）
        if '_' in text or '___' in text or '__' in text:
            # 这是填空题，下划线处是答案
            # 尝试从完整版对比获取答案
            # 暂时先保留下划线
            pass

        # 提取有实质内容的句子
        if len(text) > 15:
            # 提取标题
            title_match = re.match(r'^(\d+[、.]?\s*)?([^：:。，]+)', text)
            if title_match:
                title = title_match.group(2).strip()[:40]
            else:
                title = text[:40]

            # 检测是否是表格
            is_table = 1 if ('|' in text or '\t' in text) else 0

            point = {
                'seq': seq,
                'chapter': current_chapter or '未分类',
                'title': title,
                'content': text,
                'is_table': is_table
            }
            points.append(point)
            seq += 1

            if seq <= 10:
                preview = text[:60].replace('\n', ' ')
                print(f"  {seq}. {title[:20]}: {preview}...")

    return points

def compare_and_mark_blanks(blank_text, full_text):
    """对比填空版和完整版，自动标注{答案}"""
    # 简单的实现：查找下划线位置，从完整版提取对应文字
    result = blank_text

    # 查找所有下划线区域
    underscores = re.finditer(r'_{2,}', blank_text)
    for match in underscores:
        # 尝试从完整版找到对应内容
        # 这里需要更复杂的算法，暂时跳过
        pass

    return result

def generate_sql(points, table_name, output_path):
    """生成SQL插入语句"""
    sql = f"""-- {table_name} 背诵知识点（从最新docx提取）
SET NAMES utf8mb4;

DELETE FROM {table_name};

"""

    for p in points:
        # 转义SQL字符串
        chapter = p['chapter'].replace("'", "''").replace('\\', '\\\\')
        title = p['title'].replace("'", "''").replace('\\', '\\\\')
        content = p['content'].replace("'", "''").replace('\\', '\\\\')

        # 清理多余的空白
        content = re.sub(r'\s+', ' ', content).strip()

        sql += f"INSERT INTO {table_name} (seq, chapter, title, content, is_table) VALUES "
        sql += f"({p['seq']}, '{chapter}', '{title}', '{content}', {p['is_table']});\n"

    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(sql)

    print(f"\n[OK] 生成SQL: {output_path}")
    print(f"     共 {len(points)} 个知识点")

def main():
    base_dir = Path(r"C:\Users\xiaohei\Desktop\xiaohua")
    ref_dir = base_dir / "reference"

    # 生物 - 使用填空版
    print("="*60)
    print("提取生物知识点（填空版）")
    print("="*60)
    bio_blank = ref_dir / "生物资料" / "【填空】初中生物学核心知识点2025 填空版(1).docx"
    if bio_blank.exists():
        bio_points = extract_blanks_from_docx(bio_blank)
        generate_sql(bio_points, "biology_recite_points",
                     base_dir / "database" / "biology_recite_seed_new.sql")
    else:
        print(f"文件不存在: {bio_blank}")

    # 地理 - 使用填空版
    print("\n" + "="*60)
    print("提取地理知识点（填空版）")
    print("="*60)
    geo_blank = ref_dir / "地理资料" / "【填空】人教地理 全套2025(3).docx"
    if geo_blank.exists():
        geo_points = extract_blanks_from_docx(geo_blank)
        generate_sql(geo_points, "geography_recite_points",
                     base_dir / "database" / "geography_recite_seed_new.sql")
    else:
        print(f"文件不存在: {geo_blank}")

    # 政治 - 使用完整版（没有填空版）
    print("\n" + "="*60)
    print("提取政治知识点")
    print("="*60)
    pol_docx = ref_dir / "政治资料" / "中考道法最最最重点知识梳理2025 B站分享版.docx"
    if pol_docx.exists():
        pol_points = extract_blanks_from_docx(pol_docx)
        generate_sql(pol_points, "politics_recite_points",
                     base_dir / "database" / "politics_recite_seed_new.sql")
    else:
        print(f"文件不存在: {pol_docx}")

    print("\n" + "="*60)
    print("[OK] 全部完成！")
    print("="*60)
    print("\n下一步：")
    print("1. 检查生成的SQL文件: database/*_recite_seed_new.sql")
    print("2. 手动标注填空（将关键词用{答案}包起来）")
    print("3. 导入数据库: mysql -uroot -p xiaohua_class < database/xxx_seed_new.sql")

if __name__ == "__main__":
    main()
