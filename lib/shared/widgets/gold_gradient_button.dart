import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/design_tokens.dart';

/// Botão primário com o gradiente dourado 135° (`.gold-gradient`), com
/// estado de carregamento e desabilitado. `ButtonStyle.backgroundColor` só
/// aceita uma cor sólida, então o gradiente é aplicado via `Ink`/
/// `Container` decorado, com `InkWell` por cima para o feedback de toque.
class GoldGradientButton extends StatelessWidget {
  const GoldGradientButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<DesignTokens>()!;
    final disabled = onPressed == null || isLoading;

    final content = isLoading
        ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.onGold,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: AppColors.onGold),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.onGold,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          );

    final button = Ink(
      decoration: BoxDecoration(
        gradient: disabled ? null : tokens.goldGradient,
        color: disabled ? AppColors.surfaceHover : null,
        borderRadius: AppRadius.smRadius,
      ),
      child: InkWell(
        borderRadius: AppRadius.smRadius,
        onTap: disabled ? null : onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          child: Center(widthFactor: expanded ? null : 1, child: content),
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
