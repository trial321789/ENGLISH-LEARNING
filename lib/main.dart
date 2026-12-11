import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/content_repository.dart';
import 'data/services/progress_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final progressService = ProgressService();
  await progressService.init();

  runApp(
    EnglishReelsApp(
      contentRepository: ContentRepository(),
      progressService: progressService,
    ),
  );
}
