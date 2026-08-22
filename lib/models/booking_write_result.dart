/// `motivo` retornado pelas RPCs de mutação sobre agendamento existente
/// (`cancel_own_booking`, e futuramente `reschedule_own_booking`/
/// `swap_own_booking_service`/`add_service_to_own_booking`, fora de escopo
/// nesta tarefa). O backend restringe o valor a `'ok' | 'conflito_horario'
/// | 'nao_permitido'` — [desconhecido] é só uma rede de segurança do lado
/// do app para nunca crashar caso o backend um dia devolva algo fora desse
/// conjunto; é tratado como o caso genérico (mesmo texto de
/// `nao_permitido`).
enum WriteMotivo { ok, conflitoHorario, naoPermitido, desconhecido }

WriteMotivo parseWriteMotivo(String? raw) {
  switch (raw) {
    case 'ok':
      return WriteMotivo.ok;
    case 'conflito_horario':
      return WriteMotivo.conflitoHorario;
    case 'nao_permitido':
      return WriteMotivo.naoPermitido;
    default:
      return WriteMotivo.desconhecido;
  }
}

/// Retorno de `cancel_own_booking(_barbearia_id, _id, _whatsapp,
/// _codigo_gestao)`: `TABLE(sucesso boolean, motivo text)`.
class CancelBookingResult {
  const CancelBookingResult({required this.sucesso, required this.motivo});

  final bool sucesso;
  final WriteMotivo motivo;

  factory CancelBookingResult.fromMap(Map<String, dynamic> map) {
    return CancelBookingResult(
      sucesso: map['sucesso'] as bool? ?? false,
      motivo: parseWriteMotivo(map['motivo'] as String?),
    );
  }
}
