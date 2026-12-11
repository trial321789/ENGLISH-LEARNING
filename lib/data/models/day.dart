import 'reel.dart';

class LessonDay {
  const LessonDay({
    required this.day,
    required this.title,
    this.subtitle = '',
    required this.reels,
  });

  final int day;
  final String title;
  final String subtitle;
  final List<Reel> reels;

  factory LessonDay.fromJson(Map<String, dynamic> json) {
    return LessonDay(
      day: json['day'] as int? ?? 1,
      title: json['title'] as String? ?? 'Day',
      subtitle: json['subtitle'] as String? ?? '',
      reels: (json['reels'] as List<dynamic>? ?? const [])
          .map((reel) => Reel.fromJson(reel as Map<String, dynamic>))
          .toList(),
    );
  }
}
