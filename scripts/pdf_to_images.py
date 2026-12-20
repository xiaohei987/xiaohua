#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
PDF转图片工具 - 用于地理、生物、政治资料
使用方法：python pdf_to_images.py <pdf文件路径> <科目> <课程ID>

示例：
  python pdf_to_images.py "生物_完整版.pdf" biology 7a-biology-u1-s1
"""

import sys
import os
from pathlib import Path
from PIL import Image
import io

def pdf_to_images_simple(pdf_path, output_dir, lesson_id):
    """
    使用pypdf或其他方式提取PDF页面为图片
    如果环境不支持，请使用在线工具或Adobe Acrobat
    """
    try:
        # 尝试使用pdf2image（需要poppler）
        from pdf2image import convert_from_path

        print(f"正在转换PDF: {pdf_path}")
        images = convert_from_path(pdf_path, dpi=150)

        output_dir = Path(output_dir)
        output_dir.mkdir(parents=True, exist_ok=True)

        image_paths = []
        for i, image in enumerate(images, start=1):
            image_path = output_dir / f"{lesson_id}_p{i:03d}.jpg"
            # 转换为RGB模式并保存为JPG
            if image.mode != 'RGB':
                image = image.convert('RGB')
            image.save(image_path, 'JPEG', quality=85, optimize=True)
            image_paths.append(image_path)
            print(f"  生成图片 {i}/{len(images)}: {image_path.name}")

        return image_paths
    except ImportError:
        print("错误: 未安装pdf2image库或poppler工具")
        print("\n解决方案：")
        print("1. 安装pdf2image: pip install pdf2image")
        print("2. 下载poppler: https://github.com/oschwartz10612/poppler-windows/releases")
        print("3. 或使用在线工具: https://www.ilovepdf.com/pdf_to_jpg")
        return None
    except Exception as e:
        print(f"错误: {e}")
        return None

def main():
    if len(sys.argv) < 4:
        print(__doc__)
        sys.exit(1)

    pdf_path = Path(sys.argv[1])
    subject = sys.argv[2]  # biology, geography, politics
    lesson_id = sys.argv[3]  # 例如: 7a-biology-u1-s1

    if not pdf_path.exists():
        print(f"错误: PDF文件不存在: {pdf_path}")
        sys.exit(1)

    # 输出目录
    base_dir = Path(__file__).parent.parent
    output_dir = base_dir / "backend" / "src" / "main" / "resources" / "static" / f"{subject}_pages"

    result = pdf_to_images_simple(pdf_path, output_dir, lesson_id)

    if result:
        print(f"\n✅ 成功！共生成 {len(result)} 张图片")
        print(f"输出目录: {output_dir}")
        print(f"\n下一步：更新 src/frontend/lib/data/{subject}/page_map_{subject}.dart")
        print(f"将以下内容添加到映射中：")
        print(f"  '{lesson_id}': [{', '.join(str(i) for i in range(1, len(result)+1))}],")
    else:
        print("\n❌ 转换失败")
        print("\n手动转换步骤：")
        print("1. 使用Microsoft Word打开docx文件")
        print("2. 文件 → 另存为 → PDF")
        print("3. 使用在线工具将PDF转为图片: https://www.ilovepdf.com/pdf_to_jpg")
        print("4. 下载图片并重命名为: {lesson_id}_p001.jpg, {lesson_id}_p002.jpg ...")
        print(f"5. 复制到: {output_dir}")

if __name__ == "__main__":
    main()
