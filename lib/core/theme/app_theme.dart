import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';
import 'design_tokens.dart';

/// `ThemeData` final do redesign visual do Corte+ (Fase 2).
///
/// `ColorScheme.dark(...)` é construído manualmente (nunca `fromSeed`) a
/// partir dos tokens confirmados em `buzz-metrics/src/index.css`, para não
/// deixar o Material derivar tons que não existem no design original.
class AppTheme {
  const AppTheme._();

  static final ColorScheme _colorScheme = const ColorScheme.dark(
    brightness: Brightness.dark,
    primary: AppColors.gold,
    onPrimary: AppColors.onGold,
    primaryContainer: AppColors.goldDim,
    onPrimaryContainer: AppColors.textPrimary,
    secondary: AppColors.surfaceHover,
    onSecondary: AppColors.textPrimary,
    tertiary: AppColors.goldGlow,
    onTertiary: AppColors.onGold,
    error: AppColors.error,
    onError: AppColors.errorForeground,
    surface: AppColors.card,
    onSurface: AppColors.textPrimary,
    surfaceContainerHighest: AppColors.surfaceHover,
    onSurfaceVariant: AppColors.textMuted,
    outline: AppColors.border,
    outlineVariant: AppColors.border,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: AppColors.textPrimary,
    onInverseSurface: AppColors.background,
    inversePrimary: AppColors.goldDim,
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: _colorScheme,
    textTheme: AppTextStyles.textTheme,
    fontFamily: AppTextStyles.bodyFontFamily,
    splashFactory: InkSparkle.splashFactory,
    extensions: const [DesignTokens.dark],

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: AppTextStyles.displayFontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 20,
        color: AppColors.textPrimary,
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.onGold,
        disabledBackgroundColor: AppColors.surfaceHover,
        disabledForegroundColor: AppColors.textMuted,
        textStyle: const TextStyle(
          fontFamily: AppTextStyles.bodyFontFamily,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smRadius),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.gold,
        disabledForegroundColor: AppColors.textMuted,
        side: const BorderSide(color: AppColors.gold),
        textStyle: const TextStyle(
          fontFamily: AppTextStyles.bodyFontFamily,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smRadius),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.gold,
        disabledForegroundColor: AppColors.textMuted,
        textStyle: const TextStyle(
          fontFamily: AppTextStyles.bodyFontFamily,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smRadius),
      ),
    ),

    iconTheme: const IconThemeData(color: AppColors.textPrimary),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      labelStyle: const TextStyle(color: AppColors.textMuted),
      hintStyle: const TextStyle(color: AppColors.textMuted),
      errorStyle: const TextStyle(color: AppColors.error),
      border: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(color: AppColors.gold, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(color: AppColors.border),
      ),
    ),

    cardTheme: CardThemeData(
      color: AppColors.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.xlRadius,
        side: const BorderSide(color: AppColors.border),
      ),
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.xlRadius,
        side: const BorderSide(color: AppColors.border),
      ),
      titleTextStyle: TextStyle(
        fontFamily: AppTextStyles.displayFontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 20,
        color: AppColors.textPrimary,
      ),
      contentTextStyle: const TextStyle(
        fontFamily: AppTextStyles.bodyFontFamily,
        fontSize: 14,
        color: AppColors.textPrimary,
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.surface,
      contentTextStyle: const TextStyle(
        fontFamily: AppTextStyles.bodyFontFamily,
        color: AppColors.textPrimary,
      ),
      actionTextColor: AppColors.gold,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
    ),

    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),

    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.gold;
        return Colors.transparent;
      }),
      checkColor: const WidgetStatePropertyAll(AppColors.onGold),
      side: const BorderSide(color: AppColors.border, width: 1.5),
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.gold;
        return AppColors.textMuted;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.goldDim;
        return AppColors.surfaceHover;
      }),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),

    datePickerTheme: DatePickerThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: AppColors.surface,
      headerForegroundColor: AppColors.textPrimary,
      weekdayStyle: const TextStyle(
        fontFamily: AppTextStyles.bodyFontFamily,
        color: AppColors.textMuted,
      ),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return AppColors.textMuted;
        if (states.contains(WidgetState.selected)) return AppColors.onGold;
        return AppColors.textPrimary;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.gold;
        return null;
      }),
      todayForegroundColor: const WidgetStatePropertyAll(AppColors.gold),
      todayBorder: const BorderSide(color: AppColors.gold),
      yearForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.onGold;
        return AppColors.textPrimary;
      }),
      yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.gold;
        return null;
      }),
      rangePickerBackgroundColor: AppColors.card,
      rangePickerHeaderBackgroundColor: AppColors.surface,
      rangePickerHeaderForegroundColor: AppColors.textPrimary,
      dividerColor: AppColors.border,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.xlRadius),
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
    ),
  );
}
