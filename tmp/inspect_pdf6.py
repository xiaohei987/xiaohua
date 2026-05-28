import fitz
import os

pdf_dir = "C:/Users/xiaohei/Desktop/xiaohua/reference/试卷/数学/七年级下册/"
pdf_path = os.path.join(pdf_dir, "数学七年级下册_习题集_含图_最终版.pdf")
doc = fitz.open(pdf_path)

# Search every 10 pages for answer section
for page_num in range(0, len(doc), 5):
    page = doc.load_page(page_num)
    text = page.get_text()
    if "第二部分" in text or "参考答案" in text or "答案与解析" in text:
        print(f"\n=== Page {page_num+1} ===")
        print(text[:1500])
        print("...")
        break

# Also look at pages with high "解：" density
print("\n=== Searching for high '解：' density ===")
for page_num in range(len(doc)):
    page = doc.load_page(page_num)
    text = page.get_text()
    jie_count = text.count("解：")
    if jie_count >= 5:
        print(f"Page {page_num+1}: {jie_count} occurrences of '解：'")

doc.close()
