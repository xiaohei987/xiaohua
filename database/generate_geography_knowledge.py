#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
地理知识点数据转换脚本
将 geography_knowledge.dart 中的数据拆分为 knowledge_points 表格式
"""

import json
import re
import os
import sys

# ==================== 配置 ====================
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
DART_FILE = os.path.join(SCRIPT_DIR, '../src/frontend/lib/data/geography/geography_knowledge.dart')
OUTPUT_SQL = os.path.join(SCRIPT_DIR, 'geography_knowledge_seed.sql')


def unescape_dart_string(s):
    """将 Dart 字符串转义还原为普通字符串"""
    result = []
    i = 0
    while i < len(s):
        if s[i] == '\\' and i + 1 < len(s):
            next_char = s[i + 1]
            if next_char == 'n':
                result.append('\n')
                i += 2
            elif next_char == 't':
                result.append('\t')
                i += 2
            elif next_char == 'r':
                result.append('\r')
                i += 2
            elif next_char == '\\':
                result.append('\\')
                i += 2
            elif next_char == '"':
                result.append('"')
                i += 2
            elif next_char == "'":
                result.append("'")
                i += 2
            else:
                result.append(s[i])
                i += 1
        else:
            result.append(s[i])
            i += 1
    return ''.join(result)


def parse_dart_file(filepath):
    """解析 Dart 文件，提取课程数据"""
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    lessons = []

    # 找到 geographyLessons map 的开始和结束
    start_marker = 'const Map<String, GeographyLessonMeta> geographyLessons = {'
    end_marker = '};\n\nconst Map<String, List<GeographyUnitMeta>>'

    start_idx = content.find(start_marker)
    end_idx = content.find(end_marker)

    if start_idx == -1 or end_idx == -1:
        print("错误：无法找到 geographyLessons 的定义")
        return []

    lessons_text = content[start_idx + len(start_marker):end_idx]

    # 按 GeographyLessonMeta( 分割
    lesson_blocks = lessons_text.split('GeographyLessonMeta(')

    for block in lesson_blocks[1:]:  # 第一个是空或 map key
        # 提取 lessonId
        lesson_id_match = re.search(r"lessonId:\s*'([^']+)'", block)
        if not lesson_id_match:
            continue
        lesson_id = lesson_id_match.group(1)

        # 提取 title
        title_match = re.search(r"title:\s*'([^']+)'", block)
        title = title_match.group(1) if title_match else ''

        # 提取 contentJson
        json_start = block.find("contentJson: '")
        if json_start == -1:
            continue

        json_start += len("contentJson: '")
        # 找到匹配的结束引号（处理转义）
        json_end = json_start
        while json_end < len(block):
            if block[json_end] == "'" and (json_end == json_start or block[json_end - 1] != '\\'):
                break
            json_end += 1

        if json_end >= len(block):
            continue

        content_json_raw = block[json_start:json_end]
        # Dart 字符串还原
        content_json_str = unescape_dart_string(content_json_raw)

        try:
            content_data = json.loads(content_json_str)
        except json.JSONDecodeError as e:
            print(f"警告：无法解析 {lesson_id} 的 JSON: {e}")
            # 打印前 100 个字符帮助调试
            print(f"  内容前100字: {content_json_str[:100]}")
            continue

        lessons.append({
            'lessonId': lesson_id,
            'title': title,
            'contentJson': content_data,
        })

    return lessons


# 地理专有名词词典（用于关键词提取）
GEO_KEYWORDS = {
    # 大洲大洋
    '亚洲', '非洲', '北美洲', '南美洲', '南极洲', '欧洲', '大洋洲',
    '太平洋', '大西洋', '印度洋', '北冰洋',
    # 国家地区
    '中国', '日本', '印度', '俄罗斯', '美国', '巴西', '澳大利亚',
    '沙特阿拉伯', '伊拉克', '伊朗', '科威特', '阿联酋', '以色列',
    '英国', '法国', '德国', '意大利', '西班牙', '荷兰', '瑞士',
    '泰国', '越南', '缅甸', '柬埔寨', '印度尼西亚', '新加坡',
    '埃及', '南非', '刚果', '韩国', '朝鲜', '蒙古', '菲律宾', '马来西亚',
    '孟加拉国', '巴基斯坦', '尼泊尔', '不丹', '斯里兰卡', '马尔代夫',
    '挪威', '瑞典', '芬兰', '丹麦', '冰岛', '波兰', '捷克', '奥地利',
    '匈牙利', '罗马尼亚', '保加利亚', '希腊', '葡萄牙', '比利时',
    '卢森堡', '爱尔兰', '乌克兰', '白俄罗斯', '哈萨克斯坦', '乌兹别克斯坦',
    '吉尔吉斯斯坦', '塔吉克斯坦', '土库曼斯坦', '格鲁吉亚', '阿塞拜疆',
    '亚美尼亚', '叙利亚', '黎巴嫩', '约旦', '巴勒斯坦', '也门', '阿曼',
    '卡塔尔', '巴林', '利比亚', '阿尔及利亚', '突尼斯', '摩洛哥', '苏丹',
    '埃塞俄比亚', '索马里', '肯尼亚', '坦桑尼亚', '乌干达', '卢旺达',
    '赞比亚', '津巴布韦', '博茨瓦纳', '纳米比亚', '莫桑比克', '马达加斯加',
    '毛里求斯', '塞舌尔', '加纳', '尼日利亚', '喀麦隆', '安哥拉',
    '加拿大', '墨西哥', '古巴', '牙买加', '海地', '多米尼加', '巴拿马',
    '哥伦比亚', '委内瑞拉', '厄瓜多尔', '秘鲁', '玻利维亚', '智利',
    '阿根廷', '乌拉圭', '巴拉圭', '危地马拉', '洪都拉斯', '萨尔瓦多',
    '尼加拉瓜', '哥斯达黎加', '新西兰', '斐济', '巴布亚新几内亚',
    # 中国地理
    '青藏高原', '喜马拉雅山脉', '珠穆朗玛峰', '长江', '黄河', '恒河',
    '塔里木盆地', '准噶尔盆地', '柴达木盆地', '四川盆地',
    '东北平原', '华北平原', '长江中下游平原',
    '内蒙古高原', '黄土高原', '云贵高原',
    '大兴安岭', '太行山', '巫山', '雪峰山',
    '秦岭', '淮河', '昆仑山', '天山', '祁连山', '横断山脉',
    '台湾岛', '海南岛', '舟山群岛', '南海诸岛',
    '鄱阳湖', '洞庭湖', '太湖', '洪泽湖', '巢湖',
    '珠江', '黑龙江', '松花江', '辽河', '海河', '淮河',
    '京杭大运河', '三峡', '葛洲坝', '小浪底',
    # 世界地理
    '阿尔卑斯山脉', '落基山脉', '安第斯山脉', '喜马拉雅山',
    '乌拉尔山脉', '大高加索山脉', '阿特拉斯山脉', '德拉肯斯山脉',
    '亚马孙平原', '西西伯利亚平原', '东欧平原', '西欧平原', '波德平原',
    '巴西高原', '德干高原', '东非高原', '南非高原', '埃塞俄比亚高原',
    '刚果盆地', '马来群岛', '中南半岛', '印度半岛', '阿拉伯半岛',
    '斯堪的纳维亚半岛', '伊比利亚半岛', '亚平宁半岛', '巴尔干半岛',
    '小亚细亚半岛', '朝鲜半岛', '马来半岛',
    '波斯湾', '红海', '阿拉伯海', '地中海', '黑海', '里海', '死海',
    '白令海峡', '马六甲海峡', '霍尔木兹海峡', '土耳其海峡', '苏伊士运河',
    '巴拿马运河', '直布罗陀海峡', '英吉利海峡', '莫桑比克海峡', '台湾海峡',
    '琼州海峡', '曼德海峡', '朝鲜海峡', '对马海峡', '津轻海峡',
    '伏尔加河', '湄公河', '鄂毕河', '叶尼塞河', '勒拿河',
    '印度河', '底格里斯河', '幼发拉底河', '恒河', '尼罗河', '刚果河',
    '尼日尔河', '赞比西河', '多瑙河', '莱茵河', '塞纳河', '泰晤士河',
    '密西西比河', '密苏里河', '科罗拉多河', '哥伦比亚河', '圣劳伦斯河',
    '亚马孙河', '巴拉那河', '乌拉圭河', '墨累河', '达令河',
    '贝加尔湖', '里海', '死海', '维多利亚湖', '坦噶尼喀湖',
    '马拉开波湖', '五大湖', '苏必利尔湖', '密歇根湖', '休伦湖',
    '伊利湖', '安大略湖',
    '撒哈拉沙漠', '塔克拉玛干沙漠', '阿塔卡马沙漠', '维多利亚大沙漠',
    '卡拉哈里沙漠', '纳米布沙漠', '内夫得沙漠', '鲁卜哈利沙漠',
    '东非大裂谷', '马里亚纳海沟', '富士山', '乞力马扎罗山',
    '科迪勒拉山系', '阿巴拉契亚山脉', '喀尔巴阡山脉', '比利牛斯山脉',
    '亚平宁山脉', '兴都库什山脉', '扎格罗斯山脉', '乞拉朋齐',
    # 城市
    '北京', '上海', '广州', '深圳', '香港', '澳门', '天津', '重庆',
    '成都', '武汉', '西安', '南京', '杭州', '苏州', '郑州', '长沙',
    '沈阳', '大连', '青岛', '厦门', '宁波', '哈尔滨', '长春', '济南',
    '石家庄', '太原', '呼和浩特', '乌鲁木齐', '拉萨', '昆明', '贵阳',
    '南宁', '海口', '福州', '南昌', '合肥', '兰州', '银川', '西宁',
    '台北', '高雄',
    '东京', '京都', '大阪', '名古屋', '横滨', '神户', '札幌', '福冈',
    '孟买', '新德里', '班加罗尔', '加尔各答', '海得拉巴', '金奈',
    '莫斯科', '圣彼得堡', '伏尔加格勒', '新西伯利亚', '叶卡捷琳堡',
    '华盛顿', '纽约', '洛杉矶', '旧金山', '芝加哥', '休斯顿', '费城',
    '波士顿', '西雅图', '迈阿密', '底特律', '达拉斯', '丹佛', '亚特兰大',
    '悉尼', '墨尔本', '堪培拉', '布里斯班', '珀斯', '阿德莱德',
    '巴西利亚', '圣保罗', '里约热内卢', '萨尔瓦多', '累西腓', '贝洛奥里藏特',
    '伦敦', '巴黎', '柏林', '罗马', '米兰', '马德里', '巴塞罗那', '里斯本',
    '麦加', '耶路撒冷', '麦地那', '大马士革', '巴格达', '德黑兰', '喀布尔',
    '曼谷', '仰光', '万象', '河内', '胡志明市', '吉隆坡', '雅加达', '马尼拉',
    '首尔', '平壤', '乌兰巴托', '伊斯兰堡', '达卡', '科伦坡', '加德满都',
    '开罗', '亚历山大', '开普敦', '约翰内斯堡', '内罗毕', '亚的斯亚贝巴',
    '拉各斯', '卡萨布兰卡', '阿尔及尔', '突尼斯城', '的黎波里',
    '多伦多', '温哥华', '蒙特利尔', '渥太华', '卡尔加里',
    '墨西哥城', '瓜达拉哈拉', '哈瓦那', '圣多明各',
    '波哥大', '利马', '基多', '圣地亚哥', '布宜诺斯艾利斯', '蒙得维的亚',
    '惠灵顿', '奥克兰', '莫尔兹比港', '苏瓦',
    # 地理概念
    '赤道', '本初子午线', '经线', '纬线', '经纬网',
    '回归线', '极圈', '北极', '南极', '地轴', '北极星',
    '自转', '公转', '昼夜交替', '四季变化', '极昼', '极夜', '昼夜长短',
    '春分', '夏至', '秋分', '冬至', '太阳直射',
    '五带', '热带', '温带', '寒带', '亚热带', '北温带', '南温带', '北寒带', '南寒带',
    '等高线', '海拔', '相对高度', '比例尺', '图例', '注记',
    '山峰', '山脊', '山谷', '鞍部', '陡崖',
    '平原', '高原', '山地', '丘陵', '盆地',
    '大陆架', '大陆坡', '海沟', '洋盆', '大洋中脊',
    '季风', '季风气候', '大陆性气候', '海洋性气候',
    '热带雨林气候', '热带草原气候', '热带沙漠气候', '热带季风气候',
    '亚热带季风气候', '地中海气候', '温带季风气候', '温带海洋性气候',
    '温带大陆性气候', '寒带气候', '高原山地气候',
    '气温', '降水', '气候', '天气', '地形', '地势',
    '气温曲线图', '降水量柱状图', '等温线',
    '地形雨', '对流雨', '锋面雨',
    '空气质量', '污染指数', 'PM2.5',
    # 组织
    '联合国', 'WTO', '欧盟', 'APEC', '东盟', 'IOC', '北约', '非盟',
    '亚太经合组织', '东南亚国家联盟', '世界贸易组织', '国际奥委会',
    # 其他
    '太阳系', '银河系', '宇宙', '地球', '月球', '火星', '水星', '金星', '木星', '土星', '天王星', '海王星',
    '人造卫星', '空间站', '天眼', '祝融号', '嫦娥', '神舟', '天宫', '东方红',
    '麦哲伦', '魏格纳', '哥伦布', '郑和', '玄奘', '马可·波罗',
    '基督教', '伊斯兰教', '佛教', '犹太教', '穆斯林', '清真寺', '教堂', '寺庙',
    '白种人', '黄种人', '黑种人',
    '发达国家', '发展中国家', '南北对话', '南南合作',
    '绿色革命', '可持续发展', '生态农业', '节水农业', '滴灌',
    '加工贸易', '高新技术产业', '信息产业', '石油工业', '钢铁工业',
    '汽车工业', '电子工业', '纺织工业', '造船工业', '航空航天',
    '羊毛', '棉花', '咖啡', '甘蔗', '柑橘', '油棕', '椰子', '蕉麻', '橡胶',
    '天然橡胶', '棕榈油', '水稻', '小麦', '玉米', '大豆',
    '铁矿石', '煤炭', '石油', '天然气', '铝土矿', '铜矿', '金矿', '金刚石',
    '泰加林', '针叶林', '热带雨林', '热带草原', '常绿阔叶林', '落叶阔叶林',
    '苔原', '冰原', '草原', '荒漠', '湿地', '沼泽',
    '火山', '地震', '海啸', '台风', '飓风', '龙卷风', '沙尘暴', '泥石流',
    '滑坡', '崩塌', '洪涝', '干旱', '寒潮', '梅雨',
    '人口', '人口密度', '人口分布', '人口增长', '出生率', '死亡率', '自然增长率',
    '城市化', '城市', '乡村', '聚落', '城镇',
    '民族', '语言', '宗教', '文化', '习俗', '节日', '服饰', '饮食',
    '农业', '工业', '服务业', '畜牧业', '种植业', '渔业', '林业',
    '粗放农业', '集约农业', '灌溉农业', '旱作农业', '水田', '旱地',
    '商品谷物农业', '大牧场放牧业', '乳畜业', '混合农业',
    '工业区位', '工业区', '高新技术产业区', '硅谷',
    '交通运输', '铁路', '公路', '航空', '水运', '管道运输',
    '旅游资源', '旅游业', '世界遗产', '文化遗产', '自然遗产',
    '环境问题', '环境污染', '生态破坏', '全球变暖', '臭氧层破坏',
    '酸雨', '水土流失', '土地荒漠化', '盐碱化', '红漠化',
    '石漠化', '森林破坏', '生物多样性减少',
    '资源短缺', '能源危机', '水资源短缺', '耕地减少',
}

# 停用词
STOP_WORDS = {
    '的', '了', '和', '是', '在', '有', '我', '他', '她', '它', '你', '们', '这', '那',
    '与', '或', '及', '等', '之', '其', '为', '以', '而', '于', '由', '被', '把', '从',
    '到', '向', '往', '对', '关于', '根据', '按照', '由于', '因为', '所以', '因此', '但是',
    '而且', '并且', '或者', '还是', '不仅', '不但', '虽然', '尽管', '如果', '即使', '只要',
    '只有', '无论', '不管', '一边', '一方面', '首先', '其次', '然后', '最后', '总之',
    '例如', '比如', '像', '似的', '一样', '一般', '通常', '常常', '经常', '往往',
    '可以', '能够', '可能', '应该', '应当', '必须', '需要', '要', '会', '能', '可',
    '很', '非常', '特别', '十分', '相当', '比较', '更', '最', '太', '极', '较',
    '上', '下', '中', '内', '外', '里', '间', '旁', '边', '面', '头', '部', '侧',
    '前', '后', '左', '右', '东', '西', '南', '北', '周围', '附近',
    '个', '种', '类', '些', '部分', '方面', '程度', '水平', '情况', '问题', '方法',
    '进行', '表示', '说明', '认为', '知道', '了解', '得到', '成为', '具有', '产生',
    '形成', '发生', '发展', '变化', '增加', '减少', '提高', '降低', '扩大', '缩小',
    '使', '让', '令', '叫', '请', '求', '给', '替', '帮', '为', '对',
    '着', '过', '看', '说', '做', '来', '去', '就', '都', '也', '还',
    '又', '再', '却', '但', '已', '正', '正在', '将', '曾', '刚', '才',
    '主要', '重要', '基本', '根本', '核心', '关键', '本质', '性质', '特点', '特征',
    '原因', '结果', '目的', '意义', '作用', '影响', '效果', '好处', '坏处',
    '一个', '一种', '一些', '这些', '那些', '哪个', '什么', '怎么', '为什么',
    '其中', '这里', '那里', '哪里', '到处', '处处', '各', '每', '全', '整',
    '时', '时候', '期间', '时刻', '时间', '年代', '世纪', '时代', '时期',
    '多', '少', '大', '小', '高', '低', '长', '短', '宽', '窄', '深', '浅',
    '新', '旧', '老', '早', '晚', '快', '慢', '好', '坏', '美', '丑',
    '一', '二', '三', '四', '五', '六', '七', '八', '九', '十', '几', '许多',
    '的', '地', '得', '吗', '呢', '吧', '啊', '哦', '嗯',
    '该', '此', '某', '另', '别', '其余', '其他', '另外',
    '各', '诸', '凡', '即', '若', '令', '设', '如',
    '待', '及', '以及', '还有', '此外', '除此',
    '不但', '不仅', '不只', '不光', '不单', '不独',
    '况且', '何况', '再说', '再者',
    '虽说', '固然', '诚然',
    '可是', '然而', '不过', '只是', '偏偏',
    '因为', '由于', '因此', '因而', '所以', '于是', '从而',
    '假如', '倘若', '要是', '若是', '万一',
    '即便', '哪怕', '纵然',
    '与其', '宁可', '宁愿', '宁肯', '不如', '毋宁',
    '要么', '或者', '还是', '或', '或是',
    '既', '既然', '基于', '鉴于',
    '除开', '除去', '除非', '除却',
    '相关', '涉及', '关系到',
    '依照', '遵照', '依据', '据',
    '经由', '通过',
    '为着', '以便', '以免', '以防',
    '伴随', '跟着', '连同',
    '针对',
    '除去', '除开', '除却', '除外',
    '至', '直到', '以至', '以至于',
    '临', '趁', '趁着', '乘',
    '似', '若',
}


def split_concept_content(content_text):
    """将核心知识内容拆分为1-2个知识点"""
    if len(content_text) <= 200:
        return [content_text]

    # 尝试按段落（双换行）拆分
    paragraphs = [p.strip() for p in content_text.split('\n\n') if p.strip()]

    if len(paragraphs) >= 2:
        # 如果段落数 >= 2，按段落拆分
        mid = len(paragraphs) // 2
        first_half = '\n\n'.join(paragraphs[:mid])
        second_half = '\n\n'.join(paragraphs[mid:])
        return [first_half, second_half]

    # 否则按字数大致平分，在句号处切割
    mid_len = len(content_text) // 2
    # 从 mid_len 开始找句号
    split_pos = content_text.find('。', mid_len)
    if split_pos == -1:
        split_pos = content_text.find('；', mid_len)
    if split_pos == -1:
        split_pos = mid_len

    first = content_text[:split_pos + 1]
    second = content_text[split_pos + 1:]
    return [first, second]


def split_key_points(items):
    """将要点总结拆分为1-2个知识点"""
    if len(items) <= 4:
        return ['\n'.join(items)]
    else:
        mid = len(items) // 2
        first = '\n'.join(items[:mid])
        second = '\n'.join(items[mid:])
        return [first, second]


import jieba


def extract_keywords(text, max_keywords=10):
    """使用 jieba 分词从文本中提取关键词"""
    keywords = []

    # 1. 优先匹配地理专有名词（按长度降序，优先匹配长的）
    sorted_geo_keywords = sorted(GEO_KEYWORDS, key=len, reverse=True)
    for word in sorted_geo_keywords:
        if word in text and word not in keywords:
            keywords.append(word)

    # 2. 提取数字+单位组合
    number_patterns = re.findall(r'\d+(?:\.\d+)?\s*[多余几约]*\s*[万千亿]?\s*[平方千米公里米℃度]', text)
    for kw in number_patterns[:5]:
        kw = kw.strip()
        if kw not in keywords and len(kw) >= 2:
            keywords.append(kw)

    # 3. 使用 jieba 分词提取高频有意义词汇
    if len(keywords) < max_keywords:
        words = jieba.lcut(text)
        # 统计词频
        word_freq = {}
        for word in words:
            word = word.strip()
            if (len(word) >= 2 and
                word not in STOP_WORDS and
                not re.match(r'^\d+$', word) and
                not re.match(r'^[一二三四五六七八九十百千万亿]+$', word) and
                not re.match(r'^[^一-鿿]+$', word)):  # 不能是纯非中文
                word_freq[word] = word_freq.get(word, 0) + 1

        # 按频率排序，优先选择高频词
        sorted_words = sorted(word_freq.items(), key=lambda x: (-x[1], -len(x[0])))
        for word, freq in sorted_words:
            if word not in keywords and len(keywords) < max_keywords:
                keywords.append(word)

    # 4. 如果仍然不够，添加文本中的英文缩写
    if len(keywords) < 5:
        special_terms = re.findall(r'[A-Z]{2,}', text)
        for term in special_terms:
            if term not in keywords:
                keywords.append(term)

    return keywords[:max_keywords]


def generate_sql(lessons):
    """生成 SQL 插入语句"""
    sql_lines = [
        "-- 地理知识点复习资料数据",
        "USE xiaohua_class;",
        "",
    ]

    # 按课本分组
    books = {
        '7a': {'book_id': 'geography-7a', 'title': '地理七年级上册', 'lessons': []},
        '7b': {'book_id': 'geography-7b', 'title': '地理七年级下册', 'lessons': []},
    }

    for lesson in lessons:
        lesson_id = lesson['lessonId']
        if lesson_id.startswith('7a'):
            books['7a']['lessons'].append(lesson)
        elif lesson_id.startswith('7b'):
            books['7b']['lessons'].append(lesson)

    all_points = []

    for book_key, book in books.items():
        semester = '上册' if book_key == '7a' else '下册'
        total_points = 0

        # 先统计知识点数量
        for lesson in book['lessons']:
            content_json = lesson['contentJson']
            sections = content_json.get('sections', [])

            concept_section = None
            keypoints_section = None

            for section in sections:
                if section.get('type') == 'concept':
                    concept_section = section
                elif section.get('type') == 'key_points':
                    keypoints_section = section

            if concept_section:
                concept_parts = split_concept_content(concept_section.get('content', ''))
                total_points += len(concept_parts)

            if keypoints_section:
                keypoints_parts = split_key_points(keypoints_section.get('items', []))
                total_points += len(keypoints_parts)

        # 插入教材记录
        sql_lines.append(
            f"INSERT INTO knowledge_books (book_id, subject_id, grade_id, semester, title, total_points) "
            f"VALUES ('{book['book_id']}', 'geography', '7', '{semester}', '{book['title']}', {total_points}) "
            f"ON DUPLICATE KEY UPDATE title='{book['title']}', total_points={total_points};"
        )

        # 插入知识点
        lesson_order = 1
        for lesson in book['lessons']:
            title = lesson['title']
            content_json = lesson['contentJson']
            sections = content_json.get('sections', [])

            concept_section = None
            keypoints_section = None

            for section in sections:
                if section.get('type') == 'concept':
                    concept_section = section
                elif section.get('type') == 'key_points':
                    keypoints_section = section

            point_order = 1

            # 处理核心知识
            if concept_section:
                concept_parts = split_concept_content(concept_section.get('content', ''))
                for i, part in enumerate(concept_parts):
                    point_id = f"{book['book_id']}-{lesson_order}-{point_order}"
                    part_title = f"{title}·核心知识" if len(concept_parts) == 1 else f"{title}·核心知识({i+1})"

                    # 清理内容
                    content_clean = part.strip().replace('\n', '\\n')
                    content_clean = content_clean.replace("'", "\\'")

                    keywords = extract_keywords(part)
                    keywords_json = json.dumps(keywords, ensure_ascii=False)
                    keyword_count = len(keywords)

                    all_points.append({
                        'point_id': point_id,
                        'book_id': book['book_id'],
                        'lesson_order': lesson_order,
                        'lesson_title': title,
                        'point_order': point_order,
                        'title': part_title,
                        'content': content_clean,
                        'keywords': keywords_json,
                        'keyword_count': keyword_count,
                    })
                    point_order += 1

            # 处理要点总结
            if keypoints_section:
                keypoints_parts = split_key_points(keypoints_section.get('items', []))
                for i, part in enumerate(keypoints_parts):
                    point_id = f"{book['book_id']}-{lesson_order}-{point_order}"
                    part_title = f"{title}·要点总结" if len(keypoints_parts) == 1 else f"{title}·要点总结({i+1})"

                    content_clean = part.strip().replace('\n', '\\n')
                    content_clean = content_clean.replace("'", "\\'")

                    keywords = extract_keywords(part)
                    keywords_json = json.dumps(keywords, ensure_ascii=False)
                    keyword_count = len(keywords)

                    all_points.append({
                        'point_id': point_id,
                        'book_id': book['book_id'],
                        'lesson_order': lesson_order,
                        'lesson_title': title,
                        'point_order': point_order,
                        'title': part_title,
                        'content': content_clean,
                        'keywords': keywords_json,
                        'keyword_count': keyword_count,
                    })
                    point_order += 1

            lesson_order += 1

    # 生成知识点 SQL
    sql_lines.append("")
    for point in all_points:
        sql_lines.append(
            f"INSERT INTO knowledge_points (point_id, book_id, lesson_order, lesson_title, point_order, title, content, keywords, keyword_count) "
            f"VALUES ('{point['point_id']}', '{point['book_id']}', {point['lesson_order']}, '{point['lesson_title']}', {point['point_order']}, "
            f"'{point['title']}', '{point['content']}', '{point['keywords']}', {point['keyword_count']}) "
            f"ON DUPLICATE KEY UPDATE title='{point['title']}', content='{point['content']}', keywords='{point['keywords']}', keyword_count={point['keyword_count']};"
        )

    return '\n'.join(sql_lines)


def main():
    print("正在解析地理知识点数据...")
    lessons = parse_dart_file(DART_FILE)
    print(f"解析完成，共 {len(lessons)} 课")

    if not lessons:
        print("错误：未解析到任何课程数据")
        sys.exit(1)

    print("正在生成 SQL...")
    sql = generate_sql(lessons)

    with open(OUTPUT_SQL, 'w', encoding='utf-8') as f:
        f.write(sql)

    print(f"SQL 已生成: {OUTPUT_SQL}")

    # 统计信息
    point_count = sql.count('INSERT INTO knowledge_points')
    print(f"知识点总数: {point_count}")


if __name__ == '__main__':
    main()
