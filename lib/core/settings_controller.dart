import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends GetxController {
  final SharedPreferences _prefs;
  SettingsController(this._prefs);

  late final isArabic = (_prefs.getString('lang') == 'ar').obs;
  late final isDark = (_prefs.getBool('dark') ?? false).obs;

  Locale get locale => Locale(isArabic.value ? 'ar' : 'en');
  ThemeMode get themeMode => isDark.value ? ThemeMode.dark : ThemeMode.light;

  void setArabic(bool value) {
    isArabic.value = value;
    Get.updateLocale(locale);
    _prefs.setString('lang', value ? 'ar' : 'en');
  }

  void setDark(bool value) {
    isDark.value = value;
    Get.changeThemeMode(themeMode);
    _prefs.setBool('dark', value);
  }
}
