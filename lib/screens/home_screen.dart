import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/translate_controller.dart';
import '../widgets/language_dropdown.dart';
import '../widgets/custom_button.dart';
import '../routes.dart';

class HomeScreen extends GetView<TranslateController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lexora'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Get.toNamed(Routes.history),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Get.toNamed(Routes.settings),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// Language Selection
            Obx(() => Row(
              children: [
                Expanded(
                  child: LanguageDropdown(
                    value: controller.sourceLang.value,
                    onChanged: (val) =>
                    controller.sourceLang.value = val!,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.swap_horiz, size: 32),
                  onPressed: controller.swapLanguages,
                ),
                Expanded(
                  child: LanguageDropdown(
                    value: controller.targetLang.value,
                    onChanged: (val) =>
                    controller.targetLang.value = val!,
                  ),
                ),
              ],
            )),

            const SizedBox(height: 16),

            /// Input
            TextField(
              maxLines: 3,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter text to translate',
              ),
              onChanged: (val) =>
              controller.inputText.value = val,
            ),

            const SizedBox(height: 16),

            /// Translate Button (Full Width)

            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: 'Translate',
                onPressed: controller.translate,
              ),
            ),

            const SizedBox(height: 24),

            /// Output
            Obx(() {
              if (controller.translatedText.value.isEmpty) {
                return const SizedBox();
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Translated:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      controller.translatedText.value,
                    ),
                  ),
                ],
              );
            }),

            const SizedBox(height: 24),

            /// Voice + Camera Buttons
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Voice Translate',
                    onPressed: () =>
                        Get.toNamed(Routes.voice),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Camera Translate',
                    onPressed: () =>
                        Get.toNamed(Routes.camera),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
