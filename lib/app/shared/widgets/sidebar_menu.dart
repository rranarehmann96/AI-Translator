import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../theme/app_theme.dart';
import 'ai_translator_dashboard.dart';

/// Drawer that now shows the AI Translator dashboard instead of the old menu list.
class SidebarMenu extends StatelessWidget {
  const SidebarMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.84,
      backgroundColor: AppTheme.surface,
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: AiTranslatorDashboard(
            showMenuButton: false,
            onFeatureTap: (feature) {
              Navigator.of(context).pop();

              switch (feature) {
                case 'Text':
                  if (Get.currentRoute == AppRoutes.home ||
                      Get.currentRoute == AppRoutes.textTranslator) {
                    return;
                  }
                  Get.toNamed(AppRoutes.textTranslator);
                  return;
                case 'Voice':
                  if (Get.currentRoute == AppRoutes.voiceTranslator) {
                    return;
                  }
                  Get.toNamed(AppRoutes.voiceTranslator);
                  return;
                case 'Camera':
                  if (Get.currentRoute == AppRoutes.cameraTranslator) {
                    return;
                  }
                  Get.toNamed(AppRoutes.cameraTranslator);
                  return;
                case 'Import':
                  if (Get.currentRoute == AppRoutes.importTranslator) {
                    return;
                  }
                  Get.toNamed(AppRoutes.importTranslator);
                  return;
              }
            },
          ),
        ),
      ),
    );
  }
}

class AppDrawer extends SidebarMenu {
  const AppDrawer({super.key});
}
