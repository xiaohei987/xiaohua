#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
清理数学PDF题库中的合并题目数据

用法:
    python cleanup_math_bank.py --dry-run   # 预览将要删除的题目
    python cleanup_math_bank.py              # 执行删除
"""

import argparse
import re

import pymysql

DB_HOST = "localhost"
DB_USER = "root"
DB_PASSWORD = "13117782796a-z"
DB_NAME = "xiaohua_class"
DB_CHARSET = "utf8mb4"

# 数学PDF题库 paper_id 列表
MATH_BANK_PAPER_IDS = [
    "pdf-math-7b-bank",
    "pdf-math-7a-geometry-bank",
]


def get_db():
    return pymysql.connect(
        host=DB_HOST, user=DB_USER, password=DB_PASSWORD,
        database=DB_NAME, charset=DB_CHARSET,
        cursorclass=pymysql.cursors.DictCursor
    )


def detect_merged_questions(questions):
    """检测疑似合并的题目"""
    merged = []
    for q in questions:
        content = q.get("content", "")
        # 检测是否包含多个题号开头（如 "1. ... 2. ... 3. ..."）
        question_numbers = re.findall(r'(?:^|\n)\s*\d+\s*[\.．]\s*[^\d]', content)
        if len(question_numbers) >= 2:
            merged.append({
                "question_id": q["question_id"],
                "question_order": q["question_order"],
                "content_preview": content[:120].replace('\n', ' '),
                "question_count": len(question_numbers),
                "reason": f"内容中包含 {len(question_numbers)} 个题号"
            })
            continue

        # 检测选择题但选项为空（可能是多题合并导致选项提取失败）
        if q.get("question_type") == 1 and not q.get("options"):
            merged.append({
                "question_id": q["question_id"],
                "question_order": q["question_order"],
                "content_preview": content[:120].replace('\n', ' '),
                "question_count": 0,
                "reason": "选择题但无选项（可能是多题合并导致选项提取失败）"
            })
            continue

        # 检测内容异常长（超过800字符，可能包含多题）
        if len(content) > 800:
            merged.append({
                "question_id": q["question_id"],
                "question_order": q["question_order"],
                "content_preview": content[:120].replace('\n', ' '),
                "question_count": 0,
                "reason": f"内容过长 ({len(content)} 字符)，疑似包含多题"
            })

    return merged


def main():
    parser = argparse.ArgumentParser(description="清理数学PDF题库合并题目")
    parser.add_argument("--dry-run", action="store_true", help="仅预览，不删除")
    parser.add_argument("--paper-id", help="仅清理指定 paper_id")
    args = parser.parse_args()

    paper_ids = [args.paper_id] if args.paper_id else MATH_BANK_PAPER_IDS

    conn = get_db()
    try:
        with conn.cursor() as cur:
            for paper_id in paper_ids:
                print(f"\n{'=' * 60}")
                print(f"处理 paper_id: {paper_id}")
                print(f"{'=' * 60}")

                # 查询该试卷的所有题目
                cur.execute(
                    "SELECT question_id, question_order, question_type, content, options "
                    "FROM exam_questions WHERE paper_id = %s ORDER BY question_order",
                    (paper_id,)
                )
                questions = cur.fetchall()
                print(f"  总题目数: {len(questions)}")

                if not questions:
                    continue

                # 检测合并题目
                merged = detect_merged_questions(questions)
                print(f"  疑似合并题目: {len(merged)} 道")

                if merged:
                    print("\n  详情:")
                    for m in merged[:10]:  # 最多显示10条
                        print(f"    - {m['question_id']} (order={m['question_order']}): {m['reason']}")
                        print(f"      预览: {m['content_preview']}...")
                    if len(merged) > 10:
                        print(f"    ... 还有 {len(merged) - 10} 道")

                if args.dry_run:
                    print(f"\n  [预览模式] 将删除 {len(questions)} 道题目")
                else:
                    # 删除该试卷的所有题目
                    cur.execute(
                        "DELETE FROM exam_questions WHERE paper_id = %s",
                        (paper_id,)
                    )
                    conn.commit()
                    print(f"\n  已删除 {cur.rowcount} 道题目")

        if args.dry_run:
            print("\n" + "=" * 60)
            print("这是预览模式，没有实际删除数据。")
            print("确认无误后，去掉 --dry-run 参数重新运行以执行删除。")
            print("=" * 60)
        else:
            print("\n" + "=" * 60)
            print("清理完成！")
            print("请重新运行提取脚本导入正确的题目数据：")
            print("  python extract_math_pdf.py --semester 7b --pdf <七下PDF路径>")
            print("  python extract_math_ppt.py --pdf <七上PDF路径> --start-page <N> --end-page <M> --chapter <章节名>")
            print("=" * 60)

    finally:
        conn.close()


if __name__ == "__main__":
    main()
