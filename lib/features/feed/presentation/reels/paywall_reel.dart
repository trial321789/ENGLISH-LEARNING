import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/gradient_button.dart';

/// Subscription offer that appears inside the feed.
class PaywallReel extends StatefulWidget {
  const PaywallReel({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  State<PaywallReel> createState() => _PaywallReelState();
}

class _PaywallReelState extends State<PaywallReel> {
  bool _yearly = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.accent.withValues(alpha: 0.4),
            ),
          ),
          child: Text(
            'PREMIUM',
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.accent,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Learn without limits', style: theme.textTheme.displayMedium),
        const SizedBox(height: 12),
        Text(
          'Unlock all 5 weeks, unlimited hints, offline lessons and zero ads.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 22),
        const _FeatureRow(
          icon: Icons.auto_stories,
          text: '30 days · all weeks',
        ),
        const _FeatureRow(icon: Icons.lightbulb, text: 'Unlimited hints'),
        const _FeatureRow(icon: Icons.offline_bolt, text: 'Offline learning'),
        const _FeatureRow(icon: Icons.block, text: 'No ads'),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: _PriceCard(
                title: 'Monthly',
                price: '₹99',
                selected: !_yearly,
                onTap: () => setState(() => _yearly = false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PriceCard(
                title: 'Yearly · save 50%',
                price: '₹599',
                selected: _yearly,
                onTap: () => setState(() => _yearly = true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        GradientButton(
          label: 'Start 7-day free trial',
          icon: Icons.workspace_premium,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Play Billing arrives in milestone 4.'),
              ),
            );
          },
        ),
        Center(
          child: TextButton(
            onPressed: widget.onNext,
            child: const Text(
              'Maybe later',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
        const Spacer(),
      ],
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.accent),
          const SizedBox(width: 10),
          Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({
    required this.title,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String price;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.accent.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              price,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
