import 'package:flutter/material.dart';

/// Grade de horários de 30 em 30 minutos. [busySlots] vem de
/// `computeBusySlots` (`application/time_slot_calculator.dart`) — slots
/// ocupados ficam desabilitados, nunca selecionáveis.
class TimeSlotGrid extends StatelessWidget {
  const TimeSlotGrid({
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
      return const Text('Nenhum horário disponível para esta data.');
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: slots.map((slot) {
        final busy = busySlots.contains(slot);
        final isSelected = slot == selected;
        return ChoiceChip(
          label: Text(slot),
          selected: isSelected,
          onSelected: busy ? null : (_) => onSelect(slot),
        );
      }).toList(),
    );
  }
}
