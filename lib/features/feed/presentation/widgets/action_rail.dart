import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/reel.dart';

/// Right-side action rail, like a social feed: hint, Tamil toggle, save, share.
class ActionRail extends StatelessWidget {
  const ActionRail({
    super.key,
    required this.reel,
    required this.tamilHints,
    required this.onToggleTamil,
  });

  final Reel reel;
  final bool tamilHints;
  final VoidCallback onToggleTamil;

  void _showHint(BuildContext context) {
    final question = reel.question;
    final hintEn = question != null && question.hintEn.isNotEmpty
        ? question.hintEn
        : 'Look at the formula and the examples - the pattern is there.';
    final hintTa = question != null && question.hintTa.isNotEmpty
        ? question.hintTa
        : (reel.tamilHint ??
            'உதாரணங்களைப் பார்த்து முறையைக் கண்டுபிடிக்கவும்.');

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textMuted,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(
                    Icons.lightbulb,
                    color: AppColors.accent,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Hint',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(hintEn, style: Theme.of(context).textTheme.bodyLarge),
              if (tamilHints) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.violet.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.violet.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    hintTa,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Rewarded ad for extra hints will be added here.',
                        ),
                        backgroundColor: AppColors.surfaceLight,
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.play_circle_outline,
                    color: AppColors.accent,
                  ),
                  label: const Text(
                    'Watch an ad for more hints',
                    style: TextStyle(color: AppColors.accent),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RailButton(
          icon: Icons.lightbulb_outline,
          label: 'Hint',
          onTap: () => _showHint(context),
        ),
        const SizedBox(height: 18),
        _RailButton(
          icon: Icons.translate,
          label: 'Tamil',
          active: tamilHints,
          onTap: onToggleTamil,
        ),
        const SizedBox(height: 18),
        _RailButton(
          icon: Icons.bookmark_border,
          label: 'Save',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Saved reels arrive in the next milestone.'),
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        _RailButton(
          icon: Icons.share_outlined,
          label: 'Share',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Sharing arrives in the next milestone.'),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.accent : AppColors.textPrimary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: active
                  ? AppColors.accent.withValues(alpha: 0.18)
                  : Colors.black.withValues(alpha: 0.25),
              shape: BoxShape.circle,
              border: Border.all(
                color: active
                    ? AppColors.accent.withValues(alpha: 0.5)
                    : AppColors.border,
              ),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
