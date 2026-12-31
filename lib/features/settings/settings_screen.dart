import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../data/services/settings_service.dart';
import '../../data/services/word_notification_service.dart';
import '../../data/services/home_widget_service.dart';
import '../../data/services/progress_backup_service.dart';
import '../../data/services/word_pack_service.dart';
import '../../shared/widgets/gradient_button.dart';
import '../dictionary/whats_new_dialog.dart';

/// 💾 Progress backup: export/import all local progress as JSON text.
class _BackupSection extends StatelessWidget {
  const _BackupSection({required this.onChanged});
  final VoidCallback onChanged;

  Future<void> _export(BuildContext context) async {
    final json = await ProgressBackupService.instance.exportJson();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Your progress backup 💾'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(json,
                style: const TextStyle(fontSize: 12)),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close')),
          FilledButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Copy backup'),
          ),
        ],
      ),
    );
  }

  Future<void> _import(BuildContext context) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Import progress 💾'),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: 'Paste your backup JSON here…',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ProgressBackupService.instance.importJson(controller.text);
      onChanged();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Progress imported ✅ — restart app to refresh XP/streak screens')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Import failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Progress backup 💾',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text(
          'No account needed. Export your XP, streak, scores and settings as text — '
          'save it somewhere safe, import on your new phone.',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GradientButton(
                label: 'Export',
                icon: Icons.upload_rounded,
                onPressed: () => _export(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GradientButton(
                label: 'Import',
                icon: Icons.download_rounded,
                onPressed: () => _import(context),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 📦 Word-pack section: version, pending quarterly update, in-app update.
class _WordPackSection extends StatelessWidget {
  const _WordPackSection({required this.onChanged});
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final pack = WordPackService.instance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Word pack 📦',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          pack.isLoaded
              ? 'Installed v${pack.appliedVersion} · Bundled v${pack.bundledVersion} · '
                  '${pack.entryCount} words (12/day × ${pack.pack?.generatedForDays ?? 365} days)'
              : 'Word pack not loaded yet.',
          style: const TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 10),
        if (pack.hasPendingUpdate)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
            ),
            child: Text(
              '✨ Update available: v${pack.bundledVersion} '
              '(${pack.pendingUpdates.fold<int>(0, (a, u) => a + u.addedEntries)} new words). '
              'Tap below to see What\'s New and update inside the app.',
            ),
          ),
        const SizedBox(height: 12),
        GradientButton(
          label: pack.hasPendingUpdate
              ? 'See What\'s New & update'
              : 'Check for updates',
          icon: Icons.system_update_rounded,
          onPressed: () async {
            if (!pack.isLoaded) await pack.load();
            await pack.checkForRemoteUpdate();
            if (!context.mounted) return;
            if (!pack.hasPendingUpdate) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(
                        'You are up to date ✅ (word pack v${pack.appliedVersion})')),
              );
              return;
            }
            await showWhatsNewDialog(context);
            onChanged();
          },
        ),
        const SizedBox(height: 6),
        const Text(
          'New bunches arrive quarterly / half-yearly / yearly. '
          'On app open, a pending update shows What\'s New automatically.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}

/// ⚙️ Settings — word notifications.
/// User picks frequency (min gap 1 hour) and a sending window;
/// default 7 AM–7 PM hourly = max 12 words/day. Each notification
/// carries: word + Tamil meaning + synonyms/antonyms + brief.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _settings = SettingsService.instance;

  Future<void> _saveAndReschedule() async {
    await _settings.save();
    await WordNotificationService.instance.reschedule();
    if (mounted) setState(() {});
  }

  Future<void> _pickHour({required bool isStart}) async {
    final current = isStart ? _settings.startHour : _settings.endHour;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _settings.startHour = picked.hour;
        if (_settings.endHour <= _settings.startHour) {
          _settings.endHour = (_settings.startHour + 1) % 24;
        }
      } else {
        _settings.endHour = picked.hour;
        if (_settings.endHour <= _settings.startHour) {
          _settings.startHour = (_settings.endHour - 1 + 24) % 24;
        }
      }
    });
    await _saveAndReschedule();
  }

  String _fmt(int h) {
    final suffix = h >= 12 ? 'PM' : 'AM';
    final hh = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '$hh $suffix';
  }

  @override
  Widget build(BuildContext context) {
    final s = _settings;
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Settings ⚙️'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const Text('Word notifications 🔔',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text(
            'Dictionary words — with Tamil meaning, synonyms, antonyms & a short brief — delivered as notifications.',
            style: TextStyle(color: AppColors.textMuted),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Send me words'),
            subtitle: Text(s.enabled ? s.summary : 'Off'),
            activeThumbColor: AppColors.accent,
            value: s.enabled,
            onChanged: (v) async {
              setState(() => s.enabled = v);
              if (v) {
                await WordNotificationService.instance.requestPermission();
              }
              await _saveAndReschedule();
            },
          ),
          if (s.enabled) ...[
            const SizedBox(height: 8),
            const Text('How often? (minimum gap: 1 hour)',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final opt in const [
                  (4, 'Every 4 hours'),
                  (2, 'Every 2 hours'),
                  (1, 'Every hour'),
                  (24, 'Once a day'),
                ])
                  ChoiceChip(
                    label: Text(opt.$2),
                    selected: s.intervalHours == opt.$1,
                    onSelected: (_) async {
                      setState(() => s.intervalHours = opt.$1);
                      await _saveAndReschedule();
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (s.intervalHours >= 24)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.schedule),
                title: const Text('Send daily at'),
                trailing: Text(_fmt(s.startHour),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                onTap: () => _pickHour(isStart: true),
              )
            else ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.wb_sunny_outlined),
                title: const Text('Sending window starts'),
                trailing: Text(_fmt(s.startHour),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                onTap: () => _pickHour(isStart: true),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.nightlight_outlined),
                title: const Text('Sending window ends'),
                trailing: Text(_fmt(s.endHour),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                onTap: () => _pickHour(isStart: false),
              ),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'Example: ${s.intervalHours == 1 ? 'hourly' : 'every ${s.intervalHours}h'} between '
                  '${_fmt(s.startHour)}–${_fmt(s.endHour)} = up to ${s.maxPerDay} words/day '
                  '(default 7 AM–7 PM hourly = max 12/day).',
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text('Next words coming up',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            ...s.upcomingSlots(DateTime.now()).take(5).map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• ${t.day}/${t.month} · ${_fmt(t.hour)}',
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                ),
            const SizedBox(height: 16),
            GradientButton(
              label: 'Send test notification',
              icon: Icons.notifications_active_outlined,
              onPressed: () async {
                await WordNotificationService.instance.requestPermission();
                await WordNotificationService.instance.showTest();
              },
            ),
          ],
          const SizedBox(height: 28),
          const Text('Font size 🔤',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final opt in const [
                (0.9, 'Small'),
                (1.0, 'Normal'),
                (1.15, 'Large'),
                (1.3, 'XL'),
              ])
                ChoiceChip(
                  label: Text(opt.$2),
                  selected: (_settings.textScale - opt.$1).abs() < 0.01,
                  onSelected: (_) async {
                    _settings.textScale = opt.$1;
                    await _settings.save();
                    setState(() {});
                  },
                ),
            ],
          ),
          const SizedBox(height: 28),
          _WordPackSection(onChanged: () => setState(() {})),
          const SizedBox(height: 28),
          _BackupSection(onChanged: () async {
            await _settings.init();
            await _saveAndReschedule();
          }),
          const SizedBox(height: 28),
          const Text('Home-screen widget 🏠',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text(
            'Long-press your home screen → Widgets → English Reels → Today\'s Words '
            'to see today\'s words without opening the app.',
            style: TextStyle(color: AppColors.textMuted),
          ),
          const SizedBox(height: 10),
          GradientButton(
            label: 'Refresh widget now',
            icon: Icons.widgets_rounded,
            onPressed: () async {
              await HomeWidgetService.instance.updateTodayWords();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Home widget refreshed 🏠 (add it from Widgets menu)')),
              );
            },
          ),
          const SizedBox(height: 28),
          const Text('About notifications',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text(
            'Each notification contains one dictionary word: English word, Tamil meaning, '
            'synonyms (ஒத்த சொற்கள்), antonyms (எதிர்ச்சொற்கள்) and a one-line brief.\n\n'
            'Minimum gap is 1 hour — you can never get more than 12 words a day '
            '(7 AM–7 PM hourly). Change frequency or window anytime; settings apply immediately.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
