import 'package:flutter/material.dart';

class LanguageDropdown extends StatelessWidget {
  final String value;
  final Function(String?) onChanged;

  LanguageDropdown({required this.value, required this.onChanged, super.key});

  // Add Kannada and any other languages you want
  final List<Map<String, String>> languages = [
    {'name': 'English', 'code': 'en'},
    {'name': 'Hindi', 'code': 'hi'},
    {'name': 'Kannada', 'code': 'kn'}, // ✅ Kannada added
    {'name': 'Spanish', 'code': 'es'},
    {'name': 'French', 'code': 'fr'},
    {'name': 'German', 'code': 'de'},
    {'name': 'Japanese', 'code': 'ja'},
    {'name': 'Chinese', 'code': 'zh'}, // optional
    {'name': 'Arabic', 'code': 'ar'},
    {'name': 'Portuguese', 'code': 'pt'},
    {'name': 'Russian', 'code': 'ru'},
    {'name': 'Italian', 'code': 'it'},
  ];

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      items: languages
          .map((lang) => DropdownMenuItem(
        value: lang['code'],
        child: Text(lang['name']!),
      ))
          .toList(),
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
      ),
    );
  }
}
