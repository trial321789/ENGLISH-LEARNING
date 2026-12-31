import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/services/word_pack_service.dart';

/// 📦 In-app word-pack update dialog ("What's New").
/// Shown on app open when a newer bundled word pack is available,
/// and on demand from Settings ("Check for updates").
Future<bool> showWhatsNewDialog(BuildContext context) async {
  final pack = WordPackService.instance;
  if (!pack.isLoaded) return false;
  final updates = pack.pendingUpdates;
  final updated = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('Word pack update 📦'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'v${pack.appliedVersion} → v${pack.newestVersion}  ·  '
                '${pack.newestEntryCount} words inside',
                style: const TextStyle(
                    color: AppColors.accent, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              const Text('What\'s New ✨',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (updates.isEmpty)
                const Text('You are on the latest word pack.')
              else
                for (final u in updates) ...[
                  Text('• v${u.version} (${u.date})',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  for (final n in u.notes)
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text('– $n'),
                    ),
                  const SizedBox(height: 8),
                ],
              const Text(
                'Word packs arrive in quarterly / half-yearly / yearly bunches. '
                'Updating selects the new words for notifications, '
                'Guess-the-word and Today\'s 12.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await pack.markWhatsNewShown();
            if (ctx.mounted) Navigator.of(ctx).pop(false);
          },
          child: const Text('Later'),
        ),
        FilledButton(
          onPressed: () async {
            await pack.applyUpdate();
            if (ctx.mounted) Navigator.of(ctx).pop(true);
          },
          child: Text(updates.isEmpty ? 'Got it' : 'Update now'),
        ),
      ],
    ),
  );
  return updated ?? false;
}
