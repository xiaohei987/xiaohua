package com.xiaohua.classapp.config;

import java.util.ArrayList;
import java.util.List;

/**
 * 四科背诵（历史/地理/政治/生物）种子解析与「按内容对账」匹配。纯静态，便于单测。
 *
 * <p>背景：种子文件中的超长条目已被拆分为小条目（见 scripts/split_recite_seeds.py）。
 * 拆分满足不变式：同一原条目的各部分按顺序拼接、去掉换行后，精确等于原 content——
 * 即 {@code norm(part1) + norm(part2) + ... == norm(原content)}。
 * 据此用双指针把存量数据库的行与种子行按顺序配对，得到迁移计划：
 *
 * <ul>
 *   <li>{@link OpType#KEEP}：内容一致，行保留（学习记录不动）；</li>
 *   <li>{@link OpType#SPLIT}：DB 行是若干连续种子部分的拼接（被拆的原超长条目），
 *       原行就地改写为第一部分，其余部分插入为新行；</li>
 *   <li>{@link OpType#INSERT_TAIL}：种子中多出的行，直接插入。</li>
 * </ul>
 */
public final class ReciteSeedSupport {

    /** 种子文件中的一行（content 为逻辑内容，已还原转义）。 */
    public record SeedRow(int seq, String chapter, String title, String content,
                          boolean table, String createdAt) {
    }

    public enum OpType {KEEP, SPLIT, INSERT_TAIL}

    /**
     * @param dbIndex  对应 DB 行下标；INSERT_TAIL 时为 -1
     * @param seedFrom 种子行起始下标（闭区间）
     * @param seedTo   种子行结束下标（闭区间）
     */
    public record Op(OpType type, int dbIndex, int seedFrom, int seedTo) {
    }

    private ReciteSeedSupport() {
    }

    /**
     * MySQL 字符串字面量 → 逻辑内容。
     * 与 MySQL 语义一致：\n → 换行，未知转义序列去掉反斜杠。
     */
    static String unescape(String s) {
        StringBuilder out = new StringBuilder(s.length());
        int i = 0, n = s.length();
        while (i < n) {
            char c = s.charAt(i);
            if (c == '\\' && i + 1 < n) {
                char next = s.charAt(i + 1);
                out.append(next == 'n' ? '\n' : next);
                i += 2;
            } else {
                out.append(c);
                i++;
            }
        }
        return out.toString();
    }

    /** 对账规范化：去掉换行。 */
    static String normalize(String s) {
        return s.replace("\n", "");
    }

    /** 解析种子 SQL 文本（单行 INSERT ... VALUES (..),(..);）。 */
    public static List<SeedRow> parseSeed(String text) {
        int vs = text.indexOf("VALUES ");
        if (vs < 0) {
            throw new IllegalArgumentException("种子文件缺少 VALUES 段");
        }
        int start = vs + "VALUES ".length();
        String body = text.substring(start).trim();
        if (!body.endsWith(");")) {
            throw new IllegalArgumentException("种子文件应以 ); 结尾");
        }
        body = body.substring(0, body.length() - 1);

        List<SeedRow> rows = new ArrayList<>();
        int i = 0, n = body.length();
        while (i < n) {
            while (i < n && (body.charAt(i) == ',' || body.charAt(i) == ' ')) {
                i++;
            }
            if (i >= n || body.charAt(i) != '(') {
                throw new IllegalArgumentException("第 " + i + " 字符处应为元组左括号");
            }
            i++;
            List<String> fields = new ArrayList<>(7);
            while (true) {
                if (body.charAt(i) == '\'') {
                    StringBuilder buf = new StringBuilder();
                    i++;
                    while (true) {
                        char c = body.charAt(i);
                        if (c == '\\') {
                            char next = body.charAt(i + 1);
                            buf.append(next == 'n' ? '\n' : next);
                            i += 2;
                        } else if (c == '\'') {
                            i++;
                            break;
                        } else {
                            buf.append(c);
                            i++;
                        }
                    }
                    fields.add(buf.toString());
                } else {
                    int k = i;
                    while (k < n && body.charAt(k) != ',' && body.charAt(k) != ')') {
                        k++;
                    }
                    fields.add(body.substring(i, k));
                    i = k;
                }
                if (i < n && body.charAt(i) == ',') {
                    i++;
                    continue;
                }
                if (i < n && body.charAt(i) == ')') {
                    i++;
                    break;
                }
                throw new IllegalArgumentException("元组解析异常 @" + i);
            }
            if (fields.size() != 7) {
                throw new IllegalArgumentException("元组字段数应为 7，实际 " + fields.size());
            }
            rows.add(new SeedRow(
                    Integer.parseInt(fields.get(1)),
                    fields.get(2),
                    fields.get(3),
                    fields.get(4),
                    "1".equals(fields.get(5)),
                    fields.get(6)));
        }
        return rows;
    }

    /**
     * 双指针顺序对账：每个 DB 行消费若干连续种子行，直到规范化拼接等于其内容。
     * 无法精确还原时抛 {@link IllegalArgumentException}（调用方据此整表跳过，绝不误删）。
     *
     * @param seeds       种子行（按 seq 升序）
     * @param dbContents  DB 行内容（按 seq, id 升序）
     */
    public static List<Op> plan(List<SeedRow> seeds, List<String> dbContents) {
        List<Op> ops = new ArrayList<>();
        int i = 0;
        for (int d = 0; d < dbContents.size(); d++) {
            String target = normalize(dbContents.get(d));
            int from = i;
            StringBuilder acc = new StringBuilder();
            while (i < seeds.size() && acc.length() < target.length()) {
                acc.append(normalize(seeds.get(i).content()));
                i++;
            }
            if (!acc.toString().equals(target)) {
                String preview = dbContents.get(d);
                throw new IllegalArgumentException("第 " + (d + 1) + " 行无法与种子对账: "
                        + preview.substring(0, Math.min(preview.length(), 60)));
            }
            ops.add(i - from == 1
                    ? new Op(OpType.KEEP, d, from, from)
                    : new Op(OpType.SPLIT, d, from, i - 1));
        }
        if (i < seeds.size()) {
            ops.add(new Op(OpType.INSERT_TAIL, -1, i, seeds.size() - 1));
        }
        return ops;
    }
}
