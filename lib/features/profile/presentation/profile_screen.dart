import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/services/progress_service.dart';
import '../../../data/week_catalog.dart';
import '../../settings/settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.progressService});

  final ProgressService progressService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _tamilHints = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.surfaceLight,
                child: Icon(
                  Icons.person,
                  size: 32,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('English Learner', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    'Keep going - small steps every day.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _StatCard(
                value: '${widget.progressService.xp}',
                label: 'XP',
              ),
              const SizedBox(width: 10),
              _StatCard(
                value: '${widget.progressService.streak}',
                label: 'Day streak',
              ),
              const SizedBox(width: 10),
              _StatCard(
                value: '${widget.progressService.completedDays.length}',
                label: 'Days done',
              ),
            ],
          ),
          const SizedBox(height: 24),
          _ScoreChart(progressService: widget.progressService),
          const SizedBox(height: 24),
          Text('Settings', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tamil hints'),
            subtitle: const Text('Show Tamil explanations under examples'),
            value: _tamilHints,
            activeThumbColor: AppColors.accent,
            onChanged: (value) => setState(() => _tamilHints = value),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text('Word notifications'),
            subtitle: const Text(
                'Words with Tamil meaning + synonyms/antonyms — hourly to daily (Settings)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => const SettingsScreen()),
            ),
          ),
          const SizedBox(height: 16),
          Text('About', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.info_outline),
            title: Text('English Reels'),
            subtitle: Text('Version 0.1.0 · Made for Tamil speakers'),
          ),
        ],
      ),
    );
  }
}

/// 📊 Weekly progress: per-day Set-1 scores across the course.
/// Green bar = passed (>70%), amber = attempted, grey = not tried.
class _ScoreChart extends StatelessWidget {
  const _ScoreChart({required this.progressService});
  final ProgressService progressService;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = <(int, int)>[]; // (day, score)
    for (final w in weekCatalog) {
      for (final d in w.days) {
        entries.add((d.day, progressService.dayScore(w.week, d.day)));
      }
    }
    final attempted = entries.where((e) => e.$2 > 0).toList();
    final passed = entries.where((e) => e.$2 > ProgressService.passThreshold).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your progress 📊', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          attempted.isEmpty
              ? 'No days scored yet — finish Day 1 Set 1 to start your chart!'
              : '$passed/${entries.length} days passed (>70%) · ${attempted.length} attempted',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 12),
        if (attempted.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (day, score) in entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(score > 0 ? '$score' : '',
                            style: TextStyle(
                                fontSize: 10,
                                color: score > ProgressService.passThreshold
                                    ? AppColors.success
                                    : AppColors.accent)),
                        const SizedBox(height: 3),
                        Container(
                          width: 16,
                          height: 6 + (score / 100) * 72,
                          decoration: BoxDecoration(
                            color: score == 0
                                ? Colors.white.withValues(alpha: 0.08)
                                : score > ProgressService.passThreshold
                                    ? AppColors.success
                                    : AppColors.accent,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text('D$day',
                            style: const TextStyle(
                                fontSize: 9, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
