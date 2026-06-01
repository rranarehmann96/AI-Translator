import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/services/language_service.dart';
import '../../../core/services/translation_service.dart';

class VoiceTranslatorController extends GetxController {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final _languageService = Get.find<LanguageService>();
  final _translationService = Get.find<TranslationService>();

  final sourceText = ''.obs;
  final targetText = ''.obs;
  final isListening = false.obs;
  final isSpeaking = false.obs;
  final isTranslating = false.obs;
  final lastStatus = 'Speak now'.obs;
  final recordDurationLabel = '0:00 secs'.obs;
  final soundLevel = 0.0.obs;

  Timer? _translateDebounce;
  Timer? _recordTimer;
  int _recordSeconds = 0;
  String _lastTranslatedSource = '';

  String get sourceLanguage => _languageService.sourceLanguage.value;
  String get targetLanguage => _languageService.targetLanguage.value;

  @override
  void onInit() {
    super.onInit();
    _initSpeech();
    _initTts();
  }

  Future<void> _initSpeech() async {
    try {
      final available = await _speech.initialize(
        onStatus: _handleSpeechStatus,
        onError: (e) {
          lastStatus.value = 'Mic error';
          isListening.value = false;
          _stopRecordTimer();
        },
      );
      lastStatus.value = available ? 'Speak now' : 'Mic unavailable';
    } catch (e) {
      lastStatus.value = 'Mic unavailable';
    }
  }

  void _handleSpeechStatus(String status) {
    if (status == 'listening') {
      isListening.value = true;
      lastStatus.value = 'Listening...';
    } else if (status == 'notListening' || status == 'done') {
      isListening.value = false;
      _stopRecordTimer();
      if (sourceText.value.isEmpty) {
        lastStatus.value = 'Speak now';
      } else {
        lastStatus.value = 'Processing...';
      }
    }
  }

  void _startRecordTimer() {
    _recordSeconds = 0;
    _updateRecordLabel();
    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _recordSeconds++;
      _updateRecordLabel();
    });
  }

  void _updateRecordLabel() {
    final m = _recordSeconds ~/ 60;
    final s = _recordSeconds % 60;
    recordDurationLabel.value = '$m:${s.toString().padLeft(2, '0')} secs';
  }

  void _stopRecordTimer() {
    _recordTimer?.cancel();
    _recordTimer = null;
  }

  Future<void> _initTts() async {
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
    _tts.setStartHandler(() => isSpeaking.value = true);
    _tts.setCompletionHandler(() => isSpeaking.value = false);
    _tts.setCancelHandler(() => isSpeaking.value = false);
  }

  Future<void> toggleListening() async {
    if (isListening.value) {
      await stopListening();
    } else {
      await startListening();
    }
  }

  Future<void> startListening() async {
    if (!_speech.isAvailable) {
      await _initSpeech();
      if (!_speech.isAvailable) {
        Get.snackbar(
          'Microphone',
          'Please enable microphone permission',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
        return;
      }
    }

    if (isSpeaking.value) await _tts.stop();

    sourceText.value = '';
    targetText.value = '';
    _lastTranslatedSource = '';
    isListening.value = true;
    lastStatus.value = 'Listening...';
    _startRecordTimer();

    final locale = _languageService.speechLocaleFor(sourceLanguage);
    
    await _speech.listen(
      onResult: (result) {
        sourceText.value = result.recognizedWords;
        _scheduleTranslate();
        if (result.finalResult) {
          _translateDebounce?.cancel();
          _translate();
        }
      },
      onSoundLevelChange: (level) {
        soundLevel.value = level.clamp(0.0, 10.0);
      },
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
        localeId: locale,
      ),
    );
  }

  void _scheduleTranslate() {
    _translateDebounce?.cancel();
    _translateDebounce = Timer(const Duration(milliseconds: 600), _translate);
  }

  Future<void> stopListening() async {
    await _speech.stop();
    isListening.value = false;
    soundLevel.value = 0;
    _stopRecordTimer();
    _translateDebounce?.cancel();
    if (sourceText.value.isNotEmpty) {
      lastStatus.value = 'Translating...';
      await _translate();
    }
    lastStatus.value = sourceText.value.isNotEmpty ? 'Ready' : 'Speak now';
  }

  Future<void> _translate() async {
    final text = sourceText.value.trim();
    if (text.isEmpty || text == _lastTranslatedSource) return;

    isTranslating.value = true;
    try {
      final result = await _translationService.translateWithSource(
        text,
        sourceLanguage,
        targetLanguage,
      );
      targetText.value = result;
      _lastTranslatedSource = text;
    } catch (e) {
      print('Translation error: $e');  // Fixed: debugPrint -> print
    } finally {
      isTranslating.value = false;
    }
  }

  void setSourceLanguage(String language) {
    _languageService.setSourceLanguage(language);
    if (isListening.value) {
      stopListening().then((_) => startListening());
    } else if (sourceText.value.isNotEmpty) {
      _lastTranslatedSource = '';
      _translate();
    }
  }

  void setTargetLanguage(String language) {
    _languageService.setTargetLanguage(language);
    if (sourceText.value.isNotEmpty) {
      _lastTranslatedSource = '';
      _translate();
    }
  }

  void swapLanguages() {
    _languageService.swapLanguages();
    final s = sourceText.value;
    sourceText.value = targetText.value;
    targetText.value = s;
    _lastTranslatedSource = '';
  }

  Future<void> copySourceText() async {
    if (sourceText.value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: sourceText.value));
    Get.snackbar('Copied', 'Source text copied', snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 1));
  }

  Future<void> copyTranslatedText() async {
    if (targetText.value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: targetText.value));
    Get.snackbar('Copied', 'Translation copied', snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 1));
  }

  Future<void> speakSourceText() async {
    if (sourceText.value.isEmpty) return;
    if (isListening.value) await stopListening();
    final locale = _languageService
        .languageByName(sourceLanguage)
        .speechLocale
        .replaceAll('_', '-');
    try {
      await _tts.setLanguage(locale);
      await _tts.speak(sourceText.value);
    } catch (e) {
      print('TTS error: $e');  // Fixed: debugPrint -> print
    }
  }

  Future<void> speakTranslatedText() async {
    if (targetText.value.isEmpty) return;
    if (isListening.value) await stopListening();
    final locale = _languageService
        .languageByName(targetLanguage)
        .speechLocale
        .replaceAll('_', '-');
    try {
      await _tts.setLanguage(locale);
      await _tts.speak(targetText.value);
    } catch (e) {
      print('TTS error: $e');  // Fixed: debugPrint -> print
    }
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
    isSpeaking.value = false;
  }

  void clearText() {
    _translateDebounce?.cancel();
    sourceText.value = '';
    targetText.value = '';
    _lastTranslatedSource = '';
    _recordSeconds = 0;
    _updateRecordLabel();
    if (isListening.value) {
      stopListening();
    }
    if (isSpeaking.value) {
      stopSpeaking();
    }
    lastStatus.value = 'Speak now';
  }

  @override
  void onClose() {
    _translateDebounce?.cancel();
    _stopRecordTimer();
    _speech.stop();
    _tts.stop();
    super.onClose();
  }
}