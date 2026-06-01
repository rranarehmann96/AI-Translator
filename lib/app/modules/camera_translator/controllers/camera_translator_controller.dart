import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/services/language_service.dart';
import '../../../core/services/translation_service.dart';

class CameraTranslatorController extends GetxController {
  final _imagePicker = ImagePicker();
  TextRecognizer? _textRecognizer;
  final _languageService = Get.find<LanguageService>();
  final _translationService = Get.find<TranslationService>();

  final recognizedText = ''.obs;
  final translatedText = ''.obs;
  final captureStatus = 'Point camera at text'.obs;
  final isProcessing = false.obs;
  final flashOn = false.obs;
  final isInitializing = true.obs;
  final errorMessage = ''.obs;
  final pickedImageBytes = Rxn<Uint8List>();
  final cameraController = Rxn<CameraController>();
  final translationProgress = 0.0.obs;
  final currentChunk = 0.obs;
  final totalChunks = 0.obs;

  List<CameraDescription> _cameras = [];

  // Maximum characters per chunk for translation
  static const int maxChunkSize = 450;
  
  String get sourceLanguage => _languageService.sourceLanguage.value;
  String get targetLanguage => _languageService.targetLanguage.value;

  @override
  void onInit() {
    super.onInit();
    _initTextRecognizer();
    _setupCamera();
  }

  void _initTextRecognizer() {
    // Initialize with all scripts for better detection
    _textRecognizer = TextRecognizer(
      script: TextRecognitionScript.latin, // For English and similar
    );
  }

  Future<void> _setupCamera() async {
    try {
      isInitializing.value = true;
      errorMessage.value = '';
      _cameras = await availableCameras();
      
      if (_cameras.isEmpty) {
        throw StateError('No camera found on this device');
      }

      final backCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.high, // Changed to high for better text detection
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      
      await controller.initialize();
      cameraController.value = controller;
      captureStatus.value = 'Tap capture to scan text';
      errorMessage.value = '';
    } catch (e) {
      errorMessage.value = 'Camera error: ${e.toString()}';
      debugPrint('Camera setup error: $e');
    } finally {
      isInitializing.value = false;
    }
  }

  Future<void> retryCamera() async {
    await _setupCamera();
  }

  Future<void> toggleFlash() async {
    final camera = cameraController.value;
    if (camera == null || !camera.value.isInitialized) return;
    
    try {
      final newFlashState = !flashOn.value;
      await camera.setFlashMode(newFlashState ? FlashMode.torch : FlashMode.off);
      flashOn.value = newFlashState;
    } catch (e) {
      Get.snackbar(
        'Flash Error',
        'Unable to toggle flash',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Split text into smaller chunks while preserving sentences
  List<String> _splitTextIntoChunks(String text) {
    if (text.length <= maxChunkSize) {
      return [text];
    }
    
    List<String> chunks = [];
    List<String> sentences = text.split(RegExp(r'(?<=[.!?])\s+'));
    
    String currentChunk = '';
    
    for (String sentence in sentences) {
      if (sentence.length > maxChunkSize) {
        if (currentChunk.isNotEmpty) {
          chunks.add(currentChunk.trim());
          currentChunk = '';
        }
        
        List<String> words = sentence.split(' ');
        String wordChunk = '';
        
        for (String word in words) {
          if ((wordChunk.length + word.length + 1) <= maxChunkSize) {
            if (wordChunk.isNotEmpty) wordChunk += ' ';
            wordChunk += word;
          } else {
            if (wordChunk.isNotEmpty) {
              chunks.add(wordChunk.trim());
            }
            wordChunk = word;
          }
        }
        
        if (wordChunk.isNotEmpty) {
          chunks.add(wordChunk.trim());
        }
      } 
      else if ((currentChunk.length + sentence.length + 2) <= maxChunkSize) {
        if (currentChunk.isNotEmpty) currentChunk += ' ';
        currentChunk += sentence;
      } 
      else {
        if (currentChunk.isNotEmpty) {
          chunks.add(currentChunk.trim());
        }
        currentChunk = sentence;
      }
    }
    
    if (currentChunk.isNotEmpty) {
      chunks.add(currentChunk.trim());
    }
    
    return chunks;
  }

  void _showProgressDialog() {
    Get.dialog(
      WillPopScope(
        onWillPop: () async => false,
        child: Obx(
          () => AlertDialog(
            title: const Text('Translating...'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: translationProgress.value),
                const SizedBox(height: 16),
                Obx(() => Text(
                  'Chunk ${currentChunk.value} of ${totalChunks.value}',
                  style: const TextStyle(fontSize: 14),
                )),
                const SizedBox(height: 8),
                Obx(() => Text(
                  '${(translationProgress.value * 100).toInt()}%',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                )),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  Future<String> _translateLongText(String text) async {
    List<String> chunks = _splitTextIntoChunks(text);
    totalChunks.value = chunks.length;
    translationProgress.value = 0.0;
    
    List<String> translatedChunks = [];
    
    for (int i = 0; i < chunks.length; i++) {
      currentChunk.value = i + 1;
      translationProgress.value = (i + 1) / chunks.length;
      
      captureStatus.value = 'Translating ${i + 1}/${chunks.length}...';
      
      try {
        String translated = await _translationService.translateWithSource(
          chunks[i],
          sourceLanguage,
          targetLanguage,
        );
        translatedChunks.add(translated);
      } catch (e) {
        debugPrint('Translation error for chunk ${i + 1}: $e');
        translatedChunks.add('[Translation failed] ${chunks[i]}');
      }
    }
    
    translationProgress.value = 1.0;
    return translatedChunks.join('\n\n');
  }

  Future<void> capturePhoto() async {
    final camera = cameraController.value;
    if (camera == null || !camera.value.isInitialized) {
      Get.snackbar(
        'Error',
        'Camera is not ready',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isProcessing.value = true;
      captureStatus.value = 'Capturing...';
      
      final XFile file = await camera.takePicture();
      pickedImageBytes.value = null;
      await _recognizeAndTranslate(file.path);
    } catch (e) {
      captureStatus.value = 'Capture failed';
      Get.snackbar(
        'Camera Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> pickReferenceImage() async {
    try {
      isProcessing.value = true;
      final XFile? result = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100, // Increased quality
      );
      
      if (result == null) return;
      
      pickedImageBytes.value = await File(result.path).readAsBytes();
      await _recognizeAndTranslate(result.path);
    } catch (e) {
      Get.snackbar(
        'Gallery Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> _recognizeAndTranslate(String path) async {
    isProcessing.value = true;
    captureStatus.value = 'Reading text...';
    
    try {
      // Create input image with better configuration
      final inputImage = InputImage.fromFilePath(path);
      
      if (_textRecognizer == null) {
        _initTextRecognizer();
      }
      
      // Process the image
      final RecognizedText recognizedTextResult = 
          await _textRecognizer!.processImage(inputImage);
      
      final String extractedText = recognizedTextResult.text.trim();
      
      // Debug info
      debugPrint('Extracted text length: ${extractedText.length}');
      debugPrint('Extracted text: $extractedText');
      
      // Also check for blocks and lines for debugging
      if (recognizedTextResult.blocks.isNotEmpty) {
        debugPrint('Number of blocks: ${recognizedTextResult.blocks.length}');
        for (var block in recognizedTextResult.blocks) {
          debugPrint('Block text: ${block.text}');
        }
      }

      if (extractedText.isEmpty) {
        recognizedText.value = '';
        translatedText.value = '';
        captureStatus.value = 'No text found — try again';
        Get.snackbar(
          'No Text',
          'Could not detect any text in the image. Please make sure:\n'
          '1. Image has clear text\n'
          '2. Good lighting\n'
          '3. Text is not blurry',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      recognizedText.value = extractedText;
      
      if (extractedText.length > maxChunkSize) {
        captureStatus.value = 'Translating long text (${extractedText.length} chars)...';
        _showProgressDialog();
        translatedText.value = await _translateLongText(extractedText);
        Get.back();
        captureStatus.value = 'Done';
      } else {
        captureStatus.value = 'Translating...';
        translatedText.value = await _translationService.translateWithSource(
          extractedText,
          sourceLanguage,
          targetLanguage,
        );
        captureStatus.value = 'Done';
      }
    } catch (e) {
      captureStatus.value = 'OCR failed';
      debugPrint('Recognition error: $e');
      Get.snackbar(
        'Error',
        'Failed to recognize text: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isProcessing.value = false;
      translationProgress.value = 0.0;
      currentChunk.value = 0;
      totalChunks.value = 0;
    }
  }

  void setSourceLanguage(String language) {
    _languageService.setSourceLanguage(language);
    _retranslate();
  }

  void setTargetLanguage(String language) {
    _languageService.setTargetLanguage(language);
    _retranslate();
  }

  void swapLanguages() {
    _languageService.swapLanguages();
    final String tempRecognized = recognizedText.value;
    final String tempTranslated = translatedText.value;
    recognizedText.value = tempTranslated;
    translatedText.value = tempRecognized;
  }

  Future<void> _retranslate() async {
    if (recognizedText.value.isEmpty) return;
    
    isProcessing.value = true;
    try {
      if (recognizedText.value.length > maxChunkSize) {
        _showProgressDialog();
        translatedText.value = await _translateLongText(recognizedText.value);
        Get.back();
      } else {
        translatedText.value = await _translationService.translateWithSource(
          recognizedText.value,
          sourceLanguage,
          targetLanguage,
        );
      }
    } catch (e) {
      debugPrint('Retranslation error: $e');
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> translateRecognizedText() async {
    final String text = recognizedText.value.trim();
    if (text.isEmpty) return;

    isProcessing.value = true;
    captureStatus.value = 'Translating...';
    
    try {
      if (text.length > maxChunkSize) {
        _showProgressDialog();
        translatedText.value = await _translateLongText(text);
        Get.back();
      } else {
        translatedText.value = await _translationService.translateWithSource(
          text,
          sourceLanguage,
          targetLanguage,
        );
      }
      captureStatus.value = 'Done';
    } catch (e) {
      captureStatus.value = 'Translation failed';
      Get.snackbar(
        'Error',
        'Failed to translate text',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isProcessing.value = false;
      translationProgress.value = 0.0;
      currentChunk.value = 0;
      totalChunks.value = 0;
    }
  }

  Future<void> copyRecognizedText() async {
    if (recognizedText.value.isEmpty) return;
    
    await Clipboard.setData(ClipboardData(text: recognizedText.value));
    Get.snackbar(
      'Copied',
      'Text copied to clipboard',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
    );
  }

  Future<void> copyTranslatedText() async {
    if (translatedText.value.isEmpty) return;
    
    await Clipboard.setData(ClipboardData(text: translatedText.value));
    Get.snackbar(
      'Copied',
      'Translation copied to clipboard',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
    );
  }

  void clearCaptured() {
    recognizedText.value = '';
    translatedText.value = '';
    pickedImageBytes.value = null;
    captureStatus.value = 'Point camera at text';
    translationProgress.value = 0.0;
    currentChunk.value = 0;
    totalChunks.value = 0;
  }

  @override
  void onClose() {
    cameraController.value?.dispose();
    _textRecognizer?.close();
    super.onClose();
  }
}