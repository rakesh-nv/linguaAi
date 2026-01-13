import 'package:get/get.dart';
import '../models/translation_model.dart';
import '../services/translation_service.dart';
import 'history_controller.dart';

class TranslateController extends GetxController {
  // Main observable fields
  final inputText = ''.obs;
  final translatedText = ''.obs;
  final sourceLang = 'en'.obs;
  final targetLang = 'hi'.obs;

  // Reference to HistoryController
  final historyCtrl = Get.find<HistoryController>();

  // Supported ISO 639-1 language codes for LibreTranslate (added Kannada 'kn')
  static const List<String> supportedLangs = [
    'en', // English
    'es', // Spanish
    'fr', // French
    'de', // German
    'it', // Italian
    'pt', // Portuguese
    'ar', // Arabic
    'ru', // Russian
    'zh', // Chinese
    'hi', // Hindi
    'kn', // Kannada
  ];

  /// Swap source and target languages
  void swapLanguages() {
    final temp = sourceLang.value;
    sourceLang.value = targetLang.value;
    targetLang.value = temp;
  }

  /// Main translation method
  Future<void> translate() async {
    final text = inputText.value.trim();

    // Validation: empty input
    if (text.isEmpty) {
      Get.snackbar(
        'Warning',
        'Please enter text to translate',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Validation: supported languages
    if (!supportedLangs.contains(sourceLang.value) ||
        !supportedLangs.contains(targetLang.value)) {
      Get.snackbar(
        'Error',
        'Unsupported language selected',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      final result = await TranslationService.translateText(
        text,
        sourceLang.value,
        targetLang.value,
      );

      translatedText.value = result;
      print('Translation result: $result');

      // Save to history
      final translation = TranslationModel(
        originalText: text,
        translatedText: result,
        sourceLang: sourceLang.value,
        targetLang: targetLang.value,
        timestamp: DateTime.now(),
      );

      await historyCtrl.addTranslation(translation);
    } catch (e) {
      translatedText.value = '';
      Get.snackbar(
        'Translation Failed',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
      print('Translation error: $e');
    }
  }

  /// Clear input and output
  void clear() {
    inputText.value = '';
    translatedText.value = '';
  }
}
