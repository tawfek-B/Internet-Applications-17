import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'controllers/cart_controller.dart';
import 'controllers/current_user_controller.dart';
import 'controllers/notifications_controller.dart';
import 'core/app_theme.dart';
import 'core/app_translations.dart';
import 'core/settings_controller.dart';
import 'core/token_storage.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final settings = Get.put(SettingsController(prefs), permanent: true);
  Get.put(CartController(), permanent: true);
  Get.put(CurrentUser(), permanent: true);
  Get.put(NotificationsController(), permanent: true);
  final token = await TokenStorage.read();
  runApp(MyApp(loggedIn: token != null, settings: settings));
}

class MyApp extends StatelessWidget {
  final bool loggedIn;
  final SettingsController settings;
  const MyApp({super.key, required this.loggedIn, required this.settings});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shop',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      translations: AppTranslations(),
      locale: settings.locale,
      fallbackLocale: const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: loggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
