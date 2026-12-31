import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// 🔊 Text-to-speech for examples, questions and dictionary words.
/// Never throws — silent no-op if TTS is unavailable.
class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _ensure() async {
    if (_ready) return;
    try {
      await _tts.setLanguage('en-GB'); // course teaches British English
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
      _ready = true;
    } catch (_) {
      // leave not-ready; speak() will retry quietly
    }
  }

  Future<void> speak(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    try {
      await _ensure();
      await _tts.stop();
      await _tts.speak(clean);
    } catch (e) {
      if (kDebugMode) debugPrint('TTS failed: $e');
    }
  }
}

/// Small reusable speaker button.
class SpeakButton extends StatelessWidget {
  const SpeakButton({super.key, required this.text, this.size = 20});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      iconSize: size,
      tooltip: 'Listen',
      icon: const Icon(Icons.volume_up_rounded),
      color: Colors.amber,
      onPressed: () => TtsService.instance.speak(text),
    );
  }
}
