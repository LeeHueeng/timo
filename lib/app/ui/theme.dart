import 'package:flutter/material.dart';

ThemeData buildTimoTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF111827)),
    scaffoldBackgroundColor: const Color(0xFFF9FAFB),
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF9FAFB),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: Color(0xFF111827),
        fontWeight: FontWeight.w800,
        fontSize: 20,
      ),
    ),
    textTheme: base.textTheme.copyWith(
      titleLarge: const TextStyle(fontWeight: FontWeight.w800),
      titleMedium: const TextStyle(fontWeight: FontWeight.w700),
    ),
  );
}
