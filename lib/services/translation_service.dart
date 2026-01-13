import 'package:translator_plus/translator_plus.dart';

class TranslationService {
  static final _translator = GoogleTranslator();

  static Future<String> translateText(
      String text, String source, String target) async {
    if (text.trim().isEmpty) throw Exception('Input cannot be empty');

    try {
      final translation = await _translator.translate(
        text,
        from: source,
        to: target,
      );
      return translation.text;
    } catch (e) {
      throw Exception('Translation failed: $e');
    }
  }
}
