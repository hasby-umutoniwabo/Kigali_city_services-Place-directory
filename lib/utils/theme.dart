import 'package:flutter/material.dart';

const kNavy = Color(0xFF0D1B3E);
const kNavyLight = Color(0xFF1A2A52);
const kGold = Color(0xFFF5A623);
const kGoldLight = Color(0xFFFFC85A);
const kTextLight = Color(0xFFE8EAF0);
const kTextMuted = Color(0xFF8A94B0);
const kCardBg = Color(0xFF162040);

class AppTheme {
  static ThemeData get dark => ThemeData(
        scaffoldBackgroundColor: kNavy,
        colorScheme: const ColorScheme.dark(
          primary: kGold,
          secondary: kGoldLight,
          surface: kCardBg,
          onPrimary: kNavy,
          onSurface: kTextLight,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: kNavy,
          foregroundColor: kTextLight,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: kTextLight,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: kNavyLight,
          selectedItemColor: kGold,
          unselectedItemColor: kTextMuted,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kCardBg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kGold, width: 1.5),
          ),
          hintStyle: const TextStyle(color: kTextMuted),
          labelStyle: const TextStyle(color: kTextMuted),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kGold,
            foregroundColor: kNavy,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        cardTheme: CardThemeData(
          color: kCardBg,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
              color: kTextLight,
              fontSize: 24,
              fontWeight: FontWeight.bold),
          titleLarge: TextStyle(
              color: kTextLight,
              fontSize: 18,
              fontWeight: FontWeight.w600),
          titleMedium: TextStyle(
              color: kTextLight,
              fontSize: 16,
              fontWeight: FontWeight.w500),
          bodyMedium: TextStyle(color: kTextMuted, fontSize: 14),
          bodySmall: TextStyle(color: kTextMuted, fontSize: 12),
        ),
      );
}
