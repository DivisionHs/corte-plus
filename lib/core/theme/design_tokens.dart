import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_gradients.dart';

/// `ThemeExtension` com os tokens do redesign visual do Corte+ (Fase 2)
/// que não têm um slot direto em `ColorScheme`/`ThemeData`: gradiente
/// dourado, aparência do `glass-card` (réplica de `.glass-card` /
/// `.glow-gold` em `buzz-metrics/src/index.css`) e as superfícies extras
/// (`surface`, `surfaceHover`) e cores de estado (`success`, `info`) que o
/// design system do buzz-metrics define além do `ColorScheme` padrão do
/// Material.
///
/// Acesse via `Theme.of(context).extension<DesignTokens>()!`.
@immutable
class DesignTokens extends ThemeExtension<DesignTokens> {
  const DesignTokens({
    required this.goldGradient,
    required this.glassCardColor,
    required this.glassCardBorder,
    required this.glowGold,
    required this.surface,
    required this.surfaceHover,
    required this.success,
    required this.info,
  });

  /// Gradiente dourado 135° usado em botões/destaques primários.
  final LinearGradient goldGradient;

  /// Cor de fundo do glass-card — réplica de `--card` (`.glass-card`).
  final Color glassCardColor;

  /// Cor de borda do glass-card — réplica de `--border`.
  final Color glassCardBorder;

  /// Sombra de glow dourado — réplica de `.glow-gold`
  /// (`0 0 20px -5px hsl(gold / 0.3)`).
  final List<BoxShadow> glowGold;

  /// Superfície intermediária — réplica de `--surface`.
  final Color surface;

  /// Superfície de hover/estado ativo — réplica de `--surface-hover`.
  final Color surfaceHover;

  /// Cor de sucesso — réplica de `--success`.
  final Color success;

  /// Cor informativa — réplica de `--info`.
  final Color info;

  static const DesignTokens dark = DesignTokens(
    goldGradient: AppGradients.gold,
    glassCardColor: AppColors.card,
    glassCardBorder: AppColors.border,
    glowGold: [
      BoxShadow(
        // gold (#F59F0A) com alpha 0.3, igual a `hsl(var(--gold) / 0.3)`.
        color: Color(0x4DF59F0A),
        blurRadius: 20,
        spreadRadius: -5,
      ),
    ],
    surface: AppColors.surface,
    surfaceHover: AppColors.surfaceHover,
    success: AppColors.success,
    info: AppColors.info,
  );

  @override
  DesignTokens copyWith({
    LinearGradient? goldGradient,
    Color? glassCardColor,
    Color? glassCardBorder,
    List<BoxShadow>? glowGold,
    Color? surface,
    Color? surfaceHover,
    Color? success,
    Color? info,
  }) {
    return DesignTokens(
      goldGradient: goldGradient ?? this.goldGradient,
      glassCardColor: glassCardColor ?? this.glassCardColor,
      glassCardBorder: glassCardBorder ?? this.glassCardBorder,
      glowGold: glowGold ?? this.glowGold,
      surface: surface ?? this.surface,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      success: success ?? this.success,
      info: info ?? this.info,
    );
  }

  @override
  DesignTokens lerp(ThemeExtension<DesignTokens>? other, double t) {
    if (other is! DesignTokens) return this;
    return DesignTokens(
      goldGradient:
          LinearGradient.lerp(goldGradient, other.goldGradient, t) ??
          goldGradient,
      glassCardColor: Color.lerp(glassCardColor, other.glassCardColor, t)!,
      glassCardBorder: Color.lerp(glassCardBorder, other.glassCardBorder, t)!,
      glowGold: t < 0.5 ? glowGold : other.glowGold,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      success: Color.lerp(success, other.success, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}
