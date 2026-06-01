import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../core/services/translation_service.dart';

class HomeController extends GetxController {
  final _languageService = Get.find<LanguageService>();
  final _translationService = Get.find<TranslationService>();
  final _tts = FlutterTts();

  final sourceText = ''.obs;
  final targetText = ''.obs;
  final isTranslating = false.obs;
  final isSpeaking = false.obs;

  late final TextEditingController sourceInputController;
  bool _syncing = false;

  String get sourceLanguage => _languageService.sourceLanguage.value;
  String get targetLanguage => _languageService.targetLanguage.value;

  @override
  void onInit() {
    super.onInit();
    sourceInputController = TextEditingController();
    sourceInputController.addListener(_onInputChanged);
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setSpeechRate(0.45);
    _tts.setStartHandler(() => isSpeaking.value = true);
    _tts.setCompletionHandler(() => isSpeaking.value = false);
    _tts.setCancelHandler(() => isSpeaking.value = false);
  }

  void _onInputChanged() {
    if (_syncing) return;
    sourceText.value = sourceInputController.text;
  }

  Future<void> translateText() async {
    final text = sourceInputController.text.trim();
    if (text.isEmpty) {
      Get.snackbar('Empty', 'Type text to translate', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    isTranslating.value = true;
    try {
      final result = await _translationService.translateWithSource(
        text,
        sourceLanguage,
        targetLanguage,
      );
      targetText.value = result;
      sourceText.value = text;
    } finally {
      isTranslating.value = false;
    }
  }

  void setSourceLanguage(String language) {
    _languageService.setSourceLanguage(language);
    if (sourceInputController.text.isNotEmpty) translateText();
  }

  void setTargetLanguage(String language) {
    _languageService.setTargetLanguage(language);
    if (sourceInputController.text.isNotEmpty) translateText();
  }

  void swapLanguages() {
    _languageService.swapLanguages();
    final src = sourceText.value;
    final tgt = targetText.value;
    _syncing = true;
    sourceInputController.text = tgt;
    _syncing = false;
    sourceText.value = tgt;
    targetText.value = src;
    if (tgt.isNotEmpty) translateText();
  }

  Future<void> copyTargetText() async {
    if (targetText.value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: targetText.value));
    Get.snackbar('Copied', 'Translation copied', snackPosition: SnackPosition.BOTTOM);
  }

  Future<void> speakSource() async {
    final text = sourceInputController.text.trim();
    if (text.isEmpty) return;
    await _tts.setLanguage(_ttsLocale(sourceLanguage));
    await _tts.speak(text);
  }

  Future<void> speakTarget() async {
    if (targetText.value.isEmpty) return;
    await _tts.setLanguage(_ttsLocale(targetLanguage));
    await _tts.speak(targetText.value);
  }

  String _ttsLocale(String language) {
    return Get.find<LanguageService>().languageByName(language).speechLocale.replaceAll('_', '-');
  }

  void clearSourceText() {
    _syncing = true;
    sourceInputController.clear();
    _syncing = false;
    sourceText.value = '';
    targetText.value = '';
  }

  @override
  void onClose() {
    sourceInputController.dispose();
    _tts.stop();
    super.onClose();
  }
}
