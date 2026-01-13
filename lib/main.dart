import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hive/hive.dart';
import 'controllers/history_controller.dart';
import 'controllers/translate_controller.dart';
import 'models/translation_model.dart';
import 'models/translation_model.g.dart';
import 'routes.dart';
import 'screens/splash_screen.dart';
import 'utils/constants.dart';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:hive_flutter/hive_flutter.dart';
import 'models/translation_model.dart'; // ← your model

// lib/main.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/translation_model.dart'; // ← your model file

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Register adapter if not already
  Hive.registerAdapter(TranslationModelAdapter());

  // Open box BEFORE controllers
  await Hive.openBox<TranslationModel>(Constants.historyBox);

  // Global controller
  Get.put(HistoryController(), permanent: true);
  Get.put(TranslateController());
  runApp( MyApp());
}


class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lexora',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: Routes.splash,
      getPages: Routes.pages,
    );
  }
}
