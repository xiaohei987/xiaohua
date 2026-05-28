#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
PDF试卷扫描工具
用于分析PDF文件结构，提取元数据和图片，生成导入模板

用法:
    python pdf_scanner.py <pdf文件路径> [输出目录]
    
示例:
    python pdf_scanner.py "reference/课本/数学/人教版数学七年级上册.pdf" "output/math"
"""

import fitz  # PyMuPDF
import os
import sys
import json
from pathlib import Path
from datetime import datetime


def analyze_pdf(pdf_path, output_dir=None):
    """分析PDF文件，提取元数据和图片"""
    
    if not os.path.exists(pdf_path):
        print(f"错误: 文件不存在 {pdf_path}")
        return None
    
    pdf_path = Path(pdf_path)
    if output_dir is None:
        output_dir = pdf_path.parent / f"{pdf_path.stem}_analysis"
    else:
        output_dir = Path(output_dir)
    
    output_dir.mkdir(parents=True, exist_ok=True)
    images_dir = output_dir / "images"
    images_dir.mkdir(exist_ok=True)
    
    print(f"正在分析: {pdf_path}")
    print(f"输出目录: {output_dir}")
    
    doc = fitz.open(pdf_path)
    
    # 基础信息
    info = {
        "filename": pdf_path.name,
        "file_size_mb": round(os.path.getsize(pdf_path) / (1024 * 1024), 2),
        "total_pages": len(doc),
        "metadata": {
            "title": doc.metadata.get("title", ""),
            "author": doc.metadata.get("author", ""),
            "subject": doc.metadata.get("subject", ""),
            "creator": doc.metadata.get("creator", ""),
        },
        "pages": [],
        "total_images": 0,
        "extracted_images": []
    }
    
    # 分析每一页
    for page_num in range(len(doc)):
        page = doc[page_num]
        text = page.get_text()
        images = page.get_images()
        
        page_info = {
            "page_number": page_num + 1,
            "text_length": len(text),
            "has_text": len(text.strip()) > 0,
            "image_count": len(images),
            "text_preview": text[:200].replace('\n', ' ') if text else ""
        }
        
        info["pages"].append(page_info)
        info["total_images"] += len(images)
        
        # 提取图片
        for img_index, img in enumerate(images):
            xref = img[0]
            try:
                pix = fitz.Pixmap(doc, xref)
                if pix.n > 4:  # CMYK: convert to RGB
                    pix = fitz.Pixmap(fitz.csRGB, pix)
                
                img_filename = f"page{page_num+1}_img{img_index+1}.png"
                img_path = images_dir / img_filename
                pix.save(str(img_path))
                pix = None
                
                info["extracted_images"].append({
                    "page": page_num + 1,
                    "filename": img_filename,
                    "path": str(img_path.relative_to(output_dir))
                })
                
            except Exception as e:
                print(f"  警告: 无法提取第{page_num+1}页图片{img_index+1}: {e}")
    
    doc.close()
    
    # 保存分析报告
    report_path = output_dir / "report.json"
    with open(report_path, 'w', encoding='utf-8') as f:
        json.dump(info, f, ensure_ascii=False, indent=2)
    
    # 生成文本预览
    text_preview_path = output_dir / "text_preview.txt"
    with open(text_preview_path, 'w', encoding='utf-8') as f:
        f.write(f"PDF文件: {pdf_path.name}\n")
        f.write(f"总页数: {info['total_pages']}\n")
        f.write(f"总图片数: {info['total_images']}\n")
        f.write("=" * 80 + "\n\n")
        
        for page in info["pages"]:
            if page["has_text"]:
                f.write(f"--- 第{page['page_number']}页 ---\n")
                f.write(page["text_preview"][:500] + "\n\n")
    
    print(f"\n分析完成!")
    print(f"  总页数: {info['total_pages']}")
    print(f"  总图片数: {info['total_images']}")
    print(f"  报告保存: {report_path}")
    print(f"  图片保存: {images_dir}")
    
    return info


def batch_analyze(pdf_dir, output_base_dir="pdf_analysis"):
    """批量分析目录下的所有PDF文件"""
    
    pdf_dir = Path(pdf_dir)
    output_base_dir = Path(output_base_dir)
    output_base_dir.mkdir(exist_ok=True)
    
    pdf_files = list(pdf_dir.rglob("*.pdf"))
    print(f"找到 {len(pdf_files)} 个PDF文件\n")
    
    results = []
    for pdf_file in pdf_files:
        rel_path = pdf_file.relative_to(pdf_dir)
        output_dir = output_base_dir / rel_path.parent / pdf_file.stem
        
        try:
            info = analyze_pdf(pdf_file, output_dir)
            if info:
                results.append({
                    "path": str(rel_path),
                    "info": info
                })
        except Exception as e:
            print(f"错误分析 {pdf_file}: {e}")
    
    # 保存汇总报告
    summary_path = output_base_dir / "summary.json"
    with open(summary_path, 'w', encoding='utf-8') as f:
        json.dump(results, f, ensure_ascii=False, indent=2)
    
    print(f"\n批量分析完成! 汇总报告: {summary_path}")
    return results


def generate_import_template(subject_id, grade_id, semester, paper_type=1, output_file=None):
    """生成数据导入模板JSON"""
    
    template = {
        "paper": {
            "paper_id": f"exam-{subject_id}-{grade_id}-{semester}-001",
            "subject_id": subject_id,
            "grade_id": grade_id,
            "semester": semester,
            "paper_type": paper_type,
            "title": f"{get_subject_name(subject_id)}{grade_id}年级{semester}测试卷",
            "source_pdf": "",
            "description": f"{get_subject_name(subject_id)}测试卷",
            "total_questions": 0,
            "total_score": 100,
            "time_limit": 60,
            "difficulty": 2,
            "status": 1
        },
        "questions": [
            {
                "question_id": f"exam-{subject_id}-{grade_id}-{semester}-001-q01",
                "paper_id": f"exam-{subject_id}-{grade_id}-{semester}-001",
                "question_type": 1,
                "question_order": 1,
                "content": "题目内容",
                "options": ["选项A", "选项B", "选项C", "选项D"],
                "correct_answer": "A",
                "explanation": "解析",
                "score": 5,
                "knowledge_point": "知识点",
                "has_image": 0,
                "image_urls": []
            }
        ]
    }
    
    if output_file:
        with open(output_file, 'w', encoding='utf-8') as f:
            json.dump(template, f, ensure_ascii=False, indent=2)
        print(f"模板已保存: {output_file}")
    
    return template


def get_subject_name(subject_id):
    """获取学科名称"""
    subjects = {
        "chinese": "语文",
        "math": "数学",
        "english": "英语",
        "history": "历史",
        "geography": "地理",
        "politics": "政治",
        "biology": "生物",
        "physics": "物理"
    }
    return subjects.get(subject_id, subject_id)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("用法:")
        print("  python pdf_scanner.py <pdf文件路径> [输出目录]")
        print("  python pdf_scanner.py --batch <pdf目录> [输出目录]")
        print("  python pdf_scanner.py --template <学科ID> <年级> <学期> [输出文件]")
        print("\n示例:")
        print('  python pdf_scanner.py "math.pdf" "output/math"')
        print('  python pdf_scanner.py --batch "reference/课本" "pdf_analysis"')
        print('  python pdf_scanner.py --template math 7 上册 math_template.json')
        sys.exit(1)
    
    command = sys.argv[1]
    
    if command == "--batch":
        pdf_dir = sys.argv[2]
        output_dir = sys.argv[3] if len(sys.argv) > 3 else "pdf_analysis"
        batch_analyze(pdf_dir, output_dir)
    
    elif command == "--template":
        subject_id = sys.argv[2]
        grade_id = sys.argv[3]
        semester = sys.argv[4]
        output_file = sys.argv[5] if len(sys.argv) > 5 else f"{subject_id}_template.json"
        generate_import_template(subject_id, grade_id, semester, output_file=output_file)
    
    else:
        pdf_path = sys.argv[1]
        output_dir = sys.argv[2] if len(sys.argv) > 2 else None
        analyze_pdf(pdf_path, output_dir)
