import 'package:flutter/material.dart';

import '../models/challenge/math_content.dart';
import 'math_formula_renderer.dart';

class MathSectionRenderer extends StatelessWidget {
  final ContentSection section;

  const MathSectionRenderer({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    return switch (section.type) {
      'learning_objectives' => _buildLearningObjectives(),
      'concept' => _buildConcept(),
      'formula_box' => _buildFormulaBox(),
      'example' => _buildExamples(),
      'key_points' => _buildKeyPoints(),
      'practice_tips' => _buildPracticeTips(),
      _ => _buildUnknown(),
    };
  }

  Widget _buildLearningObjectives() {
    return _SectionCard(
      accentColor: const Color(0xFFE89A3D),
      headerIcon: Icons.flag_rounded,
      headerIconBg: const Color(0xFFFFF3E0),
      headerIconColor: const Color(0xFFE89A3D),
      title: section.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: (section.items ?? [])
            .asMap()
            .entries
            .map((entry) => Padding(
                  padding: EdgeInsets.only(
                    bottom: entry.key < (section.items!.length - 1) ? 10 : 0,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 7, right: 14),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE89A3D), Color(0xFFF1A94B)],
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${entry.key + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Text(
                            entry.value,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Color(0xFF3A3A3A),
                              height: 1.55,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildConcept() {
    return _SectionCard(
      accentColor: const Color(0xFF3D5C40),
      headerIcon: Icons.lightbulb_rounded,
      headerIconBg: const Color(0xFFE8F5E9),
      headerIconColor: const Color(0xFF3D5C40),
      title: section.title,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF3D5C40).withOpacity(0.03),
              const Color(0xFF3D5C40).withOpacity(0.01),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF3D5C40).withOpacity(0.06),
          ),
        ),
        child: Text(
          section.content ?? '',
          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF2A2A2A),
            height: 1.85,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }

  Widget _buildFormulaBox() {
    return _SectionCard(
      accentColor: const Color(0xFF3D5C40),
      headerIcon: Icons.functions_rounded,
      headerIconBg: const Color(0xFFE8F5E9),
      headerIconColor: const Color(0xFF3D5C40),
      title: section.title,
      hasAccentBar: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: (section.formulas ?? [])
            .asMap()
            .entries
            .map((entry) {
              final i = entry.key;
              final f = entry.value;
              return Container(
                margin: EdgeInsets.only(bottom: i < (section.formulas!.length - 1) ? 12 : 0),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF3D5C40).withOpacity(0.04),
                      const Color(0xFF3D5C40).withOpacity(0.01),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF3D5C40).withOpacity(0.1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MathFormulaRenderer(
                      latex: f.latex,
                      fontSize: 17,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      f.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              );
            })
            .toList(),
      ),
    );
  }

  Widget _buildExamples() {
    return _SectionCard(
      accentColor: const Color(0xFF1A73E8),
      headerIcon: Icons.edit_note_rounded,
      headerIconBg: const Color(0xFFE3F2FD),
      headerIconColor: const Color(0xFF1A73E8),
      title: section.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: (section.examples ?? []).asMap().entries.map((entry) {
          final i = entry.key;
          final ex = entry.value;
          return Container(
            margin: EdgeInsets.only(bottom: i < (section.examples!.length - 1) ? 24 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1A73E8), Color(0xFF4285F4)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '例题 ${i + 1}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A73E8).withOpacity(0.03),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF1A73E8).withOpacity(0.1),
                    ),
                  ),
                  child: Text(
                    ex.question,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF2A2A2A),
                      height: 1.7,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF3D5C40)),
                    SizedBox(width: 6),
                    Text(
                      '解：',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF3D5C40),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...ex.solutionSteps.asMap().entries.map((step) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6, left: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 3, right: 10),
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3D5C40).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${step.key + 1}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF3D5C40),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            step.value,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF4A4A4A),
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF3D5C40).withOpacity(0.06),
                        const Color(0xFF3D5C40).withOpacity(0.02),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF3D5C40).withOpacity(0.15),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        width: 20, height: 20,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3D5C40).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.check, size: 13, color: Color(0xFF3D5C40)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 14, color: Color(0xFF2A2A2A), height: 1.6),
                            children: [
                              const TextSpan(
                                text: '答案：',
                                style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF3D5C40)),
                              ),
                              TextSpan(text: ex.answer),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (ex.keyPoints != null && ex.keyPoints!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: ex.keyPoints!.map((kp) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFE89A3D).withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, size: 13, color: Color(0xFFE89A3D)),
                            const SizedBox(width: 4),
                            Text(
                              kp,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF8B6914),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildKeyPoints() {
    return _SectionCard(
      accentColor: const Color(0xFF3D5C40),
      headerIcon: Icons.check_circle_rounded,
      headerIconBg: const Color(0xFFE8F5E9),
      headerIconColor: const Color(0xFF3D5C40),
      title: section.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: (section.items ?? [])
            .asMap()
            .entries
            .map((entry) {
              final i = entry.key;
              final item = entry.value;
              return Container(
                margin: EdgeInsets.only(bottom: i < (section.items!.length - 1) ? 8 : 0),
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                decoration: BoxDecoration(
                  border: i < (section.items!.length - 1)
                      ? Border(
                          bottom: BorderSide(
                            color: const Color(0xFF3D5C40).withOpacity(0.06),
                          ),
                        )
                      : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 1),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF3D5C40).withOpacity(0.12),
                            const Color(0xFF3D5C40).withOpacity(0.06),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.check,
                        size: 14,
                        color: Color(0xFF3D5C40),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF2A2A2A),
                          height: 1.55,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            })
            .toList(),
      ),
    );
  }

  Widget _buildPracticeTips() {
    return _SectionCard(
      accentColor: const Color(0xFF5B8FF9),
      headerIcon: Icons.tips_and_updates_rounded,
      headerIconBg: const Color(0xFFE3F2FD),
      headerIconColor: const Color(0xFF5B8FF9),
      title: section.title,
      child: Text(
        section.content ?? '',
        style: const TextStyle(
          fontSize: 15,
          color: Color(0xFF2A2A2A),
          height: 1.85,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildUnknown() {
    return _SectionCard(
      accentColor: Colors.grey,
      headerIcon: Icons.article_rounded,
      headerIconBg: Colors.grey.shade100,
      headerIconColor: Colors.grey,
      title: section.title,
      child: Text(
        section.content ?? '',
        style: const TextStyle(fontSize: 15),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Color accentColor;
  final IconData headerIcon;
  final Color headerIconBg;
  final Color headerIconColor;
  final String title;
  final Widget child;
  final bool hasAccentBar;

  const _SectionCard({
    required this.accentColor,
    required this.headerIcon,
    required this.headerIconBg,
    required this.headerIconColor,
    required this.title,
    required this.child,
    this.hasAccentBar = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(20),
        border: hasAccentBar
            ? Border(
                left: BorderSide(color: accentColor.withOpacity(0.5), width: 4),
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [headerIconBg, headerIconBg.withOpacity(0.4)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(headerIcon, size: 20, color: headerIconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A1A),
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
            child: child,
          ),
        ],
      ),
    );
  }
}
