#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
将docx文档转换为PDF和图片
用于生物、地理、政治资料的处理
"""
import os
import sys
from pathlib import Path
from docx import Document
from pdf2image import convert_from_path
import subprocess

def docx_to_pdf_word(docx_path, pdf_path):
    """使用Microsoft Word COM对象转换（仅Windows）"""
    try:
        import win32com.client
        word = win32com.client.Dispatch("Word.Application")
        word.Visible = False
        doc = word.Documents.Open(str(Path(docx_path).absolute()))
        doc.SaveAs(str(Path(pdf_path).absolute()), FileFormat=17)  # 17 = PDF格式
        doc.Close()
        word.Quit()
        return True
    except Exception as e:
        print(f"Word COM转换失败: {e}")
        return False

def pdf_to_images(pdf_path, output_dir, prefix):
    """将PDF转换为图片"""
    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    print(f"正在转换PDF为图片: {pdf_path}")
    images = convert_from_path(pdf_path, dpi=150)

    image_paths = []
    for i, image in enumerate(images, start=1):
        image_path = output_dir / f"{prefix}_p{i:03d}.png"
        image.save(image_path, 'PNG')
        image_paths.append(image_path)
        print(f"  生成图片 {i}/{len(images)}: {image_path.name}")

    return image_paths

def process_subject(subject_name, docx_files, reference_dir, output_base):
    """处理一个科目的所有文档"""
    print(f"\n{'='*60}")
    print(f"处理科目: {subject_name}")
    print(f"{'='*60}")

    for docx_file in docx_files:
        docx_path = reference_dir / docx_file
        if not docx_path.exists():
            print(f"文件不存在: {docx_path}")
            continue

        # 确定输出目录和前缀
        is_blank = "填空" in docx_file or "挖空" in docx_file
        version_type = "blank" if is_blank else "full"

        pdf_name = docx_path.stem + ".pdf"
        pdf_path = reference_dir / "images" / pdf_name
        pdf_path.parent.mkdir(parents=True, exist_ok=True)

        # 转换为PDF
        print(f"\n处理文件: {docx_file}")
        if not pdf_path.exists():
            print(f"转换docx -> PDF: {pdf_path}")
            if not docx_to_pdf_word(docx_path, pdf_path):
                print(f"  跳过此文件（需要安装Microsoft Word）")
                continue
        else:
            print(f"PDF已存在: {pdf_path}")

        # 转换为图片
        image_dir = output_base / f"{subject_name}_pages" / version_type
        prefix = f"{subject_name}_{version_type}"
        pdf_to_images(pdf_path, image_dir, prefix)

def main():
    # 基础路径
    base_dir = Path(r"C:\Users\xiaohei\Desktop\xiaohua")
    reference_dir = base_dir / "reference"
    backend_static = base_dir / "backend" / "src" / "main" / "resources" / "static"

    # 三个科目的资料文件
    subjects = {
        "biology": {
            "dir": reference_dir / "生物资料",
            "files": [
                "初中生物学核心知识点2025 B站分享版(1).docx",
                "【填空】初中生物学核心知识点2025 填空版(1).docx"
            ]
        },
        "geography": {
            "dir": reference_dir / "地理资料",
            "files": [
                "旧版（24年前）人教地理2025 最终整合(3).docx",
                "【填空】人教地理 全套2025(3).docx"
            ]
        },
        "politics": {
            "dir": reference_dir / "政治资料",
            "files": [
                "中考道法最最最重点知识梳理2025 B站分享版.docx"
            ]
        }
    }

    # 处理每个科目
    for subject_name, config in subjects.items():
        process_subject(
            subject_name,
            config["files"],
            config["dir"],
            backend_static
        )

    print(f"\n{'='*60}")
    print("所有转换完成！")
    print(f"{'='*60}")

if __name__ == "__main__":
    main()
