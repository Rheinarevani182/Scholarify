// Keep compatibility with Flutter SDKs used by the existing project.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

const navy = Color(0xFF102149);
const blue = Color(0xFF3B68F4);
const soft = Color(0xFFF3F6FC);
const ink = Color(0xFF17294E);
const muted = Color(0xFF7B8DAA);
ThemeData scholarTheme() => ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: soft,
      colorScheme: ColorScheme.fromSeed(
          seedColor: blue, primary: blue, surface: Colors.white),
      textTheme: const TextTheme(
          headlineMedium: TextStyle(
              color: ink,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: -1),
          headlineSmall:
              TextStyle(color: ink, fontSize: 23, fontWeight: FontWeight.w900),
          titleMedium:
              TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w800),
          bodyMedium: TextStyle(color: ink, fontSize: 14, height: 1.4)),
      appBarTheme: const AppBarTheme(
          backgroundColor: soft,
          foregroundColor: ink,
          centerTitle: false,
          elevation: 0),
      cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: const BorderSide(color: Color(0xFFE2EAF6)))),
      inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFD7E1EF))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFDDE6F3)))),
      elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
              backgroundColor: blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 19),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13)),
              textStyle:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 14))),
      navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE5EDFF),
          height: 74,
          labelTextStyle: WidgetStateProperty.all(
              const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
    );
