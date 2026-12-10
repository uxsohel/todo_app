import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppText {
  AppText._();

  static TextStyle _style(double size, FontWeight weight, Color color) =>
      TextStyle(fontSize: size, fontWeight: weight, color: color, height: 1.5);

  static TextStyle get title => _style(16, FontWeight.w600, Colors.black);
  static TextStyle get cardTitle => _style(16, FontWeight.w500, Colors.black);
  static TextStyle get category =>
      _style(12, FontWeight.w500, AppColors.primary);
  static TextStyle get label => _style(14, FontWeight.w500, Colors.black);
  static TextStyle get input => _style(14, FontWeight.w400, Colors.black);
  static TextStyle get hint => _style(14, FontWeight.w500, AppColors.hint);
  static TextStyle get body14 => _style(14, FontWeight.w400, Colors.black);
  static TextStyle get small => _style(12, FontWeight.w400, Colors.black);
  static TextStyle get smallBold => _style(12, FontWeight.w600, Colors.black);
  static TextStyle get smallGrey =>
      _style(12, FontWeight.w400, AppColors.textGrey);
  static TextStyle get button => _style(14, FontWeight.w500, Colors.white);
}
