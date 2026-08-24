import 'package:flutter/material.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/design_tokens.dart';

/// Container com a aparência de `.glass-card` (`buzz-metrics/src/index.css`):
/// superfície + borda sutil, tematizado via [DesignTokens].
///
/// **Decisão de performance**: `.glass-card` no CSS usa `backdrop-filter:
/// blur(12px)` sobre um fundo semi-transparente. Em Flutter,
/// `BackdropFilter` força um novo `saveLayer`/composição por frame para
/// cada instância — como cards deste tipo tendem a aparecer em lista
/// (histórico de agendamentos, grade de serviços) e o fundo do app já é
/// escuro e praticamente sólido (sem imagem/conteúdo visível atrás para o
/// blur revelar), o custo do blur real não se paga: usamos [glassCardColor]
/// (`--card`, opaco) + borda, sem `BackdropFilter`. Se uma tela específica
/// precisar do efeito de vidro de verdade (ex. algo sobreposto a uma
/// imagem), usar `BackdropFilter` localmente ali, não aqui.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius,
    this.glow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;

  /// Se `true`, aplica a sombra de glow dourado (`.glow-gold`).
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<DesignTokens>()!;
    final radius = borderRadius ?? AppRadius.xlRadius;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tokens.glassCardColor,
        border: Border.all(color: tokens.glassCardBorder),
        borderRadius: radius,
        boxShadow: glow ? tokens.glowGold : null,
      ),
      child: child,
    );
  }
}
