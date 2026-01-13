import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../controllers/translate_controller.dart';
import '../widgets/custom_button.dart';

class VoiceTranslateScreen extends StatefulWidget {
  @override
  State<VoiceTranslateScreen> createState() => _VoiceTranslateScreenState();
}

class _VoiceTranslateScreenState extends State<VoiceTranslateScreen> {
  final TranslateController controller = Get.find<TranslateController>();
  late stt.SpeechToText _speech;
  bool _isListening = false;

  final FlutterTts _flutterTts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initTts();
  }

  void _initTts() {
    _flutterTts.setLanguage(controller.targetLang.value); // set TTS language
    _flutterTts.setSpeechRate(0.5);
    _flutterTts.setVolume(1.0);
    _flutterTts.setPitch(1.0);
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done') {
            setState(() => _isListening = false);
          }
        },
        onError: (error) {
          print('Speech error: $error');
          setState(() => _isListening = false);
        },
      );

      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (val) {
            controller.inputText.value = val.recognizedWords;
          },
          listenMode: stt.ListenMode.confirmation,
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  void _speak() async {
    final text = controller.translatedText.value;
    if (text.isNotEmpty) {
      await _flutterTts.setLanguage(controller.targetLang.value);
      await _flutterTts.speak(text);
    }
  }

  @override
  void dispose() {
    _speech.stop();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Voice Translate')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Obx(
                  () => TextField(
                controller: TextEditingController(
                  text: controller.inputText.value,
                ),
                maxLines: 3,
                readOnly: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Speak something...',
                ),
              ),
            ),
            SizedBox(height: 16),
            CustomButton(
              text: _isListening ? 'Stop Listening' : 'Start Speaking',
              onPressed: _listen,
            ),
            SizedBox(height: 16),
            CustomButton(text: 'Translate', onPressed: controller.translate),
            SizedBox(height: 16),
            CustomButton(text: 'Speak Translation', onPressed: _speak),
          ],
        ),
      ),
    );
  }
}
