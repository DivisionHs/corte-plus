import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/design_tokens.dart';

/// Status possíveis de `atendimentos.status` (texto livre, sem
/// CHECK/enum no banco — ver `corte-plus-automation/docs/DATA_MODEL.md`
/// §"status"). `"concluido"` e `"realizado"` são sinônimos na aplicação
/// (mesmo tratamento dado no frontend web) e mapeiam para o mesmo
/// [BookingStatus.concluido] aqui.
enum BookingStatus { pendente, concluido, cancelado, desconhecido }

/// Converte o valor bruto (nullable) de `atendimentos.status` para
/// [BookingStatus], sem diferenciar `concluido`/`realizado`.
BookingStatus bookingStatusFromRaw(String? raw) {
  switch (raw) {
    case 'pendente':
      return BookingStatus.pendente;
    case 'concluido':
    case 'realizado':
      return BookingStatus.concluido;
    case 'cancelado':
      return BookingStatus.cancelado;
    default:
      return BookingStatus.desconhecido;
  }
}

/// Badge de status de agendamento — cor derivada dos tokens de design,
/// nunca hardcoded fora deste widget.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  /// Constrói a partir do valor bruto de `atendimentos.status`
  /// (`BookingDetail.status`), sem exigir que o chamador conheça o
  /// mapeamento de sinônimos.
  factory StatusBadge.fromRaw(String? raw) {
    return StatusBadge(status: bookingStatusFromRaw(raw));
  }

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<DesignTokens>()!;
    final (color, label) = switch (status) {
      BookingStatus.pendente => (AppColors.gold, 'Pendente'),
      BookingStatus.concluido => (tokens.success, 'Concluído'),
      BookingStatus.cancelado => (AppColors.error, 'Cancelado'),
      BookingStatus.desconhecido => (AppColors.textMuted, '—'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
        borderRadius: AppRadius.fullRadius,
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}
