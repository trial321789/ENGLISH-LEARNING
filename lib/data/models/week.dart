import 'day.dart';

class Week {
  const Week({required this.week, required this.title, required this.days});

  final int week;
  final String title;
  final List<LessonDay> days;

  factory Week.fromJson(Map<String, dynamic> json) {
    return Week(
      week: json['week'] as int? ?? 1,
      title: json['title'] as String? ?? 'Week',
      days: (json['days'] as List<dynamic>? ?? const [])
          .map((day) => LessonDay.fromJson(day as Map<String, dynamic>))
          .toList(),
    );
  }
}
