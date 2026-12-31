import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/services/progress_service.dart';
import '../../../../data/week_catalog.dart';
import '../../../../shared/widgets/ad_widgets.dart';
import '../../../dictionary/dictionary_screen.dart';
import '../../../mistakes/mistake_notebook_screen.dart';
import '../../../help/help_screen.dart';
import '../../../settings/settings_screen.dart';

/// ☰ hamburger drill-down: Week → Days.
/// Weeks 2–4 start locked; unlock one-by-one by completing the
/// previous week, watching a (placeholder) rewarded ad, or purchase
/// (placeholder — Play Billing not wired yet; ads held per plan).
class HamMenu extends StatefulWidget {
  const HamMenu({
    super.key,
    required this.progressService,
    required this.currentWeek,
    required this.currentDay,
    required this.onOpenDay,
  });

  final ProgressService progressService;
  final int currentWeek;
  final int currentDay;
  final void Function(int week, int day, {bool testOut}) onOpenDay;

  @override
  State<HamMenu> createState() => _HamMenuState();
}

class _HamMenuState extends State<HamMenu> {
  ProgressService get _ps => widget.progressService;

  void _open(Widget screen) {
    Navigator.of(context).pop(); // close drawer
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  Future<void> _unlockWeekByAd(int week) async {
    final ok = await showRewardedAd(context,
        rewardLabel: 'Week $week unlock');
    if (!mounted || !ok) return;
    await _ps.unlockReward('week:$week');
    if (mounted) setState(() {});
  }

  Future<void> _lockedWeekDialog(WeekInfo w) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('${w.title} 🔒'),
        content: const Text(
          'This week is locked at start.\n\n'
          'Unlock it by:\n'
          '• Completing the previous week (pass every day >70%),\n'
          '• Watching a short ad (placeholder), or\n'
          '• Purchasing the app (placeholder — Play Billing soon), or\n'
          '• Testing out: pass Set 1 (>70%) day-by-day to skip ahead.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Later'),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (w.days.isNotEmpty) {
                widget.onOpenDay(w.week, w.days.first.day, testOut: true);
              }
            },
            icon: const Icon(Icons.fast_forward_rounded, size: 18),
            label: const Text('Test out week'),
          ),
          TextButton.icon(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _unlockWeekByAd(w.week);
            },
            icon: const Icon(Icons.smart_display_rounded, size: 18),
            label: const Text('Watch ad'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Purchase is a placeholder — Play Billing not wired yet.'),
                ),
              );
            },
            child: const Text('Purchase'),
          ),
        ],
      ),
    );
    if (mounted) setState(() {});
  }

  void _lockedDayDialog(WeekInfo w, DayInfo d) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Day ${d.day} 🔒'),
        content: Text(
          'Pass the previous day with >${ProgressService.passThreshold}% '
          'in Set 1 to unlock Day ${d.day} of ${w.title}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Got it'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.onOpenDay(w.week, d.day, testOut: true);
            },
            icon: const Icon(Icons.fast_forward_rounded, size: 18),
            label: const Text('Test out this day'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.bgMid,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              decoration: const BoxDecoration(gradient: AppColors.accentGradient),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('English Reels 🎬',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(
                    '🔥 ${_ps.streak} day streak  ·  ⚡ ${_ps.xp} XP'
                    '${_ps.premium ? '  ·  👑 Premium' : ''}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  const Text('Tap a week to drill down ↓',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            for (final w in weekCatalog) _weekTile(w),
            const Divider(color: AppColors.border, height: 32),
            ListTile(
              leading: const Icon(Icons.book_rounded, color: AppColors.accent),
              title: const Text('Dictionary 📖'),
              subtitle: const Text('Words + Guess-the-word game',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(const DictionaryScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_rounded,
                  color: AppColors.accent),
              title: const Text('Mistake notebook 📓'),
              subtitle: Text(
                  _ps.wrongCount == 0
                      ? 'Wrong answers land here for revision'
                      : '${_ps.wrongCount} to revise — spaced repetition',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              trailing: _ps.wrongCount > 0
                  ? Chip(label: Text('${_ps.wrongCount}'))
                  : const Icon(Icons.chevron_right),
              onTap: () =>
                  _open(MistakeNotebookScreen(progressService: _ps)),
            ),
            ListTile(
              leading: const Icon(Icons.help_outline_rounded,
                  color: AppColors.accent),
              title: const Text('Help ❓'),
              subtitle: const Text('Play tour — app-ஐ explain பண்ணும்',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              trailing: const Icon(Icons.play_circle_outline),
              onTap: () => _open(const HelpScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.settings_rounded,
                  color: AppColors.accent),
              title: const Text('Settings ⚙️'),
              subtitle: const Text('Word notifications (1/hr – daily)',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(const SettingsScreen()),
            ),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Weeks 2–4: complete the previous week, watch an ad, or purchase to unlock — one by one. (Ad/purchase are placeholders for now.)',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _weekTile(WeekInfo w) {
    final unlocked = _ps.isWeekUnlocked(w.week);
    final completed = _ps.isWeekCompleted(w.week);
    return ExpansionTile(
      initiallyExpanded: w.week == widget.currentWeek,
      leading: Icon(
        completed
            ? Icons.check_circle
            : unlocked
                ? Icons.menu_book_rounded
                : Icons.lock_rounded,
        color: completed
            ? AppColors.success
            : unlocked
                ? AppColors.accent
                : AppColors.textMuted,
      ),
      title: Text(w.title),
      subtitle: Text(
        completed
            ? 'Completed ✅'
            : unlocked
                ? '${w.days.length} days — tap a day'
                : 'Locked — ad / purchase / finish Week ${w.week - 1}',
        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
      ),
      onExpansionChanged: (open) {
        if (open && !unlocked) {
          // keep tile usable for the dialog; collapse again after choice
          _lockedWeekDialog(w);
        }
      },
      children: [
        if (!unlocked)
          ListTile(
            leading: const Icon(Icons.lock_outline, color: AppColors.textMuted),
            title: const Text('Locked week'),
            subtitle: const Text(
                'Watch ad (placeholder) or purchase to unlock'),
            onTap: () => _lockedWeekDialog(w),
          )
        else
          for (final d in w.days) _dayTile(w, d),
      ],
    );
  }

  Widget _dayTile(WeekInfo w, DayInfo d) {
    final unlocked = _ps.isDayUnlocked(w.week, d.day);
    final passed = _ps.passedDay(w.week, d.day);
    final score = _ps.dayScore(w.week, d.day);
    final isCurrent = w.week == widget.currentWeek && d.day == widget.currentDay;
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 52, right: 16),
      leading: Icon(
        passed
            ? Icons.check_circle
            : unlocked
                ? Icons.play_circle_fill_rounded
                : Icons.lock_outline,
        color: passed
            ? AppColors.success
            : unlocked
                ? AppColors.accent
                : AppColors.textMuted,
      ),
      title: Text('Day ${d.day} · ${d.title}',
          style: TextStyle(
              fontWeight: isCurrent ? FontWeight.w800 : FontWeight.normal)),
      subtitle: Text(
        !unlocked
            ? 'Locked — pass previous day >70%'
            : passed
                ? 'Passed $score% ✅ — replay anytime'
                : score > 0
                    ? 'Best $score% — need >70%'
                    : 'Tap to start',
        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
      ),
      trailing: isCurrent ? const Chip(label: Text('Now')) : null,
      onTap: () => unlocked
          ? widget.onOpenDay(w.week, d.day)
          : _lockedDayDialog(w, d),
    );
  }
}
