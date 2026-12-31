import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// 🎤 Speech recognition for "Speak & check" practice.
/// Never throws — returns false when unavailable/denied.
class SpeechService {
  SpeechService._();
  static final SpeechService instance = SpeechService._();

  final SpeechToText _speech = SpeechToText();
  bool _available = false;

  bool get isListening => _speech.isListening;

  Future<bool> init() async {
    if (_available) return true;
    try {
      _available = await _speech.initialize(
        onStatus: (status) {
          if (kDebugMode) debugPrint('speech status: $status');
        },
        onError: (error) {
          if (kDebugMode) debugPrint('speech error: $error');
        },
      );
    } catch (e) {
      if (kDebugMode) debugPrint('speech init failed: $e');
      _available = false;
    }
    return _available;
  }

  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    SpeechErrorListener? onError,
  }) async {
    if (!await init()) return;
    try {
      // v7 API: tuning goes through SpeechListenOptions; errors are
      // delivered via initialize(onError:) / status, not listen().
      await _speech.listen(
        onResult: (SpeechRecognitionResult result) =>
            onResult(result.recognizedWords, result.finalResult),
        listenOptions: SpeechListenOptions(
          listenFor: const Duration(seconds: 20),
          pauseFor: const Duration(seconds: 4),
          localeId: 'en_GB',
          cancelOnError: true,
          partialResults: true,
          listenMode: ListenMode.dictation,
        ),
      );
    } catch (e) {
      if (kDebugMode) debugPrint('listen failed: $e');
      onError?.call(SpeechRecognitionError('listen_failed', true));
    }
  }

  Future<void> stop() async {
    try {
      await _speech.stop();
    } catch (_) {}
  }
}
