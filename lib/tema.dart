import 'package:flutter/material.dart';

/// Sakin, düşük doygunluklu renkler: duyusal hassasiyeti olan çocuklar ve yetişkinler için yorucu olmayan bir palet.
abstract final class Renkler {
  static const ana = Color(0xFF4C9A8F);
  static const mavi = Color(0xFF4F7FB8);
  static const kirmizi = Color(0xFFC8615F);
  static const sari = Color(0xFFC9A13B);
  static const yesil = Color(0xFF5E9E6E);
  static const turuncu = Color(0xFFCC8150);
  static const mor = Color(0xFF8A75B8);
}

ThemeData temaOlustur(Brightness parlaklik, {bool yuksekKontrast = false}) {
  var sema = ColorScheme.fromSeed(
    seedColor: Renkler.ana,
    brightness: parlaklik,
    dynamicSchemeVariant: DynamicSchemeVariant.tonalSpot,
    contrastLevel: yuksekKontrast ? 1 : 0,
  );
  if (yuksekKontrast) {
    final koyu = parlaklik == Brightness.dark;
    sema = sema.copyWith(
      surface: koyu ? Colors.black : Colors.white,
      onSurface: koyu ? Colors.white : Colors.black,
      onSurfaceVariant: koyu ? Colors.white : Colors.black,
      outlineVariant: koyu ? Colors.white70 : Colors.black54,
    );
  }
  final temel = ThemeData(colorScheme: sema, fontFamily: 'Nunito', brightness: parlaklik);
  final yazi = temel.textTheme;
  final kenar = BorderSide(
    color: yuksekKontrast ? sema.onSurface : sema.outlineVariant.withValues(alpha: .5),
    width: yuksekKontrast ? 2 : 1,
  );
  return temel.copyWith(
    scaffoldBackgroundColor: sema.surface,
    textTheme: yazi.copyWith(
      headlineMedium: yazi.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
      headlineSmall: yazi.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      titleLarge: yazi.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: yazi.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      labelLarge: yazi.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      bodyLarge: yazi.bodyLarge?.copyWith(height: 1.6, fontSize: 18),
      bodyMedium: yazi.bodyMedium?.copyWith(height: 1.5, fontSize: 15),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: yuksekKontrast ? sema.surface : sema.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: kenar),
    ),
    chipTheme: temel.chipTheme.copyWith(shape: const StadiumBorder()),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 17),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 56),
        side: kenar,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 17),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 76,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 13),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(showDragHandle: true),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
  );
}
