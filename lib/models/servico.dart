/// Modelo de domínio para um serviço oferecido por uma barbearia, lido
/// diretamente de `.from('servicos')` (SELECT público, RLS permite `anon` —
/// ver `docs/FLUTTER_HANDOFF.md` §3.1). `preco`/`duracaoMinutos` só servem
/// para exibição e para montar a grade de horários no app: o `valor_pago`
/// de um agendamento é sempre recalculado no servidor a partir deste
/// catálogo, nunca enviado pelo app como parâmetro.
class Servico {
  const Servico({
    required this.id,
    required this.nome,
    required this.preco,
    required this.duracaoMinutos,
  });

  final String id;
  final String nome;
  final double preco;
  final int duracaoMinutos;

  factory Servico.fromMap(Map<String, dynamic> map) {
    return Servico(
      id: map['id'] as String,
      nome: map['nome_servico'] as String,
      preco: (map['preco'] as num).toDouble(),
      duracaoMinutos: (map['duracao_minutos'] as num?)?.toInt() ?? 30,
    );
  }
}
