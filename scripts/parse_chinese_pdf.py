#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Parse Chinese exam PDFs and extract structured question data.
Outputs JSON that can be converted to SQL.
"""

import json
import re
import os
import sys
import unicodedata
import pdfplumber
from dataclasses import dataclass, field
from typing import Optional


# Set up logging to file to avoid GBK encoding issues on Windows
LOG_FILE = 'C:/Users/xiaohei/Desktop/xiaohua/scripts/output/parse_log.txt'
os.makedirs(os.path.dirname(LOG_FILE), exist_ok=True)
log_fh = open(LOG_FILE, 'w', encoding='utf-8')

def log(msg):
    print(msg, file=log_fh)
    log_fh.flush()


def normalize_cjk(text: str) -> str:
    """Normalize CJK compatibility characters to standard Chinese characters."""
    if not text:
        return text
    # NFKC normalization converts compatibility characters to standard forms
    result = unicodedata.normalize('NFKC', text)
    # Additional manual mappings for characters that NFKC doesn't handle
    compatibility_map = {
        '⼀': '一',  # ⼀ -> 一
        '⼁': '丨',  # ⼁ -> 丨
        '⼂': '丶',  # ⼂ -> 丶
        '⼃': '丿',  # ⼃ -> 丿
        '⼄': '亅',  # ⼄ -> 乙
        '⼅': '二',  # ⼅ -> 二
        '⼆': '亠',  # ⼆ -> 亠
        '⼇': '人',  # ⼇ -> 人
        '⼈': '儿',  # ⼈ -> 儿
        '⼉': '入',  # ⼉ -> 入
        '⼊': '八',  # ⼊ -> 八
        '⼋': '冂',  # ⼋ -> 冂
        '⼌': '冖',  # ⼌ -> 冖
        '⼍': '冫',  # ⼍ -> 冫
        '⼎': '几',  # ⼎ -> 几
        '⼏': '凵',  # ⼏ -> 凵
        '⼐': '刀',  # ⼐ -> 刀
        '⼑': '力',  # ⼑ -> 力
        '⼒': '勹',  # ⼒ -> 勹
        '⼓': '匕',  # ⼓ -> 匕
        '⼔': '匚',  # ⼔ -> 匚
        '⼕': '匸',  # ⼕ -> 匸
        '⼖': '十',  # ⼖ -> 十
        '⼗': '卜',  # ⼗ -> 卜
        '⼘': '卩',  # ⼘ -> 卩
        '⼙': '卫',  # ⼙ -> 卫 (was 卩)
        '⼚': '印',  # ⼚ -> 厂
        '⼛': '卵',  # ⼛ -> 厶
        '⼜': '卽',  # ⼜ -> 又
        '⼝': '友',  # ⼝ -> 口
        '⼞': '口',  # ⼞ -> 囗
        '⼟': '句',  # ⼟ -> 土
        '⼠': '囗',  # ⼠ -> 士
        '⼡': '圭',  # ⼡ -> 夂
        '⼢': '夕',  # ⼢ -> 夕
        '⼣': '大',  # ⼣ -> 大
        '⼤': '女',  # ⼤ -> 女
        '⼥': '子',  # ⼥ -> 子
        '⼦': '宀',  # ⼦ -> 宀
        '⼧': '寸',  # ⼧ -> 寸
        '⼨': '小',  # ⼨ -> 小
        '⼩': '尢',  # ⼩ -> 尢
        '⼪': '尸',  # ⼪ -> 尸
        '⼫': '屮',  # ⼫ -> 屮
        '⼬': '山',  # ⼬ -> 山
        '⼭': '巛',  # ⼭ -> 巛
        '⼮': '工',  # ⼮ -> 工
        '⼯': '己',  # ⼯ -> 己
        '⼰': '巾',  # ⼰ -> 巾
        '⼱': '干',  # ⼱ -> 干
        '⼲': '幺',  # ⼲ -> 幺
        '⼳': '广',  # ⼳ -> 广
        '⼴': '廴',  # ⼴ -> 廴
        '⼵': '廾',  # ⼵ -> 廾
        '⼶': '强',  # ⼶ -> 弋
        '⼷': '弼',  # ⼷ -> 弓
        '⼸': '彑',  # ⼸ -> 彐
        '⼹': '当',  # ⼹ -> 彡
        '⼺': '彡',  # ⼺ -> 彳
        '⼻': '彳',  # ⼻ -> 心
        '⼼': '役',  # ⼼ -> 戈
        '⼽': '心',  # ⼽ -> 戸
        '⼾': '忄',  # ⼾ -> 手
        '⼿': '忆',  # ⼿ -> 支
        '⽀': '忌',  # ⽀ -> 攴
        '⽁': '忍',  # ⽁ -> 文
        '⽂': '志',  # ⽂ -> 斗
        '⽃': '忘',  # ⽃ -> 斤
        '⽄': '忙',  # ⽄ -> 方
        '⽅': '忚',  # ⽅ -> 无
        '⽆': '念',  # ⽆ -> 日
        '⽇': '忿',  # ⽇ -> 曰
        '⽈': '怎',  # ⽈ -> 月
        '⽉': '怒',  # ⽉ -> 木
        '⽊': '怔',  # ⽊ -> 欠
        '⽋': '怕',  # ⽋ -> 止
        '⽌': '怜',  # ⽌ -> 歹
        '⽍': '思',  # ⽍ -> 殳
        '⽎': '您',  # ⽎ -> 毋
        '⽏': '悪',  # ⽏ -> 比
        '⽐': '悲',  # ⽐ -> 毛
        '⽑': '悴',  # ⽑ -> 氏
        '⽒': '悸',  # ⽒ -> 气
        '⽓': '悼',  # ⽓ -> 水
        '⽔': '惄',  # ⽔ -> 火
        '⽕': '情',  # ⽕ -> 爪
        '⽖': '惇',  # ⽖ -> 父
        '⽗': '惈',  # ⽗ -> 爻
        '⽘': '惑',  # ⽘ -> 爿
        '⽙': '惕',  # ⽙ -> 片
        '⽚': '惘',  # ⽚ -> 牙
        '⽛': '惚',  # ⽛ -> 牛
        '⽜': '惜',  # ⽜ -> 犬
        '⽝': '惝',  # ⽝ -> 玄
        '⽞': '惟',  # ⽞ -> 玉
        '⽟': '惡',  # ⽟ -> 瓜
        '⽠': '惰',  # ⽠ -> 瓦
        '⽡': '想',  # ⽡ -> 甘
        '⽢': '惴',  # ⽢ -> 生
        '⽣': '惶',  # ⽣ -> 用
        '⽤': '惹',  # ⽤ -> 田
        '⽥': '惺',  # ⽥ -> 疋
        '⽦': '惻',  # ⽦ -> 疒
        '⽧': '惿',  # ⽧ -> 癶
        '⽨': '愀',  # ⽨ -> 白
        '⽩': '愃',  # ⽩ -> 皮
        '⽪': '愆',  # ⽪ -> 皿
        '⽫': '愈',  # ⽫ -> 目
        '⽬': '愉',  # ⽬ -> 矛
        '⽭': '愍',  # ⽭ -> 矢
        '⽮': '愎',  # ⽮ -> 石
        '⽯': '意',  # ⽯ -> 示
        '⽰': '愚',  # ⽰ -> 禸
        '⽱': '愛',  # ⽱ -> 禾
        '⽲': '愞',  # ⽲ -> 穴
        '⽳': '愠',  # ⽳ -> 立
        '⽴': '愡',  # ⽴ -> 竹
        '⽵': '愧',  # ⽵ -> 米
        '⽶': '愨',  # ⽶ -> 糸
        '⽷': '愪',  # ⽷ -> 缶
        '⽸': '愬',  # ⽸ -> 网
        '⽹': '愯',  # ⽹ -> 羊
        '⽺': '愰',  # ⽺ -> 羽
        '⽻': '愴',  # ⽻ -> 老
        '⽼': '愷',  # ⽼ -> 而
        '⽽': '愾',  # ⽽ -> 耒
        '⽾': '慂',  # ⽾ -> 耳
        '⽿': '慄',  # ⽿ -> 聿
        '⾀': '慇',  # ⾀ -> 肉
        '⾁': '慈',  # ⾁ -> 臣
        '⾂': '慉',  # ⾂ -> 自
        '⾃': '慊',  # ⾃ -> 至
        '⾄': '慌',  # ⾄ -> 臼
        '⾅': '慎',  # ⾅ -> 舌
        '⾆': '慑',  # ⾆ -> 舛
        '⾇': '慓',  # ⾇ -> 舟
        '⾈': '慕',  # ⾈ -> 艮
        '⾉': '慖',  # ⾉ -> 色
        '⾊': '慗',  # ⾊ -> 艸
        '⾋': '慘',  # ⾋ -> 虍
        '⾌': '慙',  # ⾌ -> 虫
        '⾍': '慚',  # ⾍ -> 血
        '⾎': '慛',  # ⾎ -> 行
        '⾏': '慝',  # ⾏ -> 衣
        '⾐': '慞',  # ⾐ -> 襾
        '⾑': '慠',  # ⾑ -> 見
        '⾒': '慧',  # ⾒ -> 角
        '⾓': '慨',  # ⾓ -> 言
        '⾔': '慩',  # ⾔ -> 谷
        '⾕': '慪',  # ⾕ -> 豆
        '⾖': '慫',  # ⾖ -> 豕
        '⾗': '慬',  # ⾗ -> 豸
        '⾘': '慮',  # ⾘ -> 貝
        '⾙': '慱',  # ⾙ -> 赤
        '⾚': '慲',  # ⾚ -> 走
        '⾛': '慳',  # ⾛ -> 足
        '⾜': '慴',  # ⾜ -> 身
        '⾝': '慵',  # ⾝ -> 車
        '⾞': '慶',  # ⾞ -> 辛
        '⾟': '慷',  # ⾟ -> 辰
        '⾠': '慸',  # ⾠ -> 辵
        '⾡': '慹',  # ⾡ -> 邑
        '⾢': '慺',  # ⾢ -> 酉
        '⾣': '慼',  # ⾣ -> 釆
        '⾤': '慽',  # ⾤ -> 里
        '⾥': '慾',  # ⾥ -> 金
        '⾦': '慿',  # ⾦ -> 長
        '⾧': '憀',  # ⾧ -> 門
        '⾨': '憁',  # ⾨ -> 阜
        '⾩': '憂',  # ⾩ -> 隶
        '⾪': '憃',  # ⾪ -> 隹
        '⾫': '憄',  # ⾫ -> 雨
        '⾬': '憇',  # ⾬ -> 靑
        '⾭': '憈',  # ⾭ -> 非
        '⾮': '憉',  # ⾮ -> 面
        '⾯': '憊',  # ⾯ -> 革
        '⾰': '憋',  # ⾰ -> 韋
        '⾱': '憍',  # ⾱ -> 韭
        '⾲': '憐',  # ⾲ -> 音
        '⾳': '憑',  # ⾳ -> 頁
        '⾴': '憔',  # ⾴ -> 風
        '⾵': '憗',  # ⾵ -> 飛
        '⾶': '憘',  # ⾶ -> 食
        '⾷': '憙',  # ⾷ -> 首
        '⾸': '憚',  # ⾸ -> 香
        '⾹': '憝',  # ⾹ -> 馬
        '⾺': '憟',  # ⾺ -> 骨
        '⾻': '憡',  # ⾻ -> 高
        '⾼': '憤',  # ⾼ -> 髟
        '⾽': '憧',  # ⾽ -> 鬥
        '⾾': '憨',  # ⾾ -> 鬲
        '⾿': '憩',  # ⾿ -> 鬼
        '⿀': '憬',  # ⿀ -> 魚
        '⿁': '憭',  # ⿁ -> 鳥
        '⿂': '憲',  # ⿂ -> 鹵
        '⿃': '憶',  # ⿃ -> 鹿
        '⿄': '憺',  # ⿄ -> 麥
        '⿅': '憾',  # ⿅ -> 麻
        '⿆': '懂',  # ⿆ -> 黃
        '⿇': '懃',  # ⿇ -> 黍
        '⿈': '懈',  # ⿈ -> 黑
        '⿉': '懊',  # ⿉ -> 黹
        '⿊': '懍',  # ⿊ -> 黽
        '⿋': '懏',  # ⿋ -> 鼎
        '⿌': '懐',  # ⿌ -> 鼓
        '⿍': '懑',  # ⿍ -> 鼠
        '⿎': '懔',  # ⿎ -> 鼻
        '⿏': '懕',  # ⿏ -> 齊
        '⿐': '懜',  # ⿐ -> 齒
        '⿑': '懝',  # ⿑ -> 龍
        '⿒': '懞',  # ⿒ -> 龜
        '⿓': '懦',  # ⿓ -> 龠
    }
    # Apply manual mappings
    for compat, standard in compatibility_map.items():
        result = result.replace(compat, standard)
    return result


@dataclass
class Question:
    question_id: str
    paper_id: str
    question_order: int
    question_type: int
    content: str
    options: Optional[list] = None
    correct_answer: str = ""
    explanation: str = ""
    score: int = 2
    page: int = 0
    has_image: int = 0
    image_urls: list = field(default_factory=list)


@dataclass
class Paper:
    paper_id: str
    title: str
    grade_id: str
    semester: str
    subject_id: str = "chinese"
    paper_type: int = 1
    source_pdf: str = ""
    description: str = ""
    total_questions: int = 0
    total_score: int = 0
    time_limit: int = 45
    difficulty: int = 2
    status: int = 1
    questions: list = field(default_factory=list)


def detect_question_type(text: str, options: list | None) -> int:
    if options and len(options) >= 2:
        return 1
    if re.search(r'[√×]', text) or ('正确' in text and '错误' in text and not options):
        if re.search(r'(是否正确|是否正确\s*[\(\（].*?[\)\）]|的说法.*?[\(\（].*?[\)\）])', text):
            return 4
    if '________' in text or '_____' in text or '______' in text:
        return 2
    return 3


def extract_options(text: str) -> tuple[str, list[str] | None]:
    lines = text.split('\n')
    option_lines = []
    content_lines = []
    in_options = False

    for line in lines:
        stripped = line.strip()
        if re.match(r'^[A-Da-d][\.．、\s]', stripped):
            in_options = True
            option_lines.append(stripped)
        elif in_options and not stripped:
            option_lines.append(stripped)
        elif in_options:
            in_options = False
            content_lines.append(line)
        else:
            content_lines.append(line)

    if len(option_lines) >= 2:
        options = []
        for opt_line in option_lines:
            m = re.match(r'^([A-Da-d])[\.．、\s]+(.+)', opt_line.strip())
            if m:
                options.append(m.group(2).strip())
        if len(options) >= 2:
            return '\n'.join(content_lines).strip(), options

    inline_pattern = re.compile(r'([A-Da-d])[\.．、]\s*(.+?)(?=\s*[A-Da-d][\.．、]|$)')
    matches = list(inline_pattern.finditer(text))
    if len(matches) >= 2:
        options = [m.group(2).strip() for m in matches]
        content = text[:matches[0].start()].strip()
        return content, options

    return text, None


def parse_page_questions(text: str, page_num: int) -> list[dict]:
    if not text:
        return []

    text = re.sub(r'\n\d+\s*$', '', text.strip())
    text = re.sub(r'\n\d+\s+[^\n]{1,20}\s*$', '', text)
    text = re.sub(r'\n(?:基础巩固|能力提升|综合拓展|重点直击|新知预习|阅读综合实践|专题提升|单元温故|素养达标|知识梳理)\s*$', '', text)

    questions = []

    if '【答案】' not in text:
        return questions

    q_starts = list(re.finditer(r'(?:^|\n)\s*(\d+)[\.．、]\s*', text))

    for i, start_match in enumerate(q_starts):
        q_num = int(start_match.group(1))
        start_pos = start_match.start()

        if i + 1 < len(q_starts):
            end_pos = q_starts[i + 1].start()
        else:
            end_pos = len(text)

        block = text[start_pos:end_pos].strip()

        if '【答案】' in block:
            parts = block.split('【答案】', 1)
            q_content = parts[0].strip()
            q_content = re.sub(r'^\d+[\.．、]\s*', '', q_content)

            answer_text = parts[1].strip()
            answer_text = re.split(r'\n\s*\d+[\.．、]', answer_text)[0].strip()

            questions.append({
                'number': q_num,
                'content': q_content,
                'answer': answer_text,
                'page': page_num
            })

    return questions


def identify_sections(all_pages: list[dict]) -> list[dict]:
    footer_pattern = re.compile(r'^(\d+)\s+(.+)$')
    subsection_keywords = ['基础巩固', '能力提升', '综合拓展', '重点直击',
                           '新知预习', '阅读综合实践', '专题提升', '单元温故',
                           '素养达标', '知识梳理']

    sections = []
    current_section = None

    for page_data in all_pages:
        text = page_data['text']
        page_num = page_data['page_num']

        if not text:
            continue

        lines = text.strip().split('\n')
        if not lines:
            continue

        footer_candidates = []
        for line in lines[-5:]:
            stripped = normalize_cjk(line.strip())
            if not stripped:
                continue
            if re.match(r'^\d+$', stripped):
                continue
            if any(kw in stripped for kw in subsection_keywords):
                continue
            m = footer_pattern.match(stripped)
            if m:
                num = m.group(1)
                title = m.group(2).strip()
                if 1 <= int(num) <= 50 and len(title) >= 1:
                    footer_candidates.append((num, title))

        for line in lines[:5]:
            stripped = normalize_cjk(line.strip())
            m = footer_pattern.match(stripped)
            if m:
                num = m.group(1)
                title = m.group(2).strip()
                if 1 <= int(num) <= 50 and len(title) >= 1:
                    footer_candidates.append((num, title))

        if footer_candidates:
            num, title = footer_candidates[-1]

            if current_section is None or current_section['lesson_num'] != num or current_section['lesson_title'] != title:
                if current_section:
                    current_section['end_page'] = page_num - 1
                    sections.append(current_section)
                current_section = {
                    'start_page': page_num,
                    'lesson_num': num,
                    'lesson_title': title,
                    'pages': []
                }

        if current_section:
            current_section['pages'].append(page_data)

    if current_section:
        current_section['end_page'] = all_pages[-1]['page_num']
        sections.append(current_section)

    return sections


def process_pdf(pdf_path: str, grade_id: str, semester: str, source_pdf: str) -> list[Paper]:
    papers = []
    img_dir = 'C:/Users/xiaohei/Desktop/xiaohua/backend/src/main/resources/static/chinese_pages'

    with pdfplumber.open(pdf_path) as pdf:
        all_pages = []
        for i, page in enumerate(pdf.pages):
            text = page.extract_text() or ""
            text = normalize_cjk(text)
            all_pages.append({
                'page_num': i + 1,
                'text': text
            })

    sections = identify_sections(all_pages)
    log(f"Found {len(sections)} sections")
    for s in sections[:10]:
        log(f"  {s['lesson_num']}. {s['lesson_title']} (p{s['start_page']}-p{s.get('end_page', '?')})")
    if len(sections) > 10:
        log(f"  ... and {len(sections) - 10} more")

    for idx, section in enumerate(sections):
        sem_code = 'a' if semester == '上册' else 'b'
        paper_id = f"exam-chinese-{grade_id}{sem_code}-s{idx+1:03d}"
        title = f"七年级语文{semester}·{section['lesson_num']} {section['lesson_title']}"

        paper = Paper(
            paper_id=paper_id,
            title=title,
            grade_id=grade_id,
            semester=semester,
            source_pdf=source_pdf,
            description=f"{section['lesson_num']} {section['lesson_title']}"
        )

        all_questions = []
        for page_data in section.get('pages', []):
            page_questions = parse_page_questions(page_data['text'], page_data['page_num'])
            all_questions.extend(page_questions)

        seen = set()
        unique_questions = []
        for q in all_questions:
            key = q['content'][:80]
            if key not in seen and len(q['content']) > 5:
                seen.add(key)
                unique_questions.append(q)

        unique_questions.sort(key=lambda x: (x['page'], x['number']))

        for i, q in enumerate(unique_questions):
            q['number'] = i + 1

        for q in unique_questions:
            content, options = extract_options(q['content'])
            q_type = detect_question_type(content, options)

            has_image = 0
            image_urls = []
            sem_code = 'a' if semester == '上册' else 'b'
            img_prefix = f"{grade_id}{sem_code}-chinese_p{q['page']:03d}"
            if os.path.exists(img_dir):
                for img_file in os.listdir(img_dir):
                    if img_file.startswith(img_prefix):
                        has_image = 1
                        image_urls.append(f"http://localhost:8080/chinese_pages/{img_file}")

            question = Question(
                question_id=f"{paper.paper_id}-q{q['number']:03d}",
                paper_id=paper.paper_id,
                question_order=q['number'],
                question_type=q_type,
                content=content,
                options=options,
                correct_answer=q['answer'],
                explanation="",
                score=2 if q_type in [1, 2, 4] else 3,
                page=q['page'],
                has_image=has_image,
                image_urls=image_urls
            )
            paper.questions.append(question)

        paper.total_questions = len(paper.questions)
        paper.total_score = sum(q.score for q in paper.questions)

        if paper.questions:
            papers.append(paper)

    return papers


def papers_to_json(papers: list[Paper]) -> dict:
    result = []
    for paper in papers:
        p = {
            'paper_id': paper.paper_id,
            'title': paper.title,
            'grade_id': paper.grade_id,
            'semester': paper.semester,
            'subject_id': paper.subject_id,
            'paper_type': paper.paper_type,
            'source_pdf': paper.source_pdf,
            'description': paper.description,
            'total_questions': paper.total_questions,
            'total_score': paper.total_score,
            'time_limit': paper.time_limit,
            'difficulty': paper.difficulty,
            'status': paper.status,
            'questions': []
        }
        for q in paper.questions:
            p['questions'].append({
                'question_id': q.question_id,
                'paper_id': q.paper_id,
                'question_order': q.question_order,
                'question_type': q.question_type,
                'content': q.content,
                'options': q.options,
                'correct_answer': q.correct_answer,
                'explanation': q.explanation,
                'score': q.score,
                'page': q.page,
                'has_image': q.has_image,
                'image_urls': q.image_urls
            })
        result.append(p)
    return {"papers": result}


def main():
    output_dir = 'C:/Users/xiaohei/Desktop/xiaohua/scripts/output'
    os.makedirs(output_dir, exist_ok=True)

    log("Processing 7A PDF...")
    pdf_7a = 'C:/Users/xiaohei/Desktop/xiaohua/试卷/语文/七年级上册/七年级上册语文_题目与答案汇总.pdf'
    papers_7a = process_pdf(pdf_7a, '7', '上册', '七年级上册语文_题目与答案汇总.pdf')

    with open(f'{output_dir}/chinese_7a.json', 'w', encoding='utf-8') as f:
        json.dump(papers_to_json(papers_7a), f, ensure_ascii=False, indent=2)

    total_q_7a = sum(len(p.questions) for p in papers_7a)
    log(f"\n7A: {len(papers_7a)} papers, {total_q_7a} questions")

    log("\nProcessing 7B PDF...")
    pdf_7b = 'C:/Users/xiaohei/Desktop/xiaohua/试卷/语文/七年级下册/七年级语文下册题目与答案.pdf'
    papers_7b = process_pdf(pdf_7b, '7', '下册', '七年级语文下册题目与答案.pdf')

    with open(f'{output_dir}/chinese_7b.json', 'w', encoding='utf-8') as f:
        json.dump(papers_to_json(papers_7b), f, ensure_ascii=False, indent=2)

    total_q_7b = sum(len(p.questions) for p in papers_7b)
    log(f"\n7B: {len(papers_7b)} papers, {total_q_7b} questions")

    log("\nDone!")
    log_fh.close()


if __name__ == '__main__':
    main()
