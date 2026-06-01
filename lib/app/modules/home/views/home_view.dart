import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../shared/widgets/language_card.dart';
import '../../../shared/widgets/language_picker_sheet.dart';
import '../../../shared/widgets/translator_shell.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Get.find<LanguageService>();

    return TranslatorShell(
      title: 'Text translate',
      heroHeight: 360,
      heroContent: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/translate.png',
            width: 110,
            height: 110,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.translate_rounded,
              size: 72,
              color: Colors.white70,
            ),
          ),
        ],
      ),
      heroFooter: Obx(
        () => TranslateHeroButton(
          isLoading: controller.isTranslating.value,
          onTap: controller.translateText,
        ),
      ),
      bodyContent: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Obx(
                      () => LanguageCard(
                        title: lang.sourceLanguage.value,
                        text: controller.sourceText.value.isEmpty
                            ? 'Type or paste text to translate...'
                            : controller.sourceText.value,
                        isSource: true,
                        onClear: controller.clearSourceText,
                        onSpeak: controller.speakSource,
                        child: TextField(
                          controller: controller.sourceInputController,
                          maxLines: 4,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Color(0xff20202A),
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Thank you for listen me',
                            hintStyle: TextStyle(
                              color: Color(0xffB6B8C5),
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Obx(
                      () => LanguageCard(
                        title: lang.targetLanguage.value,
                        text: controller.targetText.value.isEmpty
                            ? 'Translation will appear here...'
                            : controller.targetText.value,
                        isSource: false,
                        onCopy: controller.copyTargetText,
                        onSpeak: controller.speakTarget,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Obx(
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
          ],
        ),
      ),
    );
  }
}
