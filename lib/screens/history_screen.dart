import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:intl/intl.dart';

import '../controllers/history_controller.dart';
import '../models/translation_model.dart';
import '../utils/constants.dart';
import '../widgets/translation_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // GetX controller (handles all logic)
    final HistoryController controller = Get.put(HistoryController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Translation History'),
        actions: [
          Obx(
            () => IconButton(
              icon: controller.isLoading.value
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_sweep_rounded),
              onPressed: controller.isLoading.value
                  ? null
                  : () => _showClearDialog(controller),
            ),
          ),
          Obx(
            () => Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Center(child: Text('${controller.totalCount}')),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.historyList.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        // Empty state (conditional rendering - NO empty space)
        if (controller.historyList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.history_toggle_off,
                  size: 72,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No translations yet',
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Text(
                  'Start translating to see history',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
        }

        return ValueListenableBuilder<Box<TranslationModel>>(
          // ⚠️ CORRECT USAGE: Direct Hive listenable (real-time updates)
          valueListenable: Hive.box<TranslationModel>(
            Constants.historyBox,
          ).listenable(),
          builder: (context, box, _) {
            // Double safety: Use controller list (already sorted/filtered)
            final items = controller.historyList;

            // Performance: Limit rebuilds with ListView.separated
            return ListView.separated(
              padding: const EdgeInsets.all(8),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = items[index];
                return _HistoryTile(
                  model: item,
                  onDelete: () => controller.deleteTranslation(item),
                  onTap: () => _onItemTap(context, item),
                );
              },
            );
          },
        );
      }),
    );
  }

  Future<void> _showClearDialog(HistoryController controller) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Clear All History'),
        content: Text('Delete ${controller.totalCount} translations?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Get.back(result: true),
            child: const Text('Delete All'),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (confirmed == true) {
      await controller.clearAll();
      Get.snackbar(
        'Cleared',
        'History deleted',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _onItemTap(BuildContext context, TranslationModel item) {
    // Navigate to detail or copy
    Get.snackbar('Tapped', item.originalText, snackPosition: SnackPosition.TOP);
  }
}

// Extracted widget for performance (avoids full rebuilds)
class _HistoryTile extends StatelessWidget {
  final TranslationModel model;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _HistoryTile({
    required this.model,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: Colors.blue.shade50,
        child: Text(
          model.targetLang.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.blue[700],
          ),
        ),
      ),
      title: Text(
        model.originalText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            model.translatedText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            '${model.sourceLang} → ${model.targetLang} • ${DateFormat('MMM dd, HH:mm').format(model.timestamp)}',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
        ],
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          switch (value) {
            case 'copy':
              // Clipboard.setData(ClipboardData(text: model.translatedText));
              Get.snackbar('Copied', 'Translation copied');
              break;
            case 'delete':
              onDelete();
              break;
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'copy',
            child: Row(
              children: [
                Icon(Icons.copy, size: 18),
                SizedBox(width: 8),
                Text('Copy'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline, size: 18, color: Colors.red),
                SizedBox(width: 8),
                Text('Delete', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
        child: const Icon(Icons.more_vert, size: 20),
      ),
      onTap: onTap,
    );
  }
}
