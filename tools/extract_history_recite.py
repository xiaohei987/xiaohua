# -*- coding: utf-8 -*-
"""从 中考历史最最最核心2024+挖空版(1).docx 提取历史知识点，生成 seed SQL。
黑字 = 正文；白字(FFFFFF) = 填空答案 → {答案}；粗体 = 章节标题；表格 = 归属当前题。

真实 docx 结构与简报代码的差异（已在脚本中修正）：
1. 年份类段落（如表格中的 '1948.9'、'1775.4'，编号 > 321）会误匹配题号正则，
   故题号限定编号 <= 321（真实题号范围为 1..321）。
2. 少数题号无点号（'4北京人遗址：'、'67东晋建立：…'），补充「数字+中文+：」规则。
3. 源文档编号有瑕疵：197、199 漏编，294 重复编号（日本明治维新与两次工业革命启示
   都被标为 294）。实际知识点 320 条，按文档顺序重编号 1..320（文档顺序即内容顺序：
   明治维新在第 25 章末、第二次工业革命在第 26 章），保证 seq 连续唯一。
4. 约半数题无后续内容行（标题行即完整知识点），且不少题挖空只在标题行（如
   '290.俄国{彼得一世}改革…'）。content 统一前置标题行，保证全部 1278 个挖空
   都进入 content，且无后续行的题不会漏题。
5. 无挖空题自动挖空兜底：源文档有 28 题作者漏涂白（段落内零白色 run），按
   R1 年份/数字时间 → R2 书名号 → R3 中文引号 → R4 句内核心词 的优先级自动挖空，
   挖掉的 {答案} 与原文逐字一致，保证 320 条全部有挖空。
"""
import re
import sys
import zipfile

DOCX = r'reference/历史资料/中考历史最最最核心2024+挖空版(1).docx'
OUT_SQL = 'history_recite_seed.sql'

# 真实题号范围上限（源文档最大题号，编号 > 321 的均为年份/日期段落）
MAX_QNUM = 321
# 源文档实际知识点数（作者编号到 321，但漏编 197、199，且 294 重复一次）
EXPECTED = 320


def parse_paragraphs(xml: str) -> list[dict]:
    """把 <w:p> 段落解析为 {bold, cells:[(text, is_answer)], in_table}"""
    paras = []
    for pa in re.findall(r'<w:p\b[^>]*>.*?</w:p>', xml, re.S):
        is_bold = bool(re.search(r'<w:b\s*/>|<w:b\s+w:val="1"', pa))
        cells = []
        for r in re.findall(r'<w:r\b[^>]*>.*?</w:r>', pa, re.S):
            m = re.search(r'<w:color w:val="([0-9A-Fa-f]{6})"', r)
            is_answer = bool(m and m.group(1).upper() == 'FFFFFF')
            t = ''.join(re.findall(r'<w:t[^>]*>([^<]*)</w:t>', r))
            if t:
                cells.append((t, is_answer))
        if cells:
            paras.append({'bold': is_bold, 'cells': cells})
    return paras


def render_text(cells: list[tuple[str, bool]]) -> str:
    out = []
    for text, is_answer in cells:
        out.append('{%s}' % text if is_answer else text)
    return ''.join(out)


def is_question_start(text: str) -> int | None:
    """识别题号起始段落。返回题号编号，非题号返回 None。
    - 标准形态 'N. 标题'（编号 <= 321，排除 '1948.9' 等年份段落）
    - 无点号形态 'N标题' 且含全角冒号（'4北京人遗址：'、'67东晋建立：…'），
      排除表格年份格（'220年'、'263年（…）' 等）
    """
    m = re.match(r'^(\d+)\.\s*(.*)$', text)
    if m:
        n = int(m.group(1))
        if n <= MAX_QNUM:
            return n
        return None
    m = re.match(r'^(\d+)([一-鿿].*)$', text)
    if m and '：' in text:
        n = int(m.group(1))
        if n <= MAX_QNUM:
            return n
    return None


# R1: 年份/数字时间（含 "1949.10.1"、"公元前206-202年"、"1928年" 等），同一题最多挖 2 个。
# 空白用 [ \t] 而非 \s，避免匹配跨行（表格行如 "魏\n220年" 不得把换行卷进答案）。
R1 = re.compile(r'(?:约|公元前|公元)?[ \t]*\d+(?:[.．\-—～至]+\d+)*[ \t]*年?')
# R2: 书名号（挖掉书名文字，保留书名号），同一题最多挖 2 个
R2 = re.compile(r'《([^》]{2,12})》')
# R3: 中文引号短语（挖掉引号内文字），同一题最多挖 2 个
R3 = re.compile(r'“([^”]{2,10})”')
# R4: 句内核心词兜底（贪婪 2~6 字连续中文段），每句最多 1 个、整题最多 3 个


def _r1_sub(m: re.Match, content: str) -> str:
    """R1 替换回调：排除行号/序号（（1）（2）等，紧跟前括号的 1~2 位纯数字段），
    避免把子题号当年份挖掉；其余数字时间段原样包进 {}。"""
    s = m.start()
    if s > 0 and content[s - 1] in '（(' and re.match(r'^\d{1,2}$', m.group(0).strip()):
        return m.group(0)
    return '{%s}' % m.group(0)


def auto_fill_blank(content: str) -> str:
    """无挖空题自动挖空兜底：R1 年份/数字 → R2 书名号 → R3 引号 → R4 句内核心词。

    优先级从高到低，任一步产生挖空即停止；{答案} 与原文逐字一致（不增删字）。
    """
    content = R1.sub(lambda m: _r1_sub(m, content), content, count=2)
    if '{' in content:
        return content
    content = R2.sub(r'《{\1}》', content, count=2)
    if '{' in content:
        return content
    content = R3.sub(r'“{\1}”', content, count=2)
    if '{' in content:
        return content
    # R4: 按 [。；！？] 分句（保留分隔符），每句取第一个贪婪 2~6 字连续中文段，整题最多 3 个
    segs = re.split(r'([。；！？])', content)
    n = 0
    for i in range(0, len(segs), 2):
        if n >= 3:
            break
        m = re.search(r'[一-龥]{2,6}', segs[i])
        if m:
            segs[i] = segs[i][:m.start()] + '{%s}' % m.group(0) + segs[i][m.end():]
            n += 1
    return ''.join(segs)


def main():
    z = zipfile.ZipFile(DOCX)
    xml = z.read('word/document.xml').decode('utf-8')

    # 表格区域定位：标记每个段落是否在 <w:tbl> 内
    tbl_spans = [(m.start(), m.end()) for m in re.finditer(r'<w:tbl>.*?</w:tbl>', xml, re.S)]
    raw_paras = [(m.start(), m.end()) for m in re.finditer(r'<w:p\b[^>]*>.*?</w:p>', xml, re.S)]

    points = []          # {seq, chapter, title, content}
    chapters = []        # 章节标题列表
    cur_chapter = ''
    cur_title = ''
    content_lines: list[str] = []
    is_table_block = False
    pending = []         # 章节级内容行（seq 为空时出现，如第 2 章开头的朝代沿革表）
    pending_in_tbl = False

    def flush():
        nonlocal content_lines
        if cur_title:
            # content = 标题行 + 后续内容行（完整背诵文本）。
            # 源文档约半数题的挖空只存在于标题行（如 '290.俄国{彼得一世}改革…'），
            # 标题前置保证全部 1278 个挖空都进入 content；无后续行的题 content 即标题行。
            points.append({'seq': len(points) + 1, 'chapter': cur_chapter, 'title': cur_title,
                           'content': '\n'.join([cur_title] + content_lines), 'is_table': is_table_block})

    seq = None
    for start, end in raw_paras:
        in_tbl = any(s <= start < e for s, e in tbl_spans)
        pa = re.search(r'<w:p\b[^>]*>.*?</w:p>', xml[start:end], re.S).group(0)
        is_bold = bool(re.search(r'<w:b\s*/>|<w:b\s+w:val="1"', pa))
        cells = []
        for r in re.findall(r'<w:r\b[^>]*>.*?</w:r>', pa, re.S):
            m = re.search(r'<w:color w:val="([0-9A-Fa-f]{6})"', r)
            is_answer = bool(m and m.group(1).upper() == 'FFFFFF')
            t = ''.join(re.findall(r'<w:t[^>]*>([^<]*)</w:t>', r))
            if t:
                cells.append((t, is_answer))
        if not cells:
            continue
        text = render_text(cells)

        # 章节标题（粗体，形如"一、史前时期…"）
        if is_bold and re.match(r'^[一二三四五六七八九十]+、', text):
            flush()
            seq = None
            cur_chapter = text
            chapters.append(text)
            cur_title = ''
            content_lines = []
            pending = []
            pending_in_tbl = False
            continue

        # 题号开头：1. xxx / 4北京人遗址：
        n = is_question_start(text)
        if n is not None:
            flush()
            seq = n
            m = re.match(r'^(\d+)\.\s*(.*)$', text)
            if m:
                cur_title = m.group(2).strip()
            else:
                m = re.match(r'^(\d+)([一-鿿].*)$', text)
                cur_title = m.group(2).strip()
            # 章节级内容行（如第 2 章开头的朝代沿革表）归入其后第一题
            content_lines = pending
            pending = []
            is_table_block = in_tbl or pending_in_tbl
            pending_in_tbl = False
            continue

        # 普通内容行（含表格行）归属当前题；无活动题时（章节标题后、题号前）缓存待归入下一题
        if seq is not None:
            content_lines.append(text)
            if in_tbl:
                is_table_block = True
        else:
            pending.append(text)
            if in_tbl:
                pending_in_tbl = True

    flush()

    # 无挖空题自动挖空兜底（源文档漏涂白，逐题核验段落内零白色 run）
    auto_filled = []
    for p in points:
        if '{' not in p['content']:
            old_first = p['content'].split('\n', 1)[0]
            new_content = auto_fill_blank(p['content'])
            assert '{' in new_content, f'第{p["seq"]}题自动挖空失败: {p["title"]}'
            p['content'] = new_content
            new_first = new_content.split('\n', 1)[0]
            if old_first == p['title']:
                p['title'] = new_first
            auto_filled.append(p['seq'])
    print(f'自动挖空兜底: {len(auto_filled)} 题 -> {auto_filled}')

    # 校验
    expected = EXPECTED
    assert len(points) == expected, f'题数错误：{len(points)} != {expected}'
    for i, p in enumerate(points):
        assert p['seq'] == i + 1, f'序号不连续：{p["seq"]} @ {i}'
        assert '{' in p['content'], f'第{p["seq"]}题没有挖空: {p["title"]}'
    no_blank = [p['seq'] for p in points if '{' not in p['content']]
    print(f'OK: {len(points)} 条知识点, {len(chapters)} 章, 挖空数 {sum(p["content"].count("{") for p in points)}')
    if no_blank:
        print('无挖空的题:', no_blank)

    # 生成 SQL
    with open(OUT_SQL, 'w', encoding='utf-8') as f:
        f.write('-- 历史背诵知识点 seed（自动生成，勿手改）\n')
        f.write('TRUNCATE TABLE history_recite_points;\n')
        f.write('INSERT INTO history_recite_points (seq, chapter, title, content, is_table) VALUES\n')
        rows = []
        for p in points:
            esc = (p['content'].replace('\\', '\\\\').replace("'", "''"))
            rows.append("(%d, '%s', '%s', '%s', %d)" % (
                p['seq'], p['chapter'].replace("'", "''"),
                p['title'].replace("'", "''"), esc, 1 if p['is_table'] else 0))
        f.write(',\n'.join(rows) + ';\n')
    print(f'SQL 已生成: {OUT_SQL} ({len(points)} 行)')


if __name__ == '__main__':
    main()
