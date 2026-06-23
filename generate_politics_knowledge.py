import json
import re

# 读取 politics_knowledge.dart 中的 contentJson 数据
# 格式: 'lessonId': PoliticsLessonMeta(lessonId: '...', title: '...', contentJson: '...')

def extract_lessons_from_dart(dart_path):
    with open(dart_path, 'r', encoding='utf-8') as f:
        content = f.read()

    lessons = []
    # 匹配 7b-politics 的条目块
    pattern = r"'((?:7b-politics-u\d+-s\d+)|(?:7b-politics))':\s*PoliticsLessonMeta\(\s*lessonId:\s*'([^']+)',\s*title:\s*'([^']+)',\s*description:\s*'[^']*',\s*contentJson:\s*'((?:[^'\\]|\\.)*)'"

    # 由于 contentJson 中有很多转义字符，我们用更简单的方法：
    # 找到所有 7b-politics 开头的 key，然后提取后面的 contentJson

    # 先找到所有 lesson 的位置
    lesson_keys = re.findall(r"'(7b-politics[^']*)':\s*PoliticsLessonMeta\(", content)

    for key in lesson_keys:
        # 找到这个key对应的块
        start = content.find(f"'{key}': PoliticsLessonMeta(")
        if start == -1:
            continue

        # 找到这个块的范围（到下一个同层级条目或结束）
        block_start = start
        # 找title
        title_match = re.search(r"title:\s*'([^']+)", content[block_start:block_start+500])
        if not title_match:
            continue
        title = title_match.group(1)

        # 找contentJson - 找到 contentJson: ' 然后开始，到对应的 ' 结束
        cj_match = re.search(r"contentJson:\s*'", content[block_start:])
        if not cj_match:
            continue

        cj_start = block_start + cj_match.end()
        # 找到闭合的 '，但要处理转义
        i = cj_start
        json_str = ''
        while i < len(content):
            if content[i] == '\\' and i + 1 < len(content):
                json_str += content[i+1]
                i += 2
            elif content[i] == "'":
                break
            else:
                json_str += content[i]
                i += 1

        try:
            data = json.loads(json_str)
            lessons.append({
                'lessonId': key,
                'title': title,
                'data': data
            })
        except json.JSONDecodeError as e:
            print(f"Parse error for {key}: {e}")

    return lessons

def generate_sql(lessons):
    sql_lines = []
    sql_lines.append("-- 政治七年级下册知识点（从 politics_knowledge.dart 提取）")
    sql_lines.append("USE xiaohua_class;")
    sql_lines.append("")

    book_id = 'politics-7b'
    total_points = 0
    all_points = []

    lesson_order = 0
    for lesson in lessons:
        if not lesson['lessonId'].startswith('7b-politics-u'):
            continue

        lesson_order += 1
        lesson_title = lesson['title']
        data = lesson['data']

        # 从 key_points 提取要点
        key_points = []
        concept_text = ""
        for section in data.get('sections', []):
            if section.get('type') == 'key_points':
                key_points = section.get('items', [])
            elif section.get('type') == 'concept':
                concept_text = section.get('content', '')

        point_order = 0

        # 如果 key_points 为空，从 concept 分段
        if not key_points and concept_text:
            # 按段落拆分
            paragraphs = [p.strip() for p in concept_text.split('\\n\\n') if p.strip()]
            for para in paragraphs:
                point_order += 1
                total_points += 1
                # 取前20字作为标题
                title = para[:30].strip()
                if len(title) > 20:
                    title = title[:20] + '...'
                all_points.append({
                    'lesson_order': lesson_order,
                    'lesson_title': lesson_title,
                    'point_order': point_order,
                    'title': title,
                    'content': para
                })
        else:
            for kp in key_points:
                point_order += 1
                total_points += 1
                # 要点本身就是简短的，作为标题和内容
                title = kp[:30].strip()
                if len(title) > 20:
                    title = title[:20] + '...'
                all_points.append({
                    'lesson_order': lesson_order,
                    'lesson_title': lesson_title,
                    'point_order': point_order,
                    'title': title,
                    'content': kp
                })

    # 插入 knowledge_books
    sql_lines.append(
        f"INSERT INTO knowledge_books (book_id, subject_id, grade_id, semester, title, source_pdf, total_points) "
        f"VALUES ('{book_id}', 'politics', '7', '下册', '道德与法治七年级下册', 'politics_knowledge.dart', {total_points}) "
        f"ON DUPLICATE KEY UPDATE title='道德与法治七年级下册', source_pdf='politics_knowledge.dart', total_points={total_points};"
    )

    for point in all_points:
        point_id = f"{book_id}-{point['lesson_order']}-{point['point_order']}"
        title = point['title'].replace("'", "''")
        content = point['content'].replace("'", "''")
        lesson_title = point['lesson_title'].replace("'", "''")

        # 简单提取关键词（从内容中找2-5字的词）
        keywords = []
        # 这里简化处理，用空关键词列表
        keywords_json = '[]'
        keyword_count = 0

        sql_lines.append(
            f"INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) "
            f"VALUES ('{point_id}', '{book_id}', {point['lesson_order']}, '{lesson_title}', "
            f"{point['point_order']}, '{title}', '{content}', "
            f"'{keywords_json}', {keyword_count}) "
            f"ON DUPLICATE KEY UPDATE title='{title}', content='{content}', "
            f"keywords='{keywords_json}', keyword_count={keyword_count};"
        )

    return '\n'.join(sql_lines)

def main():
    lessons = extract_lessons_from_dart('frontend/lib/data/politics/politics_knowledge.dart')
    print(f"提取了 {len(lessons)} 课")

    for lesson in lessons:
        print(f"  {lesson['lessonId']}: {lesson['title']}")
        data = lesson['data']
        for section in data.get('sections', []):
            if section.get('type') == 'key_points':
                print(f"    key_points: {len(section.get('items', []))} 条")

    sql = generate_sql(lessons)

    output_path = 'database/politics_knowledge_seed.sql'
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(sql)

    # 统计
    point_count = sql.count("INSERT INTO knowledge_points")
    print(f"\n完成！共 {len(lessons)} 课，生成 {point_count} 个知识点")
    print(f"SQL文件: {output_path}")

if __name__ == '__main__':
    main()
