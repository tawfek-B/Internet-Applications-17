import 'package:flutter/material.dart';

class AppColors {
  static const Color dark = Color(0xFF2A2A2A);
  static const Color cream = Color(0xFFF9F5ED);
  static const Color blue = Color(0xFF5E83AE);
  static const Color darkSurface = Color(0xFF353535); // cards in dark mode

  static Color card(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkSurface
          : Colors.white;
}
