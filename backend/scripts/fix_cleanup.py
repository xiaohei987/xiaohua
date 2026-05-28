import re

with open('C:/Users/xiaohei/Desktop/xiaohua/backend/scripts/clean_answer_contamination.py', 'r', encoding='utf-8') as f:
    old_lines = f.readlines()

# 找到 truncate_fill_blank_tail 函数
start_idx = None
end_idx = None
for i, line in enumerate(old_lines):
    if 'def truncate_fill_blank_tail' in line:
        start_idx = i
    if start_idx is not None and end_idx is None:
        if i > start_idx and line.strip().startswith('def '):
            end_idx = i
            break

print(f'Found lines {start_idx+1}-{end_idx}')

new_func_lines = [
    "def truncate_fill_blank_tail(content: str) -> tuple[str, bool]:\n",
    '    """截断填空题末尾的孤立答案行"""\n',
    "    lines = content.split('\\n')\n",
    "    if len(lines) < 2:\n",
    "        return content, False\n",
    "\n",
    "    # 检查是否是填空题\n",
    "    is_fill_blank = bool(re.search(r'_{2,}|□+|（[^）]{2,}）|\\([^)]{2,}\\)', content))\n",
    "    has_fill_instruction = bool(re.search(r'填[\\s\"\"'\"'\"''\"\"'\"'\"'']', content))\n",
    "    if not is_fill_blank and not has_fill_instruction:\n",
    "        return content, False\n",
    "\n",
    "    # 噪声行模式\n",
    "    noise_patterns = [\n",
    "        re.compile(r'^第\\s*\\d+\\s*[⻚页]$'),\n",
    "        re.compile(r'^第[一二三四五六七八九十]+课时$'),\n",
    "        re.compile(r'^(基础巩固|能力提升|综合拓展|针对训练|知识梳理|课前自测|素养达标|巩固训练)$'),\n",
    "        re.compile(r'^(思路点拨|方法指导|答案|归纳总结|新知预习|重点直击|温故知新)[：:]'),\n",
    "    ]\n",
    "\n",
    "    def is_noise_line(line):\n",
    "        for pat in noise_patterns:\n",
    "            if pat.search(line.strip()):\n",
    "                return True\n",
    "        return False\n",
    "\n",
    "    def is_figure_ref(line):\n",
    "        return bool(re.match(r'^[\\s]*(?:见|如)?图\\s*\\d+[\\.。]?[\\s]*$', line.strip()))\n",
    "\n",
    "    # 从后向前找第一个非噪声、非图形引用的行作为\"有效最后一行\"\n",
    "    effective_last_idx = len(lines) - 1\n",
    "    while effective_last_idx >= 0:\n",
    "        if is_noise_line(lines[effective_last_idx]) or is_figure_ref(lines[effective_last_idx]):\n",
    "            effective_last_idx -= 1\n",
    "        else:\n",
    "            break\n",
    "\n",
    "    if effective_last_idx < 1:\n",
    "        return content, False\n",
    "\n",
    "    last_line = lines[effective_last_idx].strip()\n",
    "    # 规则: 有效最后一行很短（<=10字），不含问号、括号、选项标记、填空标记，不是纯数字，不是\"图X\"\n",
    "    if 0 < len(last_line) <= 10:\n",
    "        # 如果最后一行本身包含填空标记，说明是题目的一部分\n",
    "        if re.search(r'_{2,}|□+', last_line):\n",
    "            return content, False\n",
    "        if not re.search(r'[?？\\(\\)（）]', last_line):\n",
    "            if not re.match(r'^[A-D][\\.．]', last_line):\n",
    "                if not re.match(r'^\\d+\\.?\\d*$', last_line):\n",
    "                    # 倒数第二行（也跳过噪声）包含填空标记或\"填\"字样 -> 确定是答案\n",
    "                    effective_second_idx = effective_last_idx - 1\n",
    "                    while effective_second_idx >= 0 and (is_noise_line(lines[effective_second_idx]) or is_figure_ref(lines[effective_second_idx])):\n",
    "                        effective_second_idx -= 1\n",
    "                    if effective_second_idx >= 0:\n",
    "                        second_last = lines[effective_second_idx].strip()\n",
    "                        if re.search(r'_{2,}|□+|填[\\s\"\"'\"'\"''\"\"'\"'\"'']', second_last):\n",
    "                            return '\\n'.join(lines[:effective_last_idx]).strip(), True\n",
    "                    # 额外规则: 如果最后一行 <= 6 字且内容中有\"填\"字样 -> 也视为答案\n",
    "                    if len(last_line) <= 6 and has_fill_instruction:\n",
    "                        return '\\n'.join(lines[:effective_last_idx]).strip(), True\n",
    "\n",
    "    return content, False\n",
    "\n",
]

new_lines = old_lines[:start_idx] + new_func_lines + old_lines[end_idx:]
with open('C:/Users/xiaohei/Desktop/xiaohua/backend/scripts/clean_answer_contamination.py', 'w', encoding='utf-8') as f:
    f.writelines(new_lines)
print('done')
