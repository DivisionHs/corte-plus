/// Mapa "nome do dia em português" (como armazenado em
/// `barbearias.dias_trabalho`) -> `DateTime.weekday` (1 = segunda ... 7 =
/// domingo), espelhando `WEEKDAY_MAP` do frontend React
/// (`buzz-metrics/src/pages/BookingPage.tsx`).
const Map<String, int> diaSemanaParaWeekday = {
  'Domingo': DateTime.sunday,
  'Segunda': DateTime.monday,
  'Terça': DateTime.tuesday,
  'Quarta': DateTime.wednesday,
  'Quinta': DateTime.thursday,
  'Sexta': DateTime.friday,
  'Sábado': DateTime.saturday,
};

/// Modelo de domínio para uma barbearia, lido diretamente de
/// `.from('barbearias')` (SELECT público, RLS permite `anon` — não existe
/// RPC para isso, ver `docs/FLUTTER_HANDOFF.md` §3.1).
class Barbearia {
  const Barbearia({
    required this.id,
    required this.nome,
    required this.slug,
    required this.horarioAbertura,
    required this.horarioFechamento,
    required this.diasTrabalho,
    required this.diasFolga,
  });

  final String id;
  final String nome;
  final String? slug;

  /// Formato `HH:mm:ss` (tipo `time` do Postgres).
  final String horarioAbertura;
  final String horarioFechamento;

  /// Dias da semana em que a barbearia atende, já convertidos para
  /// `DateTime.weekday` (1 = segunda ... 7 = domingo).
  final Set<int> diasTrabalho;

  /// Datas específicas de folga, no formato `yyyy-MM-dd`.
  final Set<String> diasFolga;

  factory Barbearia.fromMap(Map<String, dynamic> map) {
    return Barbearia(
      id: map['id'] as String,
      nome: (map['nome_barbearia'] as String?) ?? 'Barbearia',
      slug: map['slug'] as String?,
      horarioAbertura: (map['horario_abertura'] as String?) ?? '08:00:00',
      horarioFechamento: (map['horario_fechamento'] as String?) ?? '19:00:00',
      diasTrabalho: _parseDiasTrabalho(map['dias_trabalho'] as String?),
      diasFolga: _parseDiasFolga(map['dias_folga'] as String?),
    );
  }

  static Set<int> _parseDiasTrabalho(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      // Mesmo default usado no schema (`dias_trabalho` sem folga aos
      // domingos), ver migration `20260401000000_baseline_pre_migration_schema.sql`.
      return {
        DateTime.monday,
        DateTime.tuesday,
        DateTime.wednesday,
        DateTime.thursday,
        DateTime.friday,
        DateTime.saturday,
      };
    }
    return raw
        .split(',')
        .map((d) => d.trim())
        .map((d) => diaSemanaParaWeekday[d])
        .whereType<int>()
        .toSet();
  }

  static Set<String> _parseDiasFolga(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const {};
    return raw
        .split(',')
        .map((d) => d.trim())
        .where((d) => d.isNotEmpty)
        .toSet();
  }
}
