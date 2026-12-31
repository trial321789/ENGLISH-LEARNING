/// Static course map for the ☰ ham-menu drill-down.
/// Week 1 is fully authored (Days 1–5); Weeks 2–4 titles follow the
/// WEEK PLAN decks and their content assets are reserved spaces.
class DayInfo {
  const DayInfo(this.day, this.title);
  final int day;
  final String title;
}

class WeekInfo {
  const WeekInfo(this.week, this.title, this.days);
  final int week;
  final String title;
  final List<DayInfo> days;
}

const List<WeekInfo> weekCatalog = [
  WeekInfo(1, 'Week 1 · Foundations', [
    DayInfo(1, 'HAVE TO & HAS TO'),
    DayInfo(2, "CAN'T · COULD · SHOULD"),
    DayInfo(3, 'SELF INTRO · BE VERBS'),
    DayInfo(4, 'SIMPLE PRESENT TENSE'),
    DayInfo(5, 'MAY · MIGHT · MAYBE'),
  ]),
  WeekInfo(2, 'Week 2 · Questions & Continuous', [
    DayInfo(7, 'Tongue Twisters · When'),
    DayInfo(8, "WH Types (Simple) · Can Be"),
    DayInfo(9, "Have / Don't Have · As"),
    DayInfo(10, 'Continuous Tense'),
    DayInfo(11, "Tense Practice · Shouldn't"),
    DayInfo(12, 'Week Rewind'),
  ]),
  WeekInfo(3, 'Week 3 · Calls & Perfect', [
    DayInfo(13, 'Tele Calling · Should Be'),
    DayInfo(14, 'WH Types (Continuous)'),
    DayInfo(15, "Presentation · Weather · Ain't"),
    DayInfo(16, 'Perfect Tense'),
    DayInfo(17, 'Tense Practice · Should Have'),
    DayInfo(18, 'Week Rewind'),
  ]),
  WeekInfo(4, 'Week 4 · Patterns & Perfect Continuous', [
    DayInfo(19, 'Sentence Pattern · Made'),
    DayInfo(20, 'Ask · Would · Had + Would Have'),
    DayInfo(21, 'Ways to Say Thank You'),
    DayInfo(22, 'Perfect Continuous Tense'),
    DayInfo(23, 'Tense Practice · Used To · Unless'),
    DayInfo(24, 'Week Rewind'),
  ]),
];

WeekInfo? weekInfoOf(int week) {
  for (final w in weekCatalog) {
    if (w.week == week) return w;
  }
  return null;
}
