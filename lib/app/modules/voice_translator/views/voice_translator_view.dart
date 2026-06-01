import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/figma_translation_panel.dart';
import '../../../shared/widgets/language_picker_sheet.dart';
import '../../../shared/widgets/translator_illustrations.dart';
import '../../../shared/widgets/translator_shell.dart';
import '../controllers/voice_translator_controller.dart';

class VoiceTranslatorView extends GetView<VoiceTranslatorController> {
  const VoiceTranslatorView({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Get.find<LanguageService>();

    return TranslatorShell(
      title: 'Voice translate',
      heroHeight: 371,
      bodyOverlap: 0,
      bodyBackgroundColor: AppTheme.bodyBackground,
      heroContent: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Expanded(
              child: Center(
                child: Obx(
                  () => VoiceHeroIllustration(
                    amplitude: controller.soundLevel.value,
                    isActive: controller.isListening.value,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(
                    () => Text(
                      controller.recordDurationLabel.value,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Obx(
                    () => _SpeakNowPill(
                      isListening: controller.isListening.value,
                      isProcessing: controller.isTranslating.value,
                      onTap: controller.toggleListening,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bodyContent: Padding(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 10),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Obx(
                  () => FigmaTranslationPanel(
                    sourceSection: FigmaTranslationSection(
                      language: lang.sourceLanguage.value,
                      text: controller.sourceText.value.isEmpty
                          ? 'Tap microphone and start speaking...'
                          : controller.sourceText.value,
                      isSource: true,
                      charCount: controller.sourceText.value.length,
                      onClear: controller.clearText,
                      onCopy: controller.copySourceText,
                      onSpeak: controller.speakSourceText,
                    ),
                    targetSection: FigmaTranslationSection(
                      language: lang.targetLanguage.value,
                      text: controller.targetText.value.isEmpty
                          ? 'Translation will appear here...'
                          : controller.targetText.value,
                      isSource: false,
                      charCount: controller.targetText.value.length,
                      onCopy: controller.copyTranslatedText,
                      onSpeak: controller.isSpeaking.value
                          ? controller.stopSpeaking
                          : controller.speakTranslatedText,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Obx(
                () => LanguageSwitcher(
                  sourceLanguage: lang.sourceLanguage.value,
                  targetLanguage: lang.targetLanguage.value,
                  onSwap: controller.swapLanguages,
                  onSourceTap: () => LanguagePickerSheet.show(
                    context: context,
                    title: 'Source language',
                    selectedLanguage: lang.sourceLanguage.value,
                    onSelected: controller.setSourceLanguage,
                  ),
                  onTargetTap: () => LanguagePickerSheet.show(
                    context: context,
                    title: 'Target language',
                    selectedLanguage: lang.targetLanguage.value,
                    onSelected: controller.setTargetLanguage,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpeakNowPill extends StatelessWidget {
  final bool isListening;
  final bool isProcessing;
  final VoidCallback onTap;

  const _SpeakNowPill({
    required this.onTap,
    this.isListening = false,
    this.isProcessing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: isProcessing ? null : onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: isListening ? Colors.green : Colors.redAccent,
                  shape: BoxShape.circle,
                ),
              ),
              Text(
                isProcessing 
                    ? 'Translating...' 
                    : (isListening ? 'Listening...' : 'Speak now'),
                style: const TextStyle(
                  color: Color(0xff20202A),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}