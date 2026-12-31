import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/week.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/services/progress_service.dart';
import '../../../data/week_catalog.dart';
import '../../feed/presentation/reel_feed_screen.dart';

/// Roadmap: all catalog weeks (drill-down, same source as the ☰ menu).
/// [week] is kept for compatibility with existing callers.
class RoadmapScreen extends StatelessWidget {
  const RoadmapScreen({
    super.key,
    required this.week,
    required this.progressService,
  });

  final Week week;
  final ProgressService progressService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Roadmap · 30 days'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          for (final w in weekCatalog) ...[
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 8),
              child: Row(children: [
                Icon(
                  progressService.isWeekCompleted(w.week)
                      ? Icons.check_circle
                      : progressService.isWeekUnlocked(w.week)
                          ? Icons.menu_book_rounded
                          : Icons.lock_rounded,
                  color: progressService.isWeekCompleted(w.week)
                      ? AppColors.success
                      : progressService.isWeekUnlocked(w.week)
                          ? AppColors.accent
                          : AppColors.textMuted,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(w.title,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800)),
                ),
                if (!progressService.isWeekUnlocked(w.week))
                  const Text('🔒 locked',
                      style: TextStyle(
                          color: AppColors.textMuted, fontSize: 12)),
              ]),
            ),
            for (final d in w.days)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Builder(builder: (context) {
                  final locked =
                      !progressService.isDayUnlocked(w.week, d.day);
                  final passed = progressService.passedDay(w.week, d.day);
                  final score = progressService.dayScore(w.week, d.day);
                  return _DayTile(
                    day: d.day,
                    title: d.title,
                    subtitle: 'Week ${w.week}',
                    completed: passed,
                    locked: locked,
                    score: score,
                    onTap: locked
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ReelFeedScreen(
                                  contentRepository: ContentRepository(),
                                  progressService: progressService,
                                  dayNumber: d.day,
                                  weekNumber: w.week,
                                ),
                              ),
                            ),
                  );
                }),
              ),
          ],
          const SizedBox(height: 8),
          const Text(
            'Pass a day >70% to unlock the next. Weeks unlock one-by-one (complete previous week, ad placeholder, or purchase).',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.title,
    required this.subtitle,
    required this.completed,
    required this.locked,
    this.score = 0,
    this.onTap,
  });

  final int day;
  final String title;
  final String subtitle;
  final bool completed;
  final bool locked;
  final int score;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = completed
        ? AppColors.success
        : locked
            ? AppColors.textMuted
            : AppColors.accent;

    return Opacity(
      opacity: locked ? 0.55 : 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: locked ? AppColors.border : accent.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: completed
                      ? const Icon(Icons.check,
                          color: AppColors.success, size: 22)
                      : locked
                          ? const Icon(Icons.lock_outline,
                              color: AppColors.textMuted, size: 20)
                          : Text('$day',
                              style: TextStyle(
                                  color: accent,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Day $day · $title',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodyMedium),
                    if (score > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                            'Score: $score% ${completed ? '✅ passed (>70%)' : '(need >70% to unlock next)'}',
                            style: TextStyle(
                                fontSize: 12,
                                color: completed
                                    ? AppColors.success
                                    : AppColors.accent)),
                      ),
                  ],
                ),
              ),
              Icon(completed ? Icons.replay : Icons.play_arrow_rounded,
                  color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
