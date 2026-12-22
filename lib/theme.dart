import 'package:material_ui/material_ui.dart';

import 'data/models.dart';

/// Renkler yoldan gelir: asfalt, levha mavisi, şerit sarısı.
class Yol {
  static const asfalt = Color(0xFF1B222C);
  static const mavi = Color(0xFF1256B8);
  static const sari = Color(0xFFFFC21F);
  static const kirmizi = Color(0xFFC42B24);
  static const dogru = Color(0xFF18794A);
  static const yanlis = kirmizi;

  /// Asfalt üzerindeki yazılar.
  static const cizgi = Color(0xFFF2F5F8);
  static const cizgiSoluk = Color(0xFFB7C1CE);

  /// Dersin levha zemini. İki temada da aynıdır, üzerine beyaz yazılır.
  static Color ders(Topic t) => switch (t) {
        Topic.trafik => mavi,
        Topic.ilkyardim => const Color(0xFF007F66),
        Topic.motor => const Color(0xFFA85510),
        Topic.adab => const Color(0xFF8A3FA6),
      };
}

extension YolColors on BuildContext {
  ColorScheme get c => Theme.of(this).colorScheme;
  TextTheme get t => Theme.of(this).textTheme;
  bool get dark => Theme.of(this).brightness == Brightness.dark;
  Color get good => dark ? const Color(0xFF5FCB8B) : Yol.dogru;
  Color get bad => dark ? const Color(0xFFFF8A80) : Yol.yanlis;

  /// Asfalt kartın zemini; koyu temada öteki kartlardan bir ton açıktır.
  Color get road => dark ? const Color(0xFF27313E) : Yol.asfalt;

  /// Kart üzerinde ders rengi: simge, çubuk ve çizgiler için.
  Color ders(Topic t) => dark
      ? switch (t) {
          Topic.trafik => const Color(0xFF5C9BFF),
          Topic.ilkyardim => const Color(0xFF1FA79A),
          Topic.motor => const Color(0xFFD27A2C),
          Topic.adab => const Color(0xFFBC74DC),
        }
      : Yol.ders(t);

  TextStyle get soft => t.bodyMedium!.copyWith(color: c.onSurfaceVariant);
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final cs = ColorScheme(
    brightness: b,
    primary: dark ? const Color(0xFF8DB8FF) : Yol.mavi,
    onPrimary: dark ? const Color(0xFF05234F) : Colors.white,
    primaryContainer: dark ? const Color(0xFF1C3A66) : const Color(0xFFDDE9FA),
    onPrimaryContainer: dark ? const Color(0xFFDDE9FA) : const Color(0xFF0B3573),
    secondary: Yol.sari,
    onSecondary: Yol.asfalt,
    error: dark ? const Color(0xFFFF8A80) : Yol.yanlis,
    onError: dark ? const Color(0xFF4A0A06) : Colors.white,
    surface: dark ? const Color(0xFF12171E) : const Color(0xFFF1F3F6),
    onSurface: dark ? const Color(0xFFE8ECF1) : Yol.asfalt,
    onSurfaceVariant: dark ? const Color(0xFFA9B4C2) : const Color(0xFF566273),
    surfaceContainerLowest: dark ? const Color(0xFF1B222C) : Colors.white,
    surfaceContainerHigh: dark ? const Color(0xFF232C38) : const Color(0xFFE9EDF1),
    surfaceContainerHighest: dark ? const Color(0xFF2A3340) : const Color(0xFFE2E7ED),
    outline: dark ? const Color(0xFF6A7789) : const Color(0xFF7F8A99),
    outlineVariant: dark ? const Color(0xFF2F3947) : const Color(0xFFD9DFE6),
  );
  final base = ThemeData(colorScheme: cs, useMaterial3: true, fontFamily: 'Barlow').textTheme;
  TextStyle head(TextStyle? s, double size) => s!.copyWith(
      fontFamily: 'Barlow Semi Condensed', fontWeight: FontWeight.w700, fontSize: size, height: 1.15, color: cs.onSurface);
  final tt = base.copyWith(
    displaySmall: head(base.displaySmall, 40),
    headlineMedium: head(base.headlineMedium, 28),
    titleLarge: head(base.titleLarge, 22),
    titleMedium: head(base.titleMedium, 18),
    bodyLarge: base.bodyLarge!.copyWith(fontSize: 17, height: 1.45, letterSpacing: 0),
    bodyMedium: base.bodyMedium!.copyWith(fontSize: 15, height: 1.45, letterSpacing: 0),
    labelLarge: base.labelLarge!.copyWith(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0),
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  final dialogColor = cs.brightness == Brightness.dark ? cs.surfaceContainerHigh : cs.surface;
  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    fontFamily: 'Barlow',
    textTheme: tt,
    scaffoldBackgroundColor: cs.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: cs.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: tt.titleLarge,
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 52), shape: shape, textStyle: tt.labelLarge)),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
            minimumSize: const Size(64, 52), shape: shape, textStyle: tt.labelLarge, side: BorderSide(color: cs.outline))),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: cs.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      indicatorColor: cs.primaryContainer,
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith((st) => IconThemeData(
          color: st.contains(WidgetState.selected) ? cs.onPrimaryContainer : cs.onSurfaceVariant)),
    ),
    dividerTheme: DividerThemeData(color: cs.outlineVariant, space: 1, thickness: 1),
    // Koyu temada pencere, arkasındaki sayfadan açık tonla ayrılır.
    dialogTheme: DialogThemeData(
      backgroundColor: dialogColor,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: tt.titleLarge,
      contentTextStyle: tt.bodyLarge,
    ),
    datePickerTheme: DatePickerThemeData(backgroundColor: dialogColor, surfaceTintColor: Colors.transparent),
    timePickerTheme: TimePickerThemeData(backgroundColor: dialogColor),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dialogColor,
      modalBackgroundColor: dialogColor,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
