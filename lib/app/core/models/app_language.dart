class AppLanguage {
  final String name;
  final String code;
  final String speechLocale;

  const AppLanguage({
    required this.name,
    required this.code,
    required this.speechLocale,
  });
}

class AppLanguageCatalog {
  static const supported = <AppLanguage>[
    AppLanguage(name: 'English', code: 'en', speechLocale: 'en-US'),
    AppLanguage(name: 'Spanish', code: 'es', speechLocale: 'es-ES'),
    AppLanguage(name: 'French', code: 'fr', speechLocale: 'fr-FR'),
    AppLanguage(name: 'German', code: 'de', speechLocale: 'de-DE'),
    AppLanguage(name: 'Portuguese', code: 'pt', speechLocale: 'pt-PT'),
    AppLanguage(name: 'Italian', code: 'it', speechLocale: 'it-IT'),
    AppLanguage(name: 'Russian', code: 'ru', speechLocale: 'ru-RU'),
    AppLanguage(name: 'Arabic', code: 'ar', speechLocale: 'ar-SA'),
    AppLanguage(name: 'Hindi', code: 'hi', speechLocale: 'hi-IN'),
    AppLanguage(name: 'Urdu', code: 'ur', speechLocale: 'ur-PK'),
    AppLanguage(name: 'Bengali', code: 'bn', speechLocale: 'bn-BD'),
    AppLanguage(name: 'Japanese', code: 'ja', speechLocale: 'ja-JP'),
    AppLanguage(name: 'Chinese', code: 'zh', speechLocale: 'zh-CN'),
    AppLanguage(name: 'Korean', code: 'ko', speechLocale: 'ko-KR'),
    AppLanguage(name: 'Turkish', code: 'tr', speechLocale: 'tr-TR'),
    AppLanguage(name: 'Dutch', code: 'nl', speechLocale: 'nl-NL'),
    AppLanguage(name: 'Polish', code: 'pl', speechLocale: 'pl-PL'),
    AppLanguage(name: 'Swedish', code: 'sv', speechLocale: 'sv-SE'),
    AppLanguage(name: 'Indonesian', code: 'id', speechLocale: 'id-ID'),
    AppLanguage(name: 'Vietnamese', code: 'vi', speechLocale: 'vi-VN'),
    AppLanguage(name: 'Thai', code: 'th', speechLocale: 'th-TH'),
    AppLanguage(name: 'Persian', code: 'fa', speechLocale: 'fa-IR'),
    AppLanguage(name: 'Hebrew', code: 'he', speechLocale: 'he-IL'),
    AppLanguage(name: 'Greek', code: 'el', speechLocale: 'el-GR'),
    AppLanguage(name: 'Romanian', code: 'ro', speechLocale: 'ro-RO'),
    AppLanguage(name: 'Czech', code: 'cs', speechLocale: 'cs-CZ'),
    AppLanguage(name: 'Danish', code: 'da', speechLocale: 'da-DK'),
    AppLanguage(name: 'Finnish', code: 'fi', speechLocale: 'fi-FI'),
    AppLanguage(name: 'Norwegian', code: 'no', speechLocale: 'nb-NO'),
    AppLanguage(name: 'Ukrainian', code: 'uk', speechLocale: 'uk-UA'),
    AppLanguage(name: 'Malay', code: 'ms', speechLocale: 'ms-MY'),
    AppLanguage(name: 'Filipino', code: 'tl', speechLocale: 'fil-PH'),
    
  ];

  static AppLanguage byName(String name) {
    final normalized = name.trim().toLowerCase();
    return supported.firstWhere(
      (language) => language.name.toLowerCase() == normalized,
      orElse: () => supported.first,
    );
  }
}
