import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/camera_scan_frame.dart';
import '../../../shared/widgets/figma_translation_panel.dart';
import '../../../shared/widgets/language_picker_sheet.dart';
import '../../../shared/widgets/sidebar_menu.dart';
import '../../../shared/widgets/translator_illustrations.dart';
import '../../../shared/widgets/translator_shell.dart';
import '../controllers/camera_translator_controller.dart';

class CameraTranslatorView extends GetView<CameraTranslatorController> {
  const CameraTranslatorView({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Get.find<LanguageService>();

    return Obx(() {
      final hasResult = controller.recognizedText.value.trim().isNotEmpty ||
          controller.translatedText.value.trim().isNotEmpty;

      if (!hasResult) {
        return _CameraPreviewMode(controller: controller);
      }

      return TranslatorShell(
        title: 'Camera translate',
        heroHeight: 371,
        bodyOverlap: 0,
        bodyBackgroundColor: AppTheme.bodyBackground,
        heroContent: const Center(child: CameraHeroIllustration()),
        heroFooter: Obx(
          () => TranslateHeroButton(
            isLoading: controller.isProcessing.value,
            onTap: controller.translateRecognizedText,
          ),
        ),
        bodyContent: Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 10),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Obx(
                    () => FigmaTranslationPanel(
                      sourceSection: FigmaTranslationSection(
                        language: lang.sourceLanguage.value,
                        text: controller.recognizedText.value.isEmpty
                            ? 'No text detected yet...'
                            : controller.recognizedText.value,
                        isSource: true,
                        charCount: controller.recognizedText.value.length,
                        onClear: controller.clearCaptured,
                        onCopy: controller.copyRecognizedText,
                      ),
                      targetSection: FigmaTranslationSection(
                        language: lang.targetLanguage.value,
                        text: controller.translatedText.value.isEmpty
                            ? 'Translation will appear here...'
                            : controller.translatedText.value,
                        isSource: false,
                        charCount: controller.translatedText.value.length,
                        onCopy: controller.copyTranslatedText,
                      ),
                    ),
                  ),
                ),
              ),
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
    });
  }
}

class _CameraPreviewMode extends StatelessWidget {
  final CameraTranslatorController controller;

  const _CameraPreviewMode({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      drawer: const SidebarMenu(),
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
              child: Row(
                children: [
                  Builder(
                    builder: (ctx) => IconButton(
                      onPressed: () => Scaffold.of(ctx).openDrawer(),
                      icon: const Icon(Icons.menu_rounded),
                      color: AppTheme.primary,
                      iconSize: 25,
                      splashRadius: 24,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Camera translate',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  ShellActionButton(
                    icon: Icons.graphic_eq_rounded,
                    onTap: () {},
                    backgroundColor: const Color(0xffEEF0FF),
                    iconColor: AppTheme.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: _CameraPreviewCard(controller: controller),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraPreviewCard extends StatelessWidget {
  final CameraTranslatorController controller;

  const _CameraPreviewCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Show camera preview when available
      if (controller.cameraController.value != null &&
          controller.cameraController.value!.value.isInitialized) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Direct camera preview
              CameraPreview(controller.cameraController.value!),

              // Scanner frame overlay
              const Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CameraScanFrame(
                    color: Colors.white,
                    cornerLength: 16,
                    strokeWidth: 2,
                    inset: 0,
                  ),
                ),
              ),

              // Gradient overlay for better visibility
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.3),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.4),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom controls
              Positioned(
                left: 0,
                right: 0,
                bottom: 16,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _IconBtn(
                        icon: Icons.photo_library_outlined,
                        onTap: controller.pickReferenceImage,
                      ),
                      Obx(
                        () => _CaptureBtn(
                          isBusy: controller.isProcessing.value,
                          onTap: controller.isProcessing.value
                              ? null
                              : controller.capturePhoto,
                        ),
                      ),
                      Obx(
                        () => _IconBtn(
                          icon: Icons.flash_on,
                          color: controller.flashOn.value
                              ? Colors.amber
                              : Colors.white70,
                          onTap: controller.toggleFlash,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }

      // Loading or error state
      return Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: controller.errorMessage.value.isNotEmpty
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        controller.errorMessage.value,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: controller.retryCamera,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                )
              : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: Colors.white,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Starting camera...',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
        ),
      );
    });
  }
}

class _CaptureBtn extends StatelessWidget {
  final bool isBusy;
  final VoidCallback? onTap;

  const _CaptureBtn({required this.isBusy, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(
              color: const Color(0xffD8DAE4),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.24),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: isBusy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppTheme.primary,
                    ),
                  )
                : Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(
                        color: const Color(0xffC9CCD9),
                        width: 1.1,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _IconBtn({
    required this.icon,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, color: color, size: 22),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 42, height: 42),
      splashRadius: 22,
    );
  }
}
