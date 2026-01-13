import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsScreen extends StatelessWidget {
  var isDarkMode = false.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Settings')),
      body: Obx(
            () => ListView(
          children: [
            SwitchListTile(
              title: Text('Dark Mode'),
              value: isDarkMode.value,
              onChanged: (val) {
                isDarkMode.value = val;
                Get.changeTheme(
                    val ? ThemeData.dark() : ThemeData.light());
              },
            ),
          ],
        ),
      ),
    );
  }
}
