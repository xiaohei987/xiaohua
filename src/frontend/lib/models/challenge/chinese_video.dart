class ChineseVideo {
  final String videoId;
  final String title;
  final String chapter;
  final int chapterNo;
  final int orderNo;
  final int durationSec;
  final String videoUrl;
  final bool watched;

  const ChineseVideo({
    required this.videoId,
    required this.title,
    required this.chapter,
    required this.chapterNo,
    required this.orderNo,
    required this.durationSec,
    required this.videoUrl,
    required this.watched,
  });

  factory ChineseVideo.fromJson(Map<String, dynamic> json) {
    return ChineseVideo(
      videoId: json['videoId'] as String,
      title: json['title'] as String,
      chapter: json['chapter'] as String? ?? '',
      chapterNo: (json['chapterNo'] as int?) ?? 0,
      orderNo: (json['orderNo'] as int?) ?? 0,
      durationSec: (json['durationSec'] as int?) ?? 0,
      videoUrl: json['videoUrl'] as String? ?? '',
      watched: (json['watched'] as bool?) ?? false,
    );
  }
}
