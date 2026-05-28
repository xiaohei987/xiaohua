#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
考试数据导入工具
将JSON格式的试卷数据导入MySQL数据库

用法:
    python import_exam_data.py <json文件>
    
示例:
    python import_exam_data.py data/math_exam_7a.json
"""

import json
import sys
import os
from pathlib import Path

# 添加项目根目录到路径
project_root = Path(__file__).parent.parent
sys.path.insert(0, str(project_root / "tools"))

try:
    import pymysql
except ImportError:
    print("正在安装依赖...")
    os.system("pip install pymysql -q")
    import pymysql


def load_config():
    """加载数据库配置"""
    # 从application.yml读取配置
    config_file = project_root / "backend" / "src" / "main" / "resources" / "application.yml"
    
    db_config = {
        "host": "localhost",
        "port": 3306,
        "user": "root",
        "password": "13117782796a-z",
        "database": "xiaohua_class",
        "charset": "utf8mb4"
    }
    
    if config_file.exists():
        try:
            with open(config_file, 'r', encoding='utf-8') as f:
                content = f.read()
                # 简单解析YAML
                for line in content.split('\n'):
                    if 'password:' in line and '${DB_PASSWORD:' in line:
                        # 提取默认密码
                        start = line.find('${DB_PASSWORD:') + len('${DB_PASSWORD:')
                        end = line.find('}', start)
                        if end > start:
                            db_config["password"] = line[start:end]
                    elif 'url:' in line and 'jdbc:mysql://' in line:
                        # 解析URL
                        url = line.split('jdbc:mysql://')[1].split('?')[0]
                        if ':' in url:
                            host_port, db = url.split('/', 1)
                            if ':' in host_port:
                                db_config["host"], port_str = host_port.split(':')
                                db_config["port"] = int(port_str)
                            else:
                                db_config["host"] = host_port
                            db_config["database"] = db
        except Exception as e:
            print(f"警告: 无法读取配置文件: {e}")
    
    return db_config


def connect_db():
    """连接数据库"""
    config = load_config()
    try:
        conn = pymysql.connect(**config)
        print(f"已连接到数据库: {config['database']}@{config['host']}")
        return conn
    except Exception as e:
        print(f"数据库连接失败: {e}")
        print(f"配置: {config}")
        return None


def import_paper(conn, paper_data):
    """导入试卷数据"""
    cursor = conn.cursor()
    
    paper = paper_data.get("paper", {})
    questions = paper_data.get("questions", [])
    
    # 检查试卷是否已存在
    check_sql = "SELECT id FROM exam_papers WHERE paper_id = %s"
    cursor.execute(check_sql, (paper.get("paper_id"),))
    if cursor.fetchone():
        print(f"  试卷已存在: {paper.get('paper_id')}, 跳过")
        return False
    
    # 插入试卷
    paper_sql = """
        INSERT INTO exam_papers 
        (paper_id, subject_id, grade_id, semester, paper_type, title, 
         source_pdf, description, total_questions, total_score, time_limit, 
         difficulty, status, created_at, updated_at)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, NOW(), NOW())
    """
    
    cursor.execute(paper_sql, (
        paper.get("paper_id"),
        paper.get("subject_id"),
        paper.get("grade_id"),
        paper.get("semester"),
        paper.get("paper_type", 1),
        paper.get("title"),
        paper.get("source_pdf", ""),
        paper.get("description", ""),
        len(questions),
        paper.get("total_score", 100),
        paper.get("time_limit", 60),
        paper.get("difficulty", 2),
        paper.get("status", 1)
    ))
    
    paper_db_id = cursor.lastrowid
    print(f"  已插入试卷: {paper.get('title')} (ID: {paper_db_id})")
    
    # 插入题目
    question_sql = """
        INSERT INTO exam_questions 
        (question_id, paper_id, question_type, question_order, content, 
         options, correct_answer, explanation, score, knowledge_point, 
         has_image, image_urls, created_at)
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, NOW())
    """
    
    for q in questions:
        options_json = json.dumps(q.get("options", []), ensure_ascii=False) if q.get("options") else None
        image_urls_json = json.dumps(q.get("image_urls", []), ensure_ascii=False) if q.get("image_urls") else None
        
        cursor.execute(question_sql, (
            q.get("question_id"),
            q.get("paper_id"),
            q.get("question_type", 1),
            q.get("question_order", 1),
            q.get("content", ""),
            options_json,
            q.get("correct_answer", ""),
            q.get("explanation", ""),
            q.get("score", 1),
            q.get("knowledge_point", ""),
            1 if q.get("has_image", 0) else 0,
            image_urls_json
        ))
    
    print(f"  已插入 {len(questions)} 道题目")
    
    conn.commit()
    return True


def import_from_json(json_file):
    """从JSON文件导入数据"""
    json_file = Path(json_file)
    
    if not json_file.exists():
        print(f"错误: 文件不存在 {json_file}")
        return False
    
    with open(json_file, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    # 支持单个试卷或试卷列表
    if isinstance(data, list):
        papers = data
    elif isinstance(data, dict) and "paper" in data:
        papers = [data]
    else:
        print("错误: JSON格式不正确")
        return False
    
    conn = connect_db()
    if not conn:
        return False
    
    try:
        imported_count = 0
        for paper_data in papers:
            if import_paper(conn, paper_data):
                imported_count += 1
        
        print(f"\n导入完成! 成功导入 {imported_count} 份试卷")
        return True
        
    except Exception as e:
        print(f"导入失败: {e}")
        conn.rollback()
        return False
    finally:
        conn.close()


def batch_import(directory):
    """批量导入目录下的所有JSON文件"""
    directory = Path(directory)
    
    if not directory.exists():
        print(f"错误: 目录不存在 {directory}")
        return
    
    json_files = list(directory.glob("*.json"))
    print(f"找到 {len(json_files)} 个JSON文件\n")
    
    for json_file in json_files:
        print(f"正在导入: {json_file.name}")
        import_from_json(json_file)
        print()


def generate_sample_data():
    """生成示例数据文件"""
    sample_dir = project_root / "tools" / "sample_data"
    sample_dir.mkdir(exist_ok=True)
    
    # 数学示例试卷
    math_exam = {
        "paper": {
            "paper_id": "exam-math-7a-mid-001",
            "subject_id": "math",
            "grade_id": "7",
            "semester": "上册",
            "paper_type": 1,
            "title": "七年级数学上册期中测试卷",
            "source_pdf": "统编版数学七年级上册.pdf",
            "description": "七年级数学上册期中考试模拟试卷",
            "total_questions": 10,
            "total_score": 100,
            "time_limit": 60,
            "difficulty": 2,
            "status": 1
        },
        "questions": [
            {
                "question_id": "exam-math-7a-mid-001-q01",
                "paper_id": "exam-math-7a-mid-001",
                "question_type": 1,
                "question_order": 1,
                "content": "-3的相反数是（　　）",
                "options": ["-3", "3", "-1/3", "1/3"],
                "correct_answer": "B",
                "explanation": "相反数的定义：只有符号不同的两个数互为相反数。-3的相反数是3。",
                "score": 3,
                "knowledge_point": "相反数",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-math-7a-mid-001-q02",
                "paper_id": "exam-math-7a-mid-001",
                "question_type": 1,
                "question_order": 2,
                "content": "下列各数中，负数是（　　）",
                "options": ["|-2|", "-(-2)", "(-2)²", "-2²"],
                "correct_answer": "D",
                "explanation": "A. |-2|=2；B. -(-2)=2；C. (-2)²=4；D. -2²=-4。所以负数是D。",
                "score": 3,
                "knowledge_point": "有理数的运算",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-math-7a-mid-001-q03",
                "paper_id": "exam-math-7a-mid-001",
                "question_type": 1,
                "question_order": 3,
                "content": "数轴上点A表示-2，将点A向右移动4个单位长度，再向左移动3个单位长度，此时点A表示的数是（　　）",
                "options": ["-1", "1", "-5", "5"],
                "correct_answer": "A",
                "explanation": "-2 + 4 - 3 = -1",
                "score": 3,
                "knowledge_point": "数轴",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-math-7a-mid-001-q04",
                "paper_id": "exam-math-7a-mid-001",
                "question_type": 2,
                "question_order": 4,
                "content": "计算：(-3) × (-4) = ______",
                "options": None,
                "correct_answer": "12",
                "explanation": "负数乘以负数得正数：(-3) × (-4) = 12",
                "score": 4,
                "knowledge_point": "有理数乘法",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-math-7a-mid-001-q05",
                "paper_id": "exam-math-7a-mid-001",
                "question_type": 2,
                "question_order": 5,
                "content": "若|x| = 5，则x = ______",
                "options": None,
                "correct_answer": "±5",
                "explanation": "绝对值等于5的数有两个：5和-5",
                "score": 4,
                "knowledge_point": "绝对值",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-math-7a-mid-001-q06",
                "paper_id": "exam-math-7a-mid-001",
                "question_type": 5,
                "question_order": 6,
                "content": "计算：-2³ + (-3) × |2 - 5|",
                "options": None,
                "correct_answer": "-17",
                "explanation": "-2³ = -8，|2-5| = 3，所以 -8 + (-3) × 3 = -8 - 9 = -17",
                "score": 6,
                "knowledge_point": "有理数混合运算",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-math-7a-mid-001-q07",
                "paper_id": "exam-math-7a-mid-001",
                "question_type": 5,
                "question_order": 7,
                "content": "化简：3x² - 2x + 5 - x² + 3x - 2",
                "options": None,
                "correct_answer": "2x² + x + 3",
                "explanation": "合并同类项：(3x² - x²) + (-2x + 3x) + (5 - 2) = 2x² + x + 3",
                "score": 6,
                "knowledge_point": "整式加减",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-math-7a-mid-001-q08",
                "paper_id": "exam-math-7a-mid-001",
                "question_type": 3,
                "question_order": 8,
                "content": "某商店以每件60元的价格购进一批商品，若按每件80元出售，一个月可卖出300件。为了获得最大利润，商店决定提高售价。经调查发现，售价每提高1元，月销售量就减少10件。问：售价定为多少元时，月利润最大？最大利润是多少？",
                "options": None,
                "correct_answer": "售价定为85元时，月利润最大，最大利润为6250元",
                "explanation": "设售价提高x元，则售价为(80+x)元，销量为(300-10x)件。利润 = (80+x-60)(300-10x) = (20+x)(300-10x) = -10x² + 100x + 6000 = -10(x-5)² + 6250。当x=5时，利润最大为6250元，此时售价为85元。",
                "score": 10,
                "knowledge_point": "二次函数应用",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-math-7a-mid-001-q09",
                "paper_id": "exam-math-7a-mid-001",
                "question_type": 3,
                "question_order": 9,
                "content": "已知a、b互为相反数，c、d互为倒数，m的绝对值为2，求：(a+b)/m - cd + m²的值。",
                "options": None,
                "correct_answer": "3",
                "explanation": "a+b=0（相反数），cd=1（倒数），|m|=2所以m²=4。原式=0/m - 1 + 4 = 3",
                "score": 10,
                "knowledge_point": "代数式求值",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-math-7a-mid-001-q10",
                "paper_id": "exam-math-7a-mid-001",
                "question_type": 3,
                "question_order": 10,
                "content": "观察下列等式：1² = 1；1² + 2² = 5；1² + 2² + 3² = 14；1² + 2² + 3² + 4² = 30；...\n(1) 写出第5个等式；\n(2) 猜想1² + 2² + 3² + ... + n²的结果，并用数学归纳法证明。",
                "options": None,
                "correct_answer": "(1) 1²+2²+3²+4²+5²=55；(2) n(n+1)(2n+1)/6",
                "explanation": "(1) 1+4+9+16+25=55\n(2) 猜想：1²+2²+...+n² = n(n+1)(2n+1)/6。用数学归纳法证明即可。",
                "score": 12,
                "knowledge_point": "规律探究",
                "has_image": 0,
                "image_urls": []
            }
        ]
    }
    
    # 语文示例试卷
    chinese_exam = {
        "paper": {
            "paper_id": "exam-chinese-7a-mid-001",
            "subject_id": "chinese",
            "grade_id": "7",
            "semester": "上册",
            "paper_type": 1,
            "title": "七年级语文上册期中测试卷",
            "source_pdf": "人教版语文七年级上册.pdf",
            "description": "七年级语文上册期中考试模拟试卷",
            "total_questions": 8,
            "total_score": 100,
            "time_limit": 90,
            "difficulty": 2,
            "status": 1
        },
        "questions": [
            {
                "question_id": "exam-chinese-7a-mid-001-q01",
                "paper_id": "exam-chinese-7a-mid-001",
                "question_type": 2,
                "question_order": 1,
                "content": "《春》的作者是______，原名______。",
                "options": None,
                "correct_answer": "朱自清 自华",
                "explanation": "《春》是朱自清的经典散文，朱自清原名自华。",
                "score": 4,
                "knowledge_point": "文学常识",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-chinese-7a-mid-001-q02",
                "paper_id": "exam-chinese-7a-mid-001",
                "question_type": 2,
                "question_order": 2,
                "content": "请默写《观沧海》中描写大海壮阔景象的诗句：______，______。",
                "options": None,
                "correct_answer": "水何澹澹 山岛竦峙",
                "explanation": "'水何澹澹，山岛竦峙'描写了大海波涛汹涌、山岛高耸的壮阔景象。",
                "score": 4,
                "knowledge_point": "古诗词默写",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-chinese-7a-mid-001-q03",
                "paper_id": "exam-chinese-7a-mid-001",
                "question_type": 1,
                "question_order": 3,
                "content": "下列词语中加点字读音全部正确的一项是（　　）",
                "options": [
                    "A. 酝酿(niàng)  窠巢(kē)    黄晕(yūn)",
                    "B. 应和(hè)     嘹亮(liáo)  抖擞(sǒu)",
                    "C. 粗犷(kuàng)  静谧(mì)    吝啬(lìn)",
                    "D. 着落(zháo)   贮蓄(chǔ)   澄清(dèng)"
                ],
                "correct_answer": "B",
                "explanation": "A. 黄晕(yùn)；C. 粗犷(guǎng)；D. 着落(zhuó)，贮蓄(zhù)，澄清(chéng)。",
                "score": 3,
                "knowledge_point": "字音",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-chinese-7a-mid-001-q04",
                "paper_id": "exam-chinese-7a-mid-001",
                "question_type": 1,
                "question_order": 4,
                "content": "下列句子中没有语病的一项是（　　）",
                "options": [
                    "A. 通过这次社会实践活动，使我们开阔了视野。",
                    "B. 能否取得好成绩，关键在于平时的努力。",
                    "C. 我们要及时解决并发现学习中存在的问题。",
                    "D. 春天的济南是一个美丽的季节。"
                ],
                "correct_answer": "B",
                "explanation": "A. 缺少主语，删去'通过'或'使'；C. 语序不当，应为'发现并解决'；D. 主宾搭配不当，应为'济南的春天'。",
                "score": 3,
                "knowledge_point": "病句辨析",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-chinese-7a-mid-001-q05",
                "paper_id": "exam-chinese-7a-mid-001",
                "question_type": 3,
                "question_order": 5,
                "content": "阅读《春》选段，回答问题：\n'小草偷偷地从土里钻出来，嫩嫩的，绿绿的。园子里，田野里，瞧去，一大片一大片满是的。坐着，躺着，打两个滚，踢几脚球，赛几趟跑，捉几回迷藏。风轻悄悄的，草软绵绵的。'\n(1) '钻'字用得好，好在哪里？\n(2) 这段文字描绘了怎样的景象？表达了作者怎样的情感？",
                "options": None,
                "correct_answer": "(1)'钻'字运用拟人手法，生动形象地写出了小草破土而出的挤劲和顽强的生命力。(2)描绘了春草萌发、生机勃勃的景象，表达了作者对春天的喜爱和赞美之情。",
                "explanation": "分析词语的表达效果要从修辞手法、描写角度等方面入手。",
                "score": 10,
                "knowledge_point": "现代文阅读",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-chinese-7a-mid-001-q06",
                "paper_id": "exam-chinese-7a-mid-001",
                "question_type": 3,
                "question_order": 6,
                "content": "请结合《秋天的怀念》一文，分析文中母亲形象的特点。",
                "options": None,
                "correct_answer": "母亲是一个坚强、隐忍、充满爱心的人。她身患重病却默默承受，悉心照顾瘫痪的儿子，用自己的坚强感染儿子，体现了母爱的伟大和深沉。",
                "explanation": "分析人物形象要从人物的言行、心理描写以及情节发展等方面综合分析。",
                "score": 12,
                "knowledge_point": "人物形象分析",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-chinese-7a-mid-001-q07",
                "paper_id": "exam-chinese-7a-mid-001",
                "question_type": 3,
                "question_order": 7,
                "content": "请以'那一刻，我长大了'为题，写一篇不少于500字的记叙文。",
                "options": None,
                "correct_answer": "（作文题，无标准答案）",
                "explanation": "写作要求：1. 内容具体，有真情实感；2. 结构完整，条理清晰；3. 语言流畅，书写工整。",
                "score": 30,
                "knowledge_point": "写作",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-chinese-7a-mid-001-q08",
                "paper_id": "exam-chinese-7a-mid-001",
                "question_type": 4,
                "question_order": 8,
                "content": "《论语》十二章中'学而不思则罔，思而不学则殆'的意思是：只学习不思考就会迷惑，只思考不学习就会疑惑。",
                "options": None,
                "correct_answer": "正确",
                "explanation": "这句话强调了学习与思考相结合的重要性。",
                "score": 3,
                "knowledge_point": "文言文理解",
                "has_image": 0,
                "image_urls": []
            }
        ]
    }
    
    # 英语示例试卷
    english_exam = {
        "paper": {
            "paper_id": "exam-english-7a-mid-001",
            "subject_id": "english",
            "grade_id": "7",
            "semester": "上册",
            "paper_type": 1,
            "title": "七年级英语上册期中测试卷",
            "source_pdf": "人教版英语七年级上册.pdf",
            "description": "七年级英语上册期中考试模拟试卷",
            "total_questions": 8,
            "total_score": 100,
            "time_limit": 60,
            "difficulty": 2,
            "status": 1
        },
        "questions": [
            {
                "question_id": "exam-english-7a-mid-001-q01",
                "paper_id": "exam-english-7a-mid-001",
                "question_type": 1,
                "question_order": 1,
                "content": "—What's your name?\n—______.",
                "options": ["A. I'm fine", "B. My name's Tom", "C. I'm 12", "D. I'm a student"],
                "correct_answer": "B",
                "explanation": "问句询问姓名，应回答自己的名字。",
                "score": 2,
                "knowledge_point": "日常交际用语",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-english-7a-mid-001-q02",
                "paper_id": "exam-english-7a-mid-001",
                "question_type": 1,
                "question_order": 2,
                "content": "This is ______ book. ______ book is on the desk.",
                "options": ["A. a; The", "B. an; The", "C. the; A", "D. a; A"],
                "correct_answer": "A",
                "explanation": "第一次提到用不定冠词a/an，第二次提到用定冠词the。",
                "score": 2,
                "knowledge_point": "冠词",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-english-7a-mid-001-q03",
                "paper_id": "exam-english-7a-mid-001",
                "question_type": 2,
                "question_order": 3,
                "content": "用所给词的适当形式填空：There ______ (be) some milk in the glass.",
                "options": None,
                "correct_answer": "is",
                "explanation": "milk是不可数名词，be动词用is。",
                "score": 2,
                "knowledge_point": "主谓一致",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-english-7a-mid-001-q04",
                "paper_id": "exam-english-7a-mid-001",
                "question_type": 2,
                "question_order": 4,
                "content": "翻译：我每天早上七点起床。\n______ at 7:00 every morning.",
                "options": None,
                "correct_answer": "I get up",
                "explanation": "'起床'译为get up，主语是I，动词用原形。",
                "score": 3,
                "knowledge_point": "汉译英",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-english-7a-mid-001-q05",
                "paper_id": "exam-english-7a-mid-001",
                "question_type": 3,
                "question_order": 5,
                "content": "阅读理解：\n\nMy name is Li Ming. I'm 13 years old. I'm a student in No.1 Middle School. I have a happy family. My father is a doctor and my mother is a teacher. I like playing basketball and reading books.\n\n问题：What does Li Ming's mother do?",
                "options": None,
                "correct_answer": "She is a teacher.",
                "explanation": "文中提到'my mother is a teacher'。",
                "score": 5,
                "knowledge_point": "阅读理解",
                "has_image": 0,
                "image_urls": []
            },
            {
                "question_id": "exam-english-7a-mid-001-q06",
                "paper_id": "exam-english-7a-mid-001",
                "question_type": 3,
                "question_order": 6,
                "content": "书面表达：\n假设你是李华，你的笔友Tom来信询问你的学校生活。请你给他回信，介绍你的学校、课程、老师和同学。\n要求：1. 词数60-80；2. 内容完整，语言流畅。",
                "options": None,
                "correct_answer": "（作文题，无标准答案）",
                "explanation": "写作要点：1. 介绍学校基本情况；2. 介绍喜欢的课程；3. 介绍老师和同学；4. 表达感受。",
                "score": 15,
                "knowledge_point": "书面表达",
                "has_image": 0,
                "image_urls": []
            }
        ]
    }
    
    # 保存示例数据
    files = {
        "math_exam_7a.json": math_exam,
        "chinese_exam_7a.json": chinese_exam,
        "english_exam_7a.json": english_exam
    }
    
    for filename, data in files.items():
        filepath = sample_dir / filename
        with open(filepath, 'w', encoding='utf-8') as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
        print(f"已生成: {filepath}")
    
    return sample_dir


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("用法:")
        print("  python import_exam_data.py <json文件>")
        print("  python import_exam_data.py --batch <目录>")
        print("  python import_exam_data.py --sample")
        print("\n示例:")
        print("  python import_exam_data.py data/math_exam.json")
        print("  python import_exam_data.py --batch data/")
        print("  python import_exam_data.py --sample")
        sys.exit(1)
    
    command = sys.argv[1]
    
    if command == "--batch":
        directory = sys.argv[2] if len(sys.argv) > 2 else "sample_data"
        batch_import(directory)
    
    elif command == "--sample":
        print("正在生成示例数据...")
        sample_dir = generate_sample_data()
        print(f"\n示例数据已生成到: {sample_dir}")
        print("现在可以导入:")
        print(f"  python import_exam_data.py {sample_dir}/math_exam_7a.json")
    
    else:
        import_from_json(command)
