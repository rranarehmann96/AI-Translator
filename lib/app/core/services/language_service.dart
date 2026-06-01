import 'package:get/get.dart';

import '../models/app_language.dart';

class LanguageService extends GetxService {
  final sourceLanguage = 'English'.obs;
  final targetLanguage = 'Portuguese'.obs;
  final recentLanguages = <String>[].obs;

  List<AppLanguage> get supportedLanguages => AppLanguageCatalog.supported;

  AppLanguage languageByName(String name) => AppLanguageCatalog.byName(name);

  String speechLocaleFor(String languageName) => languageByName(languageName).speechLocale;

  List<AppLanguage> searchLanguages(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return supportedLanguages;
    }

    return supportedLanguages
        .where((language) => language.name.toLowerCase().contains(trimmed))
        .toList(growable: false);
  }

  void setSourceLanguage(String languageName) {
    sourceLanguage.value = languageByName(languageName).name;
    markRecent(sourceLanguage.value);
  }

  void setTargetLanguage(String languageName) {
    targetLanguage.value = languageByName(languageName).name;
    markRecent(targetLanguage.value);
  }

  void swapLanguages() {
    final source = sourceLanguage.value;
    sourceLanguage.value = targetLanguage.value;
    targetLanguage.value = source;
    markRecent(sourceLanguage.value);
    markRecent(targetLanguage.value);
  }

  void markRecent(String languageName) {
    final normalized = languageByName(languageName).name;
    recentLanguages.removeWhere(
      (language) => language.toLowerCase() == normalized.toLowerCase(),
    );
    recentLanguages.insert(0, normalized);
    if (recentLanguages.length > 8) {
      recentLanguages.removeRange(8, recentLanguages.length);
    }
  }

  List<AppLanguage> recentLanguageModels() {
    final lookup = {for (final language in supportedLanguages) language.name: language};
    return recentLanguages
        .map((name) => lookup[name])
        .whereType<AppLanguage>()
        .toList(growable: false);
  }
}
