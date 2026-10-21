"""临时扫描：找出四科 seed 中相邻的纯数字拆空（如 {7}{000}）及所有相邻空组合。"""
import glob
import re

blank_re = re.compile(r'\{([^{}]*)\}')
# 相邻两个及以上的花括号空
adjacent_re = re.compile(r'(?:\{[^{}]*\}){2,}')
digit_re = re.compile(r'^[\d０-９]+$')

total_split = 0
for path in sorted(glob.glob('src/backend/src/main/resources/db/seed/*_recite_points_seed.sql')):
    sql = open(path, encoding='utf-8').read()
    name = path.replace('\\', '/').split('/')[-1]
    hits = []
    # 直接在原始 SQL 上找相邻空（content 中的 \n 不影响同行匹配）
    for m in re.finditer(r'(?:\{[^{}]*\}){2,}', sql):
        seg = m.group(0)
        parts = blank_re.findall(seg)
        if not parts:
            continue
        if all(digit_re.match(p) for p in parts):
            hits.append(seg)
    if hits:
        total_split += len(hits)
        print(f"{name}: {len(hits)} 处相邻纯数字拆空")
        for h in hits[:20]:
            print(f"   {h}")
print(f"\n合计相邻纯数字拆空: {total_split} 处")
