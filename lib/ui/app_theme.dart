import 'package:material_ui/material_ui.dart';

/// Palet Angl: hitam pekat dengan aksen oranye senja.
abstract final class AnglColors {
  static const Color ink = Color(0xFF09090B);
  static const Color surface = Color(0xFF131316);
  static const Color raised = Color(0xFF1C1C21);
  static const Color line = Color(0x1FFFFFFF);
  static const Color orange = Color(0xFFF97316);
  static const Color amber = Color(0xFFFBBF24);
  static const Color rose = Color(0xFFF43F5E);
  static const Color mint = Color(0xFF4ADE80);
  static const Color muted = Color(0xFFA1A1AA);

  /// Gradasi senja untuk ikon, judul, dan tombol utama.
  static const LinearGradient sunset = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [amber, orange, rose],
  );
}

/// Tema gelap sinematik yang dipakai aplikasi HP dan web.
ThemeData anglTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AnglColors.orange,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AnglColors.orange,
        onPrimary: Colors.black,
        secondary: AnglColors.amber,
        surface: AnglColors.surface,
        surfaceContainerLowest: AnglColors.ink,
        surfaceContainerLow: AnglColors.surface,
        surfaceContainer: AnglColors.surface,
        surfaceContainerHigh: AnglColors.raised,
        surfaceContainerHighest: AnglColors.raised,
        outlineVariant: AnglColors.line,
      );
  final base = ThemeData(colorScheme: scheme, brightness: Brightness.dark);
  final text = base.textTheme.copyWith(
    displaySmall: base.textTheme.displaySmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -1.2,
    ),
    headlineMedium: base.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
    ),
    headlineSmall: base.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    ),
    titleLarge: base.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    titleMedium: base.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    ),
    labelSmall: base.textTheme.labelSmall?.copyWith(
      letterSpacing: 1.4,
      fontWeight: FontWeight.w700,
    ),
    bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45),
    bodySmall: base.textTheme.bodySmall?.copyWith(
      height: 1.4,
      color: AnglColors.muted,
    ),
  );
  const radius = BorderRadius.all(Radius.circular(20));
  return base.copyWith(
    scaffoldBackgroundColor: AnglColors.ink,
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: AnglColors.ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: const CardThemeData(
      color: AnglColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: AnglColors.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AnglColors.orange,
        foregroundColor: Colors.black,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        side: const BorderSide(color: AnglColors.line),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AnglColors.orange),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AnglColors.surface,
      selectedColor: AnglColors.orange.withValues(alpha: 0.22),
      side: const BorderSide(color: AnglColors.line),
      shape: const StadiumBorder(),
      labelStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
      checkmarkColor: AnglColors.orange,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AnglColors.surface,
      indicatorColor: AnglColors.orange.withValues(alpha: 0.18),
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? AnglColors.orange
              : AnglColors.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: s.contains(WidgetState.selected)
              ? Colors.white
              : AnglColors.muted,
        ),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AnglColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AnglColors.raised,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AnglColors.raised,
      contentTextStyle: TextStyle(color: Colors.white),
      shape: StadiumBorder(),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: AnglColors.raised,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
    dividerTheme: const DividerThemeData(color: AnglColors.line),
    expansionTileTheme: const ExpansionTileThemeData(
      shape: Border(),
      collapsedShape: Border(),
      iconColor: AnglColors.orange,
    ),
    listTileTheme: const ListTileThemeData(iconColor: AnglColors.muted),
  );
}
