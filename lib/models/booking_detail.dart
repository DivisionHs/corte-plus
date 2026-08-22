/// Uma linha do retorno de `get_booking_detail(_barbearia_id, _whatsapp,
/// _codigo_gestao)`. Zero linhas retornadas é deliberadamente
/// indistinguível entre "telefone errado", "código errado" e "combinação
/// inexistente" (ver `docs/FLUTTER_HANDOFF.md` §3.2) — a UI nunca deve
/// tentar diferenciar essas causas.
class BookingDetail {
  const BookingDetail({
    required this.id,
    required this.servicoNome,
    required this.valorPago,
    required this.dataAtendimento,
    required this.horaInicio,
    required this.status,
    required this.nomeCliente,
  });

  final String id;
  final String servicoNome;
  final double valorPago;
  final DateTime dataAtendimento;

  /// Formato `HH:mm:ss`.
  final String horaInicio;
  final String? status;
  final String nomeCliente;

  factory BookingDetail.fromMap(Map<String, dynamic> map) {
    return BookingDetail(
      id: map['id'] as String,
      servicoNome: map['servico_nome'] as String,
      valorPago: (map['valor_pago'] as num).toDouble(),
      dataAtendimento: DateTime.parse(map['data_atendimento'] as String),
      horaInicio: map['hora_inicio'] as String,
      status: map['status'] as String?,
      nomeCliente: map['nome_cliente'] as String,
    );
  }

  BookingDetail copyWithStatus(String status) {
    return BookingDetail(
      id: id,
      servicoNome: servicoNome,
      valorPago: valorPago,
      dataAtendimento: dataAtendimento,
      horaInicio: horaInicio,
      status: status,
      nomeCliente: nomeCliente,
    );
  }
}
