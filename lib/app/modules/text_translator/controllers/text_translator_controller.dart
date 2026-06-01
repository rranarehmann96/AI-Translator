import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../core/services/translation_service.dart';

class TextTranslatorController extends GetxController {
  final _languageService = Get.find<LanguageService>();
  final _translationService = Get.find<TranslationService>();
  final _tts = FlutterTts();

  final sourceText = ''.obs;
  final targetText = ''.obs;
  final isTranslating = false.obs;
  final isSpeaking = false.obs;

  late final TextEditingController sourceInputController;
  late final FocusNode sourceFocusNode;
  bool _syncing = false;
  Timer? _debounceTimer;

  String get sourceLanguage => _languageService.sourceLanguage.value;
  String get targetLanguage => _languageService.targetLanguage.value;

  int get sourceCharCount => sourceInputController.text.trim().length;
  int get targetCharCount => targetText.value.trim().length;

  @override
  void onInit() {
    super.onInit();
    sourceInputController = TextEditingController();
    sourceFocusNode = FocusNode();
    sourceInputController.addListener(_onSourceChanged);
    _initTts();
  }

  void _onSourceChanged() {
    if (_syncing) return;
    sourceText.value = sourceInputController.text;

    _debounceTimer?.cancel();
    final text = sourceInputController.text.trim();
    if (text.isEmpty) {
      targetText.value = '';
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 650), () {
      if (!isClosed) translateText(silent: true);
    });
  }

  Future<void> _initTts() async {
    await _tts.setSpeechRate(0.45);
    _tts.setStartHandler(() => isSpeaking.value = true);
    _tts.setCompletionHandler(() => isSpeaking.value = false);
    _tts.setCancelHandler(() => isSpeaking.value = false);
  }

  Future<void> translateText({bool silent = false}) async {
    final text = sourceInputController.text.trim();
    if (text.isEmpty) {
      if (!silent) {
        Get.snackbar(
          'Empty',
          'Type text to translate',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      }
      targetText.value = '';
      return;
    }

    isTranslating.value = true;
    try {
      targetText.value = await _translationService.translateWithSource(
        text,
        sourceLanguage,
        targetLanguage,
      );
      sourceText.value = text;
    } finally {
      isTranslating.value = false;
    }
  }

  void setSourceLanguage(String language) {
    _languageService.setSourceLanguage(language);
    if (sourceInputController.text.trim().isNotEmpty) translateText(silent: true);
  }

  void setTargetLanguage(String language) {
    _languageService.setTargetLanguage(language);
    if (sourceInputController.text.trim().isNotEmpty) translateText(silent: true);
  }

  void swapLanguages() {
    _languageService.swapLanguages();
    final input = sourceInputController.text;
    final output = targetText.value;
    _syncing = true;
    sourceInputController.text = output;
    _syncing = false;
    sourceText.value = output;
    targetText.value = input;
    if (output.trim().isNotEmpty) translateText(silent: true);
  }

  Future<void> copyTargetText() async {
    if (targetText.value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: targetText.value));
    Get.snackbar(
      'Copied',
      'Translation copied',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> speakSource() async {
    final text = sourceInputController.text.trim();
    if (text.isEmpty) return;
    await _safeSpeak(text, sourceLanguage);
  }

  Future<void> speakTarget() async {
    final text = targetText.value.trim();
    if (text.isEmpty) return;
    await _safeSpeak(text, targetLanguage);
  }

  Future<void> _safeSpeak(String text, String language) async {
    try {
      final locale = _languageService.languageByName(language).speechLocale;
      await _tts.setLanguage(locale);
    } catch (_) {}
    await _tts.speak(text);
  }

  void clearSourceText() {
    _debounceTimer?.cancel();
    _syncing = true;
    sourceInputController.clear();
    _syncing = false;
    sourceText.value = '';
    targetText.value = '';
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    sourceInputController.removeListener(_onSourceChanged);
    sourceInputController.dispose();
    sourceFocusNode.dispose();
    _tts.stop();
    super.onClose();
  }
}
