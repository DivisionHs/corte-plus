import 'package:flutter/widgets.dart';

/// Escala de raio de borda do redesign visual do Corte+ (Fase 2).
///
/// `sm` (8px) é o raio padrão de inputs/botões; `lg` (12px) é o `--radius`
/// base de `buzz-metrics/src/index.css` (`0.75rem`); `xl` (16px) é usado em
/// cards maiores.
class AppRadius {
  const AppRadius._();

  static const double sm = 8;
  static const double md = 10;
  static const double lg = 12;
  static const double xl = 16;
  static const double full = 999;

  static final BorderRadius smRadius = BorderRadius.circular(sm);
  static final BorderRadius mdRadius = BorderRadius.circular(md);
  static final BorderRadius lgRadius = BorderRadius.circular(lg);
  static final BorderRadius xlRadius = BorderRadius.circular(xl);
  static final BorderRadius fullRadius = BorderRadius.circular(full);
}
