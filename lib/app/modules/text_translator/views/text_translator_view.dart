import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/figma_text_cards.dart';
import '../../../shared/widgets/language_picker_sheet.dart';
import '../../../shared/widgets/translator_illustrations.dart';
import '../../../shared/widgets/translator_shell.dart';
import '../controllers/text_translator_controller.dart';

class TextTranslatorView extends GetView<TextTranslatorController> {
  const TextTranslatorView({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Get.find<LanguageService>();

    return TranslatorShell(
      title: 'Text translate',
      heroHeight: 371,
      bodyOverlap: 0,
      bodyBackgroundColor: AppTheme.bodyBackground,
      heroContent: const Center(child: TextHeroIllustration()),
      heroFooter: Obx(
        () => TranslateHeroButton(
          isLoading: controller.isTranslating.value,
          onTap: controller.translateText,
        ),
      ),
      bodyContent: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FigmaSourceTextCard(
                    language: lang.sourceLanguage.value,
                    controller: controller.sourceInputController,
                    focusNode: controller.sourceFocusNode,
                    onSpeak: controller.speakSource,
                    onClear: controller.clearSourceText,
                    languageLabel:
                        figmaLanguageLabel(() => lang.sourceLanguage.value),
                  ),
                  Obx(
                    () => FigmaTargetTextCard(
                      language: lang.targetLanguage.value,
                      text: controller.targetText.value.isEmpty
                          ? 'Translation will appear here...'
                          : controller.targetText.value,
                      charCount: controller.targetCharCount,
                      onSpeak: controller.speakTarget,
                      onCopy: controller.copyTargetText,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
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
    );
  }
}
