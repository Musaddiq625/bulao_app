import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;

  final FlutterTts flutterTts = FlutterTts();
  bool isPlaying = false;
  Function(bool)? onStateChanged;

  TtsService._internal() {
    _initTts();
  }

  Future<void> _initTts() async {
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);

    flutterTts.setStartHandler(() {
      isPlaying = true;
      onStateChanged?.call(isPlaying);
    });

    flutterTts.setCompletionHandler(() {
      isPlaying = false;
      onStateChanged?.call(isPlaying);
    });

    flutterTts.setErrorHandler((msg) {
      isPlaying = false;
      onStateChanged?.call(isPlaying);
    });
  }

  Future<void> speak(String text, {Function(bool)? onStateChanged}) async {
    this.onStateChanged = onStateChanged;
    await flutterTts.stop();
    if (text.isNotEmpty) {
      isPlaying = true;
      onStateChanged?.call(true);
      await flutterTts.speak(text);
    }
  }

  Future<void> stop() async {
    await flutterTts.stop();
    isPlaying = false;
    onStateChanged?.call(false);
  }
}
