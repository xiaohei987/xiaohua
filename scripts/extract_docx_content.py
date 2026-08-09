#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
提取docx文档的内容结构，用于生成前端数据文件
"""
from pathlib import Path
from docx import Document
import json
import re

def extract_lessons_from_docx(docx_path):
    """从docx提取课程内容"""
    doc = Document(docx_path)

    print(f"\n处理文件: {docx_path.name}")
    print(f"段落总数: {len(doc.paragraphs)}")

    # 提取前100段看看结构
    for i, para in enumerate(doc.paragraphs[:100]):
        text = para.text.strip()
        if text:
            style = para.style.name if para.style else "Normal"
            print(f"{i:3d} [{style:20s}] {text[:80]}")

    return None

def main():
    base_dir = Path(r"C:\Users\xiaohei\Desktop\xiaohua\reference")

    # 处理生物
    biology_full = base_dir / "生物资料" / "初中生物学核心知识点2025 B站分享版(1).docx"
    biology_blank = base_dir / "生物资料" / "【填空】初中生物学核心知识点2025 填空版(1).docx"

    print("="*80)
    print("生物资料 - 完整版")
    print("="*80)
    extract_lessons_from_docx(biology_full)

    print("\n" + "="*80)
    print("生物资料 - 填空版")
    print("="*80)
    extract_lessons_from_docx(biology_blank)

    # 处理地理
    geography_full = base_dir / "地理资料" / "旧版（24年前）人教地理2025 最终整合(3).docx"
    geography_blank = base_dir / "地理资料" / "【填空】人教地理 全套2025(3).docx"

    print("\n" + "="*80)
    print("地理资料 - 完整版")
    print("="*80)
    extract_lessons_from_docx(geography_full)

    print("\n" + "="*80)
    print("地理资料 - 填空版")
    print("="*80)
    extract_lessons_from_docx(geography_blank)

    # 处理政治
    politics_full = base_dir / "政治资料" / "中考道法最最最重点知识梳理2025 B站分享版.docx"

    print("\n" + "="*80)
    print("政治资料")
    print("="*80)
    extract_lessons_from_docx(politics_full)

if __name__ == "__main__":
    main()
