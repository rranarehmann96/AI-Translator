import 'package:flutter/material.dart';

class AppTheme {
  static const primary = Color(0xff4128D9);
  static const primaryLight = Color(0xff6D58F6);
  static const primaryDark = Color(0xff3220BB);
  static const scaffoldBackground = Color(0xffF6F6FB);
  static const bodyBackground = Color(0xffF8F8FD);
  static const softSurface = Color(0xffF5F6FA);
  static const elevatedSurface = Colors.white;
  static const heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xff4530DE), Color(0xff3121B6)],
  );
  static const background = scaffoldBackground;
  static const surface = Colors.white;
  static const textDark = Color(0xff20202A);
  static const textMuted = Color(0xff6B6D78);
  static const border = Color(0xffE6E7F1);
}
