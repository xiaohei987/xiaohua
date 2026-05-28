import fitz
import os

pdf_dir = "C:/Users/xiaohei/Desktop/xiaohua/reference/试卷/数学/七年级下册/"
pdf_path = os.path.join(pdf_dir, "数学七年级下册_习题集_含图_最终版.pdf")
doc = fitz.open(pdf_path)

# Look for "第二部分" or "参考答案" more carefully
for page_num in range(90, 110):
    page = doc.load_page(page_num)
    text = page.get_text()
    if "第二部分" in text or "参考答案" in text or ("答案" in text and "解析" in text):
        print(f"\n=== Page {page_num+1} ===")
        print(text[:1200])
        print("...")

doc.close()
