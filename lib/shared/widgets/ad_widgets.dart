import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// ! Placeholder for a real AdMob banner slot (google_mobile_ads).
/// Swap the body for `AdWidget` once an ad-unit id is wired in.
class BannerAdPlaceholder extends StatelessWidget {
  const BannerAdPlaceholder({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ??
            () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ad slot — AdMob banner will load here.'),
              ),
            ),
        child: Container(
          height: 56,
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.campaign_outlined,
                  color: AppColors.textMuted, size: 18),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'AD  ·  Your banner ad here',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ! Placeholder for a real AdMob rewarded ad.
/// Shows a fake 5-second "video", then returns true = reward earned.
/// Replace [_RewardedAdDialog] body with a loaded RewardedAd once
/// google_mobile_ads + real ad-unit ids are configured.
Future<bool> showRewardedAd(
  BuildContext context, {
  required String rewardLabel,
}) async {
  final earned = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _RewardedAdDialog(rewardLabel: rewardLabel),
  );
  return earned ?? false;
}

class _RewardedAdDialog extends StatefulWidget {
  const _RewardedAdDialog({required this.rewardLabel});
  final String rewardLabel;

  @override
  State<_RewardedAdDialog> createState() => _RewardedAdDialogState();
}

class _RewardedAdDialogState extends State<_RewardedAdDialog> {
  static const int _seconds = 5;
  int _remaining = _seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _done => _remaining <= 0;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('Rewarded ad'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 140,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: AppColors.accentGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.smart_display_rounded,
                    color: Colors.white, size: 40),
                const SizedBox(height: 8),
                Text(
                  _done ? 'Ad finished — reward ready!' : 'Ad playing… $_remaining',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!_done)
            LinearProgressIndicator(
              value: 1 - (_remaining / _seconds),
              color: AppColors.accent,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
            ),
          const SizedBox(height: 10),
          Text('Reward: ${widget.rewardLabel}',
              style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
      actions: [
        if (!_done)
          Text('Reward in $_remaining s…',
              style: const TextStyle(color: AppColors.textMuted)),
        if (_done)
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Claim reward'),
          ),
      ],
    );
  }
}
