import fitz
import os

pdf_dir = "C:/Users/xiaohei/Desktop/xiaohua/reference/试卷/数学/七年级下册/"
pdf_path = os.path.join(pdf_dir, "数学七年级下册_习题集_含图_最终版.pdf")
doc = fitz.open(pdf_path)

# Look at pages around 52, 54, 100, 102 etc. for actual computation problems
for page_num in [52, 53, 54, 100, 101, 102, 103, 104, 105]:
    if page_num < len(doc):
        page = doc.load_page(page_num)
        if len(page.get_images()) > 0:
            continue
        text = page.get_text()
        print(f"\n=== Page {page_num+1} ===")
        print(text)
        print("="*60)

doc.close()
