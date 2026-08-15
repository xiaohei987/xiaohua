class SubtitleLine {
  final double start;
  final double end;
  final String text;

  const SubtitleLine({required this.start, required this.end, required this.text});

  factory SubtitleLine.fromJson(Map<String, dynamic> json) {
    return SubtitleLine(
      start: (json['start'] as num?)?.toDouble() ?? 0,
      end: (json['end'] as num?)?.toDouble() ?? 0,
      text: json['text'] as String? ?? '',
    );
  }
}
