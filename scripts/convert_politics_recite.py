#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
将 database/politics_knowledge_seed.sql 转换为 database/politics_recite_seed.sql。
每条知识点的 keywords 在 content 中第一处包成 {答案}，生成与历史背诵同构的 seed。
一次性工具，自动生成，勿手改产物。
"""
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "..", "database", "politics_knowledge_seed.sql")
DST = os.path.join(HERE, "..", "database", "politics_recite_seed.sql")


def extract_values(line):
    """从 INSERT 行提取 VALUES (...) 中括号内的原始字符串，正确跳过字符串内的引号与括号。"""
    m = re.search(r"VALUES\s*\(", line)
    if not m:
        return None
    i = m.end()
    n = len(line)
    while i < n:
        c = line[i]
        if c == "'":
            i += 1
            while i < n:
                if line[i] == "'":
                    if i + 1 < n and line[i + 1] == "'":
                        i += 2
                        continue
                    i += 1
                    break
                i += 1
        elif c == ")":
            return line[m.end():i]
        else:
            i += 1
    return None


def parse_values(s):
    """解析字段列表，处理单引号字符串（'' 转义）/ 数字 / NULL。"""
    fields = []
    i = 0
    n = len(s)
    while i < n:
        while i < n and s[i] in " \t\r\n":
            i += 1
        if i >= n:
            break
        c = s[i]
        if c == ",":
            i += 1
            continue
        if c == "'":
            i += 1
            buf = []
            while i < n:
                if s[i] == "'":
                    if i + 1 < n and s[i + 1] == "'":
                        buf.append("'")
                        i += 2
                        continue
                    i += 1
                    break
                buf.append(s[i])
                i += 1
            fields.append("".join(buf))
        else:
            j = i
            while j < n and s[j] != ",":
                j += 1
            fields.append(s[i:j].strip())
            i = j
    return fields


def wrap_keywords(content, keywords):
    """把 keywords 在 content 中第一处包成 {kw}；按长度降序避免短词破坏长词；
    已标记区用占位符替换，防止子串二次匹配。返回 (wrapped, hit, miss)。"""
    kws = sorted({k.strip() for k in keywords if k and k.strip()}, key=len, reverse=True)
    placeholders = {}
    hit = 0
    miss = 0
    for i, kw in enumerate(kws):
        idx = content.find(kw)
        if idx == -1:
            miss += 1
            continue
        ph = "\x00%d\x00" % i
        content = content[:idx] + ph + content[idx + len(kw):]
        placeholders[ph] = kw
        hit += 1
    for ph, kw in placeholders.items():
        content = content.replace(ph, "{" + kw + "}")
    return content, hit, miss


def sql_escape(s):
    return s.replace("\\", "\\\\").replace("'", "''")


# 个别 keyword 与正文不一致（源数据噪声），手动补充要包成空位的答案词
MANUAL_OVERRIDES = {
    "自信是对自身能力的肯定": ["我能行"],  # 原关键词「是我能行的信念」与正文「是"我能行"的信念」不一致
}


def main():
    with open(SRC, "r", encoding="utf-8") as f:
        lines = f.readlines()

    rows = []
    for line in lines:
        if "INSERT INTO knowledge_points" not in line:
            continue
        v = extract_values(line)
        if not v:
            continue
        f = parse_values(v)
        if len(f) < 9:
            sys.stderr.write("跳过字段不足行: %s\n" % line[:80])
            continue
        try:
            lesson_order = int(f[2])
            point_order = int(f[4])
        except ValueError:
            continue
        lesson_title = f[3]
        content = f[6]
        try:
            keywords = json.loads(f[7])
        except (ValueError, TypeError):
            keywords = []
        rows.append((lesson_order, point_order, lesson_title, content, keywords))

    rows.sort(key=lambda r: (r[0], r[1]))

    out = []
    out.append("-- 政治背诵知识点 seed（由 scripts/convert_politics_recite.py 自动生成，勿手改）")
    out.append("-- 源：database/politics_knowledge_seed.sql（七年级下册）；keywords 包成 {答案} 空位")
    out.append("TRUNCATE TABLE politics_recite_points;")
    out.append("INSERT INTO politics_recite_points (seq, chapter, title, content, is_table) VALUES")

    total = len(rows)
    total_hit = 0
    total_miss = 0
    no_blank = []
    value_lines = []
    for seq, (lo, po, chapter, content, keywords) in enumerate(rows, 1):
        kws = list(keywords)
        for prefix, extra in MANUAL_OVERRIDES.items():
            if content.startswith(prefix):
                kws.extend(extra)
                break
        wrapped, hit, miss = wrap_keywords(content, kws)
        total_hit += hit
        total_miss += miss
        if "{" not in wrapped:
            no_blank.append((seq, chapter, content))
        plain = wrapped.replace("{", "").replace("}", "")
        title = plain[:40]
        value_lines.append(
            "(%d, '%s', '%s', '%s', 0)" % (seq, sql_escape(chapter), sql_escape(title), sql_escape(wrapped))
        )

    out.append(",\n".join(value_lines) + ";")
    with open(DST, "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")

    sys.stderr.write("==== 转换统计 ====\n")
    sys.stderr.write("总条数: %d\n" % total)
    sys.stderr.write("keyword 命中包入: %d，未命中跳过: %d\n" % (total_hit, total_miss))
    sys.stderr.write("最终无空位的条数: %d\n" % len(no_blank))
    for seq, chapter, content in no_blank[:10]:
        sys.stderr.write("  无空位 seq=%d chapter=%s content=%s\n" % (seq, chapter, content[:60]))
    sys.stderr.write("产物: %s\n" % DST)


if __name__ == "__main__":
    main()
