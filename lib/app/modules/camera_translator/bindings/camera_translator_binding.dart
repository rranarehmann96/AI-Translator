import 'package:get/get.dart';

import '../controllers/camera_translator_controller.dart';

class CameraTranslatorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CameraTranslatorController>(() => CameraTranslatorController());
  }
}
