import fitz
import os

pdf_dir = "C:/Users/xiaohei/Desktop/xiaohua/reference/试卷/数学/七年级下册/"

# Look at pages from 习题集 that have "计算" or "解方程" etc.
pdf_path = os.path.join(pdf_dir, "数学七年级下册_习题集_含图_最终版.pdf")
doc = fitz.open(pdf_path)

# Find pages with computation keywords but no images
for page_num in range(len(doc)):
    page = doc.load_page(page_num)
    if len(page.get_images()) > 0:
        continue
    text = page.get_text()
    if "计算" in text or "解方程" in text or "化简" in text or "求值" in text or "解不等式" in text:
        # Check if it's a real problem page (not just explanation)
        lines = text.split('\n')
        for line in lines:
            line = line.strip()
            if "计算：" in line or "解方程：" in line or "化简：" in line or "求值：" in line or "解不等式：" in line:
                print(f"\n=== Page {page_num+1} ===")
                print(text)
                print("="*60)
                break

doc.close()
