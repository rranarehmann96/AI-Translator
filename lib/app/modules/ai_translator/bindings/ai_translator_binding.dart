import 'package:get/get.dart';

import '../controllers/ai_translator_controller.dart';

class AiTranslatorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AiTranslatorController>(() => AiTranslatorController());
  }
}
