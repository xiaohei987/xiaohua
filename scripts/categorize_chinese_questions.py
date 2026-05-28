#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
语文考试题目自动分类脚本
将 exam_questions 中的语文题目按大题模块分类：
  classical - 文言文阅读
  poetry    - 古诗阅读
  reading2  - 现代文阅读二（说明文/议论文）
  reading1  - 现代文阅读一（记叙文/散文）
  jiyu      - 积累运用（兜底）

运行方式：
  cd scripts
  python categorize_chinese_questions.py
"""

import sys
import os
from collections import defaultdict

try:
    import mysql.connector
except ImportError:
    print("请先安装 mysql-connector-python: pip install mysql-connector-python")
    sys.exit(1)

# 设置终端编码
if sys.platform == "win32":
    import io
    sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8', errors='replace')
    sys.stderr = io.TextIOWrapper(sys.stderr.buffer, encoding='utf-8', errors='replace')

# ============ 分类规则配置 ============

# 文言文阅读 - 最高优先级（只保留最明确的特征）
CLASSICAL_STRONG = [
    "文言文", "通假字", "词类活用", "古今异义", "断句",
    "《世说新语》", "《论语》", "诫子书", "穿井得一人",
    "杞人忧天", "卖油翁", "陋室铭", "爱莲说", "活板",
    "孙权劝学", "木兰诗", "核舟记", "北冥有鱼",
    "庄子与惠子", "虽有嘉肴", "大道之行也",
    "桃花源记", "小石潭记", "岳阳楼记", "醉翁亭记",
    "马说", "茅屋为秋风所破歌", "石壕吏", "卖炭翁",
    "关雎", "蒹葭",
]
CLASSICAL_WEAK = [
    "狼", "《狼》", "诫子", "《诫子书》",
    "翻译下列句子", "翻译文中", "将文中画线",
    "下列句子中加点词的意思", "加点词的意义和用法",
]

# 排除classical的现代文特征词
CLASSICAL_EXCLUDE = [
    "记叙文", "散文", "小说", "说明文", "议论文",
    "下列对文章", "下列对选文", "下列对本文",
    "阅读下列文段", "阅读下面文章",
    "作者", "写作背景", "写作手法", "表达方式",
    "比喻", "拟人", "排比", "夸张", "设问", "反问",
    "文章的主旨", "文章的主题", "文章的中心",
]

# 古诗阅读
POETRY_STRONG = [
    "古诗", "古诗词", "绝句", "律诗",
    "意象", "意境", "炼字", "颔联", "颈联", "尾联", "首联",
    "朗读节奏", "名句赏析", "对仗", "平仄",
    "《观沧海》", "《次北固山下》", "《闻王昌龄》",
    "《天净沙》", "《春望》", "《赤壁》", "《泊秦淮》",
    "《夜雨寄北》", "《登飞来峰》", "《游山西村》",
    "《己亥杂诗》", "《饮酒》", "《行路难》", "《酬乐天》",
    "《水调歌头》", "《无题》", "《钱塘湖春行》",
    "《使至塞上》", "《渡荆门送别》", "《望岳》",
    "《春夜喜雨》", "《逢入京使》", "《约客》",
    "《竹里馆》", "《晚春》", "《贾生》",
    "曹操", "王湾", "李白", "杜甫", "白居易", "李商隐",
    "杜牧", "苏轼", "辛弃疾", "陆游", "陶渊明", "王维",
    "刘禹锡", "韩愈", "孟浩然", "王安石", "杨万里",
    "范仲淹", "欧阳修", "晏殊", "李清照",
]
POETRY_WEAK = [
    "诗歌", "诗词", "诗句", "诗人",
    "朗读", "节奏", "韵律", "韵脚",
]

# 排除poetry的非古诗特征
POETRY_EXCLUDE = [
    "文言文", "通假字", "词类活用", "古今异义",
    "说明文", "议论文",
]

# 现代文阅读二（说明文/议论文）
READING2_KEYWORDS = [
    "说明文", "议论文",
    "说明方法", "论证方法", "中心论点", "论据", "论证",
    "举例子", "列数字", "作比较", "打比方", "下定义",
    "分类别", "作诠释", "摹状貌", "引资料",
    "比喻论证", "举例论证", "对比论证", "道理论证",
    "说明顺序", "逻辑顺序", "时间顺序", "空间顺序",
    "说明对象", "说明语言", "准确性", "严密性",
    "论点", "分论点", "结论",
    "说明性文字", "议论性文字",
]

# 现代文阅读一（记叙文/散文 / 课内阅读理解）- 特征较宽泛
READING1_KEYWORDS = [
    # 文体特征
    "记叙文", "散文", "小说",
    # 人物描写
    "人物形象", "人物性格", "人物心理",
    "情节", "故事情节", "开端", "发展", "高潮", "结局",
    "环境描写", "心理描写", "动作描写", "语言描写",
    "外貌描写", "神态描写", "细节描写",
    # 叙事手法
    "插叙", "倒叙", "顺叙", "补叙",
    "对比", "衬托", "烘托", "渲染", "铺垫", "伏笔", "照应",
    "以小见大", "托物言志", "借景抒情", "欲扬先抑",
    "线索", "主旨", "主题", "思想感情", "情感变化",
    # 阅读文段标记
    "（选自", "有删改", "原文", "选段", "节选",
    "下列对文章", "下列对选文", "下列对本文",
    "根据文章内容", "结合文章内容",
    "文章以", "文章主要", "文章通过", "文章描写",
    "阅读下列文段", "阅读下面文章", "阅读下面的文章",
    "阅读下面文字", "阅读下面的文字",
    # 课内阅读理解常见问法
    "选文", "本文", "文中", "文章",
    "表达效果", "表达作用", "有何作用", "有什么作用",
    "好处", "妙处", "用意", "目的",
    "为什么", "如何理解", "怎样理解",
    "修辞手法", "描写方法", "写作手法", "表现手法",
    "概括", "主要内容", "中心思想", "段落大意",
    "赏析", "品味", "体会", "感受",
    "生动形象", "具体可感", "情景交融",
    "结构上的作用", "内容上的作用",
    "开头", "结尾", "过渡", "照应",
    "画线句", "画线句子", "划线句", "划线句子",
    "加点词语", "加点的词", "加点的字",
    "朗读", "重读", "停顿", "语气",
    # 课文相关（课内阅读理解常见表述）
    "课文第", "第几段", "这几段", "这几句话",
    "联系上下文", "结合上下文", "联系全文", "结合全文",
    "联系实际", "结合实际", "联系生活",
]

# 积累运用关键词
JIYU_KEYWORDS = [
    "字音", "字形", "注音", "拼音", "汉字", "根据拼音",
    "词语", "成语", "选词填空", "词义辨析",
    "病句", "修改病句", "标点", "标点符号",
    "修辞", "仿写", "对联",
    "默写", "背诵", "根据课文内容", "根据原文",
    "文学常识", "作家", "作品", "作者简介",
    "给加点的字", "加点字", "根据意思", "解释下列词语",
    "找出下列", "圈出下列", "改正下列",
    "综合性学习", "口语交际",
    "请用", "请写出", "请补写",
]

# 阅读文段标记词（出现这些+文本较长 = reading1）
READING_PASSAGE_MARKERS = [
    "阅读下列文段", "阅读下面文章", "阅读下面的文章",
    "阅读下面文字", "阅读下面的文字",
    "阅读选文", "阅读下面的选文",
    "阅读下面的材料", "阅读下面材料",
]


def classify_question(content: str, correct_answer: str, explanation: str) -> tuple:
    """
    对单道题目进行分类
    返回: (分类名, 命中详情字符串)
    """
    text = (content or "") + " " + (correct_answer or "") + " " + (explanation or "")
    text_len = len(text)

    def count_matches(keywords):
        return sum(1 for kw in keywords if kw in text)

    def has_any(keywords):
        return any(kw in text for kw in keywords)

    # ===== 1. 文言文阅读（最高优先级）=====
    strong_hits = count_matches(CLASSICAL_STRONG)
    weak_hits = count_matches(CLASSICAL_WEAK)
    exclude_hits = count_matches(CLASSICAL_EXCLUDE)

    # 强特征词命中 >= 1，且排除特征 <= 2
    if strong_hits >= 1 and exclude_hits <= 2:
        return "classical", f"文言文-强特征{strong_hits}个"
    # 弱特征词命中 >= 2，且排除特征 <= 1
    if weak_hits >= 2 and exclude_hits <= 1:
        return "classical", f"文言文-弱特征{weak_hits}个"
    # 强1+弱1
    if strong_hits >= 1 and weak_hits >= 1:
        return "classical", f"文言文-组合命中"

    # ===== 2. 古诗阅读 =====
    strong_hits = count_matches(POETRY_STRONG)
    weak_hits = count_matches(POETRY_WEAK)
    exclude_hits = count_matches(POETRY_EXCLUDE)

    if strong_hits >= 1 and exclude_hits <= 1:
        return "poetry", f"古诗-强特征{strong_hits}个"
    if weak_hits >= 2 and exclude_hits <= 1:
        return "poetry", f"古诗-弱特征{weak_hits}个"
    if strong_hits >= 1 and weak_hits >= 1:
        return "poetry", f"古诗-组合命中"

    # ===== 3. 现代文阅读二（说明文/议论文）=====
    r2_hits = count_matches(READING2_KEYWORDS)
    if r2_hits >= 2:
        return "reading2", f"现代文二-{r2_hits}个关键词"
    if r2_hits >= 1 and ("说明" in text or "议论" in text):
        return "reading2", f"现代文二-上下文确认"

    # ===== 4. 现代文阅读一（记叙文/散文 / 含阅读文段）=====
    r1_hits = count_matches(READING1_KEYWORDS)

    # 有明确的记叙文/散文特征
    if r1_hits >= 2:
        return "reading1", f"现代文一-{r1_hits}个关键词"
    if r1_hits >= 1 and text_len > 200:
        return "reading1", f"现代文一-{r1_hits}关键词+长文本"

    # 包含阅读文段标记 + 文本较长
    has_passage = has_any(READING_PASSAGE_MARKERS)
    if has_passage and text_len > 150:
        return "reading1", f"现代文一-含阅读文段({text_len}字)"
    if has_passage:
        return "reading1", f"现代文一-含阅读文段"

    # ===== 5. 积累运用（最终兜底）=====
    jiyu_hits = count_matches(JIYU_KEYWORDS)

    # 特别处理：纯字词题（解释词语、选词填空等）
    if jiyu_hits >= 1:
        return "jiyu", f"积累运用-{jiyu_hits}个关键词"

    return "jiyu", "积累运用-兜底"


# ============ 数据库操作 ============

DB_CONFIG = {
    "host": "localhost",
    "port": 3306,
    "database": "xiaohua_class",
    "user": "root",
    "password": "13117782796a-z",
    "charset": "utf8mb4",
}


def fetch_questions():
    """获取所有未分类的语文题目"""
    conn = mysql.connector.connect(**DB_CONFIG)
    cursor = conn.cursor(dictionary=True)

    cursor.execute("""
        SELECT q.question_id, q.content, q.correct_answer, q.explanation,
               q.question_type, q.score, p.grade_id, p.semester, p.title as paper_title
        FROM exam_questions q
        JOIN exam_papers p ON q.paper_id = p.paper_id
        WHERE p.subject_id = 'chinese' AND q.is_classified = 0
        ORDER BY q.paper_id, q.question_order
    """)

    questions = cursor.fetchall()
    cursor.close()
    conn.close()
    return questions


def update_categories(updates: list):
    """批量更新分类结果到数据库"""
    if not updates:
        print("没有需要更新的记录")
        return

    conn = mysql.connector.connect(**DB_CONFIG)
    cursor = conn.cursor()

    sql = "UPDATE exam_questions SET category = %s, is_classified = 1 WHERE question_id = %s"
    batch_size = 100

    for i in range(0, len(updates), batch_size):
        batch = updates[i:i + batch_size]
        cursor.executemany(sql, batch)
        conn.commit()
        print(f"  已更新 {min(i + batch_size, len(updates))}/{len(updates)} 条")

    cursor.close()
    conn.close()


# ============ 主程序 ============

def main():
    print("=" * 60)
    print("语文题目自动分类脚本")
    print("=" * 60)

    # 1. 获取题目
    print("\n[1/4] 从数据库读取未分类题目...")
    questions = fetch_questions()
    print(f"  共读取 {len(questions)} 道题目")

    if not questions:
        print("  没有未分类题目，无需处理")
        return

    # 2. 分类
    print("\n[2/4] 开始自动分类...")
    stats = defaultdict(lambda: {"count": 0, "score_sum": 0, "samples": []})
    updates = []
    suspicious = []

    for q in questions:
        category, details = classify_question(
            q["content"], q["correct_answer"], q["explanation"]
        )

        stats[category]["count"] += 1
        stats[category]["score_sum"] += q["score"] or 0
        if len(stats[category]["samples"]) < 2:
            stats[category]["samples"].append({
                "id": q["question_id"],
                "preview": (q["content"] or "")[:60].replace("\n", " ")
            })

        updates.append((category, q["question_id"]))

        # 记录短文本被分到reading的情况（可能误判）
        text_len = len((q["content"] or "") + (q["correct_answer"] or ""))
        if category in ["reading1", "reading2"] and text_len < 100:
            suspicious.append({
                "id": q["question_id"],
                "category": category,
                "len": text_len,
                "details": details,
            })

    # 3. 打印统计
    print("\n[3/4] 分类统计结果:")
    print("-" * 60)
    print(f"{'分类':<12} {'名称':<14} {'题数':>6} {'分值':>8}")
    print("-" * 60)

    labels = {
        "classical": "文言文阅读",
        "poetry": "古诗阅读",
        "reading2": "现代文阅读二",
        "reading1": "现代文阅读一",
        "jiyu": "积累运用",
    }

    order = ["classical", "poetry", "reading2", "reading1", "jiyu"]
    total_count = 0
    total_score = 0

    for cat in order:
        if cat in stats:
            info = stats[cat]
            print(f"{cat:<12} {labels[cat]:<14} {info['count']:>6} {info['score_sum']:>8}")
            total_count += info["count"]
            total_score += info["score_sum"]

    print("-" * 60)
    print(f"{'合计':<12} {'':<14} {total_count:>6} {total_score:>8}")

    # 打印样例
    print("\n[样例] 各类别题目预览：")
    for cat in order:
        if cat in stats and stats[cat]["samples"]:
            print(f"\n  [{labels[cat]}]")
            for s in stats[cat]["samples"]:
                print(f"    {s['id']}: {s['preview']}...")

    # 可疑分类
    if suspicious:
        print(f"\n[注意] {len(suspicious)} 道短文本被分到阅读类，建议复核")

    # 4. 写入数据库
    print("\n[4/4] 写入数据库...")
    update_categories(updates)

    print("\n" + "=" * 60)
    print("分类完成！")
    print("=" * 60)

    # 按学期统计
    print("\n[附加] 按学期统计：")
    print_semester_stats()


def print_semester_stats():
    """打印按学期+分类的交叉统计"""
    conn = mysql.connector.connect(**DB_CONFIG)
    cursor = conn.cursor(dictionary=True)

    cursor.execute("""
        SELECT p.semester, q.category, COUNT(*) as cnt, SUM(q.score) as total_score
        FROM exam_questions q
        JOIN exam_papers p ON q.paper_id = p.paper_id
        WHERE p.subject_id = 'chinese' AND q.is_classified = 1
        GROUP BY p.semester, q.category
        ORDER BY p.semester, q.category
    """)

    rows = cursor.fetchall()
    cursor.close()
    conn.close()

    labels = {
        "classical": "文言文阅读",
        "poetry": "古诗阅读",
        "reading2": "现代文阅读二",
        "reading1": "现代文阅读一",
        "jiyu": "积累运用",
    }

    current_sem = ""
    for row in rows:
        if row["semester"] != current_sem:
            current_sem = row["semester"]
            print(f"\n  {current_sem}:")
        cat = row["category"] or "未分类"
        print(f"    {cat:<12}  {row['cnt']:>3}题  {row['total_score'] or 0:>5}分")


if __name__ == "__main__":
    main()
