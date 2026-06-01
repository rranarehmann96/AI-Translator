import 'package:get/get.dart';

import '../../../routes/app_routes.dart';

class AiTranslatorController extends GetxController {
  final selectedFeature = 'Text'.obs;

  void _selectAndNavigate(String feature, String route) {
    selectedFeature.value = feature;
    Get.toNamed(route);
  }

  void openTextTranslator() =>
      _selectAndNavigate('Text', AppRoutes.textTranslator);

  void openVoiceTranslator() =>
      _selectAndNavigate('Voice', AppRoutes.voiceTranslator);

  void openCameraTranslator() =>
      _selectAndNavigate('Camera', AppRoutes.cameraTranslator);

  void openImportTranslator() =>
      _selectAndNavigate('Import', AppRoutes.importTranslator);
}
