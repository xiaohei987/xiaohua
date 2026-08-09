#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
从docx中提取红色文字作为填空答案标注
"""
import sys
import io
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

from pathlib import Path
from docx import Document
from docx.shared import RGBColor
import re

def extract_with_red_marks(docx_path):
    """提取文档，标注红色文字为{答案}"""
    doc = Document(docx_path)
    points = []
    seq = 1
    current_chapter = "未分类"

    for para in doc.paragraphs:
        text_parts = []

        # 遍历段落中的所有runs（带格式的文本片段）
        for run in para.runs:
            text = run.text
            if not text:
                continue

            # 检查字体颜色是否为红色
            try:
                color = run.font.color
                if color and color.rgb:
                    # RGB红色通常是 (255, 0, 0) 或接近红色
                    r, g, b = color.rgb
                    # 判断是否为红色（R值高，G和B值低）
                    if r > 200 and g < 100 and b < 100:
                        # 这是红色文字，标记为答案
                        text_parts.append('{' + text + '}')
                    else:
                        text_parts.append(text)
                else:
                    text_parts.append(text)
            except:
                text_parts.append(text)

        # 组合成完整段落
        full_text = ''.join(text_parts).strip()

        if not full_text or len(full_text) < 10:
            continue

        # 检测章节
        if re.match(r'^第[一二三四五六七八九十\d]+[单元课章节]', full_text):
            current_chapter = full_text
            print(f"章节: {current_chapter}")
            continue

        # 提取标题
        title_match = re.match(r'^(\d+[、.]?\s*)?([^：:。，]+)', full_text)
        if title_match:
            title = title_match.group(2).strip()[:40]
        else:
            title = full_text[:40]

        # 检测是否是表格
        is_table = 1 if ('|' in full_text or '\t' in full_text) else 0

        point = {
            'seq': seq,
            'chapter': current_chapter,
            'title': title,
            'content': full_text,
            'is_table': is_table
        }
        points.append(point)

        # 显示前几个示例
        if seq <= 10:
            preview = full_text[:80].replace('\n', ' ')
            blank_count = preview.count('{')
            print(f"  {seq}. [{blank_count}个填空] {title[:20]}: {preview}...")

        seq += 1

    return points

def generate_sql(points, table_name, output_path):
    """生成SQL"""
    sql = f"""-- {table_name} 背诵知识点（从docx红色标注提取）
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
    print(f"     共 {len(points)} 个知识点")

    # 统计填空数量
    total_blanks = sum(p['content'].count('{') for p in points)
    print(f"     共 {total_blanks} 个填空标记")

def main():
    base_dir = Path(r"C:\Users\xiaohei\Desktop\xiaohua")
    ref_dir = base_dir / "reference"

    # 生物 - 使用完整版（红色标注）
    print("="*60)
    print("提取生物知识点（红色标注版）")
    print("="*60)
    bio_docx = ref_dir / "生物资料" / "初中生物学核心知识点2025 B站分享版(1).docx"
    if bio_docx.exists():
        bio_points = extract_with_red_marks(bio_docx)
        if bio_points:
            generate_sql(bio_points, "biology_recite_points",
                         base_dir / "database" / "biology_recite_red.sql")

    # 地理 - 使用完整版（红色标注）
    print("\n" + "="*60)
    print("提取地理知识点（红色标注版）")
    print("="*60)
    geo_docx = ref_dir / "地理资料" / "旧版（24年前）人教地理2025 最终整合(3).docx"
    if geo_docx.exists():
        geo_points = extract_with_red_marks(geo_docx)
        if geo_points:
            generate_sql(geo_points, "geography_recite_points",
                         base_dir / "database" / "geography_recite_red.sql")

    # 政治 - 使用完整版（红色标注）
    print("\n" + "="*60)
    print("提取政治知识点（红色标注版）")
    print("="*60)
    pol_docx = ref_dir / "政治资料" / "中考道法最最最重点知识梳理2025 B站分享版.docx"
    if pol_docx.exists():
        pol_points = extract_with_red_marks(pol_docx)
        if pol_points:
            generate_sql(pol_points, "politics_recite_points",
                         base_dir / "database" / "politics_recite_red.sql")

    print("\n" + "="*60)
    print("[OK] 全部完成！")
    print("="*60)
    print("\n下一步：")
    print("1. 检查生成的SQL文件，验证填空标记")
    print("2. 导入数据库: mysql -uroot -p xiaohua_class < database/xxx_red.sql")
    print("3. 测试填空功能")

if __name__ == "__main__":
    main()
