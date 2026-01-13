import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../controllers/translate_controller.dart';
import '../widgets/custom_button.dart';

class CameraTranslateScreen extends StatefulWidget {
  @override
  State<CameraTranslateScreen> createState() => _CameraTranslateScreenState();
}

class _CameraTranslateScreenState extends State<CameraTranslateScreen> {
  final TranslateController controller = Get.find();
  File? _image;

  final picker = ImagePicker();

  void _pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
      _extractText(_image!);
    }
  }

  void _extractText(File image) async {
    final inputImage = InputImage.fromFile(image);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    final result = await textRecognizer.processImage(inputImage);
    controller.inputText.value = result.text;
    await textRecognizer.close();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Camera Translate')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _image != null
                ? Image.file(_image!, height: 250)
                : Container(
              height: 250,
              color: Colors.grey.shade200,
              child: Center(child: Text('No image selected')),
            ),
            SizedBox(height: 16),
            CustomButton(text: 'Capture Image', onPressed: _pickImage),
            SizedBox(height: 16),
            CustomButton(text: 'Translate', onPressed: controller.translate),
            SizedBox(height: 16),
            Obx(() => controller.translatedText.value.isEmpty
                ? Container()
                : Text('Translation: ${controller.translatedText.value}')),
          ],
        ),
      ),
    );
  }
}
