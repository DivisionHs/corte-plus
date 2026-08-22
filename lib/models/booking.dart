/// Uma linha do retorno de `create_public_booking` — a RPC devolve uma
/// linha por serviço agendado, todas compartilhando o mesmo
/// `codigo_gestao` (ver `20260820120300_booking_write_rpcs.sql`). É a
/// única forma de gerenciar o agendamento depois de criado — não há
/// recuperação self-service caso se perca.
class BookingCreatedItem {
  const BookingCreatedItem({
    required this.atendimentoId,
    required this.servicoNome,
    required this.valorPago,
    required this.horaInicio,
    required this.codigoGestao,
  });

  final String atendimentoId;
  final String servicoNome;
  final double valorPago;

  /// Formato `HH:mm:ss`.
  final String horaInicio;
  final String codigoGestao;

  factory BookingCreatedItem.fromMap(Map<String, dynamic> map) {
    return BookingCreatedItem(
      atendimentoId: map['atendimento_id'] as String,
      servicoNome: map['servico_nome'] as String,
      valorPago: (map['valor_pago'] as num).toDouble(),
      horaInicio: map['hora_inicio'] as String,
      codigoGestao: map['codigo_gestao'] as String,
    );
  }
}
