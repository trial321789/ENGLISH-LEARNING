import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/week.dart';
import '../../../data/repositories/content_repository.dart';
import '../../../data/services/progress_service.dart';
import '../../feed/presentation/reel_feed_screen.dart';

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
        title: Text(week.title),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          for (final day in week.days) ...[
            Builder(builder: (context) {
              final locked = day.day > 1 &&
                  !progressService.isDayCompleted(week.week, day.day - 1);
              return _DayTile(
                day: day.day,
                title: day.title,
                subtitle: day.subtitle,
                completed: progressService.isDayCompleted(week.week, day.day),
                locked: locked,
                score: progressService.dayScore(week.week, day.day),
                onTap: locked
                    ? null
                    : () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ReelFeedScreen(
                              contentRepository: ContentRepository(),
                              progressService: progressService,
                              dayNumber: day.day,
                              weekNumber: week.week,
                            ),
                          ),
                        ),
              );
            }),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.lock_outline,
                  color: AppColors.textMuted,
                  size: 20,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Weeks 2-5 unlock as the course grows. Content is being prepared.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ),
              ],
            ),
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
                    ? const Icon(
                        Icons.check,
                        color: AppColors.success,
                        size: 22,
                      )
                    : locked
                        ? const Icon(
                            Icons.lock_outline,
                            color: AppColors.textMuted,
                            size: 20,
                          )
                        : Text(
                            '$day',
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Day $day · $title',
                    style: theme.textTheme.titleMedium,
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodyMedium),
                  ],
                  if (score > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text('Score: $score% ${completed ? '✅ passed (>70%)' : '(need >70% to unlock next)'}',
                          style: TextStyle(
                              fontSize: 12,
                              color: completed ? AppColors.success : AppColors.accent)),
                    ),
                ],
              ),
            ),
            Icon(
              completed ? Icons.replay : Icons.play_arrow_rounded,
              color: accent,
            ),
          ],
        ),
        ),
      ),
    );
  }
}
