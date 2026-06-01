import 'package:get/get.dart';

import '../controllers/text_translator_controller.dart';

class TextTranslatorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TextTranslatorController>(() => TextTranslatorController());
  }
}
