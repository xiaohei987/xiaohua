-- 修复 history_recite_points 中误把标点包进 {答案} 的脏数据。
-- 精确复现 tools/extract_history_recite.py 的 render_text 修复（纯标点白色 run 不再包花括号），
-- 对全部题（含表格/分点题）生效，共影响 21 处。
-- 幂等：还原后不再含这些模式，WHERE 不匹配，重复执行无副作用。
-- 用法（生产库）：mysql -u <user> -p classapp < fix_history_recite_punctuation.sql
-- 涉及标点: {.}, {（}, {）}, {，}, {：}, {；}

UPDATE history_recite_points
SET content = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(content, '{.}', '.'), '{（}', '（'), '{）}', '）'), '{，}', '，'), '{：}', '：'), '{；}', '；'),
    title   = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(title, '{.}', '.'), '{（}', '（'), '{）}', '）'), '{，}', '，'), '{：}', '：'), '{；}', '；')
WHERE content LIKE '%{.}%' OR
    title   LIKE '%{.}%' OR
    content LIKE '%{（}%' OR
    title   LIKE '%{（}%' OR
    content LIKE '%{）}%' OR
    title   LIKE '%{）}%' OR
    content LIKE '%{，}%' OR
    title   LIKE '%{，}%' OR
    content LIKE '%{：}%' OR
    title   LIKE '%{：}%' OR
    content LIKE '%{；}%' OR
    title   LIKE '%{；}%';
