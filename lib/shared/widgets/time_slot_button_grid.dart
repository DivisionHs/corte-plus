import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/design_tokens.dart';

/// Grade de horários com botões retangulares — substitui os `ChoiceChip`
/// da antiga `TimeSlotGrid` (`features/public_booking/presentation/widgets/
/// time_slot_grid.dart`, removida). [busySlots] fica desabilitado, nunca
/// selecionável; mesmo contrato de dados do widget anterior.
class TimeSlotButtonGrid extends StatelessWidget {
  const TimeSlotButtonGrid({
    super.key,
    required this.slots,
    required this.busySlots,
    required this.selected,
    required this.onSelect,
  });

  final List<String> slots;
  final Set<String> busySlots;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return const Text(
        'Nenhum horário disponível para esta data.',
        style: TextStyle(color: AppColors.textMuted),
      );
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: slots.map((slot) {
        final busy = busySlots.contains(slot);
        final isSelected = slot == selected;
        return TimeSlotButton(
          slot: slot,
          busy: busy,
          selected: isSelected,
          onTap: busy ? null : () => onSelect(slot),
        );
      }).toList(),
    );
  }
}

/// Botão retangular de um único horário — peça de [TimeSlotButtonGrid],
/// exposta publicamente para que testes de widget possam inspecionar
/// [busy]/[selected] diretamente (`tester.widget<TimeSlotButton>(...)`),
/// sem depender de detalhes internos de estilo/decoração.
class TimeSlotButton extends StatelessWidget {
  const TimeSlotButton({
    super.key,
    required this.slot,
    required this.busy,
    required this.selected,
    required this.onTap,
  });

  final String slot;
  final bool busy;
  final bool selected;

  /// `null` quando [busy] — nunca selecionável, igual ao `onSelected: null`
  /// do antigo `ChoiceChip`.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<DesignTokens>()!;

    return SizedBox(
      width: 84,
      height: 40,
      child: Material(
        color: selected ? null : AppColors.surface,
        borderRadius: AppRadius.smRadius,
        child: InkWell(
          borderRadius: AppRadius.smRadius,
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: selected ? tokens.goldGradient : null,
              borderRadius: AppRadius.smRadius,
              border: Border.all(
                color: selected ? Colors.transparent : AppColors.border,
              ),
            ),
            child: Text(
              slot,
              style: TextStyle(
                color: busy
                    ? AppColors.textMuted
                    : (selected ? AppColors.onGold : AppColors.textPrimary),
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                fontSize: 13,
                decoration: busy ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
