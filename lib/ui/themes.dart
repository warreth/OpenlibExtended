// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:google_fonts/google_fonts.dart';

/// Shared editorial palette for OpenlibExtended.
///
/// The app reads like a quietly printed catalogue: warm paper surfaces, ink
/// type, and a single stamp-red accent. Light and dark each carry their own
/// accessible red so the accent works as both text and a filled control.
class AppColors {
  const AppColors._();

  // Light.
  static const Color paper = Color(0xFFFAF8F3);
  static const Color card = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF1C1B19);
  static const Color inkMuted = Color(0xFF5E5A54);
  static const Color stampRed = Color(0xFFBB0A0A);
  static const Color rule = Color(0xFF8A8479);
  static const Color softRule = Color(0xFFDDD7CC);
  static const Color softFill = Color(0xFFF2EEE6);

  // Dark.
  static const Color night = Color(0xFF11100F);
  static const Color nightCard = Color(0xFF1B1A18);
  static const Color nightRaised = Color(0xFF22201D);
  static const Color nightInk = Color(0xFFF1EEE8);
  static const Color nightInkMuted = Color(0xFFC9C5BD);
  static const Color coral = Color(0xFFFF6B63);
  static const Color nightOnCoral = Color(0xFF220706);
  static const Color nightRule = Color(0xFF8E8A82);
  static const Color nightSoftRule = Color(0xFF3B3833);

  // Status tones. Each clears 4.5:1 against its theme surface.
  static const Color successLight = Color(0xFF1D6B3E);
  static const Color successDark = Color(0xFF7DD69A);
  static const Color warningLight = Color(0xFF8A4B00);
  static const Color warningDark = Color(0xFFFFB95C);
  static const Color infoLight = Color(0xFF1D4F91);
  static const Color infoDark = Color(0xFF88B8FF);
}

final secondaryColor = AppColors.stampRed;

extension AppThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get successColor =>
      isDark ? AppColors.successDark : AppColors.successLight;
  Color get warningColor =>
      isDark ? AppColors.warningDark : AppColors.warningLight;
  Color get infoColor => isDark ? AppColors.infoDark : AppColors.infoLight;
}

TextTheme _textTheme(Color ink, Color muted) {
  const family = 'Nunito';
  TextStyle base({
    required double size,
    FontWeight weight = FontWeight.w400,
    double height = 1.35,
    double letterSpacing = 0,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? ink,
    );
  }

  return TextTheme(
    displayLarge: base(
        size: 24, weight: FontWeight.w800, height: 1.2, letterSpacing: -0.4),
    displayMedium: base(size: 13.5, weight: FontWeight.w700, height: 1.25),
    displaySmall: base(size: 20, weight: FontWeight.w800),
    headlineLarge: base(
        size: 28, weight: FontWeight.w800, height: 1.18, letterSpacing: -0.5),
    headlineMedium:
        base(size: 15, weight: FontWeight.w600, height: 1.3, color: muted),
    headlineSmall: base(size: 18, weight: FontWeight.w700, height: 1.25),
    titleLarge: base(size: 20, weight: FontWeight.w700, height: 1.25),
    titleMedium: base(size: 16, weight: FontWeight.w700, height: 1.3),
    titleSmall: base(size: 14, weight: FontWeight.w700, height: 1.3),
    bodyLarge: base(size: 15, height: 1.45),
    bodyMedium: base(size: 14, height: 1.45),
    bodySmall: base(size: 12, height: 1.4, color: muted),
    labelLarge: base(size: 14, weight: FontWeight.w700, height: 1.2),
    labelMedium: base(size: 12, weight: FontWeight.w700, height: 1.2),
    labelSmall: base(size: 11, weight: FontWeight.w700, height: 1.2),
  );
}

ThemeData _buildTheme({
  required Brightness brightness,
  required ColorScheme colorScheme,
  required Color scaffoldBackground,
  required Color inputFill,
}) {
  final isDark = brightness == Brightness.dark;
  final ink = colorScheme.onSurface;
  final muted = colorScheme.onSurfaceVariant;
  final accent = colorScheme.secondary;
  final onAccent = colorScheme.onSecondary;
  final textTheme = _textTheme(ink, muted);
  final radius = BorderRadius.circular(14);
  final mediumRadius = BorderRadius.circular(16);

  OutlineInputBorder outline(Color color, [double width = 1.25]) =>
      OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    primaryColor: inputFill,
    scaffoldBackgroundColor: scaffoldBackground,
    canvasColor: colorScheme.surfaceContainerLow,
    cardColor: colorScheme.surfaceContainerLow,
    dividerColor: colorScheme.outlineVariant,
    fontFamily: 'Nunito',
    colorScheme: colorScheme,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    splashFactory: InkSparkle.splashFactory,
    focusColor: accent.withValues(alpha: 0.14),
    hoverColor: ink.withValues(alpha: 0.05),
    highlightColor: Colors.transparent,
    splashColor: accent.withValues(alpha: 0.10),
    disabledColor: muted.withValues(alpha: 0.55),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: accent,
      selectionColor: accent.withValues(alpha: isDark ? 0.42 : 0.24),
      selectionHandleColor: accent,
    ),
    iconTheme: IconThemeData(color: ink, size: 22),
    primaryIconTheme: IconThemeData(color: ink, size: 22),
    appBarTheme: AppBarTheme(
      backgroundColor: scaffoldBackground,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 60,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: IconThemeData(color: ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: inputFill,
      isDense: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      labelStyle: TextStyle(
        color: muted,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      floatingLabelStyle: TextStyle(
        color: accent,
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
      hintStyle: TextStyle(
        color: muted,
        fontWeight: FontWeight.w500,
        fontSize: 14,
      ),
      helperStyle: TextStyle(color: muted, fontSize: 12, height: 1.35),
      errorStyle: TextStyle(color: colorScheme.error, fontSize: 12),
      prefixIconColor: muted,
      suffixIconColor: muted,
      border: outline(colorScheme.outline),
      enabledBorder: outline(colorScheme.outline),
      focusedBorder: outline(accent, 2),
      errorBorder: outline(colorScheme.error),
      focusedErrorBorder: outline(colorScheme.error, 2),
      disabledBorder: outline(colorScheme.outlineVariant),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: onAccent,
        disabledBackgroundColor: colorScheme.surfaceContainerHighest,
        disabledForegroundColor: muted,
        elevation: 0,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        textStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: onAccent,
        disabledBackgroundColor: colorScheme.surfaceContainerHighest,
        disabledForegroundColor: muted,
        elevation: 0,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        textStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: accent,
        disabledForegroundColor: muted.withValues(alpha: 0.6),
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        textStyle: textTheme.labelLarge,
        side: BorderSide(color: accent, width: 1.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent,
        disabledForegroundColor: muted.withValues(alpha: 0.6),
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        textStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.all(10),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colorScheme.surfaceContainerLow,
      selectedColor: isDark ? const Color(0xFF3C1715) : const Color(0xFFF6E2E0),
      disabledColor: colorScheme.surfaceContainerHighest,
      labelStyle: textTheme.labelMedium?.copyWith(color: ink),
      secondaryLabelStyle: textTheme.labelMedium?.copyWith(
        color: isDark ? const Color(0xFFFFDAD6) : const Color(0xFF6A0A0A),
      ),
      checkmarkColor: accent,
      side: BorderSide(color: colorScheme.outline, width: 1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      labelPadding: const EdgeInsets.symmetric(horizontal: 2),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      pressElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: mediumRadius,
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: muted),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colorScheme.surfaceContainerLow,
      modalBackgroundColor: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      showDragHandle: true,
      dragHandleColor: colorScheme.outline,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colorScheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      textStyle: textTheme.bodyMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 1,
      space: 1,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: muted,
      textColor: ink,
      titleTextStyle:
          textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      subtitleTextStyle: textTheme.bodySmall,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      minVerticalPadding: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return muted.withValues(alpha: 0.55);
        }
        if (states.contains(WidgetState.selected)) return onAccent;
        return colorScheme.outline;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colorScheme.surfaceContainerHighest;
        }
        if (states.contains(WidgetState.selected)) return accent;
        return colorScheme.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return accent;
        return colorScheme.outline;
      }),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: accent,
      inactiveTrackColor: colorScheme.outlineVariant,
      thumbColor: accent,
      overlayColor: accent.withValues(alpha: 0.14),
      valueIndicatorColor: colorScheme.onSurface,
      valueIndicatorTextStyle: TextStyle(
        color: colorScheme.surface,
        fontWeight: FontWeight.w700,
      ),
      trackHeight: 4,
      showValueIndicator: ShowValueIndicator.onDrag,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: accent,
      linearTrackColor: colorScheme.surfaceContainerHighest,
      circularTrackColor: colorScheme.surfaceContainerHighest,
      strokeCap: StrokeCap.round,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colorScheme.inverseSurface,
      contentTextStyle: TextStyle(
        color: colorScheme.onInverseSurface,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      actionTextColor: colorScheme.inversePrimary,
      closeIconColor: colorScheme.onInverseSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: TextStyle(
        color: colorScheme.onInverseSurface,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor:
            WidgetStatePropertyAll(colorScheme.surfaceContainerLow),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(2),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    ),
  );
}

final ThemeData lightTheme = _buildTheme(
  brightness: Brightness.light,
  scaffoldBackground: AppColors.paper,
  inputFill: AppColors.card,
  colorScheme: const ColorScheme.light(
    primary: Color(0xFFFFFFFF),
    onPrimary: AppColors.ink,
    primaryContainer: Color(0xFFF2EEE6),
    onPrimaryContainer: AppColors.ink,
    secondary: AppColors.stampRed,
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFF6E2E0),
    onSecondaryContainer: Color(0xFF6A0A0A),
    tertiary: AppColors.ink,
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: AppColors.card,
    onTertiaryContainer: AppColors.ink,
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: AppColors.paper,
    onSurface: AppColors.ink,
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: AppColors.card,
    surfaceContainer: AppColors.softFill,
    surfaceContainerHigh: Color(0xFFEAE4D9),
    surfaceContainerHighest: Color(0xFFE3DCD0),
    onSurfaceVariant: AppColors.inkMuted,
    outline: AppColors.rule,
    outlineVariant: AppColors.softRule,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: AppColors.ink,
    onInverseSurface: Color(0xFFFAF8F3),
    inversePrimary: Color(0xFFFFDAD6),
  ),
);

final ThemeData darkTheme = _buildTheme(
  brightness: Brightness.dark,
  scaffoldBackground: AppColors.night,
  inputFill: const Color(0xFF171614),
  colorScheme: const ColorScheme.dark(
    primary: AppColors.nightInk,
    onPrimary: AppColors.ink,
    primaryContainer: Color(0xFF22201D),
    onPrimaryContainer: AppColors.nightInk,
    secondary: AppColors.coral,
    onSecondary: AppColors.nightOnCoral,
    secondaryContainer: Color(0xFF4A1513),
    onSecondaryContainer: Color(0xFFFFDAD6),
    tertiary: AppColors.nightInk,
    onTertiary: AppColors.ink,
    tertiaryContainer: AppColors.nightCard,
    onTertiaryContainer: AppColors.nightInk,
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: AppColors.night,
    onSurface: AppColors.nightInk,
    surfaceContainerLowest: Color(0xFF0B0B0A),
    surfaceContainerLow: Color(0xFF171614),
    surfaceContainer: AppColors.nightCard,
    surfaceContainerHigh: AppColors.nightRaised,
    surfaceContainerHighest: Color(0xFF2B2925),
    onSurfaceVariant: AppColors.nightInkMuted,
    outline: AppColors.nightRule,
    outlineVariant: AppColors.nightSoftRule,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: AppColors.nightInk,
    onInverseSurface: AppColors.night,
    inversePrimary: Color(0xFF8F0E0E),
  ),
);

// Keep the Nunito family name from Google Fonts in one place for callers
// that build text styles outside the theme.
final String appFontFamily = GoogleFonts.nunito().fontFamily ?? 'Nunito';
