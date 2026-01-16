import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/translate_controller.dart';
import '../widgets/language_dropdown.dart';
import '../routes.dart';

class HomeScreen extends GetView<TranslateController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF4F7FA), // Soft modern background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Lexora',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 24,
            color: theme.colorScheme.primary,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          _CircleActionButton(
            icon: Icons.history_rounded,
            onTap: () => Get.toNamed(Routes.history),
          ),
          const SizedBox(width: 12),
          _CircleActionButton(
            icon: Icons.settings_rounded,
            onTap: () => Get.toNamed(Routes.settings),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Stack(
        children: [
          // Background Aesthetic Circle
          Positioned(
            top: -100,
            right: -50,
            child: CircleAvatar(
              radius: 150,
              backgroundColor: theme.colorScheme.primary.withOpacity(0.05),
            ),
          ),

          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 110, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 1. Interactive Language Bar
                _buildModernLanguageBar(theme),

                const SizedBox(height: 24),

                /// 2. Translation Workspace (Input/Output)
                _buildTranslationWorkspace(theme),

                const SizedBox(height: 24),

                /// 3. Quick Action Grid
                Row(
                  children: [
                    Expanded(
                      child: _FeatureCard(
                        label: 'Voice',
                        icon: Icons.mic_rounded,
                        color: Colors.blueAccent,
                        onTap: () => Get.toNamed(Routes.voice),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _FeatureCard(
                        label: 'Camera',
                        icon: Icons.camera_rounded,
                        color: Colors.deepPurpleAccent,
                        onTap: () => Get.toNamed(Routes.camera),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),

      /// 4. Primary Floating Action Button
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        height: 65,
        width: Get.width * 0.85,
        child: FloatingActionButton.extended(
          onPressed: controller.translate,
          backgroundColor: theme.colorScheme.primary,
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          icon: const Icon(Icons.auto_awesome, color: Colors.white),
          label: const Text(
            "Translate Now",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildModernLanguageBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Obx(() => Row(
        children: [
          Expanded(
            child: LanguageDropdown(
              value: controller.sourceLang.value,
              onChanged: (val) => controller.sourceLang.value = val!,
            ),
          ),

          /// Interactive Swap Button
          GestureDetector(
            onTap: () => controller.swapLanguages(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.swap_horiz_rounded, color: theme.colorScheme.primary, size: 22),
            ),
          ),

          Expanded(
            child: LanguageDropdown(
              value: controller.targetLang.value,
              onChanged: (val) => controller.targetLang.value = val!,
            ),
          ),
        ],
      )),
    );
  }

  Widget _buildTranslationWorkspace(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        children: [
          // Input Area
          TextField(
            maxLines: 5,
            onChanged: (val) => controller.inputText.value = val,
            style: const TextStyle(fontSize: 18, height: 1.4),
            decoration: InputDecoration(
              hintText: 'Enter text here...',
              hintStyle: TextStyle(color: Colors.grey.shade400),
              contentPadding: const EdgeInsets.all(24),
              border: InputBorder.none,
            ),
          ),

          // Result Section
          Obx(() {
            if (controller.translatedText.value.isEmpty) return const SizedBox();
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [theme.colorScheme.primary.withOpacity(0.08), Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
                border: Border(top: BorderSide(color: Colors.grey.shade100)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("TRANSLATION",
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: theme.colorScheme.primary, letterSpacing: 1)),
                      Icon(Icons.copy_rounded, size: 18, color: Colors.grey.shade400),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    controller.translatedText.value,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Simplified Custom Widgets
class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Icon(icon, size: 20, color: Colors.black87),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _FeatureCard({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}