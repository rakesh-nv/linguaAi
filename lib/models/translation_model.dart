// lib/models/translation_model.dart

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';


@HiveType(typeId: 0)
class TranslationModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String originalText;

  @HiveField(2)
  final String translatedText;

  @HiveField(3)
  final String sourceLang;

  @HiveField(4)
  final String targetLang;

  @HiveField(5)
  final DateTime timestamp;

  TranslationModel({
    String? id,
    required this.originalText,
    required this.translatedText,
    required this.sourceLang,
    required this.targetLang,
    DateTime? timestamp,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();
}