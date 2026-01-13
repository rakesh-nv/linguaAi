import 'package:hive/hive.dart';

import 'package:linguaai/models/translation_model.dart'; // adjust path if needed

class TranslationModelAdapter extends TypeAdapter<TranslationModel> {
  @override
  final int typeId = 0;

  @override
  TranslationModel read(BinaryReader reader) {
    return TranslationModel(
      id: reader.readString(),
      originalText: reader.readString(),
      translatedText: reader.readString(),
      sourceLang: reader.readString(),
      targetLang: reader.readString(),
      // timestamp: reader.readDateTime(),
      // Add more fields here in the same order as you write them
    );
  }

  @override
  void write(BinaryWriter writer, TranslationModel obj) {
    writer
      ..writeString(obj.id ?? '')
      ..writeString(obj.originalText ?? '')
      ..writeString(obj.translatedText ?? '')
      ..writeString(obj.sourceLang ?? '')
      ..writeString(obj.targetLang ?? '');
      // ..writeDateTime(obj.timestamp ?? DateTime.now());
    // Add more write calls here if you have additional fields
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is TranslationModelAdapter &&
              runtimeType == other.runtimeType &&
              typeId == other.typeId;
}