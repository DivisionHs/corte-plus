// Teste de integração de ponta a ponta do fluxo público de agendamento —
// criar → confirmar (código de gestão) → localizar → detalhar → cancelar —
// batendo nas RPCs REAIS (`create_public_booking`, `locate_own_bookings`,
// `get_booking_detail`, `cancel_own_booking`, `get_horarios_ocupados`).
//
// ATENÇÃO — regras não negociáveis deste arquivo:
//
// 1. Só roda contra Supabase LOCAL (`supabase start`, via Docker) — NUNCA
//    staging (`qtjynppureutxfmtkddo`) nem produção
//    (`erhzwdqatnonnyztdmtm`). Não existe salvaguarda em código que impeça
//    isso: o valor de `SUPABASE_URL` vem inteiramente de
//    `--dart-define-from-file`, então quem rodar este arquivo é responsável
//    por garantir que aponta para `http://127.0.0.1:<porta>` (a URL que
//    `supabase status` imprime), nunca para uma URL `*.supabase.co`.
// 2. Este teste ESCREVE de verdade (cria e cancela um atendimento) — só
//    seguro porque o alvo é um banco local, descartável a qualquer momento
//    via `supabase db reset`.
// 3. Reusa o fixture já seedado por `buzz-metrics/supabase/seed.sql`
//    (aplicado automaticamente em todo `supabase start`/`db reset` local)
//    em vez de inserir dados novos: barbearia
//    `aaaaaaaa-0000-0000-0000-000000000001` ("Barbearia A (Seed
//    Fictício)", horário 08:00–19:00) e serviço
//    `bbbbbbbb-0000-0000-0000-000000000001` ("Corte", 30 min). Ver o
//    comentário daquele arquivo sobre por que os IDs são deliberadamente
//    diferentes do fixture de `security_hardening.test.sql`.
// 4. NÃO FOI EXECUTADO como parte desta tarefa (só escrito) — rodar isso é
//    trabalho de outro agente/etapa, com um Supabase local de pé e:
//      flutter test integration_test/public_booking_flow_test.dart \
//        --dart-define-from-file=dart_defines/local.json
//    (copiar `dart_defines/local.example.json` para `local.json`,
//    preenchendo com a URL/anon key que `supabase status` imprime — nunca
//    commitar `local.json`.)
//
// Decisão técnica: em vez de dirigir a UI completa (incluindo o
// `DatePicker` nativo do Material, frágil de automatizar em CI e já
// coberto por simulação em `test/features/public_booking/presentation/`),
// este teste exercita diretamente `PublicBookingRepository` — a mesma
// classe usada pelos controllers/telas de produção — contra um backend
// real. Isso cobre o contrato de ponta a ponta (RPCs, RLS, `codigo_gestao`)
// sem a fragilidade de simular gestos sobre um calendário.
import 'package:corte_plus/core/env/env.dart';
import 'package:corte_plus/features/public_booking/application/time_slot_calculator.dart';
import 'package:corte_plus/features/public_booking/data/public_booking_exceptions.dart';
import 'package:corte_plus/features/public_booking/data/public_booking_repository.dart';
import 'package:corte_plus/models/booking_write_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Fixture seedado localmente — ver `buzz-metrics/supabase/seed.sql`.
const _barbeariaId = 'aaaaaaaa-0000-0000-0000-000000000001';
const _servicoId = 'bbbbbbbb-0000-0000-0000-000000000001';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late PublicBookingRepository repository;

  setUpAll(() async {
    if (!Env.isConfigured) {
      throw StateError(
        'SUPABASE_URL/SUPABASE_ANON_KEY não configurados. Rode com '
        '--dart-define-from-file=dart_defines/local.json apontando para '
        'um Supabase LOCAL (supabase start) — nunca staging/produção.',
      );
    }
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabaseAnonKey,
    );
    repository = PublicBookingRepository(Supabase.instance.client);
  });

  testWidgets(
    'criar -> confirmar -> localizar -> detalhar -> cancelar (RPCs reais, Supabase local)',
    (tester) async {
      // Data/hora arbitrárias, dentro do horário de funcionamento do
      // fixture (08:00–19:00) e no futuro — evita colidir com qualquer
      // agendamento remanescente de uma rodada anterior do teste ao usar
      // um horário determinístico por execução.
      final data = DateTime.now().add(const Duration(days: 30));
      final hora =
          '${(10 + DateTime.now().second % 8).toString().padLeft(2, '0')}:00';
      final whatsappDigits =
          '11999${DateTime.now().millisecondsSinceEpoch % 1000000}'
              .padRight(11, '0')
              .substring(0, 11);
      const nome = 'Cliente Teste Integração';

      // 1. Criar — `create_public_booking`.
      final createdItems = await repository.createPublicBooking(
        barbeariaId: _barbeariaId,
        nome: nome,
        whatsappDigits: whatsappDigits,
        servicoIds: [_servicoId],
        data: data,
        hora: '$hora:00',
      );
      expect(createdItems, isNotEmpty);
      final codigoGestao = createdItems.first.codigoGestao;
      final atendimentoId = createdItems.first.atendimentoId;
      expect(codigoGestao, isNotEmpty);
      expect(atendimentoId, isNotEmpty);

      // 2. Confirmar — o "código de gestão" retornado é exatamente o que a
      // tela de confirmação (`BookingConfirmationScreen`) exibe e persiste
      // localmente; aqui só confirmamos que ele está presente e é o mesmo
      // em todas as linhas retornadas (um por serviço agendado).
      expect(
        createdItems.every((item) => item.codigoGestao == codigoGestao),
        isTrue,
      );

      // 3. Localizar — `locate_own_bookings` (só telefone, sem código).
      final locateResult = await repository.locateOwnBookings(
        barbeariaId: _barbeariaId,
        whatsappDigits: whatsappDigits,
      );
      expect(locateResult.temHistorico, isTrue);
      expect(locateResult.pendenteCount, greaterThanOrEqualTo(1));

      // 4. Detalhar — `get_booking_detail` (telefone + código juntos).
      final detailRows = await repository.getBookingDetail(
        barbeariaId: _barbeariaId,
        whatsappDigits: whatsappDigits,
        codigoGestao: codigoGestao,
      );
      expect(detailRows, isNotEmpty);
      final detail = detailRows.firstWhere((r) => r.id == atendimentoId);
      expect(detail.status, 'pendente');
      expect(detail.nomeCliente, nome);
      expect(
        formatDateYmd(detail.dataAtendimento),
        formatDateYmd(data),
      );

      // Prova de posse: combinação errada (código certo, telefone errado)
      // não deve encontrar nada — mesma regra de indistinguibilidade
      // documentada em `BookingDetailController`.
      final wrongPhoneRows = await repository.getBookingDetail(
        barbeariaId: _barbeariaId,
        whatsappDigits: '11900000000',
        codigoGestao: codigoGestao,
      );
      expect(wrongPhoneRows, isEmpty);

      // 5. Cancelar — `cancel_own_booking`.
      final cancelResult = await repository.cancelOwnBooking(
        barbeariaId: _barbeariaId,
        atendimentoId: atendimentoId,
        whatsappDigits: whatsappDigits,
        codigoGestao: codigoGestao,
      );
      expect(cancelResult.sucesso, isTrue);
      expect(cancelResult.motivo, WriteMotivo.ok);

      // Confirma que o cancelamento realmente refletiu no status.
      final afterCancelRows = await repository.getBookingDetail(
        barbeariaId: _barbeariaId,
        whatsappDigits: whatsappDigits,
        codigoGestao: codigoGestao,
      );
      final afterCancel = afterCancelRows.firstWhere(
        (r) => r.id == atendimentoId,
      );
      expect(afterCancel.status, 'cancelado');

      // Cancelar de novo (já cancelado) deve ser negado, nunca lançar.
      final secondCancel = await repository.cancelOwnBooking(
        barbeariaId: _barbeariaId,
        atendimentoId: atendimentoId,
        whatsappDigits: whatsappDigits,
        codigoGestao: codigoGestao,
      );
      expect(secondCancel.sucesso, isFalse);
    },
  );

  testWidgets(
    'get_horarios_ocupados reflete um agendamento pendente recém-criado (RPCs reais, Supabase local)',
    (tester) async {
      final data = DateTime.now().add(const Duration(days: 31));
      const hora = '14:00';
      final whatsappDigits =
          '11988${DateTime.now().millisecondsSinceEpoch % 1000000}'
              .padRight(11, '0')
              .substring(0, 11);

      final beforeCreate = await repository.fetchHorariosOcupados(
        barbeariaId: _barbeariaId,
        data: data,
      );
      expect(beforeCreate, isNot(contains('$hora:00')));

      final created = await repository.createPublicBooking(
        barbeariaId: _barbeariaId,
        nome: 'Cliente Teste Horários',
        whatsappDigits: whatsappDigits,
        servicoIds: [_servicoId],
        data: data,
        hora: '$hora:00',
      );

      final afterCreate = await repository.fetchHorariosOcupados(
        barbeariaId: _barbeariaId,
        data: data,
      );
      expect(afterCreate, contains('$hora:00'));

      // Tentar agendar exatamente o mesmo horário deve falhar com
      // `horario_indisponivel` — a condição de corrida real é fechada no
      // servidor (`has_schedule_conflict`), não só na UI.
      await expectLater(
        () => repository.createPublicBooking(
          barbeariaId: _barbeariaId,
          nome: 'Cliente Teste Conflito',
          whatsappDigits: '11977${whatsappDigits.substring(4)}',
          servicoIds: [_servicoId],
          data: data,
          hora: '$hora:00',
        ),
        throwsA(isA<CreatePublicBookingException>()),
      );

      // Limpeza: cancela o agendamento criado por este teste para não
      // deixar resíduo entre execuções locais.
      await repository.cancelOwnBooking(
        barbeariaId: _barbeariaId,
        atendimentoId: created.first.atendimentoId,
        whatsappDigits: whatsappDigits,
        codigoGestao: created.first.codigoGestao,
      );
    },
  );
}
