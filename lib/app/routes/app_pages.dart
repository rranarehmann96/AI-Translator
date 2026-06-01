import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../shared/widgets/premium_info_page.dart';
import 'app_routes.dart';
import '../modules/ai_translator/bindings/ai_translator_binding.dart';
import '../modules/ai_translator/views/ai_translator_view.dart';
import '../modules/text_translator/bindings/text_translator_binding.dart';
import '../modules/text_translator/views/text_translator_view.dart';
import '../modules/voice_translator/bindings/voice_translator_binding.dart';
import '../modules/voice_translator/views/voice_translator_view.dart';
import '../modules/camera_translator/bindings/camera_translator_binding.dart';
import '../modules/camera_translator/views/camera_translator_view.dart';
import '../modules/import_translator/bindings/import_translator_binding.dart';
import '../modules/import_translator/views/import_translator_view.dart';

class AppPages {
  static const initial = AppRoutes.home;

  static final routes = [
    GetPage(
      name: AppRoutes.home,
      page: () => const TextTranslatorView(),
      binding: TextTranslatorBinding(),
    ),
    GetPage(
      name: AppRoutes.aiTranslator,
      page: () => const AiTranslatorView(),
      binding: AiTranslatorBinding(),
    ),
    GetPage(
      name: AppRoutes.textTranslator,
      page: () => const TextTranslatorView(),
      binding: TextTranslatorBinding(),
    ),
    GetPage(
      name: AppRoutes.voiceTranslator,
      page: () => const VoiceTranslatorView(),
      binding: VoiceTranslatorBinding(),
    ),
    GetPage(
      name: AppRoutes.cameraTranslator,
      page: () => const CameraTranslatorView(),
      binding: CameraTranslatorBinding(),
    ),
    GetPage(
      name: AppRoutes.importTranslator,
      page: () => const ImportTranslatorView(),
      binding: ImportTranslatorBinding(),
    ),
    GetPage(
      name: AppRoutes.chatTranslator,
      page: () => const PremiumInfoPage(
        title: 'Chat Translation',
        subtitle:
            'Translate conversations in real time with a clean chat-style flow.',
        icon: Icons.chat_bubble_rounded,
        highlights: [
          'Real-time conversation UI',
          'Voice-ready chat flow',
          'Language toggle support',
        ],
      ),
    ),
    GetPage(
      name: AppRoutes.history,
      page: () => const PremiumInfoPage(
        title: 'Recent History',
        subtitle:
            'Review recent translations, starred results, and saved snippets.',
        icon: Icons.history_rounded,
        highlights: [
          'Recent translations',
          'Starred phrases',
          'Exportable history',
        ],
      ),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const PremiumInfoPage(
        title: 'Settings',
        subtitle:
            'Personalize language defaults, audio behavior, and app preferences.',
        icon: Icons.settings_rounded,
        highlights: [
          'Language preferences',
          'Voice and audio options',
          'Theme ready structure',
        ],
      ),
    ),
    GetPage(
      name: AppRoutes.about,
      page: () => const PremiumInfoPage(
        title: 'About',
        subtitle:
            'Built as a modern AI translator shell with reusable polished screens.',
        icon: Icons.info_outline_rounded,
        highlights: [
          'Material 3 design',
          'Reusable stacked layout',
          'Responsive mobile UI',
        ],
      ),
    ),
  ];
}
