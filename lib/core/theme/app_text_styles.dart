import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tipografia do redesign visual do Corte+ (Fase 2).
///
/// Corpo: Outfit. Título/display: Space Grotesk — mesmas famílias de
/// `buzz-metrics/tailwind.config.ts` (`fontFamily.sans` / `fontFamily.display`).
///
/// Os dois arquivos bundled em `assets/fonts/` (`Outfit[wght].ttf`,
/// `SpaceGrotesk[wght].ttf`, baixados sem modificação de
/// `github.com/google/fonts`) são fontes variáveis de eixo único (`wght`)
/// — o repositório oficial não distribui essas duas famílias como `.ttf`
/// estáticos por peso. `pubspec.yaml` mapeia cada `FontWeight` discreto
/// usado abaixo para o mesmo arquivo variável repetido (padrão documentado
/// pelo Flutter para variable fonts), então o valor de `fontWeight` aqui
/// precisa continuar batendo com os pesos declarados lá.
class AppTextStyles {
  const AppTextStyles._();

  static const String bodyFontFamily = 'Outfit';
  static const String displayFontFamily = 'Space Grotesk';

  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: displayFontFamily,
      fontWeight: FontWeight.w700,
      fontSize: 57,
      height: 1.12,
      color: AppColors.textPrimary,
    ),
    displayMedium: TextStyle(
      fontFamily: displayFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 45,
      height: 1.16,
      color: AppColors.textPrimary,
    ),
    displaySmall: TextStyle(
      fontFamily: displayFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 36,
      height: 1.22,
      color: AppColors.textPrimary,
    ),
    headlineLarge: TextStyle(
      fontFamily: displayFontFamily,
      fontWeight: FontWeight.w700,
      fontSize: 32,
      height: 1.25,
      color: AppColors.textPrimary,
    ),
    headlineMedium: TextStyle(
      fontFamily: displayFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 28,
      height: 1.29,
      color: AppColors.textPrimary,
    ),
    headlineSmall: TextStyle(
      fontFamily: displayFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 24,
      height: 1.33,
      color: AppColors.textPrimary,
    ),
    titleLarge: TextStyle(
      fontFamily: displayFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 22,
      height: 1.27,
      color: AppColors.textPrimary,
    ),
    titleMedium: TextStyle(
      fontFamily: bodyFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 16,
      height: 1.5,
      color: AppColors.textPrimary,
    ),
    titleSmall: TextStyle(
      fontFamily: bodyFontFamily,
      fontWeight: FontWeight.w500,
      fontSize: 14,
      height: 1.43,
      color: AppColors.textPrimary,
    ),
    bodyLarge: TextStyle(
      fontFamily: bodyFontFamily,
      fontWeight: FontWeight.w400,
      fontSize: 16,
      height: 1.5,
      color: AppColors.textPrimary,
    ),
    bodyMedium: TextStyle(
      fontFamily: bodyFontFamily,
      fontWeight: FontWeight.w400,
      fontSize: 14,
      height: 1.43,
      color: AppColors.textPrimary,
    ),
    bodySmall: TextStyle(
      fontFamily: bodyFontFamily,
      fontWeight: FontWeight.w400,
      fontSize: 12,
      height: 1.33,
      color: AppColors.textMuted,
    ),
    labelLarge: TextStyle(
      fontFamily: bodyFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 14,
      height: 1.43,
      color: AppColors.textPrimary,
    ),
    labelMedium: TextStyle(
      fontFamily: bodyFontFamily,
      fontWeight: FontWeight.w500,
      fontSize: 12,
      height: 1.33,
      color: AppColors.textPrimary,
    ),
    labelSmall: TextStyle(
      fontFamily: bodyFontFamily,
      fontWeight: FontWeight.w500,
      fontSize: 11,
      height: 1.45,
      color: AppColors.textMuted,
    ),
  );
}
