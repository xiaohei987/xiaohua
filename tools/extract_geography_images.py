"""Extract geography textbook page images from PDFs with correct page numbers.
PDF page = textbook page + 5 (2 covers + 1 copyright + 2 TOC).
"""
import fitz
import os
import sys
import io

sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

BASE = r'C:\Users\xiaohei\Desktop\Project\xiaohua'
PDF_DIR = os.path.join(BASE, 'reference', '课本', '地理')
OUT_DIR = os.path.join(BASE, 'backend', 'src', 'main', 'resources', 'static', 'geography_pages')

# Correct PDF page ranges (1-indexed PDF page numbers)
PAGE_MAP_7A = {
    '7a-geography-u1-s1': [10, 11, 12, 13, 14, 15],
    '7a-geography-u1-s2': [16, 17, 18, 19, 20, 21, 22, 23, 24, 25],
    '7a-geography-u1-s3': [26, 27, 28, 29, 30, 31],
    '7a-geography-u2-s1': [32, 33, 34, 35, 36],
    '7a-geography-u2-s2': [37, 38, 39, 40, 41],
    '7a-geography-u2-s3': [42, 43, 44, 45],
    '7a-geography-u3-s1': [48, 49, 50, 51, 52, 53, 54, 55, 56],
    '7a-geography-u3-s2': [57, 58, 59, 60, 61],
    '7a-geography-u3-s3': [62, 63, 64, 65, 66, 67, 68, 69],
    '7a-geography-u4-s1': [70, 71, 72, 73, 74, 75, 76],
    '7a-geography-u4-s2': [77, 78, 79, 80, 81, 82, 83],
    '7a-geography-u4-s3': [84, 85, 86, 87, 88],
    '7a-geography-u4-s4': [89, 90, 91, 92, 93, 94, 95],
    '7a-geography-u5-s1': [96, 97, 98, 99, 100, 101, 102],
    '7a-geography-u5-s2': [103, 104, 105, 106, 107],
    '7a-geography-u5-s3': [108, 109, 110, 111, 112, 113],
    '7a-geography-u6-s1': [114, 115, 116, 117, 118, 119, 120, 121],
}

PAGE_MAP_7B = {
    '7b-geography-u1-s1': [6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16],
    '7b-geography-u1-s2': [17, 18, 19, 20, 21, 22, 23],
    '7b-geography-u2-s1': [24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34],
    '7b-geography-u2-s2': [35, 36, 37, 38, 39, 40, 41, 42],
    '7b-geography-u2-s3': [43, 44, 45, 46, 47, 48, 49, 50],
    '7b-geography-u2-s4': [51, 52, 53, 54, 55, 56, 57, 58, 59],
    '7b-geography-u3-s1': [62, 63, 64, 65, 66, 67, 68, 69, 70],
    '7b-geography-u3-s2': [71, 72, 73, 74, 75, 76, 77, 78],
    '7b-geography-u3-s3': [79, 80, 81, 82, 83, 84, 85, 86],
    '7b-geography-u3-s4': [87, 88, 89, 90, 91, 92, 93],
    '7b-geography-u4-s1': [94, 95, 96, 97, 98, 99, 100, 101, 102],
    '7b-geography-u4-s2': [103, 104, 105, 106, 107, 108, 109, 110, 111],
    '7b-geography-u5-s1': [114, 115, 116, 117, 118, 119, 120, 121, 122],
}

os.makedirs(OUT_DIR, exist_ok=True)

def extract_images(pdf_path, page_map):
    doc = fitz.open(pdf_path)
    total = sum(len(v) for v in page_map.values())
    done = 0
    for lesson_id, pages in page_map.items():
        for pnum in pages:
            page_idx = pnum - 1
            if page_idx < 0 or page_idx >= doc.page_count:
                print(f'  SKIP {lesson_id} page {pnum} (out of range, max {doc.page_count})')
                continue
            out_name = f'{lesson_id}_p{pnum:03d}.jpg'
            out_path = os.path.join(OUT_DIR, out_name)
            page = doc[page_idx]
            pix = page.get_pixmap(dpi=200)
            pix.save(out_path)
            done += 1
            if done % 20 == 0:
                print(f'  Progress: {done}/{total}')
    doc.close()
    print(f'  Done: {done}/{total} pages')

def clean_old_images():
    """Remove old incorrectly-named images."""
    import glob
    count = 0
    for f in glob.glob(os.path.join(OUT_DIR, '*.jpg')):
        os.remove(f)
        count += 1
    print(f'  Removed {count} old images')

print('=== Cleaning old images ===')
clean_old_images()

print('=== Extracting 7A ===')
extract_images(os.path.join(PDF_DIR, '人教版·地理七年级上册.pdf'), PAGE_MAP_7A)

print('=== Extracting 7B ===')
extract_images(os.path.join(PDF_DIR, '人教版·地理七年级下册.pdf'), PAGE_MAP_7B)

print('All images re-extracted with correct page numbers!')
