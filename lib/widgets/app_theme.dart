
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Design tokens - single source of truth for the whole app.
/// No colour or size literals should appear in screens.
abstract final class AppPalette {
  // Light
  static const background = Color(0xFFF6F7F9);
  static const surface = Color(0xFFFFFFFF);
  static const surface2 = Color(0xFFF9FAFB);
  static const line = Color(0xFFE4E7EC);
  static const foreground = Color(0xFF101828);
  static const muted = Color(0xFF667085);
  static const accent = Color(0xFF2457E6);
  static const accentSoft = Color(0xFFEAF0FF);
  static const success = Color(0xFF12B76A);
  static const warning = Color(0xFFF79009);
  static const danger = Color(0xFFD92D20);
  static const onAccent = Color(0xFFFFFFFF);

  // Dark
  static const backgroundDark = Color(0xFF0E1116);
  static const surfaceDark = Color(0xFF171B22);
  static const surface2Dark = Color(0xFF1D222B);
  static const lineDark = Color(0xFF272C35);
  static const foregroundDark = Color(0xFFF2F4F7);
  static const mutedDark = Color(0xFF98A2B3);
  static const accentDark = Color(0xFF6B8CFF);
  static const accentSoftDark = Color(0xFF1B2540);
  static const successDark = Color(0xFF32D583);
  static const warningDark = Color(0xFFFDB022);
  static const dangerDark = Color(0xFFF97066);
  static const onAccentDark = Color(0xFF0E1116);
}

abstract final class AppSpace {
  static const double x4 = 4;
  static const double x8 = 8;
  static const double x12 = 12;
  static const double x16 = 16;
  static const double x24 = 24;
  static const double x32 = 32;
  static const double screen = 16;
  static const double gap = 12;
  static const double maxContentWidth = 520;
  static const double twoColumnBreak = 720;
}

abstract final class AppRadius {
  static const double card = 16;
  static const double control = 12;
  static const double chip = 999;
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(card));
  static const BorderRadius controlRadius = BorderRadius.all(Radius.circular(control));
}

abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static Duration duration(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return reduce ? Duration.zero : fast;
  }
}

class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color surface;
  final Color surface2;
  final Color line;
  final Color text;
  final Color muted;
  final Color accent;
  final Color accentSoft;
  final Color success;
  final Color warning;
  final Color danger;
  final Color onAccent;

  const AppColors({
    required this.background,
    required this.surface,
    required this.surface2,
    required this.line,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onAccent,
  });

  static const light = AppColors(
    background: AppPalette.background,
    surface: AppPalette.surface,
    surface2: AppPalette.surface2,
    line: AppPalette.line,
    text: AppPalette.foreground,
    muted: AppPalette.muted,
    accent: AppPalette.accent,
    accentSoft: AppPalette.accentSoft,
    success: AppPalette.success,
    warning: AppPalette.warning,
    danger: AppPalette.danger,
    onAccent: AppPalette.onAccent,
  );

  static const dark = AppColors(
    background: AppPalette.backgroundDark,
    surface: AppPalette.surfaceDark,
    surface2: AppPalette.surface2Dark,
    line: AppPalette.lineDark,
    text: AppPalette.foregroundDark,
    muted: AppPalette.mutedDark,
    accent: AppPalette.accentDark,
    accentSoft: AppPalette.accentSoftDark,
    success: AppPalette.successDark,
    warning: AppPalette.warningDark,
    danger: AppPalette.dangerDark,
    onAccent: AppPalette.onAccentDark,
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surface2,
    Color? line,
    Color? text,
    Color? muted,
    Color? accent,
    Color? accentSoft,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onAccent,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surface2: surface2 ?? this.surface2,
      line: line ?? this.line,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      line: Color.lerp(line, other.line, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get textTheme => Theme.of(this).textTheme;
}

final NumberFormat _inrFormat = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '\u20B9',
  decimalDigits: 2,
);

String formatInr(double value) => _inrFormat.format(value);

String formatPlainNumber(double value, {int decimals = 2}) {
  final f = NumberFormat.decimalPattern('en_IN')
    ..minimumFractionDigits = 0
    ..maximumFractionDigits = decimals;
  return f.format(value);
}

ThemeData buildLightTheme() => _buildTheme(Brightness.light, AppColors.light);
ThemeData buildDarkTheme() => _buildTheme(Brightness.dark, AppColors.dark);

ThemeData _buildTheme(Brightness brightness, AppColors c) {
  final isLight = brightness == Brightness.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    secondary: c.accent,
    onSecondary: c.onAccent,
    error: c.danger,
    onError: c.onAccent,
    surface: c.surface,
    onSurface: c.text,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: c.background,
    colorScheme: scheme,
    extensions: [c],
    dividerColor: c.line,
    splashFactory: InkSparkle.splashFactory,
  );

  TextStyle t({
    required double size,
    required FontWeight weight,
    required Color color,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Inter',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  final textTheme = TextTheme(
    displaySmall: t(size: 28, weight: FontWeight.w700, color: c.text, height: 1.2),
    titleLarge: t(size: 20, weight: FontWeight.w600, color: c.text, height: 1.3),
    titleMedium: t(size: 16, weight: FontWeight.w600, color: c.text, height: 1.4),
    bodyMedium: t(size: 14, weight: FontWeight.w400, color: c.text, height: 1.5),
    bodySmall: t(size: 12, weight: FontWeight.w400, color: c.muted, height: 1.4),
    labelSmall: t(size: 12, weight: FontWeight.w500, color: c.muted, height: 1.3, letterSpacing: 0.4),
  );

  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.text,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardRadius,
        side: BorderSide(color: c.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      labelStyle: t(size: 13, weight: FontWeight.w400, color: c.muted),
      hintStyle: t(size: 13, weight: FontWeight.w400, color: c.muted),
      errorStyle: t(size: 12, weight: FontWeight.w400, color: c.danger),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: AppRadius.controlRadius,
        borderSide: BorderSide(color: c.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.controlRadius,
        borderSide: BorderSide(color: c.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.controlRadius,
        borderSide: BorderSide(color: c.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.controlRadius,
        borderSide: BorderSide(color: c.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadius.controlRadius,
        borderSide: BorderSide(color: c.danger, width: 1.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        disabledBackgroundColor: c.line,
        disabledForegroundColor: c.muted,
        minimumSize: const Size.fromHeight(52),
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.controlRadius),
        textStyle: t(size: 16, weight: FontWeight.w600, color: c.onAccent),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.text,
        minimumSize: const Size(48, 48),
        side: BorderSide(color: c.line),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.controlRadius),
        textStyle: t(size: 14, weight: FontWeight.w600, color: c.text),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accent,
        minimumSize: const Size(48, 48),
        textStyle: t(size: 14, weight: FontWeight.w600, color: c.accent),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.controlRadius),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onAccent : c.muted),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : c.line),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : c.line),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: c.surface,
      selectedItemColor: c.accent,
      unselectedItemColor: c.muted,
      selectedLabelStyle: t(size: 12, weight: FontWeight.w600, color: c.accent),
      unselectedLabelStyle: t(size: 12, weight: FontWeight.w500, color: c.muted),
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: isLight ? c.text : c.surface2,
      contentTextStyle: t(size: 14, weight: FontWeight.w400, color: isLight ? c.surface : c.text),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.controlRadius),
    ),
  );
}
