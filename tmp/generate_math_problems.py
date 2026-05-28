#!/usr/bin/env python3
"""
根据七年级上下册知识点生成纯文本计算题
"""

import json

def generate_7a():
    problems = []
    pid = 41

    # === 第一章 有理数 ===
    # 有理数加减法
    add_sub = [
        ("(-3) + (-8)", "-11", "同号两数相加，取相同符号，绝对值相加：-(3+8)=-11", 1),
        ("(-7) + 5", "-2", "异号两数相加，取绝对值较大的符号（|-7|>5），用大减小：-(7-5)=-2", 1),
        ("5 - (-3)", "8", "减去一个数等于加上它的相反数：5-(-3)=5+3=8", 1),
        ("(-6) - 4", "-10", "(-6)-4=(-6)+(-4)=-(6+4)=-10", 1),
        ("(-2.5) + 1.5", "-1", "异号相加，绝对值相减：-(2.5-1.5)=-1", 1),
        ("3.6 + (-2.1)", "1.5", "3.6-2.1=1.5", 1),
        ("(-1/2) + (-1/3)", "-5/6", "通分：(-3/6)+(-2/6)=-5/6", 2),
        ("(-3/4) + 1/2", "-1/4", "(-3/4)+(2/4)=-1/4", 2),
    ]
    for expr, ans, expl, diff in add_sub:
        problems.append({
            'problem_id': f'mc-7a-{pid:03d}',
            'grade_semester': '7a',
            'content': f"计算：{expr}",
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P30-35'
        })
        pid += 1

    # 有理数乘除法
    mul_div = [
        ("(-4) × 6", "-24", "异号得负，绝对值相乘：-(4×6)=-24", 1),
        ("(-5) × (-7)", "35", "同号得正，绝对值相乘：5×7=35", 1),
        ("(-36) ÷ (-9)", "4", "同号得正，绝对值相除：36÷9=4", 1),
        ("48 ÷ (-8)", "-6", "异号得负，绝对值相除：-(48÷8)=-6", 1),
        ("(-2/3) × (9/4)", "-3/2", "异号得负：(2×9)/(3×4)=18/12=3/2", 2),
        ("(-5/6) ÷ (-10/3)", "1/4", "同号得正，除以一个数等于乘倒数：(-5/6)×(-3/10)=15/60=1/4", 2),
    ]
    for expr, ans, expl, diff in mul_div:
        problems.append({
            'problem_id': f'mc-7a-{pid:03d}',
            'grade_semester': '7a',
            'content': f"计算：{expr}",
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P38-45'
        })
        pid += 1

    # 乘方运算
    power = [
        ("(-3)^2", "9", "负数的偶次幂是正数：(-3)×(-3)=9", 2),
        ("(-2)^3", "-8", "负数的奇次幂是负数：(-2)×(-2)×(-2)=-8", 2),
        ("(-1)^2025", "-1", "-1的奇次幂是-1，2025是奇数", 2),
        ("-3^2", "-9", "注意：-3^2=-(3^2)=-9，与(-3)^2=9不同", 2),
        ("(-2)^4", "16", "负数的偶次幂是正数：2^4=16", 2),
    ]
    for expr, ans, expl, diff in power:
        problems.append({
            'problem_id': f'mc-7a-{pid:03d}',
            'grade_semester': '7a',
            'content': f"计算：{expr}",
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P51'
        })
        pid += 1

    # 混合运算
    mixed = [
        ("(-2)^3 × (-3)^2 - 8 ÷ (-2)", "-68", "先乘方：-8×9=-72；再除法：8÷(-2)=-4；最后加减：-72-(-4)=-68", 3),
        ("(-1/2) + (-1/3) + 1/6", "-2/3", "通分：-3/6-2/6+1/6=-4/6=-2/3", 2),
        ("(-3/4) × (8/9) ÷ (-2/3)", "1", "(-3/4)×(8/9)=-2/3；(-2/3)÷(-2/3)=1", 3),
        ("|−5| + |3| − |−8|", "0", "5+3-8=0", 1),
        ("(-0.25)^100 × 4^101", "4", "(-0.25)^100×4^100×4=((-0.25)×4)^100×4=(-1)^100×4=4", 4),
    ]
    for expr, ans, expl, diff in mixed:
        problems.append({
            'problem_id': f'mc-7a-{pid:03d}',
            'grade_semester': '7a',
            'content': f"计算：{expr}",
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P57'
        })
        pid += 1

    # === 第三章 代数式 ===
    algebra = [
        ("当 a=3, b=-2 时，求代数式 a^2 - 2ab + b^2 的值", "25", "代入：3^2-2×3×(-2)+(-2)^2=9+12+4=25。也可用公式(a-b)^2=(3-(-2))^2=25", 2),
        ("当 x=-2 时，求代数式 2x^2 - 3x + 1 的值", "15", "代入：2×(-2)^2-3×(-2)+1=8+6+1=15", 2),
        ("当 a=1/2, b=-1/3 时，求代数式 3a - 2b 的值", "13/6", "代入：3×(1/2)-2×(-1/3)=3/2+2/3=9/6+4/6=13/6", 2),
        ("当 x=-1, y=2 时，求代数式 x^2 + y^2 - xy 的值", "7", "代入：(-1)^2+2^2-(-1)×2=1+4+2=7", 2),
        ("用代数式表示：x的3倍与y的2倍的差", "3x-2y", "3倍即3x，2倍即2y，差为3x-2y", 1),
    ]
    for content, ans, expl, diff in algebra:
        problems.append({
            'problem_id': f'mc-7a-{pid:03d}',
            'grade_semester': '7a',
            'content': content,
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P72'
        })
        pid += 1

    # === 第四章 整式 ===
    poly = [
        ("合并同类项：3x^2 - 2x + 5 + 2x^2 + 3x - 7", "5x^2 + x - 2", "(3+2)x^2 + (-2+3)x + (5-7) = 5x^2 + x - 2", 2),
        ("化简：2(a^2 - 3a + 1) - 3(a^2 - 2a - 1)", "-a^2 + 5", "去括号：2a^2-6a+2-3a^2+6a+3 = -a^2 + 5", 3),
        ("化简：3a - [2a - (a - b)] + 2b", "2a + b", "从内到外：3a-[2a-a+b]+2b = 3a-[a+b]+2b = 3a-a-b+2b = 2a+b", 3),
        ("化简：5(a^2b - 2ab^2) - 3(2a^2b - ab^2)", "-a^2b - 7ab^2", "展开：5a^2b-10ab^2-6a^2b+3ab^2 = -a^2b-7ab^2", 3),
    ]
    for content, ans, expl, diff in poly:
        problems.append({
            'problem_id': f'mc-7a-{pid:03d}',
            'grade_semester': '7a',
            'content': content,
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P85-88'
        })
        pid += 1

    # === 第五章 一元一次方程 ===
    equations = [
        ("4x - 3 = 2x + 5", "x = 4", "移项：4x-2x=5+3，2x=8，x=4", 2),
        ("3(x - 2) + 2 = 2(x + 1)", "x = 6", "去括号：3x-6+2=2x+2，3x-4=2x+2，x=6", 2),
        ("(2x - 1)/3 = (x + 2)/2", "x = 8", "去分母(×6)：2(2x-1)=3(x+2)，4x-2=3x+6，x=8", 3),
        ("0.3x + 0.5 = 0.2x + 1.2", "x = 7", "移项：0.3x-0.2x=1.2-0.5，0.1x=0.7，x=7", 2),
        ("2(x + 3) - 3(x - 1) = 7", "x = 2", "去括号：2x+6-3x+3=7，-x+9=7，-x=-2，x=2", 2),
        ("(x + 1)/4 - (2x - 1)/3 = 1", "x = -1", "去分母(×12)：3(x+1)-4(2x-1)=12，3x+3-8x+4=12，-5x=5，x=-1", 3),
    ]
    for eq, ans, expl, diff in equations:
        problems.append({
            'problem_id': f'mc-7a-{pid:03d}',
            'grade_semester': '7a',
            'content': f"解方程：{eq}",
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P100-105'
        })
        pid += 1

    # 应用题
    word = [
        ("某班有学生48人，其中男生比女生多4人，求男生和女生各有多少人", "男生26人，女生22人", "设女生x人，则男生(x+4)人。x+(x+4)=48，2x=44，x=22。男生=22+4=26", 2),
        ("一项工程，甲单独做需要10天完成，乙单独做需要15天完成。两人合作需要多少天完成", "6天", "设工程总量为1，甲效率1/10，乙效率1/15。合作效率=1/10+1/15=1/6。所以需6天", 3),
    ]
    for content, ans, expl, diff in word:
        problems.append({
            'problem_id': f'mc-7a-{pid:03d}',
            'grade_semester': '7a',
            'content': content + "。",
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P115-116'
        })
        pid += 1

    return problems


def generate_7b():
    problems = []
    pid = 33  # 从mc-7b-033开始（前30道已有+2道PDF原题）

    # === 第八章 实数 ===
    sqrt_problems = [
        ("√81", "9", "√81=9，因为9²=81", 1),
        ("√0.25", "0.5", "√0.25=0.5，因为0.5²=0.25", 1),
        ("√(16/25)", "4/5", "√(16/25)=√16/√25=4/5", 2),
        ("√((-7)²)", "7", "√((-7)²)=√49=7。注意先算平方再开方", 2),
        ("√12 + √27", "5√3", "√12=2√3，√27=3√3，和为5√3", 3),
        ("√8 × √2", "4", "√8×√2=√(8×2)=√16=4", 2),
        ("√50 - √18", "2√2", "√50=5√2，√18=3√2，差为2√2", 3),
    ]
    for content, ans, expl, diff in sqrt_problems:
        problems.append({
            'problem_id': f'mc-7b-{pid:03d}',
            'grade_semester': '7b',
            'content': f"计算：{content}",
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P45-60'
        })
        pid += 1

    # 立方根
    cbrt_problems = [
        ("∛27", "3", "∛27=3，因为3³=27", 1),
        ("∛(-8)", "-2", "∛(-8)=-2，因为(-2)³=-8", 1),
        ("∛0.125", "0.5", "∛0.125=0.5，因为0.5³=0.125", 2),
        ("∛64 + ∛(-27)", "1", "∛64=4，∛(-27)=-3，4+(-3)=1", 2),
    ]
    for content, ans, expl, diff in cbrt_problems:
        problems.append({
            'problem_id': f'mc-7b-{pid:03d}',
            'grade_semester': '7b',
            'content': f"计算：{content}",
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P52'
        })
        pid += 1

    # 实数运算
    real_problems = [
        ("计算：|√3 - 2| + √3", "2", "√3≈1.732<2，所以|√3-2|=2-√3。原式=2-√3+√3=2", 3),
        ("计算：(√5 + √3)(√5 - √3)", "2", "平方差公式：(√5)²-(√3)²=5-3=2", 3),
        ("计算：√(-3)² + ∛(-8) - √4", "-1", "√(-3)²=3，∛(-8)=-2，√4=2。3+(-2)-2=-1", 3),
        ("估算：√30在哪两个连续整数之间", "5和6之间", "5²=25<30<36=6²，所以在5和6之间", 2),
    ]
    for content, ans, expl, diff in real_problems:
        problems.append({
            'problem_id': f'mc-7b-{pid:03d}',
            'grade_semester': '7b',
            'content': content,
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P48-58'
        })
        pid += 1

    # === 第九章 平面直角坐标系 ===
    coord_problems = [
        ("点A(4, -3)到x轴的距离是多少？到y轴的距离是多少", "到x轴：3，到y轴：4", "到x轴距离=|y|=|-3|=3；到y轴距离=|x|=|4|=4", 1),
        ("已知点B(-2, 5)，求点B关于x轴对称的点的坐标", "(-2, -5)", "关于x轴对称，x不变，y变号：(-2, -5)", 2),
        ("已知点C(3, -4)，求点C到原点O的距离", "5", "OC=√(3²+(-4)²)=√25=5", 2),
        ("已知点P(2m+1, m-3)在y轴上，求m的值和P点坐标", "m=-0.5，P(0, -3.5)", "在y轴上则x=0：2m+1=0→m=-0.5；y=m-3=-0.5-3=-3.5", 2),
        ("已知点M(-1, 2)，N(3, 2)，求线段MN的长度", "4", "两点y坐标相同，MN=|3-(-1)|=4", 1),
    ]
    for content, ans, expl, diff in coord_problems:
        problems.append({
            'problem_id': f'mc-7b-{pid:03d}',
            'grade_semester': '7b',
            'content': content + "。",
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P68-75'
        })
        pid += 1

    # === 第十章 二元一次方程组 ===
    eq2_problems = [
        ("x + y = 7\nx - y = 3", "x=5, y=2", "两式相加：2x=10→x=5；代入①：5+y=7→y=2", 1),
        ("2x + 3y = 12\n3x - 2y = 5", "x=3, y=2", "①×2+②×3：4x+6y+9x-6y=24+15→13x=39→x=3；代入①：6+3y=12→y=2", 3),
        ("3x + 2y = 8\nx - y = 1", "x=2, y=1", "由②：x=y+1；代入①：3(y+1)+2y=8→5y=5→y=1→x=2", 2),
        ("5x - 2y = 4\n2x + 3y = 13", "x=2, y=3", "①×3+②×2：15x-6y+4x+6y=12+26→19x=38→x=2；代入②：4+3y=13→y=3", 3),
        ("x + 2y = 5\n2x - y = 0", "x=1, y=2", "由②：y=2x；代入①：x+4x=5→5x=5→x=1；y=2×1=2", 2),
    ]
    for eq, ans, expl, diff in eq2_problems:
        problems.append({
            'problem_id': f'mc-7b-{pid:03d}',
            'grade_semester': '7b',
            'content': f"解方程组：{eq}",
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P91-95'
        })
        pid += 1

    # 应用题
    problems.append({
        'problem_id': f'mc-7b-{pid:03d}',
        'grade_semester': '7b',
        'content': "鸡兔同笼，共有头35个，脚94只。求鸡和兔各有多少只。",
        'correct_answer': "鸡23只，兔12只",
        'explanation': "设鸡x只，兔y只。x+y=35①，2x+4y=94②。由①：x=35-y；代入②：2(35-y)+4y=94→70+2y=94→y=12→x=23",
        'difficulty': 3,
        'source': 'P98'
    })
    pid += 1

    # === 第十一章 不等式与不等式组 ===
    ineq_problems = [
        ("2x + 5 > 11", "x > 3", "2x>6→x>3", 1),
        ("-3x + 1 ≥ 7", "x ≤ -2", "-3x≥6→x≤-2（除以负数，不等号方向改变）", 2),
        ("3(x - 2) < 2(x + 1)", "x < 8", "去括号：3x-6<2x+2→x<8", 2),
        ("(x + 1)/2 ≥ (2x - 1)/3", "x ≤ 5", "去分母(×6)：3(x+1)≥2(2x-1)→3x+3≥4x-2→-x≥-5→x≤5", 3),
    ]
    for content, ans, expl, diff in ineq_problems:
        problems.append({
            'problem_id': f'mc-7b-{pid:03d}',
            'grade_semester': '7b',
            'content': f"解不等式：{content}",
            'correct_answer': ans,
            'explanation': expl,
            'difficulty': diff,
            'source': 'P118-121'
        })
        pid += 1

    # 不等式组
    problems.append({
        'problem_id': f'mc-7b-{pid:03d}',
        'grade_semester': '7b',
        'content': "解不等式组：x + 2 > 4\n2x - 1 ≤ 5",
        'correct_answer': "2 < x ≤ 3",
        'explanation': "由①：x>2；由②：2x≤6→x≤3。综合：2<x≤3",
        'difficulty': 2,
        'source': 'P125'
    })
    pid += 1

    problems.append({
        'problem_id': f'mc-7b-{pid:03d}',
        'grade_semester': '7b',
        'content': "解不等式组：2x + 1 > x + 3\nx/2 + 1 ≤ x",
        'correct_answer': "x ≥ 2",
        'explanation': "由①：x>2；由②：x+2≤2x→2≤x。综合：x≥2",
        'difficulty': 3,
        'source': 'P127'
    })
    pid += 1

    # === 几何计算（七下） ===
    problems.append({
        'problem_id': f'mc-7b-{pid:03d}',
        'grade_semester': '7b',
        'content': "已知∠1=55°，∠1与∠2互余，∠2与∠3互补，求∠3的度数。",
        'correct_answer': "145°",
        'explanation': "∠1+∠2=90°→∠2=35°；∠2+∠3=180°→∠3=145°",
        'difficulty': 2,
        'source': 'P8'
    })
    pid += 1

    return problems


if __name__ == '__main__':
    problems_7a = generate_7a()
    problems_7b = generate_7b()

    print(f"Generated {len(problems_7a)} problems for 7a")
    print(f"Generated {len(problems_7b)} problems for 7b")

    with open('tmp/generated_7a.json', 'w', encoding='utf-8') as f:
        json.dump(problems_7a, f, ensure_ascii=False, indent=2)

    with open('tmp/generated_7b.json', 'w', encoding='utf-8') as f:
        json.dump(problems_7b, f, ensure_ascii=False, indent=2)

    print("Saved to tmp/generated_7a.json and tmp/generated_7b.json")
