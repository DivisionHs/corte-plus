import 'package:flutter/material.dart';

/// Botão secundário com contorno dourado — usa o `OutlinedButtonTheme`
/// global (`AppTheme.dark`), só adiciona ícone opcional e largura total.
class GoldOutlineButton extends StatelessWidget {
  const GoldOutlineButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = icon == null
        ? OutlinedButton(onPressed: onPressed, child: Text(label))
        : OutlinedButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: 18),
            label: Text(label),
          );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
