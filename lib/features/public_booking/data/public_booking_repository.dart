import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/barbearia.dart';
import '../../../models/booking.dart';
import '../../../models/booking_detail.dart';
import '../../../models/booking_locate_result.dart';
import '../../../models/booking_write_result.dart';
import '../../../models/servico.dart';
import '../application/time_slot_calculator.dart' show formatDateYmd;
import 'public_booking_exceptions.dart';

/// Camada de dados do fluxo público de agendamento — encapsula as chamadas
/// `.from(...)` (leitura pública direta, sem RPC) e `.rpc(...)`
/// documentadas em `docs/FLUTTER_HANDOFF.md`
/// (`create_public_booking`, `locate_own_bookings`, `get_booking_detail`,
/// `cancel_own_booking`, `get_horarios_ocupados`).
///
/// `reschedule_own_booking`, `swap_own_booking_service` e
/// `add_service_to_own_booking` estão fora de escopo desta tarefa — não
/// implementadas aqui.
///
/// Nenhum `INSERT`/`UPDATE`/`DELETE` direto em `atendimentos` como `anon` —
/// a policy de RLS não permite mesmo (ver `20260820120400_tighten_atendimentos_rls.sql`),
/// toda escrita passa pelas RPCs `SECURITY DEFINER` acima.
class PublicBookingRepository {
  const PublicBookingRepository(this.client);

  final SupabaseClient client;

  /// `.from('barbearias').select(...).eq('slug', slug)` — leitura pública
  /// direta (SELECT liberado para `anon` por RLS), não uma RPC.
  Future<Barbearia> fetchBarbeariaBySlug(String slug) async {
    final row = await client
        .from('barbearias')
        .select(
          'id, nome_barbearia, slug, horario_abertura, horario_fechamento, dias_trabalho, dias_folga',
        )
        .eq('slug', slug)
        .maybeSingle();
    if (row == null) {
      throw const BarbeariaNaoEncontradaException();
    }
    return Barbearia.fromMap(row);
  }

  /// `.from('servicos').select(...).eq('barbearia_id', ...)` — idem, SELECT
  /// público direto, não uma RPC.
  Future<List<Servico>> fetchServicos(String barbeariaId) async {
    final rows = await client
        .from('servicos')
        .select('id, nome_servico, preco, duracao_minutos')
        .eq('barbearia_id', barbeariaId)
        .order('nome_servico');
    return rows.map(Servico.fromMap).toList();
  }

  /// `get_horarios_ocupados(_barbearia_id, _data)` — só devolve
  /// `hora_inicio` (sem duração); usado para desenhar a grade de horários,
  /// não é a barreira real contra condição de corrida (isso é feito no
  /// servidor, dentro de `create_public_booking`).
  Future<List<String>> fetchHorariosOcupados({
    required String barbeariaId,
    required DateTime data,
  }) async {
    final result = await client.rpc(
      'get_horarios_ocupados',
      params: {'_barbearia_id': barbeariaId, '_data': formatDateYmd(data)},
    );
    return (result as List)
        .map((row) => (row as Map<String, dynamic>)['hora_inicio'] as String)
        .toList();
  }

  /// `create_public_booking(_barbearia_id, _nome, _whatsapp, _servico_ids,
  /// _data, _hora)`. `hora` deve estar no formato `HH:mm:ss` ou `HH:mm`.
  /// Lança [CreatePublicBookingException] para os erros de negócio
  /// conhecidos (`nome_invalido`, `telefone_invalido`, `servico_invalido`,
  /// `agendamento_duplicado`, `horario_indisponivel`).
  Future<List<BookingCreatedItem>> createPublicBooking({
    required String barbeariaId,
    required String nome,
    required String whatsappDigits,
    required List<String> servicoIds,
    required DateTime data,
    required String hora,
  }) async {
    try {
      final result = await client.rpc(
        'create_public_booking',
        params: {
          '_barbearia_id': barbeariaId,
          '_nome': nome,
          '_whatsapp': whatsappDigits,
          '_servico_ids': servicoIds,
          '_data': formatDateYmd(data),
          '_hora': hora,
        },
      );
      return (result as List)
          .map((row) => BookingCreatedItem.fromMap(row as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw CreatePublicBookingException.fromPostgrestMessage(e.message);
    }
  }

  /// `locate_own_bookings(_barbearia_id, _whatsapp)` — retorna só
  /// `pendente_count`, `proxima_data`, `tem_historico`. Nunca adicionar
  /// nome/serviço/valor/`id` ao resultado: a RPC não os devolve.
  Future<BookingLocateResult> locateOwnBookings({
    required String barbeariaId,
    required String whatsappDigits,
  }) async {
    final result = await client.rpc(
      'locate_own_bookings',
      params: {'_barbearia_id': barbeariaId, '_whatsapp': whatsappDigits},
    );
    final rows = result as List;
    if (rows.isEmpty) return BookingLocateResult.vazio;
    return BookingLocateResult.fromMap(rows.first as Map<String, dynamic>);
  }

  /// `get_booking_detail(_barbearia_id, _whatsapp, _codigo_gestao)` — exige
  /// telefone E código juntos. Lista vazia é deliberadamente indistinguível
  /// entre "telefone errado", "código errado" e "combinação inexistente" —
  /// a camada de aplicação/apresentação nunca deve tentar diferenciar isso.
  Future<List<BookingDetail>> getBookingDetail({
    required String barbeariaId,
    required String whatsappDigits,
    required String codigoGestao,
  }) async {
    final result = await client.rpc(
      'get_booking_detail',
      params: {
        '_barbearia_id': barbeariaId,
        '_whatsapp': whatsappDigits,
        '_codigo_gestao': codigoGestao,
      },
    );
    return (result as List)
        .map((row) => BookingDetail.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// `cancel_own_booking(_barbearia_id, _id, _whatsapp, _codigo_gestao)` —
  /// retorna `(sucesso, motivo)`, `motivo` restrito a `'ok' |
  /// 'conflito_horario' | 'nao_permitido'` (qualquer outro valor é tratado
  /// como caso genérico por [parseWriteMotivo], nunca lança exceção).
  Future<CancelBookingResult> cancelOwnBooking({
    required String barbeariaId,
    required String atendimentoId,
    required String whatsappDigits,
    required String codigoGestao,
  }) async {
    final result = await client.rpc(
      'cancel_own_booking',
      params: {
        '_barbearia_id': barbeariaId,
        '_id': atendimentoId,
        '_whatsapp': whatsappDigits,
        '_codigo_gestao': codigoGestao,
      },
    );
    final rows = result as List;
    if (rows.isEmpty) {
      return const CancelBookingResult(
        sucesso: false,
        motivo: WriteMotivo.desconhecido,
      );
    }
    return CancelBookingResult.fromMap(rows.first as Map<String, dynamic>);
  }
}
