#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
智能对比填空版和完整版，精确标注{答案}
基于文本相似度匹配
"""
import sys
import io
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

from pathlib import Path
from docx import Document
import re
from difflib import SequenceMatcher

def extract_all_text(docx_path):
    """提取文档所有文本为一个大字符串"""
    doc = Document(docx_path)
    text = []
    for para in doc.paragraphs:
        t = para.text.strip()
        if t:
            text.append(t)
    return '\n'.join(text)

def smart_mark_blanks(blank_text, full_text):
    """智能标注填空"""
    # 找出所有下划线区域
    pattern = r'_{2,}'
    matches = list(re.finditer(pattern, blank_text))

    if not matches:
        return blank_text

    result = blank_text
    offset = 0

    for match in matches:
        blank_start = match.start() + offset
        blank_end = match.end() + offset

        # 获取上下文（下划线前后各20个字符）
        context_before = result[max(0, blank_start-30):blank_start]
        context_after = result[blank_end:min(len(result), blank_end+30)]

        # 在完整版中查找相同的上下文
        try:
            # 清理上下文
            before_clean = context_before.strip()
            after_clean = context_after.strip()

            if not before_clean or not after_clean:
                # 如果上下文不够，跳过
                answer = '___'
            else:
                # 在完整版中定位
                before_idx = full_text.find(before_clean)
                if before_idx == -1:
                    answer = '___'
                else:
                    # 从这个位置往后找，直到找到后文
                    search_start = before_idx + len(before_clean)
                    after_idx = full_text.find(after_clean, search_start)

                    if after_idx > search_start:
                        # 提取答案
                        answer = full_text[search_start:after_idx].strip()
                        # 清理答案
                        answer = answer.strip('、。，；：！？\n\r\t ')
                        # 限制答案长度
                        if len(answer) > 30:
                            answer = '___'
                    else:
                        answer = '___'
        except Exception as e:
            answer = '___'

        # 替换
        replacement = '{' + answer + '}'
        result = result[:blank_start] + replacement + result[blank_end:]
        offset += len(replacement) - (blank_end - blank_start)

    return result

def process_with_smart_match(blank_docx, full_docx):
    """使用智能匹配处理"""
    print(f"读取填空版...")
    blank_text = extract_all_text(blank_docx)
    print(f"  长度: {len(blank_text)} 字符")

    print(f"读取完整版...")
    full_text = extract_all_text(full_docx)
    print(f"  长度: {len(full_text)} 字符")

    print(f"智能标注填空...")
    marked_text = smart_mark_blanks(blank_text, full_text)

    # 统计填空数量
    blank_count = len(re.findall(r'{[^}]+}', marked_text))
    print(f"  标注了 {blank_count} 个填空")

    # 分段并生成知识点
    lines = marked_text.split('\n')
    points = []
    seq = 1
    current_chapter = "未分类"

    for line in lines:
        line = line.strip()
        if not line or len(line) < 10:
            continue

        # 检测章节
        if re.match(r'^第[一二三四五六七八九十\d]+[单元课章节]', line):
            current_chapter = line
            continue

        # 提取标题
        title = line[:40].strip('REDACTED_TEST_PASSWORD90.、 ')

        point = {
            'seq': seq,
            'chapter': current_chapter,
            'title': title,
            'content': line,
            'is_table': 0
        }
        points.append(point)
        seq += 1

    return points

def generate_sql(points, table_name, output_path):
    """生成SQL"""
    sql = f"""-- {table_name} 背诵知识点（智能标注填空）
SET NAMES utf8mb4;

DELETE FROM {table_name};

"""
    for p in points:
        chapter = p['chapter'].replace("'", "''").replace('\\', '\\\\')
        title = p['title'].replace("'", "''").replace('\\', '\\\\')
        content = p['content'].replace("'", "''").replace('\\', '\\\\')
        content = re.sub(r'\s+', ' ', content).strip()

        sql += f"INSERT INTO {table_name} (seq, chapter, title, content, is_table) VALUES "
        sql += f"({p['seq']}, '{chapter}', '{title}', '{content}', {p['is_table']});\n"

    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(sql)

    print(f"\n[OK] 生成SQL: {output_path}")
    print(f"     共 {len(points)} 个知识点")

def main():
    base_dir = Path(r"C:\Users\xiaohei\Desktop\xiaohua")
    ref_dir = base_dir / "reference"

    # 生物
    print("="*60)
    print("处理生物")
    print("="*60)
    bio_blank = ref_dir / "生物资料" / "【填空】初中生物学核心知识点2025 填空版(1).docx"
    bio_full = ref_dir / "生物资料" / "初中生物学核心知识点2025 B站分享版(1).docx"

    if bio_blank.exists() and bio_full.exists():
        bio_points = process_with_smart_match(bio_blank, bio_full)
        generate_sql(bio_points, "biology_recite_points",
                     base_dir / "database" / "biology_recite_auto.sql")

    # 地理
    print("\n" + "="*60)
    print("处理地理")
    print("="*60)
    geo_blank = ref_dir / "地理资料" / "【填空】人教地理 全套2025(3).docx"
    geo_full = ref_dir / "地理资料" / "旧版（24年前）人教地理2025 最终整合(3).docx"

    if geo_blank.exists() and geo_full.exists():
        geo_points = process_with_smart_match(geo_blank, geo_full)
        generate_sql(geo_points, "geography_recite_points",
                     base_dir / "database" / "geography_recite_auto.sql")

    print("\n" + "="*60)
    print("[OK] 完成！")
    print("="*60)

if __name__ == "__main__":
    main()
