import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../models/servico.dart';

/// Seleção múltipla (toggle) de serviços — usada no formulário de criação
/// de agendamento. Total e duração são recalculados pelo chamador a partir
/// de [selectedIds], em tempo real a cada toggle.
class ServiceMultiSelect extends StatelessWidget {
  const ServiceMultiSelect({
    super.key,
    required this.servicos,
    required this.selectedIds,
    required this.onToggle,
  });

  final List<Servico> servicos;
  final Set<String> selectedIds;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return Column(
      children: servicos.map((servico) {
        final selected = selectedIds.contains(servico.id);
        return CheckboxListTile(
          value: selected,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (_) => onToggle(servico.id),
          title: Text(servico.nome),
          subtitle: Text(
            '${currency.format(servico.preco)} • ${servico.duracaoMinutos} min',
          ),
        );
      }).toList(),
    );
  }
}
