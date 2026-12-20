#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
地理背诵数据导入脚本
从答案数据生成SQL插入语句
"""
import sys
sys.path.append('.')

# 地理知识点示例数据（基于reference/地理资料/_answers.py）
geography_points = []

# 第一章：地球和地图
geography_points.append({
    'seq': 1,
    'chapter': '第一章 地球和地图',
    'title': '地球的宇宙环境',
    'content': '太阳系有{八}大行星，它们是{水星金星地球火星木星土星天王星海王星}。地球和月球组成{地月系}，太阳系位于{银河系}中。银河系之外还有{河外星系}，所有星系组成{可观测宇宙}。',
    'is_table': 0
})

geography_points.append({
    'seq': 2,
    'chapter': '第一章 地球和地图',
    'title': '地球适宜生命存在的条件',
    'content': '地球适宜生命存在的条件：与太阳{距离适中}，有适宜的{温度}，能够形成{液态水}；地球的{质量}和体积适中，能够形成和保留{大气}。',
    'is_table': 0
})

geography_points.append({
    'seq': 3,
    'chapter': '第一章 地球和地图',
    'title': '地球的形状和大小',
    'content': '地球是一个{两极稍扁、赤道略鼓}的球体。地球的平均半径约为{6371}千米。',
    'is_table': 0
})

geography_points.append({
    'seq': 4,
    'chapter': '第一章 地球和地图',
    'title': '经线和纬线',
    'content': '{本初子午线}的经度是0度，向东向西各分为{180度}，以东为{东经}，以西为{西经}。东半球的范围是{20度W以东、160度E以西}，西半球的范围是{20度W以西、160度E以东}。南北两{极点}处纬线是一个{圆}点，纬度越高，纬线越{缩短}。所有经线长度{都相互平行}，纬线指示{东西}方向。赤道是{0度纬线}，也叫{赤道}。赤道以北为{北纬}。',
    'is_table': 0
})

geography_points.append({
    'seq': 5,
    'chapter': '第一章 地球和地图',
    'title': '南北半球的划分',
    'content': '南极用字母{S}表示，北极用字母N表示。{赤道}以北为{北半球}，以南为{南半球}。低中高纬度的划分：0度-30度为{低纬度}，30度-60度为{中纬度}，60度-90度为{高纬度}。',
    'is_table': 0
})

# 生成SQL
sql_lines = ['-- 地理背诵知识点数据', '-- 基于reference/地理资料数据生成', '']

for point in geography_points:
    content_escaped = point['content'].replace("'", "''")
    title_escaped = point['title'].replace("'", "''")
    chapter_escaped = point['chapter'].replace("'", "''")
    sql = f"INSERT INTO geography_recite_points (seq, chapter, title, content, is_table) VALUES ({point['seq']}, '{chapter_escaped}', '{title_escaped}', '{content_escaped}', {point['is_table']});"
    sql_lines.append(sql)

# 保存SQL文件
output_sql = '\n'.join(sql_lines)
with open('backend/scripts/geography_recite_data.sql', 'w', encoding='utf-8') as f:
    f.write(output_sql)

print(f'[OK] Generated {len(geography_points)} geography recite points')
print('[INFO] Output: backend/scripts/geography_recite_data.sql')
print('')
print('[WARNING] This is sample data (5 points). Full data needs PDF extraction.')
print('[TIP] Reference: 1316 blanks across 24 pages in the geography PDF.')
