import 'package:flutter/material.dart';

abstract final class KairooColors {
  static const evergreen = Color(0xFF173D38);
  static const forest = Color(0xFF214E46);
  static const teal = Color(0xFF287F7B);
  static const turquoise = Color(0xFF83D1CC);
  static const mint = Color(0xFFE5F1EB);
  static const paleMint = Color(0xFFF0F6F1);
  static const ivory = Color(0xFFFAF9F5);
  static const paper = Color(0xFFFFFEFC);
  static const neutral = Color(0xFFF1F3F0);
  static const ink = Color(0xFF1C302D);
  static const muted = Color(0xFF77837F);
  static const line = Color(0xFFE4EAE6);
  static const yellow = Color(0xFFEBCB78);
  static const coral = Color(0xFFE9A18D);
  static const red = Color(0xFFC6534C);
  static const blueWash = Color(0xFFEAF1F0);
}

ThemeData buildKairooTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: KairooColors.evergreen,
    brightness: Brightness.light,
  ).copyWith(
    primary: KairooColors.evergreen,
    onPrimary: Colors.white,
    secondary: KairooColors.teal,
    onSecondary: Colors.white,
    surface: KairooColors.paper,
    onSurface: KairooColors.ink,
    error: KairooColors.red,
    onError: Colors.white,
  );
  final outline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: KairooColors.line),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: KairooColors.ivory,
    fontFamily: 'Inter',
    visualDensity: VisualDensity.standard,
    splashFactory: InkSparkle.splashFactory,
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 36, height: 1.08, fontWeight: FontWeight.w800, letterSpacing: -1.5, color: KairooColors.ink),
      displaySmall: TextStyle(fontSize: 31, height: 1.1, fontWeight: FontWeight.w800, letterSpacing: -1.1, color: KairooColors.ink),
      headlineMedium: TextStyle(fontSize: 25, height: 1.15, fontWeight: FontWeight.w800, letterSpacing: -.8, color: KairooColors.ink),
      titleLarge: TextStyle(fontSize: 19, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: -.25, color: KairooColors.ink),
      titleMedium: TextStyle(fontSize: 15, height: 1.25, fontWeight: FontWeight.w700, color: KairooColors.ink),
      bodyLarge: TextStyle(fontSize: 14, height: 1.5, color: KairooColors.ink),
      bodyMedium: TextStyle(fontSize: 12, height: 1.45, color: KairooColors.muted),
      labelLarge: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: .1),
    ),
    appBarTheme: const AppBarTheme(
      toolbarHeight: 72,
      backgroundColor: KairooColors.ivory,
      foregroundColor: KairooColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 22,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: KairooColors.paper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: outline,
      enabledBorder: outline,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: KairooColors.teal, width: 1.5),
      ),
      hintStyle: const TextStyle(color: KairooColors.muted, fontSize: 13),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: KairooColors.evergreen,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 50),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: KairooColors.evergreen,
        side: const BorderSide(color: KairooColors.line),
        minimumSize: const Size(44, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: KairooColors.paper,
      elevation: 0,
      indicatorColor: KairooColors.mint,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
        fontSize: 10,
        fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
        color: s.contains(WidgetState.selected) ? KairooColors.evergreen : KairooColors.muted,
      )),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
        size: 21,
        color: s.contains(WidgetState.selected) ? KairooColors.evergreen : KairooColors.muted,
      )),
    ),
    dividerColor: KairooColors.line,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: KairooColors.ink,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    ),
  );
}
