import fitz
import os

pdf_dir = "C:/Users/xiaohei/Desktop/xiaohua/reference/试卷/数学/七年级下册/"

# Look at ALL pages of a smaller PDF to find computation problems
pdf_path = os.path.join(pdf_dir, "平面直角坐标系_全章素养达标训练A.pdf")
doc = fitz.open(pdf_path)
print(f"=== {pdf_path} ===")
for page_num in range(len(doc)):
    page = doc.load_page(page_num)
    text = page.get_text()
    img_count = len(page.get_images())
    print(f"\n--- Page {page_num+1} (images: {img_count}) ---")
    print(text)
    print("="*50)
doc.close()
