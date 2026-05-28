import fitz
import os

pdf_dir = "C:/Users/xiaohei/Desktop/xiaohua/reference/试卷/数学/七年级下册/"
pdf_path = os.path.join(pdf_dir, "数学七年级下册_习题集_含图_最终版.pdf")
doc = fitz.open(pdf_path)

# Look at some sample pages from different sections
sample_pages = [10, 30, 50, 70, 100, 120, 140, 160]
for page_num in sample_pages:
    if page_num < len(doc):
        page = doc.load_page(page_num)
        text = page.get_text()
        img_count = len(page.get_images())
        print(f"\n=== Page {page_num+1} (images: {img_count}) ===")
        print(text[:800])
        print("...")

doc.close()
