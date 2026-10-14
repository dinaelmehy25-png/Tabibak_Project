import 'package:speech_to_text/speech_to_text.dart';

/// Voice dictation for the e-prescription (Arabic by default).
class SpeechService {
  final SpeechToText _stt = SpeechToText();
  bool _ready = false;

  Future<bool> init() async => _ready = await _stt.initialize();

  Future<void> start({
    required void Function(String text, bool isFinal) onResult,
    String localeId = 'ar_EG',
  }) async {
    if (!_ready && !await init()) return;
    await _stt.listen(
      localeId: localeId,
      onResult: (r) => onResult(r.recognizedWords, r.finalResult),
    );
  }

  Future<void> stop() => _stt.stop();
  bool get isListening => _stt.isListening;
}
