import 'package:material_ui/material_ui.dart';

/// Palet warna utama SIBD RSUD-POLMAN.
abstract final class AppColors {
  static const primary = Color(0xFFC1121F);
  static const primaryDeep = Color(0xFF7A0A12);
  static const primarySoft = Color(0xFFFFEDEF);

  static const ink = Color(0xFF101828);
  static const inkSoft = Color(0xFF344054);
  static const muted = Color(0xFF667085);

  static const bg = Color(0xFFF6F7FB);
  static const surface = Colors.white;
  static const field = Color(0xFFF9FAFB);
  static const border = Color(0xFFE4E7EC);
  static const borderSoft = Color(0xFFF2F4F7);

  static const green = Color(0xFF067647);
  static const greenSoft = Color(0xFFECFDF3);
  static const amber = Color(0xFFB54708);
  static const amberSoft = Color(0xFFFFFAEB);
  static const red = Color(0xFFB42318);
  static const redSoft = Color(0xFFFEF3F2);
  static const blue = Color(0xFF175CD3);
  static const blueSoft = Color(0xFFEFF8FF);
  static const navy = Color(0xFF0B1220);
}

/// Titik henti responsif (desktop-first, tetap nyaman di layar kecil).
abstract final class AppBreakpoints {
  static const double wide = 1080;
  static const double medium = 760;
  static const double narrow = 560;
  static const double desktop = 960;
}

const kCardShadow = [
  BoxShadow(
    color: Color(0x0A101828),
    blurRadius: 24,
    offset: Offset(0, 8),
  ),
];

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
  ).copyWith(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.primarySoft,
    onPrimaryContainer: AppColors.primaryDeep,
    secondary: AppColors.primaryDeep,
    onSecondary: Colors.white,
    surface: Colors.white,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.muted,
    outline: AppColors.border,
    outlineVariant: AppColors.borderSoft,
    error: AppColors.red,
    onError: Colors.white,
    errorContainer: AppColors.redSoft,
    onErrorContainer: AppColors.red,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: const Color(0xFFFCFCFD),
    surfaceContainer: AppColors.field,
    surfaceContainerHigh: AppColors.borderSoft,
    surfaceContainerHighest: const Color(0xFFEAECF0),
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
  );

  const text = TextTheme(
    displaySmall: TextStyle(
      fontSize: 36,
      height: 1.18,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
      color: AppColors.ink,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      height: 1.25,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: AppColors.ink,
    ),
    headlineSmall: TextStyle(
      fontSize: 22,
      height: 1.3,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      color: AppColors.ink,
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      height: 1.4,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
    ),
    titleMedium: TextStyle(
      fontSize: 15,
      height: 1.45,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    titleSmall: TextStyle(
      fontSize: 13,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    bodyLarge: TextStyle(
      fontSize: 15,
      height: 1.6,
      color: AppColors.inkSoft,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      height: 1.55,
      color: AppColors.inkSoft,
    ),
    bodySmall: TextStyle(
      fontSize: 12.5,
      height: 1.5,
      color: AppColors.muted,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    labelMedium: TextStyle(
      fontSize: 12.5,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: AppColors.muted,
    ),
  );

  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.border, width: 1.2),
  );

  return base.copyWith(
    textTheme: text,
    primaryTextTheme: text.apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.field,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: const TextStyle(
        color: AppColors.muted,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      labelStyle: const TextStyle(color: AppColors.muted, fontSize: 14),
      floatingLabelStyle: const TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
      border: border,
      enabledBorder: border,
      disabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
      errorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.red, width: 1.2),
      ),
      focusedErrorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.red, width: 1.6),
      ),
      errorStyle: const TextStyle(fontSize: 12.5, color: AppColors.red),
      prefixIconColor: AppColors.muted,
      suffixIconColor: AppColors.muted,
      prefixIconConstraints: const BoxConstraints(minWidth: 46),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        backgroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        side: const BorderSide(color: AppColors.border, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: text.bodyMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 13.5,
        height: 1.4,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: const EdgeInsets.all(18),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      side: const BorderSide(color: AppColors.border, width: 1.4),
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.primary
            : Colors.white,
      ),
      checkColor: const WidgetStatePropertyAll(Colors.white),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: const WidgetStatePropertyAll(8),
      radius: const Radius.circular(8),
      thumbColor: WidgetStatePropertyAll(
        AppColors.muted.withValues(alpha: 0.35),
      ),
      crossAxisMargin: 2,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: const TextStyle(color: Colors.white, fontSize: 12),
      waitDuration: const Duration(milliseconds: 400),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.primary,
      selectionColor: Color(0x33C1121F),
      selectionHandleColor: AppColors.primary,
    ),
  );
}

/// Dekorasi standar untuk dropdown / input kustom.
InputDecoration appSelectDecoration({String? hintText}) {
  return InputDecoration(
    hintText: hintText,
    filled: true,
    fillColor: AppColors.field,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border, width: 1.2),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border, width: 1.2),
    ),
  );
}
