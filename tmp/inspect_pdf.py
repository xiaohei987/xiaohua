import fitz
import os

pdf_dir = "C:/Users/xiaohei/Desktop/xiaohua/reference/试卷/数学/七年级下册/"
pdf_files = [
    "2026春季七年级数学期中试卷 .pdf",
    "七年级数学期中考试试卷 .pdf",
    "平面直角坐标系_全章素养达标训练A.pdf",
    "数学七年级下册_习题集_含图_最终版.pdf",
    "相交线与平行线_全章素养达标训练B.pdf",
]

for pdf_file in pdf_files:
    pdf_path = os.path.join(pdf_dir, pdf_file)
    doc = fitz.open(pdf_path)
    print(f"\n=== {pdf_file} ===")
    print(f"Pages: {len(doc)}")
    for page_num in range(min(3, len(doc))):
        page = doc.load_page(page_num)
        text = page.get_text()
        img_count = len(page.get_images())
        print(f"\n--- Page {page_num+1} (images: {img_count}) ---")
        print(text[:500])
        print("...")
    doc.close()
