import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../models/app_language.dart';

class TranslationService extends GetxService {
  static const _baseUrl = 'https://api.mymemory.translated.net/get';

  final Map<String, String> _langCodes = {
    for (final language in AppLanguageCatalog.supported) language.name: language.code,
  };

  final Map<String, Map<String, String>> _fallbackTranslations = {
    'thank you for listen me': {
      'Portuguese': 'Obrigado por me ouvir',
      'Spanish': 'Gracias por escucharme',
      'French': 'Merci de m\'avoir écouté',
      'Urdu': 'میری بات سننے کا شکریہ',
      'Arabic': 'شكرا لاستماعك لي',
      'Hindi': 'मेरी बात सुनने के लिए धन्यवाद',
    },
    'thank you for listening to me': {
      'Portuguese': 'Obrigado por me ouvir',
      'Spanish': 'Gracias por escucharme',
      'French': 'Merci de m\'avoir écouté',
      'Urdu': 'میری بات سننے کا شکریہ',
    },
    'hello': {
      'Urdu': 'السلام علیکم',
      'Arabic': 'مرحبا',
      'Spanish': 'Hola',
      'French': 'Bonjour',
      'Portuguese': 'Olá',
      'Hindi': 'नमस्ते',
    },
    'good morning': {
      'Urdu': 'صبح بخیر',
      'Arabic': 'صباح الخير',
      'Spanish': 'Buenos días',
      'French': 'Bonjour',
      'Portuguese': 'Bom dia',
    },
  };

  Future<String> translate(String text, String targetLanguage, {String? sourceLanguage}) async {
    final source = sourceLanguage ?? 'English';
    return translateWithSource(text, source, targetLanguage);
  }

  Future<String> translateWithSource(
    String text,
    String sourceLanguage,
    String targetLanguage,
  ) async {
    if (text.trim().isEmpty) return '';

    final sourceCode = _langCodes[sourceLanguage] ?? 'en';
    final targetCode = _langCodes[targetLanguage] ?? 'en';

    if (sourceCode == targetCode) return text;

    try {
      final url = Uri.parse(
        '$_baseUrl?q=${Uri.encodeComponent(text)}&langpair=$sourceCode|$targetCode',
      );
      final response = await http.get(url).timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final translatedText = data['responseData']?['translatedText'] as String?;
        if (translatedText != null && translatedText.isNotEmpty) {
          return _cleanTranslation(translatedText);
        }
      }
    } catch (_) {
      // fall through to offline phrases
    }

    return _getFallbackTranslation(text, targetLanguage);
  }

  String _cleanTranslation(String value) {
    return value
        .replaceAll('&#39;', "'")
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&');
  }

  String _getFallbackTranslation(String text, String targetLanguage) {
    final normalized = text.trim().toLowerCase();

    if (_fallbackTranslations.containsKey(normalized)) {
      return _fallbackTranslations[normalized]![targetLanguage] ?? text;
    }

    for (final entry in _fallbackTranslations.entries) {
      if (normalized.contains(entry.key) || entry.key.contains(normalized)) {
        return entry.value[targetLanguage] ?? text;
      }
    }

    return text;
  }

  String getLanguageCode(String language) => _langCodes[language] ?? 'en';

  bool isRTL(String language) {
    const rtlLanguages = ['Urdu', 'Arabic', 'Persian', 'Hebrew'];
    return rtlLanguages.contains(language);
  }

  TextDirection getTextDirection(String language) {
    return isRTL(language) ? TextDirection.rtl : TextDirection.ltr;
  }
}
