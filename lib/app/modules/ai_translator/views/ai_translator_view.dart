import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/theme/app_theme.dart';
import '../../../shared/widgets/ai_translator_dashboard.dart';
import '../../../shared/widgets/sidebar_menu.dart';
import '../controllers/ai_translator_controller.dart';

class AiTranslatorView extends GetView<AiTranslatorController> {
  const AiTranslatorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const SidebarMenu(),
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
          child: Obx(
            () => AiTranslatorDashboard(
              selectedFeature: controller.selectedFeature.value,
              onFeatureTap: (feature) {
                switch (feature) {
                  case 'Text':
                    controller.openTextTranslator();
                    return;
                  case 'Voice':
                    controller.openVoiceTranslator();
                    return;
                  case 'Camera':
                    controller.openCameraTranslator();
                    return;
                  case 'Import':
                    controller.openImportTranslator();
                    return;
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
