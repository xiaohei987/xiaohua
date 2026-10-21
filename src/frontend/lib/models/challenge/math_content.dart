class MathContent {
  final int version;
  final List<ContentSection> sections;

  const MathContent({required this.version, required this.sections});

  factory MathContent.fromJson(Map<String, dynamic> json) {
    final sectionsRaw = json['sections'] as List<dynamic>;
    return MathContent(
      version: json['version'] as int? ?? 1,
      sections: sectionsRaw
          .map((s) => ContentSection.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ContentSection {
  final String type;
  final String title;
  final String? content;
  final List<String>? items;
  final List<FormulaItem>? formulas;
  final List<ExampleItem>? examples;

  const ContentSection({
    required this.type,
    required this.title,
    this.content,
    this.items,
    this.formulas,
    this.examples,
  });

  factory ContentSection.fromJson(Map<String, dynamic> json) {
    return ContentSection(
      type: json['type'] as String,
      title: json['title'] as String,
      content: json['content'] as String?,
      items: json['items'] != null
          ? List<String>.from(json['items'] as List)
          : null,
      formulas: json['formulas'] != null
          ? (json['formulas'] as List)
              .map((f) => FormulaItem.fromJson(f as Map<String, dynamic>))
              .toList()
          : null,
      examples: json['examples'] != null
          ? (json['examples'] as List)
              .map((e) => ExampleItem.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
    );
  }
}

class FormulaItem {
  final String latex;
  final String description;

  const FormulaItem({required this.latex, required this.description});

  factory FormulaItem.fromJson(Map<String, dynamic> json) {
    return FormulaItem(
      latex: json['latex'] as String,
      description: json['description'] as String,
    );
  }
}

class ExampleItem {
  final String question;
  final List<String> solutionSteps;
  final String answer;
  final List<String>? keyPoints;

  const ExampleItem({
    required this.question,
    required this.solutionSteps,
    required this.answer,
    this.keyPoints,
  });

  factory ExampleItem.fromJson(Map<String, dynamic> json) {
    return ExampleItem(
      question: json['question'] as String,
      solutionSteps: List<String>.from(json['solution_steps'] as List),
      answer: json['answer'] as String,
      keyPoints: json['key_points'] != null
          ? List<String>.from(json['key_points'] as List)
          : null,
    );
  }
}
