import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Gradientes do redesign visual do Corte+ (Fase 2).
///
/// Réplica de `.gold-gradient` / `.gold-text` em
/// `buzz-metrics/src/index.css`: `linear-gradient(135deg, gold 0%, glow
/// 100%)`. Em CSS, 0° aponta para cima e o ângulo cresce em sentido
/// horário — 135° corresponde à diagonal de `topLeft` para `bottomRight`.
class AppGradients {
  const AppGradients._();

  static const LinearGradient gold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.gold, AppColors.goldGlow],
  );
}
