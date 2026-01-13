import 'package:collection/collection.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';

import '../models/translation_model.dart';
import '../utils/constants.dart';

class HistoryController extends GetxController {
  /// Hive box (already opened in main.dart)
  late final Box<TranslationModel> _historyBox;

  /// Reactive state
  final RxList<TranslationModel> historyList =
      <TranslationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt totalCount = 0.obs;

  /// Config
  static const int maxInMemoryItems = 150;

  @override
  void onInit() {
    super.onInit();

    // SAFE: box is already opened
    _historyBox = Hive.box<TranslationModel>(
      Constants.historyBox,
    );

    _syncFromBox();
    _historyBox.listenable().addListener(_onBoxChanged);
  }

  // ─────────────────────────────────────────────────────
  // Internal sync
  // ─────────────────────────────────────────────────────

  void _onBoxChanged() {
    if (isClosed) return;
    _syncFromBox();
  }

  void _syncFromBox() {
    isLoading.value = true;

    try {
      final items = _historyBox.values.toList()
        ..sort((a, b) =>
            b.timestamp.compareTo(a.timestamp));

      totalCount.value = items.length;

      final limited =
      items.take(maxInMemoryItems).toList();

      if (!const DeepCollectionEquality()
          .equals(historyList, limited)) {
        historyList.assignAll(limited);
      }
    } catch (e, stack) {
      print('History sync error: $e\n$stack');
    } finally {
      isLoading.value = false;
    }
  }

  // ─────────────────────────────────────────────────────
  // Add
  // ─────────────────────────────────────────────────────

  Future<void> addTranslation(
      TranslationModel translation,
      ) async {
    await _historyBox.add(translation);
  }

  Future<void> addTranslations(
      List<TranslationModel> translations,
      ) async {
    if (translations.isEmpty) return;
    await _historyBox.addAll(translations);
  }

  // ─────────────────────────────────────────────────────
  // Read
  // ─────────────────────────────────────────────────────

  TranslationModel? getItemAt(int index) {
    if (index < 0 || index >= historyList.length) {
      return null;
    }
    return historyList[index];
  }

  // ─────────────────────────────────────────────────────
  // Delete
  // ─────────────────────────────────────────────────────

  Future<bool> deleteTranslation(
      TranslationModel item,
      ) async {
    if (item.id == null || item.id!.isEmpty) {
      return false;
    }

    try {
      final key = _historyBox.keys.firstWhereOrNull(
            (k) => _historyBox.get(k)?.id == item.id,
      );

      if (key == null) return false;

      await _historyBox.delete(key);
      return true;
    } catch (e) {
      print('Delete error: $e');
      return false;
    }
  }

  Future<bool> deleteByKey(dynamic key) async {
    if (!_historyBox.containsKey(key)) return false;
    await _historyBox.delete(key);
    return true;
  }

  // ─────────────────────────────────────────────────────
  // Clear
  // ─────────────────────────────────────────────────────

  Future<bool> clearAll() async {
    isLoading.value = true;
    try {
      await _historyBox.clear();
      return true;
    } catch (e) {
      print('Clear history error: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<int> clearOlderThan(int days) async {
    if (days < 1) return 0;

    isLoading.value = true;
    try {
      final cutoff =
      DateTime.now().subtract(Duration(days: days));

      final keysToDelete = _historyBox.keys.where((key) {
        final item = _historyBox.get(key);
        return item != null &&
            item.timestamp.isBefore(cutoff);
      }).toList();

      if (keysToDelete.isNotEmpty) {
        await _historyBox.deleteAll(keysToDelete);
      }

      return keysToDelete.length;
    } catch (e) {
      print('Clear old error: $e');
      return 0;
    } finally {
      isLoading.value = false;
    }
  }

  // ─────────────────────────────────────────────────────
  // Search (in-memory, fast)
  // ─────────────────────────────────────────────────────

  List<TranslationModel> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List.from(historyList);

    return historyList.where((t) {
      return (t.originalText?.toLowerCase().contains(q) ??
          false) ||
          (t.translatedText?.toLowerCase().contains(q) ??
              false) ||
          (t.sourceLang?.toLowerCase().contains(q) ??
              false) ||
          (t.targetLang?.toLowerCase().contains(q) ??
              false);
    }).toList();
  }

  // ─────────────────────────────────────────────────────
  // Lifecycle
  // ─────────────────────────────────────────────────────

  @override
  void onClose() {
    if (_historyBox.isOpen) {
      _historyBox.listenable()
          .removeListener(_onBoxChanged);
    }
    super.onClose();
  }
}
