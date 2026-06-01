import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:ai_translator/app/core/services/language_service.dart';
import 'package:ai_translator/app/core/services/translation_service.dart';
import 'package:ai_translator/main.dart';

void main() {
  testWidgets('AI Translator home loads', (WidgetTester tester) async {
    Get.testMode = true;
    Get.put(LanguageService(), permanent: true);
    Get.put(TranslationService(), permanent: true);

    await tester.pumpWidget(const AiTranslatorApp());
    await tester.pumpAndSettle();

    expect(find.text('AI Translator'), findsWidgets);
    expect(find.text('Text'), findsOneWidget);
    expect(find.text('Voice'), findsOneWidget);

    Get.reset();
  });
}
