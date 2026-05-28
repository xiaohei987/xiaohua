# -*- coding: utf-8 -*-
"""Import SQL files using subprocess with mysql CLI."""
import subprocess
import os

# MySQL connection parameters
host = '127.0.0.1'
user = 'root'
password = '13117782796a-z'
database = 'xiaohua_class'

# Temp file approach: write combined SQL, then pipe through mysql CLI
with open('C:/Users/xiaohei/Desktop/xiaohua/database/chinese_exam_papers_7a.sql', 'r', encoding='utf-8') as f:
    sql_a = f.read()
with open('C:/Users/xiaohei/Desktop/xiaohua/database/chinese_exam_papers_7b.sql', 'r', encoding='utf-8') as f:
    sql_b = f.read()

# Add cleanup first
cleanup = """
DELETE FROM exam_user_answers WHERE result_id IN (SELECT result_id FROM exam_user_results WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%');
DELETE FROM exam_user_results WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%';
DELETE FROM exam_questions WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%';
DELETE FROM exam_papers WHERE paper_id LIKE 'exam-chinese-7a-%' OR paper_id LIKE 'exam-chinese-7b-%';
"""

combined = cleanup + '\n' + sql_a + '\n' + sql_b

# Write to temp file with UTF-8 encoding
tmp_path = 'C:/Users/xiaohei/Desktop/xiaohua/database/tmp_import.sql'
with open(tmp_path, 'w', encoding='utf-8') as f:
    f.write(combined)

# Use mysql CLI with --default-character-set=utf8mb4
env = os.environ.copy()
env['MYSQL_PWD'] = password

cmd = [
    'mysql',
    f'--host={host}',
    f'--user={user}',
    f'--database={database}',
    '--default-character-set=utf8mb4',
    '-e', f'source {tmp_path}'
]

print("Importing with mysql CLI (source command)...")
result = subprocess.run(
    ['mysql', f'--host={host}', f'--user={user}', f'--database={database}',
     '--default-character-set=utf8mb4',
     '-e', f'SOURCE {tmp_path}'],
    env=env,
    capture_output=True,
    text=True
)

if result.returncode == 0:
    print("Import successful!")
    if result.stderr:
        print(f"Warnings: {result.stderr[:500]}")
else:
    print(f"Error: {result.stderr[:1000]}")
    print(f"Stdout: {result.stdout[:500]}")
    
    # Try alternative: pipe the SQL content directly
    print("\nTrying alternative approach: piping SQL via stdin...")
    result2 = subprocess.run(
        ['mysql', f'--host={host}', f'--user={user}', f'--database={database}',
         '--default-character-set=utf8mb4'],
        input=combined,
        capture_output=True,
        text=True,
        env=env
    )
    if result2.returncode == 0:
        print("Alternative import successful!")
        if result2.stderr:
            print(f"Warnings: {result2.stderr[:500]}")
    else:
        print(f"Alternative error: {result2.stderr[:1000]}")

# Verify
print("\n" + "="*50)
print("VERIFICATION")
print("="*50)
result3 = subprocess.run(
    ['mysql', f'--host={host}', f'--user={user}', f'--database={database}',
     '--default-character-set=utf8mb4',
     '-e', 
     'SELECT COUNT(*) as paper_count FROM exam_papers WHERE subject_id="chinese";'
     'SELECT COUNT(*) as question_count FROM exam_questions WHERE paper_id LIKE "exam-chinese-7a-%" OR paper_id LIKE "exam-chinese-7b-%";'],
    capture_output=True, text=True, env=env
)
print(result3.stdout)
if result3.stderr:
    print(f"Errors: {result3.stderr[:500]}")
