import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/day.dart';
import '../../data/models/reel.dart';
import '../../data/models/week.dart';
import '../../data/repositories/content_repository.dart';
import '../../data/services/progress_service.dart';
import '../feed/application/feed_controller.dart';
import '../feed/presentation/widgets/fun_background.dart';
import '../feed/presentation/widgets/one_card_snap_physics.dart';
import '../feed/presentation/widgets/reel_page.dart';

/// 📓 Mistake notebook: every wrongly-answered question, kept for
/// spaced repetition. Answering correctly here clears it.
class MistakeNotebookScreen extends StatefulWidget {
  const MistakeNotebookScreen({super.key, required this.progressService});

  final ProgressService progressService;

  @override
  State<MistakeNotebookScreen> createState() => _MistakeNotebookScreenState();
}

class _MistakeNotebookScreenState extends State<MistakeNotebookScreen> {
  final ScrollController _scroll = ScrollController();
  FeedController? _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = ContentRepository();
    final wrongIds = widget.progressService.wrongIds;
    final reels = <Reel>[];
    for (var w = 1; w <= 5; w++) {
      try {
        final week = await repo.loadWeek(w);
        for (final day in week.days) {
          for (final r in day.reels) {
            if (r.isQuestion && wrongIds.contains(r.id)) {
              reels.add(Reel(
                id: r.id,
                type: r.type,
                title: r.title,
                body: r.body,
                formula: r.formula,
                tamilHint: r.tamilHint,
                examples: r.examples,
                question: r.question,
                xp: r.xp,
                locked: false,
                testSet: 1,
                rewardKey: null,
              ));
            }
          }
        }
      } catch (_) {
        // week asset missing — skip
      }
    }
    if (!mounted) return;
    final synthetic = Week(
      week: 99,
      title: 'Mistakes',
      days: [
        LessonDay(day: 1, title: 'Revision', reels: reels),
      ],
    );
    setState(() {
      _loading = false;
      _controller = FeedController(
        week: synthetic,
        progressService: widget.progressService,
        dayNumber: 1,
      );
    });
  }

  void _next() {
    final c = _controller;
    if (c == null || !_scroll.hasClients) return;
    final cardExtent = MediaQuery.sizeOf(context).height * 0.78 + 16;
    final target = ((c.currentIndex + 1) * cardExtent)
        .clamp(0.0, _scroll.position.maxScrollExtent);
    _scroll.animateTo(target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
            'Mistake notebook 📓 (${widget.progressService.wrongCount})'),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accent))
          : controller == null || controller.reels.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'No mistakes saved — super da! 🎉\nWrong answers will appear here for revision.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                )
              : AnimatedBuilder(
                  animation: controller,
                  builder: (context, _) {
                    final cardHeight =
                        MediaQuery.sizeOf(context).height * 0.78;
                    return Stack(
                      children: [
                        const Positioned.fill(child: FunBackground()),
                        NotificationListener<ScrollNotification>(
                          onNotification: (n) {
                            if (n is ScrollUpdateNotification) {
                              final idx =
                                  (n.metrics.pixels / (cardHeight + 16))
                                      .round();
                              if (idx != controller.currentIndex) {
                                controller.onPageChanged(idx);
                              }
                            }
                            return false;
                          },
                          child: ListView.builder(
                            controller: _scroll,
                            physics: OneCardSnapPhysics(
                                itemExtent: cardHeight + 16,
                                parent: const BouncingScrollPhysics()),
                            itemExtent: cardHeight + 16,
                            padding:
                                const EdgeInsets.fromLTRB(0, 16, 0, 32),
                            itemCount: controller.reels.length,
                            itemBuilder: (context, index) => SizedBox(
                              height: cardHeight,
                              child: ReelPage(
                                reel: controller.reels[index],
                                controller: controller,
                                tamilHints: true,
                                onNext: _next,
                                onOpenRoadmap: () => Navigator.of(context).pop(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
    );
  }
}
