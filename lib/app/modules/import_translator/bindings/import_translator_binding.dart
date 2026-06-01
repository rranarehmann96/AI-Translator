import 'package:get/get.dart';

import '../controllers/import_translator_controller.dart';

class ImportTranslatorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ImportTranslatorController>(() => ImportTranslatorController());
  }
}
