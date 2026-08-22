/// Retorno de `locate_own_bookings(_barbearia_id, _whatsapp)`.
///
/// Desenho deliberado de privacidade (ver `docs/FLUTTER_HANDOFF.md` §3.2 e
/// `SECURITY_REMEDIATION_PLAN.md` §1.5.3-1.5.4, Opção B): a RPC **não**
/// retorna nome, valor, serviço nem `id` — só estes três campos. Nunca
/// adicionar campos além destes três a este modelo sem confirmar antes com
/// `db-agent` que a RPC de fato passou a devolvê-los.
class BookingLocateResult {
  const BookingLocateResult({
    required this.pendenteCount,
    required this.proximaData,
    required this.temHistorico,
  });

  final int pendenteCount;
  final DateTime? proximaData;
  final bool temHistorico;

  factory BookingLocateResult.fromMap(Map<String, dynamic> map) {
    final proximaDataRaw = map['proxima_data'] as String?;
    return BookingLocateResult(
      pendenteCount: (map['pendente_count'] as num?)?.toInt() ?? 0,
      proximaData: proximaDataRaw != null
          ? DateTime.tryParse(proximaDataRaw)
          : null,
      temHistorico: map['tem_historico'] as bool? ?? false,
    );
  }

  static const vazio = BookingLocateResult(
    pendenteCount: 0,
    proximaData: null,
    temHistorico: false,
  );
}
