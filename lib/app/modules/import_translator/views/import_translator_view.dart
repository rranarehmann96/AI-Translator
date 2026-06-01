import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/language_service.dart';
import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/figma_translation_panel.dart';
import '../../../shared/widgets/language_picker_sheet.dart';
import '../../../shared/widgets/translator_shell.dart';
import '../../../shared/widgets/sidebar_menu.dart';
import '../controllers/import_translator_controller.dart';

class ImportTranslatorView extends GetView<ImportTranslatorController> {
  const ImportTranslatorView({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Get.find<LanguageService>();

    return Scaffold(
      drawer: const SidebarMenu(),
      backgroundColor: Colors.white,  // Full white background
      body: SafeArea(
        child: Column(
          children: [
            // Header - Full White (No Blue Gradient)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              color: Colors.white,  // White background
              child: Column(
                children: [
                  Row(
                    children: [
                      Builder(
                        builder: (context) => IconButton(
                          onPressed: () => Scaffold.of(context).openDrawer(),
                          icon: const Icon(Icons.menu_rounded, color: AppTheme.textDark),
                          iconSize: 24,
                        ),
                      ),
                      const Spacer(),
                      // Language Switcher in Header
                      Obx(
                        () => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: () => LanguagePickerSheet.show(
                                  context: context,
                                  title: 'Source language',
                                  selectedLanguage: lang.sourceLanguage.value,
                                  onSelected: (language) {
                                    controller.setSourceLanguage(language);
                                  },
                                ),
                                child: Text(
                                  lang.sourceLanguage.value,
                                  style: const TextStyle(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: controller.swapLanguages,
                                child: Icon(
                                  Icons.swap_horiz_rounded,
                                  color: AppTheme.primary,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () => LanguagePickerSheet.show(
                                  context: context,
                                  title: 'Target language',
                                  selectedLanguage: lang.targetLanguage.value,
                                  onSelected: (language) {
                                    controller.setTargetLanguage(language);
                                  },
                                ),
                                child: Text(
                                  lang.targetLanguage.value,
                                  style: const TextStyle(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                     
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Import & Translate',
                    style: TextStyle(
                      color: AppTheme.textDark,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Seamlessly convert documents and images\ninto any language with ethereal precision.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Translate Button
                  Obx(
                    () => ElevatedButton.icon(
                      onPressed: controller.isProcessing.value ? null : controller.pickFiles,
                      icon: controller.isProcessing.value
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.translate_rounded),
                      label: Text(controller.isProcessing.value ? 'Processing...' : 'Translate'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            // Body Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Drop Zone
                    Obx(
                      () => _ImportDropZone(
                        onBrowse: controller.isProcessing.value ? null : controller.pickFiles,
                        statusLabel: controller.status.value,
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Progress Section
                    Obx(() {
                      if (!controller.isProcessing.value && controller.progress.value == 0) {
                        return const SizedBox.shrink();
                      }
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  controller.analysisLabel.value,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primary,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${controller.progress.value}%',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: controller.progress.value / 100,
                                minHeight: 8,
                                backgroundColor: Colors.grey.shade200,
                                color: AppTheme.primary,
                              ),
                            ),
                            if (controller.selectedFileName.value.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(Icons.insert_drive_file, size: 16, color: AppTheme.textMuted),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      controller.selectedFileName.value,
                                      style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 20),
                    
                    // File Type Chips
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: [
                          _FileTypeChip(icon: Icons.picture_as_pdf_rounded, label: 'PDF', accent: Color(0xffFF5C5C)),
                          SizedBox(width: 12),
                          _FileTypeChip(icon: Icons.image_rounded, label: 'IMAGE', accent: Color(0xff4D8CFF)),
                          SizedBox(width: 12),
                          _FileTypeChip(icon: Icons.description_rounded, label: 'DOCX', accent: Color(0xff7E9DF8)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Translation Result
                    Obx(() {
                      if (controller.sourceText.value.isEmpty && controller.translatedText.value.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Translation Result',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          FigmaTranslationPanel(
                            sourceSection: FigmaTranslationSection(
                              language: lang.sourceLanguage.value,
                              text: controller.sourceText.value.isEmpty
                                  ? 'No text extracted...'
                                  : controller.sourceText.value,
                              isSource: true,
                              charCount: controller.sourceText.value.length,
                              onCopy: controller.copySourceText,
                              onClear: controller.clearImport,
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
                        ],
                      );
                    }),
                    const SizedBox(height: 24),
                    
                    // Bottom Language Switcher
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
                            onSelected: (language) {
                              controller.setSourceLanguage(language);
                            },
                          ),
                          onTargetTap: () => LanguagePickerSheet.show(
                            context: context,
                            title: 'Target language',
                            selectedLanguage: lang.targetLanguage.value,
                            onSelected: (language) {
                              controller.setTargetLanguage(language);
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Recently Imported Section
                    Obx(() {
                      if (controller.recentImports.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Recently Imported',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              TextButton(
                                onPressed: controller.clearRecentHistory,
                                child: const Text(
                                  'Clear All',
                                  style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: controller.recentImports.length.clamp(0, 3),
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final asset = controller.recentImports[index];
                              return _RecentFileCard(asset: asset);
                            },
                          ),
                        ],
                      );
                    }),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================ DROP ZONE WIDGET ==================
class _ImportDropZone extends StatelessWidget {
  final VoidCallback? onBrowse;
  final String statusLabel;

  const _ImportDropZone({
    required this.onBrowse,
    required this.statusLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xffF5F6FA),  // Light grey background
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppTheme.primary.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_upload_rounded,
              color: AppTheme.primary,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Drop files here',
            style: TextStyle(
              color: AppTheme.textDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            statusLabel,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),
          Material(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(30),
            child: InkWell(
              onTap: onBrowse,
              borderRadius: BorderRadius.circular(30),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onBrowse == null)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    else
                      const Icon(Icons.folder_open_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      onBrowse == null ? 'Processing...' : 'Browse Files',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================ FILE TYPE CHIP ==================
class _FileTypeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;

  const _FileTypeChip({
    required this.icon,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: accent, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textDark,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ================ RECENT FILE CARD ==================
class _RecentFileCard extends StatelessWidget {
  final ImportedAsset asset;

  const _RecentFileCard({required this.asset});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: asset.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(asset.icon, color: asset.accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asset.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  asset.subtitle,
                  style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: asset.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _getFileExtension(asset.name),
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: asset.accent),
            ),
          ),
        ],
      ),
    );
  }

  String _getFileExtension(String fileName) {
    final parts = fileName.split('.');
    return parts.length > 1 ? parts.last.toUpperCase() : 'FILE';
  }
}