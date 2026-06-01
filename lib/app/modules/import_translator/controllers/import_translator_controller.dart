import 'dart:async';
import 'dart:io';

import 'package:docx_to_text/docx_to_text.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import '../../../core/services/language_service.dart';
import '../../../core/services/translation_service.dart';

/// Professional Import Translator Controller
/// Handles file import, text extraction, translation, and history management
class ImportTranslatorController extends GetxController {
  // ==================== DEPENDENCIES ====================
  final LanguageService _languageService = Get.find<LanguageService>();
  final TranslationService _translationService = Get.find<TranslationService>();
  late final TextRecognizer _textRecognizer;
  
  // ==================== OBSERVABLE STATE ====================
  
  /// Extracted source text from file
  final RxString sourceText = ''.obs;
  
  /// Translated target text
  final RxString translatedText = ''.obs;
  
  /// Current operation label (for UI feedback)
  final RxString analysisLabel = 'Import & Translate'.obs;
  
  /// Translation/Processing progress (0-100)
  final RxInt progress = 0.obs;
  
  /// Status message for drop zone
  final RxString status = 'PDF, JPG, DOCX supported (max 50MB)'.obs;
  
  /// Whether an operation is in progress
  final RxBool isProcessing = false.obs;
  
  /// Name of selected file
  final RxString selectedFileName = ''.obs;
  
  /// List of recently imported files
  final RxList<ImportedAsset> recentImports = <ImportedAsset>[].obs;
  
  // ==================== PRIVATE VARIABLES ====================
  Timer? _progressTimer;
  Timer? _debounceTimer;
  static const int _maxFileSizeMB = 50;
  static const int _maxRecentImports = 8;
  static const int _progressSteps = 40;
  
  // ==================== COMPUTED PROPERTIES ====================
  String get sourceLanguage => _languageService.sourceLanguage.value;
  String get targetLanguage => _languageService.targetLanguage.value;
  bool get hasContent => sourceText.value.isNotEmpty || translatedText.value.isNotEmpty;
  bool get isIdle => !isProcessing.value && progress.value == 0;
  
  // ==================== LIFECYCLE ====================
  
  @override
  void onInit() {
    super.onInit();
    _initializeTextRecognizer();
  }
  
  @override
  void onClose() {
    _disposeResources();
    super.onClose();
  }
  
  // ==================== INITIALIZATION ====================
  
  void _initializeTextRecognizer() {
    _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  }
  
  void _disposeResources() {
    _progressTimer?.cancel();
    _debounceTimer?.cancel();
    _textRecognizer.close();
  }
  
  // ==================== PUBLIC METHODS ====================
  
  /// Pick file from device storage
  Future<void> pickFiles() async {
    if (isProcessing.value) {
      _showSnackbar('Processing', 'Please wait for current operation to complete', isError: false);
      return;
    }
    
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'jpg', 'jpeg', 'png'],
        allowMultiple: false,
      );
      
      if (result == null || result.files.isEmpty) return;
      
      final file = result.files.first; // This is PlatformFile
      await _processSelectedFile(file);
      
    } catch (e) {
      _handleError('File selection failed', e);
    }
  }
  
  /// Set source language and retranslate
  void setSourceLanguage(String language) {
    if (_languageService.sourceLanguage.value == language) return;
    _languageService.setSourceLanguage(language);
    _scheduleRetranslate();
  }
  
  /// Set target language and retranslate
  void setTargetLanguage(String language) {
    if (_languageService.targetLanguage.value == language) return;
    _languageService.setTargetLanguage(language);
    _scheduleRetranslate();
  }
  
  /// Swap source and target languages
  void swapLanguages() {
    _languageService.swapLanguages();
    final temp = sourceText.value;
    sourceText.value = translatedText.value;
    translatedText.value = temp;
    _scheduleRetranslate();
    _showSnackbar('Languages Swapped', '${sourceLanguage} ↔ ${targetLanguage}', isError: false);
  }
  
  /// Copy source text to clipboard
  Future<void> copySourceText() async {
    if (sourceText.value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: sourceText.value));
    _showSnackbar('Copied', 'Source text copied to clipboard', isError: false, duration: 1);
  }
  
  /// Copy translated text to clipboard
  Future<void> copyTranslatedText() async {
    if (translatedText.value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: translatedText.value));
    _showSnackbar('Copied', 'Translation copied to clipboard', isError: false, duration: 1);
  }
  
  /// Share translated text
  Future<void> shareTranslatedText() async {
    if (translatedText.value.isEmpty) {
      _showSnackbar('Nothing to share', 'Please import and translate a file first', isError: true);
      return;
    }
    await Share.share(translatedText.value);
  }
  
  /// Clear all imported content
  void clearImport() {
    _progressTimer?.cancel();
    sourceText.value = '';
    translatedText.value = '';
    selectedFileName.value = '';
    progress.value = 0;
    isProcessing.value = false;
    status.value = 'PDF, JPG, DOCX supported (max 50MB)';
    analysisLabel.value = 'Import & Translate';
    _showSnackbar('Cleared', 'All content has been cleared', isError: false, duration: 1);
  }
  
  /// Clear recent imports history
  void clearRecentHistory() {
    recentImports.clear();
    _showSnackbar('History Cleared', 'Recent imports history has been cleared', isError: false, duration: 1);
  }
  
  // ==================== PRIVATE METHODS ====================
  
  Future<void> _processSelectedFile(PlatformFile file) async {
    final path = file.path;
    if (path == null) {
      _showSnackbar('Error', 'Unable to access file path', isError: true);
      return;
    }
    
    if (file.size > _maxFileSizeMB * 1024 * 1024) {
      _showSnackbar('File Too Large', 'File exceeds ${_maxFileSizeMB}MB limit', isError: true);
      return;
    }
    
    isProcessing.value = true;
    selectedFileName.value = file.name;
    
    await _startExtractionPhase(file.name);
    
    final extractedText = await _extractTextFromFile(path, file.name);
    
    if (extractedText.trim().isEmpty) {
      _handleEmptyText();
      return;
    }
    
    sourceText.value = extractedText;
    await _startTranslationPhase();
    
    final translated = await _performTranslation(extractedText);
    translatedText.value = translated;
    
    await _completeImport(file.name, file.size, extractedText, translated);
  }
  
  Future<void> _startExtractionPhase(String fileName) async {
    analysisLabel.value = 'Analyzing document...';
    status.value = 'Reading file...';
    await _animateProgress(to: 35);
  }
  
  Future<void> _startTranslationPhase() async {
    await _animateProgress(to: 68);
    analysisLabel.value = 'Translating...';
    status.value = 'Translating...';
  }
  
  Future<String> _extractTextFromFile(String path, String fileName) async {
    final extension = _getFileExtension(fileName);
    
    try {
      switch (extension) {
        case 'txt':
          return await File(path).readAsString();
          
        case 'pdf':
          return await _extractFromPdf(path);
          
        case 'doc':
        case 'docx':
          return await _extractFromDocx(path);
          
        case 'jpg':
        case 'jpeg':
        case 'png':
          return await _extractFromImage(path);
          
        default:
          return await File(path).readAsString();
      }
    } catch (e) {
      _handleError('Text extraction failed', e);
      return '';
    }
  }
  
  Future<String> _extractFromPdf(String path) async {
    final bytes = await File(path).readAsBytes();
    final document = PdfDocument(inputBytes: bytes);
    final extractor = PdfTextExtractor(document);
    final text = extractor.extractText();
    document.dispose();
    return text ?? '';
  }
  
  Future<String> _extractFromDocx(String path) async {
    final bytes = await File(path).readAsBytes();
    return await docxToText(bytes);
  }
  
  Future<String> _extractFromImage(String path) async {
    final inputImage = InputImage.fromFilePath(path);
    final recognized = await _textRecognizer.processImage(inputImage);
    return recognized.text;
  }
  
  Future<String> _performTranslation(String text) async {
    try {
      return await _translationService.translateWithSource(
        text,
        sourceLanguage,
        targetLanguage,
      );
    } catch (e) {
      _handleError('Translation failed', e);
      return text;
    }
  }
  
  Future<void> _completeImport(String fileName, int fileSize, String extracted, String translated) async {
    await _animateProgress(to: 100);
    
    status.value = 'Import complete';
    analysisLabel.value = 'Recently imported';
    isProcessing.value = false;
    
    _addToRecentImports(fileName, fileSize, extracted, translated);
    
    _showSnackbar(
      'Import Successful',
      'File imported and translated successfully',
      isError: false,
      duration: 2,
    );
  }
  
  void _addToRecentImports(String fileName, int fileSize, String extracted, String translated) {
    final extension = _getFileExtension(fileName);
    final asset = ImportedAsset(
      name: fileName,
      subtitle: '$sourceLanguage → $targetLanguage • ${_formatBytes(fileSize)}',
      previewText: extracted.length > 80 ? '${extracted.substring(0, 80)}...' : extracted,
      translatedText: translated.length > 60 ? '${translated.substring(0, 60)}...' : translated,
      icon: _getIconForExtension(extension),
      accent: _getAccentForExtension(extension),
    );
    
    recentImports.insert(0, asset);
    
    if (recentImports.length > _maxRecentImports) {
      recentImports.removeRange(_maxRecentImports, recentImports.length);
    }
  }
  
  void _scheduleRetranslate() {
    _debounceTimer?.cancel();
    if (sourceText.value.isNotEmpty) {
      _debounceTimer = Timer(const Duration(milliseconds: 500), _retranslate);
    }
  }
  
  Future<void> _retranslate() async {
    if (sourceText.value.isEmpty) return;
    
    isProcessing.value = true;
    analysisLabel.value = 'Translating...';
    await _animateProgress(to: 55);
    
    try {
      translatedText.value = await _translationService.translateWithSource(
        sourceText.value,
        sourceLanguage,
        targetLanguage,
      );
      await _animateProgress(to: 100);
      analysisLabel.value = 'Recently imported';
    } catch (e) {
      _handleError('Retranslation failed', e);
    } finally {
      isProcessing.value = false;
      _progressTimer?.cancel();
    }
  }
  
  Future<void> _animateProgress({required int to}) async {
    _progressTimer?.cancel();
    final start = progress.value;
    final steps = (to - start).abs().clamp(1, _progressSteps);
    var step = 0;
    final completer = Completer<void>();
    
    _progressTimer = Timer.periodic(const Duration(milliseconds: 40), (timer) {
      step++;
      progress.value = start + ((to - start) * step / steps).round();
      
      if (step >= steps) {
        progress.value = to;
        timer.cancel();
        if (!completer.isCompleted) completer.complete();
      }
    });
    
    await completer.future;
  }
  
  void _handleEmptyText() {
    _resetProgress();
    _showSnackbar('No Text Found', 'Could not detect any text in the file', isError: true);
  }
  
  void _resetProgress() {
    _progressTimer?.cancel();
    progress.value = 0;
    isProcessing.value = false;
    analysisLabel.value = 'Import & Translate';
    status.value = 'PDF, JPG, DOCX supported (max 50MB)';
  }
  
  void _handleError(String message, Object error) {
    print('ImportTranslatorController Error: $message - $error');
    _resetProgress();
    _showSnackbar('Error', message, isError: true);
  }
  
  void _showSnackbar(String title, String message, {required bool isError, int duration = 2}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: Duration(seconds: duration),
      backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade600,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }
  
  // ==================== HELPER METHODS ====================
  
  String _getFileExtension(String fileName) {
    final parts = fileName.split('.');
    return parts.length < 2 ? '' : parts.last.toLowerCase();
  }
  
  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var size = bytes.toDouble();
    var i = 0;
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    return '${size.toStringAsFixed(size >= 10 ? 0 : 1)} ${suffixes[i]}';
  }
  
  IconData _getIconForExtension(String extension) {
    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }
  
  Color _getAccentForExtension(String extension) {
    switch (extension) {
      case 'pdf':
        return const Color(0xffFF5C5C);
      case 'doc':
      case 'docx':
        return const Color(0xff4D8CFF);
      case 'jpg':
      case 'jpeg':
      case 'png':
        return const Color(0xff7E9DF8);
      default:
        return const Color(0xff9A84FF);
    }
  }
}

// ==================== DATA MODEL ====================

/// Model for recently imported file
class ImportedAsset {
  final String name;
  final String subtitle;
  final String previewText;
  final String translatedText;
  final IconData icon;
  final Color accent;
  final DateTime importedAt;

  ImportedAsset({
    required this.name,
    required this.subtitle,
    required this.previewText,
    required this.translatedText,
    required this.icon,
    required this.accent,
  }) : importedAt = DateTime.now();
}