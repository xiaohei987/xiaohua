class MathVideo {
  final String videoId;
  final String title;
  final int chapterNo;
  final int orderNo;
  final int durationSec;
  final String videoUrl;
  final bool watched;

  const MathVideo({
    required this.videoId,
    required this.title,
    required this.chapterNo,
    required this.orderNo,
    required this.durationSec,
    required this.videoUrl,
    required this.watched,
  });

  factory MathVideo.fromJson(Map<String, dynamic> json) {
    return MathVideo(
      videoId: json['videoId'] as String,
      title: json['title'] as String,
      chapterNo: (json['chapterNo'] as int?) ?? 0,
      orderNo: (json['orderNo'] as int?) ?? 0,
      durationSec: (json['durationSec'] as int?) ?? 0,
      videoUrl: json['videoUrl'] as String? ?? '',
      watched: (json['watched'] as bool?) ?? false,
    );
  }
}
