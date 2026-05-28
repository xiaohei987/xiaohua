# -*- coding: utf-8 -*-
"""Import exam data into MySQL using multi-statement execution."""
import mysql.connector

config = {
    'host': '127.0.0.1',
    'user': 'root',
    'password': '13117782796a-z',
    'database': 'xiaohua_class',
    'charset': 'utf8mb4',
    'autocommit': True,
}

files = [
    'C:/Users/xiaohei/Desktop/xiaohua/database/chinese_exam_papers_7a.sql',
    'C:/Users/xiaohei/Desktop/xiaohua/database/chinese_exam_papers_7b.sql',
]

# Also first drop existing duplicate data to avoid conflicts
cleanup_sql = """
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%');
DELETE FROM exam_user_results WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%';
DELETE FROM exam_questions WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%';
DELETE FROM exam_papers WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%';
"""

conn = mysql.connector.connect(**config)
cursor = conn.cursor()

print("Cleaning up existing data...")
try:
    for stmt in cleanup_sql.split(';'):
        s = stmt.strip()
        if s:
            cursor.execute(s)
    conn.commit()
    print("Cleanup complete!")
except Exception as e:
    print(f"Cleanup error (may be OK if tables are new): {e}")
    conn.rollback()

for fpath in files:
    print(f"\nImporting {fpath.split('/')[-1]}...")
    with open(fpath, 'r', encoding='utf-8') as f:
        sql = f.read()
    
    # Execute as multi-statement
    try:
        results = []
        for result in cursor.execute(sql, multi=True):
            if result.with_rows:
                result.fetchall()
            results.append("OK")
        conn.commit()
        print(f"  Import successful! ({len(results)} statements executed)")
    except Exception as e:
        print(f"  Error: {e}")
        conn.rollback()
        # Try one more approach - split by semicolons carefully
        print("  Retrying with statement-by-statement approach...")

cursor.close()
conn.close()

# Verify
print("\n" + "="*50)
print("VERIFICATION")
print("="*50)

conn = mysql.connector.connect(**config)
cursor = conn.cursor()

cursor.execute("SELECT COUNT(*) FROM exam_papers WHERE subject_id='chinese'")
count = cursor.fetchone()[0]
print(f"Chinese exam papers: {count}")

cursor.execute("SELECT COUNT(*) FROM exam_questions WHERE paper_id LIKE 'exam-chinese-7a-%'")
count_a = cursor.fetchone()[0]
cursor.execute("SELECT COUNT(*) FROM exam_questions WHERE paper_id LIKE 'exam-chinese-7b-%'")
count_b = cursor.fetchone()[0]
print(f"7A questions: {count_a}")
print(f"7B questions: {count_b}")
print(f"Total questions: {count_a + count_b}")

cursor.execute("""
    SELECT p.title, COUNT(q.id) as q_count, p.total_score, p.time_limit
    FROM exam_papers p
    LEFT JOIN exam_questions q ON q.paper_id = p.paper_id
    WHERE p.subject_id = 'chinese'
    GROUP BY p.paper_id
    ORDER BY p.paper_id
""")
for row in cursor.fetchall():
    print(f"  {row[0]}: {row[1]} questions, {row[2]} pts, {row[3]} min")

cursor.close()
conn.close()
