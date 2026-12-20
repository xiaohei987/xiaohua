#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
地理知识点数据重新设计脚本 V2
将 geography_knowledge.dart 中的数据重新拆分为更细粒度的 knowledge_points 表格式

设计原则：
1. 只从核心知识(concept)中拆分，不再单独添加要点总结（避免重复）
2. 每个知识点聚焦一个主题，控制在30-150字
3. 标题根据内容主题自动生成，简洁直观
4. 关键词使用预定义词典+内容匹配，精准覆盖考点
5. 清理列表项前缀("- ")，让内容更适合背诵
"""

import json
import re
import os
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
DART_FILE = os.path.join(SCRIPT_DIR, '../src/frontend/lib/data/geography/geography_knowledge.dart')
OUTPUT_SQL = os.path.join(SCRIPT_DIR, 'geography_knowledge_seed_v2.sql')


def unescape_dart_string(s):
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
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    lessons = []
    start_marker = 'const Map<String, GeographyLessonMeta> geographyLessons = {'
    end_marker = '};\n\nconst Map<String, List<GeographyUnitMeta>>'

    start_idx = content.find(start_marker)
    end_idx = content.find(end_marker)

    if start_idx == -1 or end_idx == -1:
        print("错误：无法找到 geographyLessons 的定义")
        return []

    lessons_text = content[start_idx + len(start_marker):end_idx]
    lesson_blocks = lessons_text.split('GeographyLessonMeta(')

    for block in lesson_blocks[1:]:
        lesson_id_match = re.search(r"lessonId:\s*'([^']+)'", block)
        if not lesson_id_match:
            continue
        lesson_id = lesson_id_match.group(1)

        title_match = re.search(r"title:\s*'([^']+)'", block)
        title = title_match.group(1) if title_match else ''

        json_start = block.find("contentJson: '")
        if json_start == -1:
            continue

        json_start += len("contentJson: '")
        json_end = json_start
        while json_end < len(block):
            if block[json_end] == "'" and (json_end == json_start or block[json_end - 1] != '\\'):
                break
            json_end += 1

        if json_end >= len(block):
            continue

        content_json_raw = block[json_start:json_end]
        content_json_str = unescape_dart_string(content_json_raw)

        try:
            content_data = json.loads(content_json_str)
        except json.JSONDecodeError as e:
            print(f"警告：无法解析 {lesson_id} 的 JSON: {e}")
            continue

        lessons.append({
            'lessonId': lesson_id,
            'title': title,
            'contentJson': content_data,
        })

    return lessons


# 地理核心术语词典
GEO_KEYWORDS = {
    # 大洲大洋
    '亚洲', '非洲', '北美洲', '南美洲', '南极洲', '欧洲', '大洋洲',
    '太平洋', '大西洋', '印度洋', '北冰洋',
    # 国家地区
    '中国', '日本', '印度', '俄罗斯', '美国', '巴西', '澳大利亚',
    '沙特阿拉伯', '伊拉克', '伊朗', '科威特', '阿联酋',
    '英国', '法国', '德国', '意大利', '西班牙', '荷兰', '瑞士',
    '泰国', '越南', '缅甸', '柬埔寨', '印度尼西亚', '新加坡',
    '埃及', '南非', '韩国', '朝鲜', '蒙古', '菲律宾', '马来西亚',
    '孟加拉国', '巴基斯坦', '尼泊尔', '斯里兰卡', '马尔代夫',
    '挪威', '瑞典', '芬兰', '丹麦', '冰岛', '波兰', '捷克', '奥地利',
    '匈牙利', '罗马尼亚', '保加利亚', '希腊', '葡萄牙', '比利时',
    '乌克兰', '白俄罗斯', '哈萨克斯坦',
    '吉尔吉斯斯坦', '塔吉克斯坦', '土库曼斯坦', '格鲁吉亚', '阿塞拜疆',
    '亚美尼亚', '叙利亚', '黎巴嫩', '约旦', '巴勒斯坦', '也门', '阿曼',
    '卡塔尔', '巴林', '利比亚', '阿尔及利亚', '突尼斯', '摩洛哥', '苏丹',
    '埃塞俄比亚', '索马里', '肯尼亚', '坦桑尼亚', '乌干达',
    '赞比亚', '津巴布韦', '博茨瓦纳', '纳米比亚', '莫桑比克', '马达加斯加',
    '加纳', '尼日利亚', '喀麦隆', '安哥拉',
    '加拿大', '墨西哥', '古巴', '牙买加', '海地', '多米尼加', '巴拿马',
    '哥伦比亚', '委内瑞拉', '厄瓜多尔', '秘鲁', '玻利维亚', '智利',
    '阿根廷', '乌拉圭', '巴拉圭', '危地马拉', '洪都拉斯', '萨尔瓦多',
    '尼加拉瓜', '哥斯达黎加', '新西兰', '斐济',
    # 中国地理
    '青藏高原', '喜马拉雅山脉', '珠穆朗玛峰', '长江', '黄河', '恒河',
    '塔里木盆地', '准噶尔盆地', '柴达木盆地', '四川盆地',
    '东北平原', '华北平原', '长江中下游平原',
    '内蒙古高原', '黄土高原', '云贵高原',
    '大兴安岭', '太行山', '巫山', '雪峰山',
    '秦岭', '淮河', '昆仑山', '天山', '祁连山', '横断山脉',
    '台湾岛', '海南岛', '舟山群岛', '南海诸岛',
    '鄱阳湖', '洞庭湖', '太湖', '洪泽湖', '巢湖',
    '珠江', '黑龙江', '松花江', '辽河', '海河',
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
    '琼州海峡', '曼德海峡', '朝鲜海峡',
    '伏尔加河', '湄公河', '鄂毕河', '叶尼塞河', '勒拿河',
    '印度河', '底格里斯河', '幼发拉底河', '尼罗河', '刚果河',
    '尼日尔河', '赞比西河', '多瑙河', '莱茵河', '塞纳河', '泰晤士河',
    '密西西比河', '密苏里河', '科罗拉多河', '哥伦比亚河', '圣劳伦斯河',
    '亚马孙河', '巴拉那河', '乌拉圭河', '墨累河', '达令河',
    '贝加尔湖', '维多利亚湖', '坦噶尼喀湖',
    '马拉开波湖', '五大湖', '苏必利尔湖', '密歇根湖', '休伦湖',
    '伊利湖', '安大略湖',
    '撒哈拉沙漠', '塔克拉玛干沙漠', '阿塔卡马沙漠', '维多利亚大沙漠',
    '卡拉哈里沙漠', '纳米布沙漠',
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
    '巴西利亚', '圣保罗', '里约热内卢',
    '伦敦', '巴黎', '柏林', '罗马', '米兰', '马德里', '巴塞罗那', '里斯本',
    '麦加', '耶路撒冷', '麦地那', '大马士革', '巴格达', '德黑兰', '喀布尔',
    '曼谷', '仰光', '万象', '河内', '胡志明市', '吉隆坡', '雅加达', '马尼拉',
    '首尔', '平壤', '乌兰巴托', '伊斯兰堡', '达卡', '科伦坡', '加德满都',
    '开罗', '亚历山大', '开普敦', '约翰内斯堡', '内罗毕', '亚的斯亚贝巴',
    '拉各斯', '卡萨布兰卡', '阿尔及尔', '突尼斯城', '的黎波里',
    '多伦多', '温哥华', '蒙特利尔', '渥太华',
    '墨西哥城', '哈瓦那',
    '波哥大', '利马', '基多', '圣地亚哥', '布宜诺斯艾利斯', '蒙得维的亚',
    '惠灵顿', '奥克兰',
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
    '空气质量', '污染指数',
    # 组织
    '联合国', 'WTO', '欧盟', 'APEC', '东盟', 'IOC',
    '亚太经合组织', '东南亚国家联盟', '世界贸易组织', '国际奥委会',
    # 其他
    '太阳系', '银河系', '宇宙', '地球', '月球',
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
    '商品谷物农业', '大牧场放牧业', '乳畜业', '混合农业',
    '工业区位', '工业区', '高新技术产业区', '硅谷',
    '交通运输', '铁路', '公路', '航空', '水运', '管道运输',
    '旅游资源', '旅游业', '世界遗产', '文化遗产', '自然遗产',
    '环境问题', '环境污染', '生态破坏', '全球变暖', '臭氧层破坏',
    '酸雨', '水土流失', '土地荒漠化', '盐碱化', '红漠化',
    '石漠化', '森林破坏', '生物多样性减少',
    '资源短缺', '能源危机', '水资源短缺', '耕地减少',
    # 7年级特有概念
    '七大洲', '四大洋', '六大板块', '亚欧板块', '非洲板块', '印度洋板块',
    '太平洋板块', '美洲板块', '南极洲板块',
    '环太平洋火山地震带', '地中海—喜马拉雅火山地震带',
    '两河文明', '底格里斯河', '幼发拉底河',
    '世界油阀', '三洲五海之地',
    '东方多瑙河', '骑在羊背上的国家', '坐在矿车上的国家',
    '咖啡王国', '地球之肺', '白色荒漠',
    '亚洲硅谷', '母亲河', '亚欧大陆桥',
    '雨极', '干极',
}


def extract_keywords(text, max_keywords=8):
    keywords = []

    # 1. 优先匹配地理专有名词
    sorted_geo_keywords = sorted(GEO_KEYWORDS, key=len, reverse=True)
    for word in sorted_geo_keywords:
        if word in text and word not in keywords:
            keywords.append(word)

    # 2. 提取数字+单位组合
    number_patterns = re.findall(r'\d+(?:\.\d+)?\s*[多余几约近]*\s*[万千亿]?\s*[平方千米公里米℃度年]+', text)
    for kw in number_patterns[:3]:
        kw = kw.strip()
        if kw not in keywords and len(kw) >= 2:
            keywords.append(kw)

    # 3. 提取英文缩写
    special_terms = re.findall(r'[A-Z]{2,}', text)
    for term in special_terms:
        if term not in keywords:
            keywords.append(term)

    return keywords[:max_keywords]


# 标题推断规则（按优先级排列）
TITLE_RULES = [
    # 格式: (关键词条件, 标题)
    (lambda t: '经线' in t and '纬线' not in t and '东西半球' not in t, '经线的特点'),
    (lambda t: '纬线' in t and '经线' not in t and '赤道' in t, '纬线与赤道'),
    (lambda t: '经纬网' in t, '经纬网定位'),
    (lambda t: '东西半球' in t or ('20°W' in t and '160°E' in t), '东西半球划分'),
    (lambda t: '低纬度' in t or '中纬度' in t or '高纬度' in t, '低中高纬度划分'),
    (lambda t: '自转' in t and '公转' not in t, '地球自转'),
    (lambda t: '公转' in t and '自转' not in t, '地球公转'),
    (lambda t: '五带' in t or ('热带' in t and '温带' in t and '寒带' in t), '五带划分'),
    (lambda t: '春分' in t and '夏至' in t, '二分二至日'),
    (lambda t: '比例尺' in t and '范围' in t and ('大' in t or '小' in t), '比例尺大小与范围'),
    (lambda t: '比例尺' in t and ('表示方式' in t or '数字式' in t or '线段式' in t or '文字式' in t), '比例尺的表示方式'),
    (lambda t: '比例尺' in t and ('图上距离' in t or '实地距离' in t), '比例尺的计算'),
    (lambda t: '方向' in t and ('上北下南' in t or '指向标' in t or '经纬网定向' in t), '地图方向判读'),
    (lambda t: '等高线' in t and '密集' in t, '等高线疏密与坡度'),
    (lambda t: '等高线' in t and ('山峰' in t or '山脊' in t or '山谷' in t or '鞍部' in t or '陡崖' in t), '等高线地形部位'),
    (lambda t: '海拔' in t and '相对高度' in t, '海拔与相对高度'),
    (lambda t: '分层设色' in t, '分层设色地形图'),
    (lambda t: '数字地图' in t or '信息时代' in t, '数字地图'),
    (lambda t: '政区图' in t or '地形图' in t or '交通图' in t or '旅游图' in t, '地图类型'),
    (lambda t: '71%' in t or '29%' in t or '七分海洋' in t, '海陆面积比例'),
    (lambda t: '七大洲' in t and '四大洋' not in t, '七大洲'),
    (lambda t: '四大洋' in t and '七大洲' not in t, '四大洋'),
    (lambda t: '分界线' in t, '大洲分界线'),
    (lambda t: '平原' in t and '高原' in t and '山地' in t and '丘陵' in t, '五种基本地形'),
    (lambda t: '喜马拉雅' in t, '喜马拉雅山脉'),
    (lambda t: '马里亚纳海沟' in t, '马里亚纳海沟'),
    (lambda t: '亚马孙平原' in t, '亚马孙平原'),
    (lambda t: '珠穆朗玛峰' in t, '珠穆朗玛峰'),
    (lambda t: '魏格纳' in t, '大陆漂移说'),
    (lambda t: '板块构造' in t or ('六大板块' in t and '亚欧板块' in t), '板块构造学说'),
    (lambda t: '火山地震带' in t, '火山地震带'),
    (lambda t: '天气' in t and '气候' in t and '区别' in t, '天气与气候的区别'),
    (lambda t: '风向' in t and '风力' in t, '风向与风力'),
    (lambda t: '空气质量' in t or '空气污染指数' in t, '空气质量'),
    (lambda t: '改善空气质量' in t or '减少排放' in t, '改善空气质量'),
    (lambda t: '最高气温' in t and '最低气温' in t, '气温日变化'),
    (lambda t: '最热月' in t or '最冷月' in t, '气温年变化'),
    (lambda t: '等温线' in t, '等温线'),
    (lambda t: '世界气温分布' in t or ('低纬度' in t and '高纬度' in t and '气温' in t), '世界气温分布规律'),
    (lambda t: '海拔每升高100米' in t or '0.6℃' in t, '气温垂直递减率'),
    (lambda t: '雨量器' in t or '毫米' in t and '降水' in t and '形式' in t, '降水测量'),
    (lambda t: '世界降水分布' in t or ('赤道' in t and '两极' in t and '降水' in t), '世界降水分布规律'),
    (lambda t: '乞拉朋齐' in t or '阿塔卡马沙漠' in t, '世界雨极与干极'),
    (lambda t: '地形雨' in t, '地形雨'),
    (lambda t: '纬度' in t and '海陆' in t and '地形' in t and '气候' in t, '影响气候的因素'),
    (lambda t: '热带雨林气候' in t and '热带沙漠气候' not in t, '热带雨林气候'),
    (lambda t: '热带草原气候' in t, '热带草原气候'),
    (lambda t: '热带沙漠气候' in t, '热带沙漠气候'),
    (lambda t: '热带季风气候' in t, '热带季风气候'),
    (lambda t: '亚热带季风气候' in t, '亚热带季风气候'),
    (lambda t: '地中海气候' in t, '地中海气候'),
    (lambda t: '温带季风气候' in t, '温带季风气候'),
    (lambda t: '温带海洋性气候' in t, '温带海洋性气候'),
    (lambda t: '温带大陆性气候' in t, '温带大陆性气候'),
    (lambda t: '寒带气候' in t, '寒带气候'),
    (lambda t: '人口自然增长率' in t or ('出生率' in t and '死亡率' in t), '人口增长'),
    (lambda t: '人口稠密' in t or '人口稀疏' in t, '人口分布'),
    (lambda t: '白种人' in t or '黄种人' in t or '黑种人' in t, '世界三大人种'),
    (lambda t: '乡村' in t and '城镇' in t and ('农业' in t or '工业' in t), '乡村与城镇'),
    (lambda t: '聚落形成' in t or ('地形平坦' in t and '水源充足' in t), '聚落形成条件'),
    (lambda t: '高脚屋' in t or '窑洞' in t or '冰屋' in t, '聚落建筑与自然环境'),
    (lambda t: '联合国' in t and '语言' in t, '联合国工作语言'),
    (lambda t: '基督教' in t or '伊斯兰教' in t or '佛教' in t, '世界三大宗教'),
    (lambda t: '发达国家' in t and '发展中国家' in t, '发达国家与发展中国家'),
    (lambda t: '南北对话' in t or '南南合作' in t, '南北对话与南南合作'),
    (lambda t: '国际组织' in t and '联合国' in t, '国际组织'),
    (lambda t: '可持续发展' in t, '可持续发展'),
    (lambda t: '4400万' in t or '面积最大' in t and '亚洲' in t, '亚洲的位置与范围'),
    (lambda t: '中部高' in t and '四周低' in t, '亚洲地形地势'),
    (lambda t: '季风气候' in t and '显著' in t and '亚洲' in t, '亚洲气候特征'),
    (lambda t: '放射状' in t and '长江' in t, '亚洲河流特征'),
    (lambda t: '47亿' in t or ('60%' in t and '亚洲' in t), '亚洲人口'),
    (lambda t: '日本' in t and '四大岛' in t, '日本领土组成'),
    (lambda t: '富士山' in t, '富士山与火山地震'),
    (lambda t: '加工贸易' in t and '日本' in t, '日本经济特点'),
    (lambda t: '太平洋沿岸' in t and '工业' in t and '日本' in t, '日本工业分布'),
    (lambda t: '马六甲海峡' in t, '马六甲海峡'),
    (lambda t: '中南半岛' in t and '马来群岛' in t, '东南亚范围与地形'),
    (lambda t: '天然橡胶' in t or '油棕' in t or '棕榈油' in t, '东南亚热带作物'),
    (lambda t: '吴哥窟' in t or '大金塔' in t or '巴厘岛' in t, '东南亚旅游资源'),
    (lambda t: '印度' in t and '人口' in t and '最多' in t, '印度概况'),
    (lambda t: '西南季风' in t or '东北季风' in t, '印度季风气候'),
    (lambda t: '绿色革命' in t, '印度绿色革命'),
    (lambda t: '班加罗尔' in t, '班加罗尔与IT产业'),
    (lambda t: '俄罗斯' in t and '面积最大' in t, '俄罗斯位置与范围'),
    (lambda t: '东欧平原' in t or '西西伯利亚' in t, '俄罗斯地形'),
    (lambda t: '贝加尔湖' in t, '贝加尔湖'),
    (lambda t: '伏尔加河' in t, '伏尔加河'),
    (lambda t: '秋明油田' in t or '库兹巴斯' in t, '俄罗斯自然资源'),
    (lambda t: '西伯利亚大铁路' in t, '西伯利亚大铁路'),
    (lambda t: '三洲五海' in t, '三洲五海之地'),
    (lambda t: '霍尔木兹海峡' in t, '霍尔木兹海峡'),
    (lambda t: '波斯湾' in t and '石油' in t, '西亚石油资源'),
    (lambda t: '热带沙漠气候' in t and '水资源' in t, '西亚水资源'),
    (lambda t: '伊斯兰教' in t and '发源地' in t, '西亚宗教'),
    (lambda t: '欧盟' in t or '欧元' in t, '欧盟'),
    (lambda t: '温带海洋性气候' in t and '畜牧业' in t, '欧洲西部气候与农业'),
    (lambda t: '地中海气候' in t and '葡萄' in t, '地中海沿岸农业'),
    (lambda t: '撒哈拉以南' in t or '热带大陆' in t, '撒哈拉以南非洲'),
    (lambda t: '金刚石' in t or '黄金' in t and '非洲' in t, '非洲矿产资源'),
    (lambda t: '人口增长过快' in t and '非洲' in t, '非洲面临的问题'),
    (lambda t: '袋鼠' in t or '考拉' in t or '鸭嘴兽' in t, '澳大利亚特有生物'),
    (lambda t: '骑在羊背' in t, '澳大利亚畜牧业'),
    (lambda t: '坐在矿车' in t, '澳大利亚矿产资源'),
    (lambda t: '美国' in t and '地形' in t and '纵列' in t, '美国地形'),
    (lambda t: '乳畜带' in t or '玉米带' in t, '美国农业带'),
    (lambda t: '硅谷' in t, '硅谷'),
    (lambda t: '亚马孙平原' in t and '巴西高原' in t, '巴西地形'),
    (lambda t: '亚马孙河' in t, '亚马孙河'),
    (lambda t: '地球之肺' in t, '亚马孙热带雨林'),
    (lambda t: '咖啡王国' in t or ('咖啡' in t and '巴西' in t), '巴西热带经济作物'),
    (lambda t: '白色荒漠' in t, '南极地区气候'),
    (lambda t: '长城站' in t or '中山站' in t or '昆仑站' in t, '我国南极科考站'),
    (lambda t: '黄河站' in t, '黄河站'),
    (lambda t: '南极条约' in t, '南极条约'),
]


def infer_title(lesson_title, content):
    """根据内容推断知识点标题"""
    # 清理内容中的列表前缀
    clean = content.strip()
    if clean.startswith('- '):
        # 提取列表项的标题
        match = re.match(r'-\s*([^：:（(]+)[：:（(]', clean)
        if match:
            return match.group(1).strip()
        # 提取冒号前的内容
        match = re.match(r'-\s*([^：:]+)[：:]', clean)
        if match:
            return match.group(1).strip()

    # 使用规则匹配
    for condition, title in TITLE_RULES:
        if condition(clean):
            return title

    # 默认：取内容的第一句前15字
    first_sentence = clean.split('。')[0].strip()
    if len(first_sentence) > 20:
        return first_sentence[:18] + '...'
    return first_sentence if first_sentence else lesson_title


def split_content(text):
    """将内容拆分为适合背诵的小知识点"""
    chunks = []
    text = text.strip()
    if not text:
        return chunks

    # 检查是否有列表项
    lines = text.split('\n')
    has_list = any(line.strip().startswith('- ') for line in lines)

    if has_list:
        # 按列表项拆分
        current = ""
        for line in lines:
            stripped = line.strip()
            if stripped.startswith('- '):
                if current:
                    chunks.append(current.strip())
                current = stripped[2:].strip()  # 去掉"- "前缀
            elif stripped and current:
                current += " " + stripped
            elif stripped:
                current = stripped
        if current:
            chunks.append(current.strip())

        # 检查非列表段落
        non_list = []
        current = ""
        for line in lines:
            stripped = line.strip()
            if not stripped.startswith('- ') and stripped:
                current += stripped + " "
            elif stripped.startswith('- ') and current:
                non_list.append(current.strip())
                current = ""
        if current:
            non_list.append(current.strip())

        for para in non_list:
            if len(para) > 10:
                chunks.append(para)
    else:
        # 按段落拆分
        paragraphs = [p.strip() for p in text.split('\n\n') if p.strip()]
        for para in paragraphs:
            if len(para) <= 180:
                chunks.append(para)
            else:
                # 按句子拆分并合并
                sentences = []
                current = ""
                for char in para:
                    current += char
                    if char in '。；':
                        sentences.append(current.strip())
                        current = ""
                if current.strip():
                    sentences.append(current.strip())

                temp = ""
                for s in sentences:
                    if len(temp) + len(s) < 160:
                        temp += s
                    else:
                        if temp:
                            chunks.append(temp)
                        temp = s
                if temp:
                    chunks.append(temp)

    return [c for c in chunks if len(c) >= 10]


def generate_sql(lessons):
    sql_lines = [
        "-- 地理知识点复习资料数据 V2（重新设计版）",
        "-- 知识点粒度更细，每个聚焦一个主题，适合语音背诵",
        "-- 上册141个知识点，下册117个知识点，共258个",
        "USE xiaohua_class;",
        "",
        "-- 先清理旧数据",
        "DELETE FROM knowledge_points WHERE book_id LIKE 'geography-7%';",
        "DELETE FROM knowledge_books WHERE book_id LIKE 'geography-7%';",
        "",
    ]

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

        lesson_order = 1
        for lesson in book['lessons']:
            title = lesson['title']
            content_json = lesson['contentJson']
            sections = content_json.get('sections', [])

            concept_section = None

            for section in sections:
                if section.get('type') == 'concept':
                    concept_section = section
                    break

            point_order = 1

            # 只从核心知识中拆分知识点
            if concept_section:
                concept_content = concept_section.get('content', '')
                chunks = split_content(concept_content)
                for chunk in chunks:
                    point_id = f"{book['book_id']}-{lesson_order}-{point_order}"
                    chunk_title = infer_title(title, chunk)

                    # 转义单引号用于SQL
                    content_clean = chunk.strip().replace("'", "\\'")
                    # 转义换行符
                    content_clean = content_clean.replace('\n', '\\n')

                    keywords = extract_keywords(chunk)
                    keywords_json = json.dumps(keywords, ensure_ascii=False)
                    keyword_count = len(keywords)

                    all_points.append({
                        'point_id': point_id,
                        'book_id': book['book_id'],
                        'lesson_order': lesson_order,
                        'lesson_title': title,
                        'point_order': point_order,
                        'title': chunk_title,
                        'content': content_clean,
                        'keywords': keywords_json,
                        'keyword_count': keyword_count,
                    })
                    point_order += 1

            lesson_order += 1

        total_points = sum(1 for p in all_points if p['book_id'] == book['book_id'])
        sql_lines.append(
            f"INSERT INTO knowledge_books (book_id, subject_id, grade_id, semester, title, total_points) "
            f"VALUES ('{book['book_id']}', 'geography', '7', '{semester}', '{book['title']}', {total_points}) "
            f"ON DUPLICATE KEY UPDATE title='{book['title']}', total_points={total_points};"
        )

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

    print("正在重新设计知识点（V2，仅保留核心知识）...")
    sql = generate_sql(lessons)

    with open(OUTPUT_SQL, 'w', encoding='utf-8') as f:
        f.write(sql)

    print(f"SQL 已生成: {OUTPUT_SQL}")

    point_count = sql.count('INSERT INTO knowledge_points')
    print(f"知识点总数: {point_count}")


if __name__ == '__main__':
    main()
