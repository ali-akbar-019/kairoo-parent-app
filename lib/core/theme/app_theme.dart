import 'package:flutter/material.dart';

abstract final class KairooColors {
  static const evergreen = Color(0xFF173D38);
  static const deepForest = Color(0xFF102F2B);
  static const teal = Color(0xFF287F7B);
  static const turquoise = Color(0xFF83D2CC);
  static const mint = Color(0xFFE5F2ED);
  static const paleMint = Color(0xFFF0F7F3);
  static const ivory = Color(0xFFF7F8F5);
  static const paper = Color(0xFFFFFFFF);
  static const neutral = Color(0xFFEEF2EF);
  static const ink = Color(0xFF1B302D);
  static const muted = Color(0xFF71817B);
  static const line = Color(0xFFE3EAE5);
  static const yellow = Color(0xFFF0D58B);
  static const coral = Color(0xFFE9A18D);
  static const red = Color(0xFFC6534C);
  static const blue = Color(0xFFDCECEF);
}

ThemeData buildKairooTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: KairooColors.evergreen,
    onPrimary: Colors.white,
    secondary: KairooColors.teal,
    onSecondary: Colors.white,
    error: KairooColors.red,
    onError: Colors.white,
    surface: KairooColors.paper,
    onSurface: KairooColors.ink,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Inter');
  return base.copyWith(
    scaffoldBackgroundColor: KairooColors.ivory,
    textTheme: const TextTheme(
      displaySmall: TextStyle(fontSize: 31, fontWeight: FontWeight.w800, letterSpacing: -1.15, color: KairooColors.ink, height: 1.08),
      headlineMedium: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: -.8, color: KairooColors.ink, height: 1.12),
      titleLarge: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: KairooColors.ink, letterSpacing: -.35),
      titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: KairooColors.ink),
      bodyLarge: TextStyle(fontSize: 14, height: 1.5, color: KairooColors.ink),
      bodyMedium: TextStyle(fontSize: 12, height: 1.45, color: KairooColors.muted),
      labelLarge: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: KairooColors.ivory,
      foregroundColor: KairooColors.ink,
      elevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleSpacing: 20,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: KairooColors.line)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      hintStyle: const TextStyle(color: KairooColors.muted, fontSize: 13),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: KairooColors.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: KairooColors.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: KairooColors.teal, width: 1.5)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      backgroundColor: KairooColors.evergreen, foregroundColor: Colors.white,
      minimumSize: const Size(48, 50), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
    )),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
      foregroundColor: KairooColors.evergreen, minimumSize: const Size(44, 46),
      side: const BorderSide(color: KairooColors.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
    )),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: KairooColors.teal, textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
    navigationBarTheme: NavigationBarThemeData(
      height: 70,
      backgroundColor: Colors.white,
      elevation: 0,
      indicatorColor: KairooColors.mint,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(size: 21, color: s.contains(WidgetState.selected) ? KairooColors.evergreen : KairooColors.muted)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(fontSize: 10, letterSpacing: .1, fontWeight: s.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w500, color: s.contains(WidgetState.selected) ? KairooColors.evergreen : KairooColors.muted)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: KairooColors.deepForest,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    ),
    dividerColor: KairooColors.line,
    splashColor: KairooColors.mint.withOpacity(.55),
    highlightColor: KairooColors.mint.withOpacity(.25),
  );
}
