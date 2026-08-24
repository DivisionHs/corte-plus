// Testes de widget da tela de entrada do fluxo público de agendamento
// (`PublicBookingScreen`). `PublicBookingRepository` é mockado via override
// de `publicBookingRepositoryProvider` (ver `support/mocks.dart`) — nenhuma
// chamada real ao Supabase acontece aqui.
//
// Decisão técnica sobre interação com o `DatePicker`: em vez de tocar em
// células específicas do calendário (frágil, pois depende do mês/ano
// exibido, que depende da data real do sistema no momento em que o teste
// roda), a maioria dos testes confirma a data pré-selecionada
// (`initialDate` = hoje) tocando no botão "OK" do diálogo — suficiente para
// exercitar a integração real com `get_horarios_ocupados`. O teste de dias
// desabilitados, por sua vez, extrai o `selectableDayPredicate` real
// passado para o `DatePickerDialog` (widget público do Flutter) e chama a
// função diretamente com datas relativas a "hoje" computadas em tempo de
// teste — assim o teste nunca fica frágil por depender de uma data fixa no
// calendário.
import 'dart:async';

import 'package:corte_plus/features/public_booking/application/public_booking_providers.dart';
import 'package:corte_plus/features/public_booking/data/public_booking_exceptions.dart';
import 'package:corte_plus/models/barbearia.dart';
import 'package:corte_plus/shared/widgets/time_slot_button_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mocktail/mocktail.dart';

import 'support/fixtures.dart';
import 'support/mocks.dart';
import 'support/pump_app.dart';

/// Próxima data (sem hora) a partir de hoje + [startOffset] dias cujo
/// `weekday` seja [weekday]. Sempre dentro da janela de 90 dias aceita pelo
/// `DatePicker` da tela (a busca nunca avança mais que 7 dias).
DateTime _nextDateWithWeekday(int weekday, {int startOffset = 1}) {
  var date = DateTime.now().add(Duration(days: startOffset));
  while (date.weekday != weekday) {
    date = date.add(const Duration(days: 1));
  }
  return DateTime(date.year, date.month, date.day);
}

/// Mesmo formatador usado pela tela (`PublicBookingScreen`), para montar o
/// texto exato esperado do resumo de total sem hardcodar o espaço
/// insecável (` `) que o `NumberFormat.currency` de `pt_BR` insere
/// entre o símbolo "R$" e o valor.
final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

void main() {
  setUpAll(() async {
    registerPublicBookingFallbackValues();
    await initPumpAppTestBindings();
  });

  late MockPublicBookingRepository repo;

  setUp(() {
    repo = MockPublicBookingRepository();
  });

  List<Override> overrides() => [
    publicBookingRepositoryProvider.overrideWithValue(repo),
  ];

  void stubHappyPath({List<String> horariosOcupados = const []}) {
    when(
      () => repo.fetchBarbeariaBySlug('barbearia-teste'),
    ).thenAnswer((_) async => buildBarbearia());
    when(
      () => repo.fetchServicos(fixtureBarbeariaId),
    ).thenAnswer((_) async => buildServicos());
    when(
      () => repo.fetchHorariosOcupados(
        barbeariaId: any(named: 'barbeariaId'),
        data: any(named: 'data'),
      ),
    ).thenAnswer((_) async => horariosOcupados);
  }

  /// Abre o `DatePicker` e confirma a data pré-selecionada (hoje) tocando
  /// em "OK" — ver comentário de topo de arquivo sobre por que não tocamos
  /// numa célula específica do calendário.
  Future<void> pickAnyDate(WidgetTester tester) async {
    await tester.tap(find.text('Selecionar data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  /// Preenche nome/WhatsApp válidos, seleciona o serviço "Corte", a data de
  /// hoje e o primeiro horário da grade (`08:00`, sempre presente com a
  /// barbearia padrão de `buildBarbearia`), depois toca em "Enviar
  /// agendamento".
  Future<void> fillValidFormAndSubmit(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).first, 'João');
    await tester.enterText(find.byType(TextField).at(1), '(11) 99999-9999');
    await tester.tap(find.text('Corte'));
    await tester.pump();
    await pickAnyDate(tester);
    await tester.ensureVisible(find.text('08:00'));
    await tester.pump();
    await tester.tap(find.text('08:00'));
    await tester.pump();
    await tester.ensureVisible(find.text('Enviar agendamento'));
    await tester.pump();
    await tester.tap(find.text('Enviar agendamento'));
    await tester.pumpAndSettle();
  }

  TimeSlotButton timeSlotButtonFor(WidgetTester tester, String label) {
    return tester
        .widgetList<TimeSlotButton>(find.byType(TimeSlotButton))
        .firstWhere((w) => w.slot == label);
  }

  group('entrada por slug', () {
    testWidgets('mostra loading enquanto a barbearia carrega', (
      tester,
    ) async {
      final completer = Completer<Barbearia>();
      when(
        () => repo.fetchBarbeariaBySlug('barbearia-teste'),
      ).thenAnswer((_) => completer.future);

      await pumpApp(
        tester,
        overrides: overrides(),
        initialLocation: '/barbearia-teste',
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(buildBarbearia());
      await tester.pumpAndSettle();
    });

    testWidgets('sucesso: mostra nome da barbearia e formulário', (
      tester,
    ) async {
      stubHappyPath();

      await pumpApp(
        tester,
        overrides: overrides(),
        initialLocation: '/barbearia-teste',
      );
      await tester.pumpAndSettle();

      expect(find.text('Barbearia Teste'), findsOneWidget);
      expect(find.text('Seus dados'), findsOneWidget);
      expect(find.text('Corte'), findsOneWidget);
      expect(find.text('Barba'), findsOneWidget);
    });

    testWidgets('barbearia não encontrada mostra mensagem de erro', (
      tester,
    ) async {
      when(
        () => repo.fetchBarbeariaBySlug('barbearia-teste'),
      ).thenThrow(const BarbeariaNaoEncontradaException());

      await pumpApp(
        tester,
        overrides: overrides(),
        initialLocation: '/barbearia-teste',
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Não foi possível carregar esta barbearia. Confira o link e tente novamente.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('erro ao carregar serviços mostra mensagem específica', (
      tester,
    ) async {
      when(
        () => repo.fetchBarbeariaBySlug('barbearia-teste'),
      ).thenAnswer((_) async => buildBarbearia());
      when(
        () => repo.fetchServicos(fixtureBarbeariaId),
      ).thenThrow(Exception('falha de rede'));

      await pumpApp(
        tester,
        overrides: overrides(),
        initialLocation: '/barbearia-teste',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Não foi possível carregar os serviços desta barbearia.'),
        findsOneWidget,
      );
    });

    testWidgets('ícone de busca navega para "meus agendamentos"', (
      tester,
    ) async {
      stubHappyPath();

      await pumpApp(
        tester,
        overrides: overrides(),
        initialLocation: '/barbearia-teste',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(LucideIcons.search));
      await tester.pumpAndSettle();

      expect(find.text('Meus agendamentos'), findsOneWidget);
    });
  });

  group('seleção de serviços', () {
    testWidgets('recalcula total e duração ao selecionar/desmarcar', (
      tester,
    ) async {
      stubHappyPath();

      await pumpApp(
        tester,
        overrides: overrides(),
        initialLocation: '/barbearia-teste',
      );
      await tester.pumpAndSettle();

      // Usa o texto completo e exato do resumo ("Total: ... • Duração
      // estimada: ..."), não um `textContaining` solto pelo preço/duração
      // isolados: o subtítulo de cada card na grade (`ServiceSelectableCard`)
      // também mostra "R$ X,XX • Y min" para o mesmo serviço, então um
      // finder por substring do preço/duração sozinho é ambíguo (bate tanto
      // no subtítulo quanto no resumo).
      await tester.tap(find.text('Corte'));
      await tester.pump();
      expect(
        find.text(
          'Total: ${_currency.format(40)} • Duração estimada: 30 min',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Barba'));
      await tester.pump();
      expect(
        find.text(
          'Total: ${_currency.format(65)} • Duração estimada: 60 min',
        ),
        findsOneWidget,
      );

      // Desmarcar volta ao total de um único serviço.
      await tester.tap(find.text('Corte'));
      await tester.pump();
      expect(
        find.text(
          'Total: ${_currency.format(25)} • Duração estimada: 30 min',
        ),
        findsOneWidget,
      );
    });

    testWidgets('trocar a seleção de serviço limpa o horário escolhido', (
      tester,
    ) async {
      stubHappyPath();

      await pumpApp(
        tester,
        overrides: overrides(),
        initialLocation: '/barbearia-teste',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Corte'));
      await tester.pump();
      await pickAnyDate(tester);

      await tester.ensureVisible(find.text('08:00'));
      await tester.pump();
      await tester.tap(find.text('08:00'));
      await tester.pump();
      expect(timeSlotButtonFor(tester, '08:00').selected, isTrue);

      await tester.tap(find.text('Barba'));
      await tester.pump();

      expect(timeSlotButtonFor(tester, '08:00').selected, isFalse);
    });
  });

  group('validação antes de chamar o repositório', () {
    testWidgets(
      'nome, WhatsApp, serviço, data e hora são validados nesta ordem',
      (tester) async {
        stubHappyPath();

        await pumpApp(
          tester,
          overrides: overrides(),
          initialLocation: '/barbearia-teste',
        );
        await tester.pumpAndSettle();

        Future<void> submit() async {
          // `ensureVisible` é necessário aqui: cada validação anterior
          // adiciona um texto de erro inline logo acima do botão (ver
          // `PublicBookingScreen._submit`), o que empurra "Enviar
          // agendamento" para fora do viewport fixo do teste (800x600) a
          // partir da segunda chamada.
          await tester.ensureVisible(find.text('Enviar agendamento'));
          await tester.pump();
          await tester.tap(find.text('Enviar agendamento'));
          await tester.pump();
        }

        await submit();
        expect(find.text('Preencha seu nome.'), findsOneWidget);

        await tester.enterText(find.byType(TextField).first, 'João');
        await submit();
        expect(
          find.text('Preencha seu WhatsApp corretamente.'),
          findsOneWidget,
        );

        await tester.enterText(
          find.byType(TextField).at(1),
          '(11) 99999-9999',
        );
        await submit();
        expect(find.text('Selecione pelo menos um serviço.'), findsOneWidget);

        await tester.tap(find.text('Corte'));
        await tester.pump();
        await submit();
        expect(find.text('Selecione uma data.'), findsOneWidget);

        await pickAnyDate(tester);
        await submit();
        expect(find.text('Selecione um horário.'), findsOneWidget);

        verifyNever(
          () => repo.createPublicBooking(
            barbeariaId: any(named: 'barbeariaId'),
            nome: any(named: 'nome'),
            whatsappDigits: any(named: 'whatsappDigits'),
            servicoIds: any(named: 'servicoIds'),
            data: any(named: 'data'),
            hora: any(named: 'hora'),
          ),
        );
      },
    );
  });

  group('seleção de data', () {
    testWidgets(
      'selectableDayPredicate rejeita datas em diasFolga e aceita as demais',
      (tester) async {
        final diaFolga = DateTime.now().add(const Duration(days: 3));
        final diaFolgaYmd =
            '${diaFolga.year.toString().padLeft(4, '0')}-'
            '${diaFolga.month.toString().padLeft(2, '0')}-'
            '${diaFolga.day.toString().padLeft(2, '0')}';

        when(() => repo.fetchBarbeariaBySlug('barbearia-teste')).thenAnswer(
          (_) async => buildBarbearia(diasFolga: {diaFolgaYmd}),
        );
        when(
          () => repo.fetchServicos(fixtureBarbeariaId),
        ).thenAnswer((_) async => buildServicos());

        await pumpApp(
          tester,
          overrides: overrides(),
          initialLocation: '/barbearia-teste',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Selecionar data'));
        await tester.pumpAndSettle();

        final dialog = tester.widget<DatePickerDialog>(
          find.byType(DatePickerDialog),
        );
        final predicate = dialog.selectableDayPredicate!;

        expect(
          predicate(DateTime(diaFolga.year, diaFolga.month, diaFolga.day)),
          isFalse,
        );
        final diaSeguinte = diaFolga.add(const Duration(days: 1));
        expect(
          predicate(
            DateTime(diaSeguinte.year, diaSeguinte.month, diaSeguinte.day),
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'selectableDayPredicate rejeita dias fora de diasTrabalho',
      (tester) async {
        // Nunca exclui o weekday de "hoje": senão o próprio `initialDate`
        // do DatePicker violaria o predicate e `showDatePicker` lançaria
        // (assert do framework), o que não é o que este teste quer cobrir.
        final hojeWeekday = DateTime.now().weekday;
        final diaExcluido = hojeWeekday == DateTime.sunday
            ? DateTime.saturday
            : DateTime.sunday;
        final diasTrabalho = {
          DateTime.monday,
          DateTime.tuesday,
          DateTime.wednesday,
          DateTime.thursday,
          DateTime.friday,
          DateTime.saturday,
          DateTime.sunday,
        }..remove(diaExcluido);

        when(() => repo.fetchBarbeariaBySlug('barbearia-teste')).thenAnswer(
          (_) async => buildBarbearia(diasTrabalho: diasTrabalho),
        );
        when(
          () => repo.fetchServicos(fixtureBarbeariaId),
        ).thenAnswer((_) async => buildServicos());

        await pumpApp(
          tester,
          overrides: overrides(),
          initialLocation: '/barbearia-teste',
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Selecionar data'));
        await tester.pumpAndSettle();

        final dialog = tester.widget<DatePickerDialog>(
          find.byType(DatePickerDialog),
        );
        final predicate = dialog.selectableDayPredicate!;

        expect(predicate(_nextDateWithWeekday(diaExcluido)), isFalse);
        expect(predicate(_nextDateWithWeekday(hojeWeekday, startOffset: 7)), isTrue);
      },
    );
  });

  group('grade de horários', () {
    testWidgets('mostra loading enquanto busca horários ocupados', (
      tester,
    ) async {
      when(
        () => repo.fetchBarbeariaBySlug('barbearia-teste'),
      ).thenAnswer((_) async => buildBarbearia());
      when(
        () => repo.fetchServicos(fixtureBarbeariaId),
      ).thenAnswer((_) async => buildServicos());
      final completer = Completer<List<String>>();
      when(
        () => repo.fetchHorariosOcupados(
          barbeariaId: any(named: 'barbeariaId'),
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) => completer.future);

      await pumpApp(
        tester,
        overrides: overrides(),
        initialLocation: '/barbearia-teste',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Selecionar data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      // Não usa `pumpAndSettle` aqui: o `CircularProgressIndicator`
      // (indeterminado) que aparece nunca "assenta" sozinho.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Escolha um horário'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(TimeSlotButton), findsNothing);

      completer.complete(const []);
      await tester.pumpAndSettle();

      expect(find.byType(TimeSlotButton), findsWidgets);
    });

    testWidgets('desabilita os slots retornados por get_horarios_ocupados', (
      tester,
    ) async {
      stubHappyPath(horariosOcupados: ['09:00:00']);

      await pumpApp(
        tester,
        overrides: overrides(),
        initialLocation: '/barbearia-teste',
      );
      await tester.pumpAndSettle();

      await pickAnyDate(tester);

      expect(timeSlotButtonFor(tester, '09:00').onTap, isNull);
      expect(timeSlotButtonFor(tester, '08:00').onTap, isNotNull);
    });
  });

  group('erros de rede', () {
    testWidgets('erro ao carregar horários mostra mensagem inline', (
      tester,
    ) async {
      when(
        () => repo.fetchBarbeariaBySlug('barbearia-teste'),
      ).thenAnswer((_) async => buildBarbearia());
      when(
        () => repo.fetchServicos(fixtureBarbeariaId),
      ).thenAnswer((_) async => buildServicos());
      when(
        () => repo.fetchHorariosOcupados(
          barbeariaId: any(named: 'barbeariaId'),
          data: any(named: 'data'),
        ),
      ).thenThrow(Exception('rede indisponível'));

      await pumpApp(
        tester,
        overrides: overrides(),
        initialLocation: '/barbearia-teste',
      );
      await tester.pumpAndSettle();

      await pickAnyDate(tester);

      expect(
        find.text(
          'Não foi possível carregar os horários disponíveis. Tente novamente.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('erro de rede no submit mostra mensagem genérica', (
      tester,
    ) async {
      stubHappyPath();
      when(
        () => repo.createPublicBooking(
          barbeariaId: any(named: 'barbeariaId'),
          nome: any(named: 'nome'),
          whatsappDigits: any(named: 'whatsappDigits'),
          servicoIds: any(named: 'servicoIds'),
          data: any(named: 'data'),
          hora: any(named: 'hora'),
        ),
      ).thenThrow(Exception('falha de rede'));

      await pumpApp(
        tester,
        overrides: overrides(),
        initialLocation: '/barbearia-teste',
      );
      await tester.pumpAndSettle();

      await fillValidFormAndSubmit(tester);

      expect(
        find.text('Erro ao enviar agendamento. Tente novamente.'),
        findsOneWidget,
      );
    });
  });

  group('conflito de horário (horario_indisponivel)', () {
    testWidgets(
      'recarrega a grade, limpa a hora selecionada e mostra mensagem inline',
      (tester) async {
        stubHappyPath();
        when(
          () => repo.createPublicBooking(
            barbeariaId: any(named: 'barbeariaId'),
            nome: any(named: 'nome'),
            whatsappDigits: any(named: 'whatsappDigits'),
            servicoIds: any(named: 'servicoIds'),
            data: any(named: 'data'),
            hora: any(named: 'hora'),
          ),
        ).thenThrow(
          CreatePublicBookingException.fromPostgrestMessage(
            'horario_indisponivel',
          ),
        );

        await pumpApp(
          tester,
          overrides: overrides(),
          initialLocation: '/barbearia-teste',
        );
        await tester.pumpAndSettle();

        await fillValidFormAndSubmit(tester);

        expect(
          find.text('Este horário já está ocupado. Escolha outro.'),
          findsOneWidget,
        );
        expect(timeSlotButtonFor(tester, '08:00').selected, isFalse);
        // Uma vez na seleção de data, outra vez após o conflito.
        verify(
          () => repo.fetchHorariosOcupados(
            barbeariaId: any(named: 'barbeariaId'),
            data: any(named: 'data'),
          ),
        ).called(2);
      },
    );
  });

  group('duplicidade (agendamento_duplicado)', () {
    void stubDuplicado() {
      stubHappyPath();
      when(
        () => repo.createPublicBooking(
          barbeariaId: any(named: 'barbeariaId'),
          nome: any(named: 'nome'),
          whatsappDigits: any(named: 'whatsappDigits'),
          servicoIds: any(named: 'servicoIds'),
          data: any(named: 'data'),
          hora: any(named: 'hora'),
        ),
      ).thenThrow(
        CreatePublicBookingException.fromPostgrestMessage(
          'agendamento_duplicado',
        ),
      );
    }

    testWidgets(
      'mostra dialog com mensagem específica, sem mensagem inline duplicada',
      (tester) async {
        stubDuplicado();

        await pumpApp(
          tester,
          overrides: overrides(),
          initialLocation: '/barbearia-teste',
        );
        await tester.pumpAndSettle();

        await fillValidFormAndSubmit(tester);

        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('Você já tem um agendamento'), findsOneWidget);
        // A mensagem aparece exatamente uma vez (só no dialog) — nunca
        // duplicada também como mensagem inline embaixo do formulário.
        expect(
          find.text('Você já tem um agendamento pendente nesta data.'),
          findsOneWidget,
        );
        expect(find.text('Fechar'), findsOneWidget);
        expect(find.text('Ver meus agendamentos'), findsOneWidget);

        await tester.tap(find.text('Fechar'));
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text('Enviar agendamento'), findsOneWidget);
      },
    );

    testWidgets('botão "Ver meus agendamentos" navega para a busca', (
      tester,
    ) async {
      stubDuplicado();

      await pumpApp(
        tester,
        overrides: overrides(),
        initialLocation: '/barbearia-teste',
      );
      await tester.pumpAndSettle();

      await fillValidFormAndSubmit(tester);

      await tester.tap(find.text('Ver meus agendamentos'));
      await tester.pumpAndSettle();

      expect(find.text('Meus agendamentos'), findsOneWidget);
    });
  });
}
