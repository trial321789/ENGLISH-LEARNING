import 'package:english_reels/app.dart';
import 'package:english_reels/data/repositories/content_repository.dart';
import 'package:english_reels/data/services/progress_service.dart';
import 'package:english_reels/features/feed/presentation/reel_feed_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('feed screen loads Day 1 hook from bundled assets',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'tour_seen_v1': true,
      'word_pack_applied_version': '1.2.0',
      'word_pack_shown_version': '1.2.0',
    });
    final progress = ProgressService();
    await progress.init();

    await tester.pumpWidget(
      EnglishReelsApp(
        contentRepository: ContentRepository(),
        progressService: progress,
      ),
    );
    expect(find.byType(ReelFeedScreen), findsOneWidget);

    // Asset load is async; FunBackground animates forever so we
    // cannot pumpAndSettle — give real time, then pump a frame.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 900)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(ListView), findsWidgets);
    expect(find.textContaining('HAVE TO'), findsWidgets);
  });
}
