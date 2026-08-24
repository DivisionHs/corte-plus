import 'package:flutter/material.dart';

/// Envolve o conteúdo de uma tela do fluxo público de agendamento com um
/// limite de largura para desktop/Chrome (o app é pensado mobile-first,
/// mas roda também em janela larga de navegador/desktop).
///
/// Uso: `ResponsiveBookingScaffold(child: ...)` no lugar do `body` direto
/// de um `Scaffold`.
class ResponsiveBookingScaffold extends StatelessWidget {
  const ResponsiveBookingScaffold({
    super.key,
    required this.child,
    this.maxWidth = 512,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: padding == null ? child : Padding(padding: padding!, child: child),
      ),
    );
  }
}
