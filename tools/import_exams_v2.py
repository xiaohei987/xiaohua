# -*- coding: utf-8 -*-
"""Import exam SQL using subprocess with mysql CLI, proper encoding."""
import subprocess
import os

host = '127.0.0.1'
user = 'root'
password = '13117782796a-z'
database = 'xiaohua_class'

# Read both SQL files
with open('C:/Users/xiaohei/Desktop/xiaohua/database/chinese_exam_papers_7a.sql', 'r', encoding='utf-8') as f:
    sql_a = f.read()
with open('C:/Users/xiaohei/Desktop/xiaohua/database/chinese_exam_papers_7b.sql', 'r', encoding='utf-8') as f:
    sql_b = f.read()

# Cleanup first
cleanup = """DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%');
DELETE FROM exam_user_results WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%';
DELETE FROM exam_questions WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%';
DELETE FROM exam_papers WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%';
"""

combined = cleanup + '\n' + sql_a + '\n' + sql_b

# Write as UTF-8 without BOM
tmp_path = 'C:/Users/xiaohei/Desktop/xiaohua/database/tmp_import.sql'
with open(tmp_path, 'w', encoding='utf-8') as f:
    f.write(combined)

# Approach: pipe through stdin with explicit UTF-8 encoding on the connection
print("Importing via mysql CLI with UTF-8 encoding...")
result = subprocess.run(
    ['mysql',
     f'--host={host}',
     f'--user={user}',
     f'--password={password}',
     database,
     '--default-character-set=utf8mb4'],
    input=combined.encode('utf-8'),
    capture_output=True,
    timeout=120
)

if result.returncode == 0:
    print("Import successful!")
    if result.stderr:
        stderr = result.stderr.decode('utf-8', errors='replace')
        if stderr.strip():
            print(f"Warnings: {stderr[:500]}")
else:
    stderr = result.stderr.decode('utf-8', errors='replace')
    stdout = result.stdout.decode('utf-8', errors='replace')
    print(f"Error: {stderr[:2000]}")
    print(f"Stdout: {stdout[:500]}")
    
    # Try with --binary-mode
    print("\nRetrying with --binary-mode...")
    result2 = subprocess.run(
        ['mysql',
         f'--host={host}',
         f'--user={user}',
         f'--password={password}',
         database,
         '--default-character-set=utf8mb4',
         '--binary-mode'],
        input=combined.encode('utf-8'),
        capture_output=True,
        timeout=120
    )
    if result2.returncode == 0:
        print("Binary mode import successful!")
    else:
        err2 = result2.stderr.decode('utf-8', errors='replace')
        print(f"Binary mode error: {err2[:2000]}")

# Verify
print("\n" + "="*60)
print("VERIFICATION")
print("="*60)

result3 = subprocess.run(
    ['mysql',
     f'--host={host}', f'--user={user}', f'--password={password}', database,
     '--default-character-set=utf8mb4',
     '-e',
     'SELECT COUNT(*) as chinese_papers FROM exam_papers WHERE subject_id="chinese";'
    ],
    capture_output=True, timeout=30
)
print(result3.stdout.decode('utf-8', errors='replace'))

result4 = subprocess.run(
    ['mysql',
     f'--host={host}', f'--user={user}', f'--password={password}', database,
     '--default-character-set=utf8mb4',
     '-e',
     'SELECT p.title, COUNT(q.id) as questions, p.total_score as score, p.time_limit as minutes FROM exam_papers p LEFT JOIN exam_questions q ON q.paper_id=p.paper_id WHERE p.subject_id="chinese" GROUP BY p.paper_id ORDER BY p.paper_id;'
    ],
    capture_output=True, timeout=30
)
print(result4.stdout.decode('utf-8', errors='replace'))
if result4.stderr:
    print(result4.stderr.decode('utf-8', errors='replace')[:200])
