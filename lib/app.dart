import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/content_repository.dart';
import 'data/services/progress_service.dart';
import 'data/services/settings_service.dart';
import 'features/feed/presentation/reel_feed_screen.dart';

class EnglishReelsApp extends StatelessWidget {
  const EnglishReelsApp({
    super.key,
    required this.contentRepository,
    required this.progressService,
  });

  final ContentRepository contentRepository;
  final ProgressService progressService;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: SettingsService.instance.textScaleNotifier,
      builder: (context, textScale, _) {
        return MaterialApp(
          title: 'English Reels',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: ReelFeedScreen(
            contentRepository: contentRepository,
            progressService: progressService,
          ),
        );
      },
    );
  }
}
