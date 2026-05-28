import fitz
import os
import re

pdf_dir = "C:/Users/xiaohei/Desktop/xiaohua/reference/试卷/数学/七年级下册/"

# Look at a page from each PDF to understand text structure better
for pdf_file in ["2026春季七年级数学期中试卷 .pdf", "七年级数学期中考试试卷 .pdf", "平面直角坐标系_全章素养达标训练A.pdf"]:
    pdf_path = os.path.join(pdf_dir, pdf_file)
    doc = fitz.open(pdf_path)
    print(f"\n=== {pdf_file} ===")
    for page_num in range(len(doc)):
        page = doc.load_page(page_num)
        if len(page.get_images()) > 0:
            continue
        text = page.get_text()
        if "计算" in text or "解方程" in text or "化简" in text or "求值" in text or "解不等式" in text:
            print(f"\n--- Page {page_num+1} ---")
            # Find lines with computation keywords
            lines = text.split('\n')
            for i, line in enumerate(lines):
                if "计算" in line or "解方程" in line or "化简" in line or "求值" in line or "解不等式" in line:
                    # Print context
                    start = max(0, i-3)
                    end = min(len(lines), i+5)
                    context = '\n'.join(lines[start:end])
                    print(context)
                    print("---")
            break
    doc.close()
