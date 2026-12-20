class EnglishVideo {
  final String videoId;
  final String title;
  final String section;
  final int sectionNo;
  final int orderNo;
  final bool quizRequired;
  final int durationSec;
  final String videoUrl;
  final bool watched;

  const EnglishVideo({
    required this.videoId,
    required this.title,
    required this.section,
    required this.sectionNo,
    required this.orderNo,
    required this.quizRequired,
    required this.durationSec,
    required this.videoUrl,
    required this.watched,
  });

  factory EnglishVideo.fromJson(Map<String, dynamic> json) => EnglishVideo(
        videoId: json['videoId'] as String,
        title: json['title'] as String,
        section: json['section'] as String? ?? '',
        sectionNo: json['sectionNo'] as int? ?? 0,
        orderNo: json['orderNo'] as int? ?? 0,
        quizRequired: json['quizRequired'] as bool? ?? true,
        durationSec: json['durationSec'] as int? ?? 0,
        videoUrl: json['videoUrl'] as String? ?? '',
        watched: json['watched'] as bool? ?? false,
      );
}
