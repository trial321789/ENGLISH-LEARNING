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
    DayInfo(7, 'WHEN · STILL · TILL · UNTIL'),
    DayInfo(8, "WH QUESTIONS · CAN BE / CAN'T BE"),
    DayInfo(9, "HAVE · DON'T HAVE · AS"),
    DayInfo(10, 'CONTINUOUS TENSE'),
    DayInfo(11, "TENSE PRACTICE · SHOULDN'T"),
    DayInfo(12, 'WEEK REWIND · HAVE / HAD + V3'),
  ]),
  WeekInfo(3, 'Week 3 · Calls & Perfect', [
    DayInfo(13, 'TELE CALLING · SHOULD BE'),
    DayInfo(14, 'WH (CONTINUOUS) · BECAUSE OF · EVEN'),
    DayInfo(15, "PRESENTATION · WEATHER · AIN'T"),
    DayInfo(16, 'PERFECT TENSE'),
    DayInfo(17, "TENSE PRACTICE · SHOULD HAVE"),
    DayInfo(18, 'WEEK REWIND · TENSE ID'),
  ]),
  WeekInfo(4, 'Week 4 · Patterns & Perfect Continuous', [
    DayInfo(19, 'SENTENCE PATTERN · MADE'),
    DayInfo(20, 'ASK · WOULD · HAD + WOULD HAVE'),
    DayInfo(21, 'THANK YOU · 1000 WAYS'),
    DayInfo(22, 'PERFECT CONTINUOUS TENSE'),
    DayInfo(23, 'PRACTICE · USED TO · UNLESS'),
    DayInfo(24, 'WEEK REWIND · FINALE'),
  ]),
  WeekInfo(5, 'Week 5 · British, Slang & Basics', [
    DayInfo(25, 'BRITISH ENGLISH · PREPOSITIONS'),
    DayInfo(26, 'PRACTICE · WEEKS 1–4'),
    DayInfo(27, 'ADVANCE SLANG'),
    DayInfo(28, 'NUMBERS · DAYS · MONTHS'),
    DayInfo(29, 'PRACTICE · WEEKS 1–5'),
    DayInfo(30, 'PRACTICE · COURSE FINALE 🏆'),
  ]),
];

WeekInfo? weekInfoOf(int week) {
  for (final w in weekCatalog) {
    if (w.week == week) return w;
  }
  return null;
}
