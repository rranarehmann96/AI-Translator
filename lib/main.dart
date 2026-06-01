import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/core/services/language_service.dart';
import 'app/core/services/translation_service.dart';
import 'app/routes/app_pages.dart';
import 'app/shared/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Get.put(LanguageService(), permanent: true);
  Get.put(TranslationService(), permanent: true);

  runApp(const AiTranslatorApp());
}

class AiTranslatorApp extends StatelessWidget {
  const AiTranslatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'AI Translator',
      debugShowCheckedModeBanner: false,
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppTheme.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppTheme.primary,
          brightness: Brightness.light,
        ),
      ),
    );
  }
}
