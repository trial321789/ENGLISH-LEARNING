import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../application/feed_controller.dart';

class FeedTopBar extends StatelessWidget {
  const FeedTopBar({
    super.key,
    required this.controller,
    required this.onRoadmap,
    required this.onProfile,
    this.onMenu,
  });

  final FeedController controller;
  final VoidCallback onRoadmap;
  final VoidCallback onProfile;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          children: [
            LayoutBuilder(builder: (context, constraints) {
              final compact = constraints.maxWidth < 380;
              final btnSize = compact ? 36.0 : 48.0;
              return Row(
                children: [
                  if (onMenu != null)
                    IconButton(
                      onPressed: onMenu,
                      tooltip: 'Menu — weeks & days',
                      constraints: BoxConstraints(
                          minWidth: btnSize, minHeight: btnSize),
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.menu_rounded,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  _StatChip(
                    icon: '🔥',
                    value: '${controller.progressService.streak}',
                    color: AppColors.accent,
                    compact: compact,
                  ),
                  const SizedBox(width: 8),
                  _StatChip(
                    icon: '⚡',
                    value: '${controller.progressService.xp}',
                    color: AppColors.violet,
                    compact: compact,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onRoadmap,
                    tooltip: 'Roadmap',
                    constraints: BoxConstraints(
                        minWidth: btnSize, minHeight: btnSize),
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.map_outlined,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: onProfile,
                    child: CircleAvatar(
                      radius: compact ? 16 : 18,
                      backgroundColor: AppColors.surfaceLight,
                      child: Icon(
                        Icons.person_outline,
                        size: compact ? 18 : 20,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: controller.progress,
                minHeight: 4,
                backgroundColor: AppColors.surfaceLight,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.value,
    required this.color,
    this.compact = false,
  });

  final String icon;
  final String value;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 10, vertical: compact ? 4 : 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
