import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/design_tokens.dart';
import '../../models/servico.dart';

/// Card de serviço selecionável, para grid — substitui o
/// `CheckboxListTile` de `service_multi_select.dart` no fluxo de criação
/// de agendamento. Nome, preço e duração; borda/glow dourados quando
/// selecionado.
class ServiceSelectableCard extends StatelessWidget {
  const ServiceSelectableCard({
    super.key,
    required this.servico,
    required this.selected,
    required this.onTap,
  });

  final Servico servico;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<DesignTokens>()!;
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgRadius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: selected ? AppColors.surfaceHover : tokens.glassCardColor,
            borderRadius: AppRadius.lgRadius,
            border: Border.all(
              color: selected ? AppColors.gold : tokens.glassCardBorder,
              width: selected ? 1.5 : 1,
            ),
            boxShadow: selected ? tokens.glowGold : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      servico.nome,
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 150),
                    opacity: selected ? 1 : 0,
                    child: const Icon(
                      Icons.check_circle,
                      color: AppColors.gold,
                      size: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${currency.format(servico.preco)} • ${servico.duracaoMinutos} min',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
