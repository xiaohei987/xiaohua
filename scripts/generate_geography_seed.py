#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
地理背诵 seed SQL 生成器（从 _blanks.json + _answers.py 重建）

数据源：
  reference/地理资料/_blanks.json  —— 1317 个填空，含 idx/pno/line/base，与答案一一对应
  reference/地理资料/_answers.py   —— {页码: [答案按 上→下、左→右 顺序]}
  reference/地理资料/_pdf_text.txt  —— 仅用于解析章节标题

算法：
  1. 按 (pno, round(base)) 分组视觉行；组内按 idx 排序
  2. 组内 line 片段去重叠拼接（前片尾 == 后片头 则去重）
  3. 拼接文本里的每个 ___ 按序替换为该组 blank 的答案（容错：多出填 {}，少了记 log）
  4. 视觉行按编号前缀 `\\d+、` 切分知识点，续行直接追加
  5. 表格碎片行（去 {} 和空白后有效文本 < 4）跳过并 log，事后手工补表格题
  6. 输出 database/geography_recite_seed.sql（含 DELETE，幂等）
"""
import json
import re
import importlib.util
from pathlib import Path
from collections import defaultdict

BASE = Path(__file__).resolve().parent.parent
SRC = BASE / 'reference' / '地理资料'
BLANKS = SRC / '_blanks.json'
ANSWERS = SRC / '_answers.py'
PDF_TEXT = SRC / '_pdf_text.txt'
OUT = BASE / 'database' / 'geography_recite_seed.sql'

NUM_RE = re.compile(r'^\s*(\d+)、')
BLANK_RE = re.compile(r'_+')

# ---------- 加载数据 ----------
blanks_all = json.loads(BLANKS.read_text(encoding='utf-8'))
spec = importlib.util.spec_from_file_location('geo_answers', str(ANSWERS))
ans_mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ans_mod)
flat = []  # idx -> 答案
for p in sorted(ans_mod.answers_by_page):
    flat.extend(ans_mod.answers_by_page[p])
assert len(flat) == len(blanks_all), f'答案数{len(flat)} != blank数{len(blanks_all)}'

# 表格区域（节气表/黄河治理表/工业基地表）的 idx 整体跳过：
# PDF 提取时这些区域被打散成单字碎片，无法拼成可读句子；
# 这些表事后手工补为 is_table=1 的 Markdown 表格题。
SKIP_RANGES = [(50, 91), (903, 920), (979, 1004)]

def _skipped(idx):
    return any(a <= idx <= b for a, b in SKIP_RANGES)

blanks = [x for x in blanks_all if not _skipped(x['idx'])]
print(f'[跳过] 表格区域 idx 范围 {SKIP_RANGES}，共 {len(blanks_all) - len(blanks)} 个空（待手工补表格题）')

# ---------- 章节映射（页内分段）----------
# 章节标题常出现在一页的中间（一页跨两章），按整页取一个章节会错标。
# 做法：用 _pdf_text 章节标题在该页行序列中的相对位置，匹配视觉行 base(y) 的相对位置。
_pdf_raw = PDF_TEXT.read_text(encoding='utf-8').split('\n')
page_lines = {}
cur_page = None
_buf = []
for ln in _pdf_raw:
    m = re.match(r'=====\s*第(\d+)页', ln)
    if m:
        if cur_page is not None:
            page_lines[cur_page] = _buf
        cur_page = int(m.group(1)) - 1
        _buf = []
    else:
        _buf.append(ln)
if cur_page is not None:
    page_lines[cur_page] = _buf

page_chapter_spans = {}  # pno -> [(相对位置0-1, 章节名)]
_cur = '未分类'
for pno in range(24):
    pls = page_lines.get(pno, [])
    spans = [(0.0, _cur)]
    n = max(len(pls), 1)
    for i, ln in enumerate(pls):
        s = ln.strip()
        if re.match(r'^第[一二三四五六七八九十]+章', s):
            _cur = s
            spans.append((i / n, _cur))
    page_chapter_spans[pno] = spans
    _cur = spans[-1][1]  # 该页末尾章节，供下页页首继承

# 每页 base 范围（归一化视觉行 y 坐标）
page_base_range = {}
for x in blanks_all:
    p, b = x['pno'], x['base']
    if p not in page_base_range:
        page_base_range[p] = [b, b]
    page_base_range[p][0] = min(page_base_range[p][0], b)
    page_base_range[p][1] = max(page_base_range[p][1], b)

def chapter_label(pno, base):
    part = '中国地理 ' if pno >= 12 else '世界地理 '
    spans = page_chapter_spans.get(pno, [(0, '未分类')])
    rng = page_base_range.get(pno)
    pos = (base - rng[0]) / (rng[1] - rng[0]) if rng and rng[1] > rng[0] else 0
    ch = spans[0][1]
    for sp_pos, sp_ch in spans:
        if pos >= sp_pos - 0.03:
            ch = sp_ch
    return part + ch

# ---------- 视觉行重建 ----------
rows = defaultdict(list)  # (pno, base_key) -> [blank...]
for x in blanks:
    rows[(x['pno'], round(x['base']))].append(x)

# 按 (pno, base) 顺序处理
ordered_keys = sorted(rows.keys(), key=lambda k: (k[0], k[1]))

rebuilt = []  # [{pno, text}] 每个视觉行的完整文本（含{答案}）
mismatch_log = []
for key in ordered_keys:
    pno, _ = key
    grp = sorted(rows[key], key=lambda x: x['idx'])
    # 收集去重后的有序片段：
    #   完整副本型（同组 blank 共享同一整行 line）只保留一份；
    #   片段型（各 blank 的 line 不同）全部保留用于拼接。
    pieces = []
    for x in grp:
        ln = x.get('line', '') or ''
        if not ln:
            continue
        if any(ln == p or ln in p for p in pieces):
            continue
        pieces.append(ln)
    if not pieces:
        continue
    # 去重叠拼接（前片尾 == 后片头 则去重，重叠部分不含下划线）
    text = pieces[0]
    for i in range(1, len(pieces)):
        ly = pieces[i]
        k = 0
        for kk in range(min(10, len(text), len(ly)), 0, -1):
            seg = text[-kk:]
            if '_' in seg or '_' in ly[:kk]:
                continue
            if seg == ly[:kk]:
                k = kk
                break
        text = text + ly[k:]
    # 替换 ___ 为答案（容错）
    answers = [flat[x['idx']] for x in grp]
    ai = 0
    out = []
    last = 0
    used = 0
    for m in BLANK_RE.finditer(text):
        out.append(text[last:m.start()])
        if ai < len(answers):
            v = answers[ai]
            out.append('{' + v + '}' if v else '{}')
            ai += 1
            used += 1
        else:
            out.append('{}')  # 多出的空
        last = m.end()
    out.append(text[last:])
    final = ''.join(out)
    if used != len(grp):
        mismatch_log.append((pno, grp[0]['idx'], len(grp), used, final[:40]))
    rebuilt.append({'pno': pno, 'base': grp[0]['base'], 'text': final, 'blank_n': len(grp)})

# ---------- 知识点合并 ----------
points = []  # [{chapter, content}]
cur = None
for r in rebuilt:
    t = r['text'].strip()
    if not t:
        continue
    # 跳过纯页眉碎片
    eff = re.sub(r'\{[^{}]*\}', '', t).replace(' ', '').replace('_', '')
    if len(eff) < 4:
        continue
    m = NUM_RE.match(t)
    if m:
        if cur:
            points.append(cur)
        cur = {'chapter': chapter_label(r['pno'], r['base']), 'content': t}
    else:
        if cur is None:
            cur = {'chapter': chapter_label(r['pno'], r['base']), 'content': t}
        else:
            cur['content'] += t
if cur:
    points.append(cur)

# ---------- 标题 ----------
def make_title(content):
    s = re.sub(r'\{[^{}]*\}', '□', content)
    s = s.replace('_', '').strip()
    # 取到第一个逗号/句号/分号/括号或前 20 字（content 首部已含编号，不再重复加）
    cut = re.split(r'[，。；,;（(]', s)
    first = cut[0] if cut else s
    return first[:20].strip()

# ---------- 输出 SQL ----------
def esc(s):
    return s.replace('\\', '\\\\').replace("'", "''")

lines_out = []
lines_out.append('-- 地理背诵知识点 seed（自动生成，幂等：先 DELETE 再 INSERT）')
lines_out.append('-- 来源：reference/地理资料/_blanks.json + _answers.py（人教版核心百句填空）')
lines_out.append('SET NAMES utf8mb4;')
lines_out.append('')
lines_out.append('DELETE FROM geography_recite_points;')
lines_out.append('')
total_blanks = 0
for i, p in enumerate(points, 1):
    nb = len(re.findall(r'\{[^{}]*\}', p['content']))
    total_blanks += nb
    title = make_title(p['content'])
    lines_out.append(
        f"INSERT INTO geography_recite_points (seq, chapter, title, content, is_table) VALUES "
        f"({i}, '{esc(p['chapter'])}', '{esc(title)}', '{esc(p['content'])}', 0);"
    )
lines_out.append('')
lines_out.append(f"-- 共 {len(points)} 条知识点，{total_blanks} 个填空")

OUT.write_text('\n'.join(lines_out), encoding='utf-8')

print(f'[OK] 生成 {len(points)} 条知识点，{total_blanks} 个填空')
print(f'[OK] 跳过表格碎片/页眉行未计入（见 mismatch 与碎片 log）')
print(f'[输出] {OUT}')
print()
if mismatch_log:
    print(f'[警告] ___数与blank数不匹配的视觉行 {len(mismatch_log)} 条（已容错，请抽查）：')
    for pno, idx, nb, used, txt in mismatch_log[:15]:
        print(f'  pno{pno} idx{idx} blank={nb} 替换={used} | {txt}')
print()
# 章节分布
ch_dist = defaultdict(int)
for p in points:
    ch_dist[p['chapter']] += 1
print('[章节分布]')
for ch, n in ch_dist.items():
    print(f'  {ch}: {n} 条')
