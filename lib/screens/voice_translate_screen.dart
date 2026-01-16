import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:math' as math;

import '../controllers/translate_controller.dart';

class VoiceTranslateScreen extends StatefulWidget {
  const VoiceTranslateScreen({Key? key}) : super(key: key);

  @override
  State<VoiceTranslateScreen> createState() => _VoiceTranslateScreenState();
}

class _VoiceTranslateScreenState extends State<VoiceTranslateScreen>
    with SingleTickerProviderStateMixin {
  final TranslateController controller = Get.find<TranslateController>();
  late stt.SpeechToText _speech;
  bool _isListening = false;
  final FlutterTts _flutterTts = FlutterTts();
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initTts();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  void _initTts() async {
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  Future<bool> _requestMicPermission() async {
    var status = await Permission.microphone.status;
    if (status.isGranted) return true;
    status = await Permission.microphone.request();
    return status.isGranted;
  }

  Future<void> _toggleListening() async {
    bool granted = await _requestMicPermission();
    if (!granted) return;

    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            setState(() => _isListening = false);
            if (controller.inputText.value.isNotEmpty) controller.translate();
          }
        },
      );

      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) => controller.inputText.value = result.recognizedWords,
        );
      }
    } else {
      await _speech.stop();
      setState(() => _isListening = false);
    }
  }

  Future<void> _speak() async {
    if (controller.translatedText.value.isEmpty) return;
    await _flutterTts.setLanguage(controller.targetLang.value);
    await _flutterTts.speak(controller.translatedText.value);
  }

  @override
  void dispose() {
    _speech.stop();
    _flutterTts.stop();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 18),
              onPressed: () => Get.back(),
            ),
          ),
        ),
        title: const Text('Conversation',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
      ),
      body: Stack(
        children: [
          // Background Gradient decoration
          Positioned(
            top: -50,
            left: -50,
            child: CircleAvatar(radius: 100, backgroundColor: theme.colorScheme.primary.withOpacity(0.05)),
          ),

          Column(
            children: [
              const SizedBox(height: kToolbarHeight + 40),

              /// 1. Language Pill (Top)
              _buildLanguagePill(theme),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    children: [
                      /// Input Bubble
                      _buildModernVoiceBubble(
                        isInput: true,
                        textStream: controller.inputText,
                        label: "You Said",
                        color: Colors.white,
                        textColor: Colors.black87,
                      ),

                      const SizedBox(height: 20),

                      /// Output Bubble
                      Obx(() => AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        child: controller.translatedText.isNotEmpty
                            ? _buildModernVoiceBubble(
                          isInput: false,
                          textStream: controller.translatedText,
                          label: "Translated",
                          color: theme.colorScheme.primary,
                          textColor: Colors.white,
                          onAction: _speak,
                        )
                            : const SizedBox(),
                      )),
                    ],
                  ),
                ),
              ),

              /// 2. Modern Mic Section
              _buildMicControlArea(theme),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLanguagePill(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Obx(() => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(controller.sourceLang.value, style: const TextStyle(fontWeight: FontWeight.bold)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Icon(Icons.sync_alt_rounded, size: 16, color: Colors.grey),
          ),
          Text(controller.targetLang.value, style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
        ],
      )),
    );
  }

  Widget _buildModernVoiceBubble({
    required bool isInput,
    required RxString textStream,
    required String label,
    required Color color,
    required Color textColor,
    VoidCallback? onAction
  }) {
    return Align(
      alignment: isInput ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(maxWidth: Get.width * 0.85),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(24),
            topRight: const Radius.circular(24),
            bottomLeft: Radius.circular(isInput ? 4 : 24),
            bottomRight: Radius.circular(isInput ? 24 : 4),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(isInput ? Icons.person_outline_rounded : Icons.translate_rounded,
                    size: 14, color: isInput ? Colors.grey : Colors.white70),
                const SizedBox(width: 6),
                Text(label.toUpperCase(),
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: isInput ? Colors.grey : Colors.white70,
                        letterSpacing: 1.1
                    )),
              ],
            ),
            const SizedBox(height: 10),
            Obx(() => Text(
              textStream.value.isEmpty ? "..." : textStream.value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: textColor,
                height: 1.4,
              ),
            )),
            if (onAction != null) ...[
              const SizedBox(height: 12),
              GestureDetector(
                onTap: onAction,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.volume_up_rounded, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text("Listen", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildMicControlArea(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.only(bottom: 50, top: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
      ),
      child: Column(
        children: [
          Text(
            _isListening ? "I'm listening..." : "Ready to translate",
            style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _toggleListening,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (_isListening)
                  ...List.generate(3, (index) => _buildRipple(index)),
                Container(
                  width: 85,
                  height: 85,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: _isListening
                          ? [Colors.redAccent, Colors.orangeAccent]
                          : [theme.colorScheme.primary, theme.colorScheme.primary.withOpacity(0.8)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_isListening ? Colors.redAccent : theme.colorScheme.primary).withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      )
                    ],
                  ),
                  child: Icon(
                    _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRipple(int index) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final progress = (_pulseController.value + (index * 0.33)) % 1.0;
        return Container(
          width: 85 + (progress * 120),
          height: 85 + (progress * 120),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.redAccent.withOpacity(1 - progress),
          ),
        );
      },
    );
  }
}