#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
从docx文档提取背诵知识点
支持生物、地理、政治三科
"""
import sys
from pathlib import Path
from docx import Document
import re
import json

def extract_biology_points(docx_path):
    """提取生物知识点"""
    doc = Document(docx_path)
    points = []
    seq = 1
    current_chapter = ""

    for para in doc.paragraphs:
        text = para.text.strip()
        if not text:
            continue

        # 检测章节标题
        if re.match(r'^第[一二三四五六七八九十]+单元', text):
            current_chapter = text
            print(f"章节: {current_chapter}")
            continue

        # 检测知识点（通常是数字开头或特定格式）
        if text and len(text) > 10:
            # 提取知识点
            # 查找可能的标题（冒号前的内容）
            if '：' in text or ':' in text:
                parts = re.split('[：:]', text, 1)
                title = parts[0].strip()
                content = parts[1].strip() if len(parts) > 1 else text
            else:
                # 提取前几个词作为标题
                words = text.split('。')[0][:20]
                title = words
                content = text

            # 标记填空（假设需要记忆的关键词）
            # 这里需要人工或AI标注，暂时保留原文

            point = {
                'seq': seq,
                'chapter': current_chapter or '未分类',
                'title': title,
                'content': content,
                'is_table': 0
            }
            points.append(point)
            seq += 1

            if seq <= 5:
                print(f"  {seq}. {title}: {content[:50]}...")

    return points

def extract_geography_points(docx_path):
    """提取地理知识点"""
    doc = Document(docx_path)
    points = []
    seq = 1
    current_chapter = "世界地理"

    for para in doc.paragraphs:
        text = para.text.strip()
        if not text or len(text) < 10:
            continue

        # 检测编号的知识点
        match = re.match(r'^(\d+)[、．.]', text)
        if match:
            # 提取标题和内容
            rest = text[len(match.group(0)):].strip()
            if '，' in rest or '。' in rest:
                title = rest.split('，')[0].split('。')[0][:30]
            else:
                title = rest[:30]

            point = {
                'seq': seq,
                'chapter': current_chapter,
                'title': title,
                'content': rest,
                'is_table': 0
            }
            points.append(point)
            seq += 1

            if seq <= 5:
                print(f"  {seq}. {title}: {rest[:50]}...")

    return points

def extract_politics_points(docx_path):
    """提取政治知识点"""
    doc = Document(docx_path)
    points = []
    seq = 1
    current_chapter = ""

    for para in doc.paragraphs:
        text = para.text.strip()
        if not text:
            continue

        # 检测课号
        if re.match(r'^第\d+课', text):
            current_chapter = text
            print(f"章节: {current_chapter}")
            continue

        # 提取知识点
        if len(text) > 15 and ('：' in text or ':' in text):
            parts = re.split('[：:]', text, 1)
            title = parts[0].strip()
            content = parts[1].strip() if len(parts) > 1 else text

            point = {
                'seq': seq,
                'chapter': current_chapter or '未分类',
                'title': title,
                'content': content,
                'is_table': 0
            }
            points.append(point)
            seq += 1

            if seq <= 5:
                print(f"  {seq}. {title}: {content[:50]}...")

    return points

def generate_sql(points, table_name, output_path):
    """生成SQL插入语句"""
    sql = f"""-- {table_name} 背诵知识点（从最新docx提取）
SET NAMES utf8mb4;

DELETE FROM {table_name};

"""

    for p in points:
        # 转义SQL字符串
        chapter = p['chapter'].replace("'", "''")
        title = p['title'].replace("'", "''")
        content = p['content'].replace("'", "''")

        sql += f"INSERT INTO {table_name} (seq, chapter, title, content, is_table) VALUES "
        sql += f"({p['seq']}, '{chapter}', '{title}', '{content}', {p['is_table']});\n"

    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(sql)

    print(f"\n✅ 生成SQL: {output_path}")
    print(f"   共 {len(points)} 个知识点")

def main():
    base_dir = Path(r"C:\Users\xiaohei\Desktop\xiaohua")
    ref_dir = base_dir / "reference"

    # 生物
    print("="*60)
    print("提取生物知识点")
    print("="*60)
    bio_docx = ref_dir / "生物资料" / "初中生物学核心知识点2025 B站分享版(1).docx"
    bio_points = extract_biology_points(bio_docx)
    generate_sql(bio_points, "biology_recite_points",
                 base_dir / "database" / "biology_recite_seed_new.sql")

    # 地理
    print("\n" + "="*60)
    print("提取地理知识点")
    print("="*60)
    geo_docx = ref_dir / "地理资料" / "旧版（24年前）人教地理2025 最终整合(3).docx"
    geo_points = extract_geography_points(geo_docx)
    generate_sql(geo_points, "geography_recite_points",
                 base_dir / "database" / "geography_recite_seed_new.sql")

    # 政治
    print("\n" + "="*60)
    print("提取政治知识点")
    print("="*60)
    pol_docx = ref_dir / "政治资料" / "中考道法最最最重点知识梳理2025 B站分享版.docx"
    pol_points = extract_politics_points(pol_docx)
    generate_sql(pol_points, "politics_recite_points",
                 base_dir / "database" / "politics_recite_seed_new.sql")

    print("\n" + "="*60)
    print("✅ 全部完成！")
    print("="*60)
    print("\n下一步：")
    print("1. 检查生成的SQL文件")
    print("2. 手动标注填空（将关键词用{答案}包起来）")
    print("3. 导入数据库")

if __name__ == "__main__":
    main()
