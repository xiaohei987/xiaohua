import fitz
import os

pdf_dir = "C:/Users/xiaohei/Desktop/xiaohua/reference/试卷/数学/七年级下册/"

# Inspect the large exercise book more thoroughly
pdf_path = os.path.join(pdf_dir, "数学七年级下册_习题集_含图_最终版.pdf")
doc = fitz.open(pdf_path)
print(f"Pages: {len(doc)}")

# Find answer section
for page_num in range(len(doc)):
    page = doc.load_page(page_num)
    text = page.get_text()
    if "参考答案" in text or ("答案" in text and page_num > 50):
        print(f"\n=== Possible answer start at page {page_num+1} ===")
        print(text[:800])
        print("...")
        if page_num > 80:
            break

doc.close()
