/// Funções puras (sem dependência de Flutter/Supabase) para montar a grade
/// de horários do fluxo público de agendamento. Espelham exatamente o
/// comportamento de referência do frontend React
/// (`buzz-metrics/src/pages/BookingPage.tsx`, `generateTimeSlots` e
/// `expandBusySlots`), documentado em `docs/BEHAVIOR_SPEC.md` como o
/// comportamento a preservar.
library;

int _toMinutes(String hhmm) {
  final parts = hhmm.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

String _fromMinutes(int totalMinutos) {
  final h = (totalMinutos ~/ 60).toString().padLeft(2, '0');
  final m = (totalMinutos % 60).toString().padLeft(2, '0');
  return '$h:$m';
}

/// Gera a grade de horários em intervalos fixos de [intervaloMinutos]
/// (padrão 30) entre [abertura] e [fechamento] — aceita `HH:mm` ou
/// `HH:mm:ss` (só os 5 primeiros caracteres são usados). A duração real dos
/// serviços NÃO entra aqui — só decide quais desses slots ficam ocupados
/// (ver [computeBusySlots]).
List<String> buildTimeSlots({
  required String abertura,
  required String fechamento,
  int intervaloMinutos = 30,
}) {
  final start = _toMinutes(abertura.substring(0, 5));
  final end = _toMinutes(fechamento.substring(0, 5));
  final slots = <String>[];
  var current = start;
  while (current < end) {
    slots.add(_fromMinutes(current));
    current += intervaloMinutos;
  }
  return slots;
}

/// Marca quais slots de [grade] ficam ocupados, dados os horários já
/// ocupados retornados por `get_horarios_ocupados` (só `hora_inicio` — a
/// RPC não devolve duração, então cada ocupação existente é tratada como um
/// bloco fixo de [duracaoPadraoMinutos], igual ao frontend de referência) e
/// a duração total dos serviços que o cliente está tentando agendar agora
/// (que pode ocupar mais de um slot de 30 min, "empurrando" o bloqueio para
/// os slots seguintes ao horário escolhido).
Set<String> computeBusySlots({
  required List<String> horariosOcupados,
  required List<String> grade,
  required int duracaoTotalMinutos,
  int duracaoPadraoMinutos = 30,
}) {
  final extra = duracaoTotalMinutos > 30 ? duracaoTotalMinutos - 30 : 0;
  final busy = <String>{};
  for (final ocupado in horariosOcupados) {
    if (ocupado.length < 5) continue;
    final inicio = _toMinutes(ocupado.substring(0, 5));
    final fim = inicio + duracaoPadraoMinutos;
    for (final slot in grade) {
      final slotInicio = _toMinutes(slot);
      final slotFim = slotInicio + 30 + extra;
      if (slotInicio < fim && slotFim > inicio) {
        busy.add(slot);
      }
    }
  }
  return busy;
}

/// Se a [data] pode ser selecionada no calendário: não pode ser passada,
/// precisa cair num dia de [diasTrabalho] (`DateTime.weekday`) e não pode
/// estar em [diasFolga] (datas específicas, formato `yyyy-MM-dd`).
bool isDataSelecionavel(
  DateTime data, {
  required Set<int> diasTrabalho,
  required Set<String> diasFolga,
}) {
  final hoje = DateTime.now();
  final hojeSemHora = DateTime(hoje.year, hoje.month, hoje.day);
  final dataSemHora = DateTime(data.year, data.month, data.day);
  if (dataSemHora.isBefore(hojeSemHora)) return false;
  if (!diasTrabalho.contains(data.weekday)) return false;
  if (diasFolga.contains(formatDateYmd(data))) return false;
  return true;
}

/// Formata uma data como `yyyy-MM-dd`, o formato aceito pelos parâmetros
/// `date` das RPCs (`_data`, `_nova_data`) e usado em `dias_folga`.
String formatDateYmd(DateTime data) {
  final y = data.year.toString().padLeft(4, '0');
  final m = data.month.toString().padLeft(2, '0');
  final d = data.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
