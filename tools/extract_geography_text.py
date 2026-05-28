"""Generate geography knowledge data, questions, and SQL from PDF extraction.
This script reads text from geography PDF pages and generates structured output files.
"""
import fitz
import json
import os
import sys
import io

sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

BASE = r'C:\Users\xiaohei\Desktop\Project\xiaohua'
PDF_7A = os.path.join(BASE, 'reference', '课本', '地理', '人教版·地理七年级上册.pdf')
PDF_7B = os.path.join(BASE, 'reference', '课本', '地理', '人教版·地理七年级下册.pdf')

# Lesson definitions: (lessonId, title, unitId, unitName, unitOrder, pages)
LESSONS_7A = [
    # Unit 1: 地球
    ('7a-geography-u1-s1', '地球的宇宙环境', '7a-geography-u1', '第一章 地球', 1, [5,6,7,8,9,10]),
    ('7a-geography-u1-s2', '地球与地球仪', '7a-geography-u1', '第一章 地球', 1, [11,12,13,14,15,16,17,18,19,20]),
    ('7a-geography-u1-s3', '地球的运动', '7a-geography-u1', '第一章 地球', 1, [21,22,23,24,25,26]),
    # Unit 2: 地图
    ('7a-geography-u2-s1', '地图的阅读', '7a-geography-u2', '第二章 地图', 2, [27,28,29,30,31]),
    ('7a-geography-u2-s2', '地形图的判读', '7a-geography-u2', '第二章 地图', 2, [32,33,34,35,36]),
    ('7a-geography-u2-s3', '地图的选择和应用', '7a-geography-u2', '第二章 地图', 2, [37,38,39,40]),
    # Unit 3: 陆地和海洋
    ('7a-geography-u3-s1', '大洲和大洋', '7a-geography-u3', '第三章 陆地和海洋', 3, [43,44,45,46,47,48,49,50,51]),
    ('7a-geography-u3-s2', '世界的地形', '7a-geography-u3', '第三章 陆地和海洋', 3, [52,53,54,55,56]),
    ('7a-geography-u3-s3', '海陆的变迁', '7a-geography-u3', '第三章 陆地和海洋', 3, [57,58,59,60,61,62,63,64]),
    # Unit 4: 天气与气候
    ('7a-geography-u4-s1', '多变的天气', '7a-geography-u4', '第四章 天气与气候', 4, [65,66,67,68,69,70,71]),
    ('7a-geography-u4-s2', '气温的变化与分布', '7a-geography-u4', '第四章 天气与气候', 4, [72,73,74,75,76,77,78]),
    ('7a-geography-u4-s3', '降水的变化与分布', '7a-geography-u4', '第四章 天气与气候', 4, [79,80,81,82,83]),
    ('7a-geography-u4-s4', '世界的气候', '7a-geography-u4', '第四章 天气与气候', 4, [84,85,86,87,88,89,90]),
    # Unit 5: 居民与文化
    ('7a-geography-u5-s1', '人口与人种', '7a-geography-u5', '第五章 居民与文化', 5, [91,92,93,94,95,96,97]),
    ('7a-geography-u5-s2', '城镇与乡村', '7a-geography-u5', '第五章 居民与文化', 5, [98,99,100,101,102]),
    ('7a-geography-u5-s3', '多样的文化', '7a-geography-u5', '第五章 居民与文化', 5, [103,104,105,106,107,108]),
    # Unit 6: 发展与合作
    ('7a-geography-u6-s1', '发展与合作', '7a-geography-u6', '第六章 发展与合作', 6, [109,110,111,112,113,114,115,116]),
]

LESSONS_7B = [
    # Unit 1: 亚洲
    ('7b-geography-u1-s1', '自然环境', '7b-geography-u1', '第七章 我们生活的大洲——亚洲', 1, [1,2,3,4,5,6,7,8,9,10,11]),
    ('7b-geography-u1-s2', '人文环境', '7b-geography-u1', '第七章 我们生活的大洲——亚洲', 1, [12,13,14,15,16,17,18]),
    # Unit 2: 邻近地区和国家
    ('7b-geography-u2-s1', '日本', '7b-geography-u2', '第八章 我们邻近的地区和国家', 2, [19,20,21,22,23,24,25,26,27,28,29]),
    ('7b-geography-u2-s2', '东南亚', '7b-geography-u2', '第八章 我们邻近的地区和国家', 2, [30,31,32,33,34,35,36,37]),
    ('7b-geography-u2-s3', '印度', '7b-geography-u2', '第八章 我们邻近的地区和国家', 2, [38,39,40,41,42,43,44,45]),
    ('7b-geography-u2-s4', '俄罗斯', '7b-geography-u2', '第八章 我们邻近的地区和国家', 2, [46,47,48,49,50,51,52,53,54]),
    # Unit 3: 东半球其他地区
    ('7b-geography-u3-s1', '西亚', '7b-geography-u3', '第九章 东半球其他的地区和国家', 3, [57,58,59,60,61,62,63,64,65]),
    ('7b-geography-u3-s2', '欧洲西部', '7b-geography-u3', '第九章 东半球其他的地区和国家', 3, [66,67,68,69,70,71,72,73]),
    ('7b-geography-u3-s3', '撒哈拉以南非洲', '7b-geography-u3', '第九章 东半球其他的地区和国家', 3, [74,75,76,77,78,79,80,81]),
    ('7b-geography-u3-s4', '澳大利亚', '7b-geography-u3', '第九章 东半球其他的地区和国家', 3, [82,83,84,85,86,87,88]),
    # Unit 4: 西半球的国家
    ('7b-geography-u4-s1', '美国', '7b-geography-u4', '第十章 西半球的国家', 4, [89,90,91,92,93,94,95,96,97]),
    ('7b-geography-u4-s2', '巴西', '7b-geography-u4', '第十章 西半球的国家', 4, [98,99,100,101,102,103,104,105,106]),
    # Unit 5: 极地地区
    ('7b-geography-u5-s1', '极地地区', '7b-geography-u5', '第十一章 极地地区', 5, [109,110,111,112,113,114,115,116,117]),
]

# Extract text for each lesson
def extract_lesson_texts(pdf_path, lessons):
    doc = fitz.open(pdf_path)
    results = {}
    for lesson_id, title, unit_id, unit_name, unit_order, pages in lessons:
        texts = []
        for p in pages:
            idx = p - 1
            if 0 <= idx < doc.page_count:
                texts.append(doc[idx].get_text())
        results[lesson_id] = '\n'.join(texts)
        print(f'  Extracted: {lesson_id} ({len(pages)} pages, {sum(len(t) for t in texts)} chars)')
    doc.close()
    return results

print('=== Extracting 7A texts ===')
texts_7a = extract_lesson_texts(PDF_7A, LESSONS_7A)

print('=== Extracting 7B texts ===')
texts_7b = extract_lesson_texts(PDF_7B, LESSONS_7B)

# Print extracted texts for review
print('\n\n========== FULL TEXT DUMP ==========\n')
for lid, text in {**texts_7a, **texts_7b}.items():
    print(f'\n===== {lid} =====')
    print(text[:3000])
    print('...' if len(text) > 3000 else '')
