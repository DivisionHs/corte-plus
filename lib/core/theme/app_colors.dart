import 'package:flutter/material.dart';

/// Tokens de cor do redesign visual do Corte+ (Fase 2).
///
/// Fonte de verdade: `buzz-metrics/src/index.css` (variáveis HSL em
/// `:root`) — os valores abaixo são a conversão para hex dessas mesmas
/// variáveis, reconfirmada linha a linha na fonte antes de escrever este
/// arquivo. `buzz-metrics/tailwind.config.ts` só referencia essas mesmas
/// variáveis (`hsl(var(--x))`), não introduz nenhum valor novo.
///
/// **Divergência encontrada vs. o valor pré-briefado**: `--success` na
/// fonte primária é `142 71% 45%` → `#21C45D`, não `#21C488` como constava
/// no pedido original. Usamos o valor real da fonte primária.
///
/// **Não usar** `#d4af37` — essa cor só aparece em `index.css` em seletores
/// específicos da área administrativa web (input `time-gold`, switch
/// `gold-switch`), fora do escopo do app Flutter.
class AppColors {
  const AppColors._();

  // --background: 0 0% 4%
  static const Color background = Color(0xFF0A0A0A);

  // --card: 0 0% 7%
  static const Color card = Color(0xFF121212);

  // --surface: 0 0% 9%
  static const Color surface = Color(0xFF171717);

  // --surface-hover / --secondary: 0 0% 12%
  static const Color surfaceHover = Color(0xFF1F1F1F);

  // --muted: 0 0% 14%
  static const Color muted = Color(0xFF242424);

  // --border / --input: 0 0% 16%
  static const Color border = Color(0xFF292929);

  // --foreground: 40 20% 92%
  static const Color textPrimary = Color(0xFFEFECE7);

  // --muted-foreground: 0 0% 55%
  static const Color textMuted = Color(0xFF8C8C8C);

  // --primary / --accent / --gold / --ring: 38 92% 50%
  static const Color gold = Color(0xFFF59F0A);

  // --gold-glow: 38 100% 60%
  static const Color goldGlow = Color(0xFFFFB433);

  // --gold-dim: 38 60% 35%
  static const Color goldDim = Color(0xFF8F660E);

  // --destructive: 0 72% 51%
  static const Color error = Color(0xFFDC2828);

  // --destructive-foreground: 0 0% 98%
  static const Color errorForeground = Color(0xFFFAFAFA);

  // --success: 142 71% 45% (ver divergência no comment do topo do arquivo)
  static const Color success = Color(0xFF21C45D);

  // --info: 210 100% 52%
  static const Color info = Color(0xFF0A85FF);

  /// --primary-foreground: 0 0% 4% (== background, texto sobre botão/gold)
  static const Color onGold = background;
}
