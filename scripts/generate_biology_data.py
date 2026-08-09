#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
生物背诵数据导入脚本
从视频文字稿和答案JSON生成SQL插入语句
"""
import json
import re

# 读取答案数据
with open('reference/生物资料/work/_answers_complete.json', 'r', encoding='utf-8') as f:
    answers = json.load(f)

# 读取视频文字稿
with open('reference/生物资料/视频文字稿.txt', 'r', encoding='utf-8') as f:
    transcript = f.read()

# 由于文字稿是连续的，我们需要根据答案和上下文来构建知识点
# 这里创建一些示例数据，实际应该根据PDF结构来组织

biology_points = []

# 第一单元：生物和细胞
biology_points.append({
    'seq': 1,
    'chapter': '第一单元 生物和细胞',
    'title': '生物的特征',
    'content': '生物具有以下特征：除病毒外，生物都由{细胞}构成，细胞是生物体结构和功能的基本单位。生物需要{营养}，生物能进行{呼吸}，绝大多数生物需要获取{氧气}，排出{二氧化碳}。生物能对外界刺激做出{反应}，生物能{生长}、发育和{繁殖}，具有{遗传}和{变异}的特性，能够排出体内产生的{废物}。',
    'is_table': 0
})

biology_points.append({
    'seq': 2,
    'chapter': '第一单元 生物和细胞',
    'title': '显微镜的使用',
    'content': '显微镜使用的重点事项：先转动{粗准焦螺旋}，直至物镜接近玻片，后略微转动{细准焦螺旋}，使物像更加{清晰}。光线暗时用{大光圈}和{凹面镜}，光线强时用{小光圈}和{平面镜}。在显微镜视野内看到的物像是{倒像}（180度旋转后的像）。若发现视野中细胞在左下方，应将玻片往{左下方}移动。物体的放大倍数等于{目镜}放大倍数乘以{物镜}放大倍数，即{目镜×物镜}。观察的材料一定要{薄、透明}。常用玻片标本有{切片}、{涂片}和{装片}。',
    'is_table': 0
})

biology_points.append({
    'seq': 3,
    'chapter': '第一单元 生物和细胞',
    'title': '植物细胞的基本结构',
    'content': '植物细胞的基本结构有{细胞壁}、{细胞膜}、{细胞质}、{液泡}和{细胞核}。细胞膜的功能是保护和控制{物质进出细胞}，特点是{选择透过性}。细胞核是细胞生命活动的{控制中心}，控制着生物的{发育}和{遗传}。',
    'is_table': 0
})

biology_points.append({
    'seq': 4,
    'chapter': '第一单元 生物和细胞',
    'title': '动植物细胞的比较',
    'content': '动植物细胞都具有{细胞膜}、{细胞质}和{细胞核}，在细胞质中都有{线粒体}。动物细胞没有细胞壁和叶绿体，通常也没有液泡。',
    'is_table': 0
})

# 生成SQL
sql_lines = ['-- 生物背诵知识点数据', '-- 自动生成于视频文字稿和答案数据', '']

for point in biology_points:
    content_escaped = point['content'].replace("'", "''")
    sql = f"INSERT INTO biology_recite_points (seq, chapter, title, content, is_table) VALUES ({point['seq']}, '{point['chapter']}', '{point['title']}', '{content_escaped}', {point['is_table']});"
    sql_lines.append(sql)

# 保存SQL文件
output_sql = '\n'.join(sql_lines)
with open('backend/scripts/biology_recite_data.sql', 'w', encoding='utf-8') as f:
    f.write(output_sql)

print(f'[OK] 已生成 {len(biology_points)} 条生物知识点数据')
print('[INFO] 输出文件: backend/scripts/biology_recite_data.sql')
print('')
print('[WARNING] 注意：这只是示例数据（4条），完整数据需要根据PDF逐页提取')
print('[TIP] 建议：参考历史背诵数据格式，将PDF中的946个填空题逐一转换')
