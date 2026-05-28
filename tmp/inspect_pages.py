# -*- coding: utf-8 -*-
import fitz
import sys
sys.stdout.reconfigure(encoding='utf-8')

pdf_path = "reference/试卷/数学/七年级上册/七年级上册数学PPT题目答案汇总_完整版.pdf"
doc = fitz.open(pdf_path)

# 查看几个可能有计算题的页面
pages_to_check = [55, 56, 64, 65, 74, 75, 76, 79, 80, 86, 87, 88, 103, 104, 191, 192, 193, 243, 244, 245]

for p in pages_to_check:
    if p >= doc.page_count:
        continue
    page = doc[p]
    text = page.get_text()
    images = page.get_images()
    print(f"\n{'='*60}")
    print(f"Page {p+1} (images: {len(images)})")
    print(f"{'='*60}")
    print(text[:1500])
    print("...")

doc.close()
