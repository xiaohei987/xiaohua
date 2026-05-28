import fitz
import os

pdf_dir = "C:/Users/xiaohei/Desktop/xiaohua/reference/试卷/数学/七年级下册/"
pdf_path = os.path.join(pdf_dir, "数学七年级下册_习题集_含图_最终版.pdf")
doc = fitz.open(pdf_path)

# Search for answer section keywords
keywords = ["第二部分", "参考答案", "答案", "解析", "解："]
for page_num in range(len(doc)):
    page = doc.load_page(page_num)
    text = page.get_text()
    if "第二部分" in text or "参考答案" in text:
        print(f"\n=== Page {page_num+1} ===")
        print(text[:1500])
        print("...")
        break
    # Also check for high density of "解：" which indicates answer section
    jie_count = text.count("解：")
    if jie_count >= 3 and page_num > 80:
        print(f"\n=== Page {page_num+1} (解： count={jie_count}) ===")
        print(text[:1500])
        print("...")

doc.close()
