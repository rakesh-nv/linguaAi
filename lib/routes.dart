import 'package:get/get.dart';
import 'package:linguaai/screens/camera_translate_screen.dart';
import 'package:linguaai/screens/history_screen.dart';
import 'package:linguaai/screens/home_screen.dart';
import 'package:linguaai/screens/settings_screen.dart';
import 'package:linguaai/screens/splash_screen.dart';
import 'package:linguaai/screens/voice_translate_screen.dart';

class Routes {
  static const splash = '/';
  static const home = '/home';
  static const history = '/history';
  static const settings = '/settings';
  static const camera = '/camera';
  static const voice = '/voice';

  static final pages = [
    GetPage(name: splash, page: () => SplashScreen()),
    GetPage(name: home, page: () => HomeScreen()),
    GetPage(name: history, page: () => HistoryScreen()),
    GetPage(name: settings, page: () => SettingsScreen()),
    GetPage(name: camera, page: () => CameraTranslateScreen()),
    GetPage(name: voice, page: () => VoiceTranslateScreen()),
  ];
}
