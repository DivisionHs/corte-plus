// Testes de widget da tela de gestão manual de um agendamento
// (`BookingDetailScreen`, `get_booking_detail`/`cancel_own_booking`).
//
// Os grupos parametrizados abaixo existem para provar, na prática (não só
// por leitura de código), a regra de segurança documentada em
// `application/booking_detail_controller.dart`: nenhuma causa de rejeição
// (código errado, telefone errado, erro de rede, ou qualquer `motivo` do
// cancelamento diferente de `conflito_horario`) pode ser diferenciada pela
// mensagem mostrada ao usuário — todas caem em [genericDeniedMessage].
import 'dart:async';

import 'package:corte_plus/features/public_booking/application/booking_error_messages.dart';
import 'package:corte_plus/features/public_booking/application/public_booking_providers.dart';
import 'package:corte_plus/models/booking_detail.dart';
import 'package:corte_plus/models/booking_write_result.dart';
import 'package:corte_plus/shared/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'support/fixtures.dart';
import 'support/mocks.dart';
import 'support/pump_app.dart';

void main() {
  setUpAll(() async {
    await initPumpAppTestBindings();
  });

  late MockPublicBookingRepository repo;

  setUp(() {
    repo = MockPublicBookingRepository();
    when(
      () => repo.fetchBarbeariaBySlug('barbearia-teste'),
    ).thenAnswer((_) async => buildBarbearia());
  });

  List<Override> overrides() => [
    publicBookingRepositoryProvider.overrideWithValue(repo),
  ];

  Future<void> pumpScreen(WidgetTester tester) {
    return pumpApp(
      tester,
      overrides: overrides(),
      initialLocation: '/barbearia-teste/agendamento/manual',
    );
  }

  /// Status atualmente exibido pelo (único) `StatusBadge` na tela — a
  /// contrapartida visual de `BookingDetail.status`, agora renderizada como
  /// badge (`StatusBadge`) em vez de texto plano "Status: ...".
  BookingStatus currentStatusBadge(WidgetTester tester) {
    return tester.widget<StatusBadge>(find.byType(StatusBadge)).status;
  }

  Future<void> fillAndSearch(
    WidgetTester tester, {
    String whatsapp = '(11) 99999-9999',
    String codigo = 'ABC123',
  }) async {
    await tester.enterText(find.byType(TextField).first, whatsapp);
    await tester.enterText(find.byType(TextField).at(1), codigo);
    await tester.tap(find.text('Ver meu agendamento'));
    await tester.pumpAndSettle();
  }

  void stubGetBookingDetail(Future<List<BookingDetail>> Function() answer) {
    when(
      () => repo.getBookingDetail(
        barbeariaId: any(named: 'barbeariaId'),
        whatsappDigits: any(named: 'whatsappDigits'),
        codigoGestao: any(named: 'codigoGestao'),
      ),
    ).thenAnswer((_) => answer());
  }

  void stubGetBookingDetailThrows(Object error) {
    when(
      () => repo.getBookingDetail(
        barbeariaId: any(named: 'barbeariaId'),
        whatsappDigits: any(named: 'whatsappDigits'),
        codigoGestao: any(named: 'codigoGestao'),
      ),
    ).thenThrow(error);
  }

  void stubCancelOwnBooking(Future<CancelBookingResult> Function() answer) {
    when(
      () => repo.cancelOwnBooking(
        barbeariaId: any(named: 'barbeariaId'),
        atendimentoId: any(named: 'atendimentoId'),
        whatsappDigits: any(named: 'whatsappDigits'),
        codigoGestao: any(named: 'codigoGestao'),
      ),
    ).thenAnswer((_) => answer());
  }

  void stubCancelOwnBookingThrows(Object error) {
    when(
      () => repo.cancelOwnBooking(
        barbeariaId: any(named: 'barbeariaId'),
        atendimentoId: any(named: 'atendimentoId'),
        whatsappDigits: any(named: 'whatsappDigits'),
        codigoGestao: any(named: 'codigoGestao'),
      ),
    ).thenThrow(error);
  }

  testWidgets('validação: exige WhatsApp e código de gestão juntos', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver meu agendamento'));
    await tester.pump();

    expect(
      find.text(
        'Informe seu WhatsApp e o código de gestão recebido na confirmação.',
      ),
      findsOneWidget,
    );
    verifyNever(
      () => repo.getBookingDetail(
        barbeariaId: any(named: 'barbeariaId'),
        whatsappDigits: any(named: 'whatsappDigits'),
        codigoGestao: any(named: 'codigoGestao'),
      ),
    );
  });

  testWidgets('sucesso mostra o card do agendamento', (tester) async {
    stubGetBookingDetail(() async => [buildBookingDetail()]);

    await pumpScreen(tester);
    await tester.pumpAndSettle();
    await fillAndSearch(tester);

    expect(find.text('Corte'), findsOneWidget);
    expect(find.textContaining('40,00'), findsOneWidget);
    expect(currentStatusBadge(tester), BookingStatus.pendente);
    expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);
  });

  group('busca negada — sempre a mesma mensagem genérica', () {
    testWidgets('código de gestão errado (lista vazia)', (tester) async {
      stubGetBookingDetail(() async => <BookingDetail>[]);

      await pumpScreen(tester);
      await tester.pumpAndSettle();
      await fillAndSearch(tester, codigo: 'CODIGO-ERRADO');

      expect(find.text(genericDeniedMessage), findsOneWidget);
    });

    testWidgets('telefone errado (lista vazia)', (tester) async {
      stubGetBookingDetail(() async => <BookingDetail>[]);

      await pumpScreen(tester);
      await tester.pumpAndSettle();
      await fillAndSearch(tester, whatsapp: '(21) 98888-8888');

      expect(find.text(genericDeniedMessage), findsOneWidget);
    });

    testWidgets('exceção de rede', (tester) async {
      stubGetBookingDetailThrows(Exception('falha de rede'));

      await pumpScreen(tester);
      await tester.pumpAndSettle();
      await fillAndSearch(tester);

      expect(find.text(genericDeniedMessage), findsOneWidget);
    });
  });

  testWidgets('cancelamento bem-sucedido atualiza status e remove o ícone', (
    tester,
  ) async {
    stubGetBookingDetail(() async => [buildBookingDetail()]);
    stubCancelOwnBooking(
      () async =>
          buildCancelBookingResult(sucesso: true, motivo: WriteMotivo.ok),
    );

    await pumpScreen(tester);
    await tester.pumpAndSettle();
    await fillAndSearch(tester);

    expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.cancel_outlined));
    await tester.pumpAndSettle();

    expect(currentStatusBadge(tester), BookingStatus.cancelado);
    expect(find.byIcon(Icons.cancel_outlined), findsNothing);
  });

  testWidgets('loading do cancelamento mostra spinner enquanto aguarda', (
    tester,
  ) async {
    stubGetBookingDetail(() async => [buildBookingDetail()]);
    final completer = Completer<CancelBookingResult>();
    when(
      () => repo.cancelOwnBooking(
        barbeariaId: any(named: 'barbeariaId'),
        atendimentoId: any(named: 'atendimentoId'),
        whatsappDigits: any(named: 'whatsappDigits'),
        codigoGestao: any(named: 'codigoGestao'),
      ),
    ).thenAnswer((_) => completer.future);

    await pumpScreen(tester);
    await tester.pumpAndSettle();
    await fillAndSearch(tester);

    await tester.tap(find.byIcon(Icons.cancel_outlined));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(buildCancelBookingResult());
    await tester.pumpAndSettle();

    expect(currentStatusBadge(tester), BookingStatus.cancelado);
  });

  group('cancelamento negado — sempre a mesma mensagem genérica', () {
    testWidgets('motivo nao_permitido', (tester) async {
      stubGetBookingDetail(() async => [buildBookingDetail()]);
      stubCancelOwnBooking(
        () async => buildCancelBookingResult(
          sucesso: false,
          motivo: WriteMotivo.naoPermitido,
        ),
      );

      await pumpScreen(tester);
      await tester.pumpAndSettle();
      await fillAndSearch(tester);

      await tester.tap(find.byIcon(Icons.cancel_outlined));
      await tester.pumpAndSettle();

      expect(find.text(genericDeniedMessage), findsOneWidget);
      // Status não muda quando o cancelamento é negado.
      expect(currentStatusBadge(tester), BookingStatus.pendente);
    });

    testWidgets('motivo desconhecido (nunca visto na prática)', (
      tester,
    ) async {
      stubGetBookingDetail(() async => [buildBookingDetail()]);
      stubCancelOwnBooking(
        () async => buildCancelBookingResult(
          sucesso: false,
          motivo: WriteMotivo.desconhecido,
        ),
      );

      await pumpScreen(tester);
      await tester.pumpAndSettle();
      await fillAndSearch(tester);

      await tester.tap(find.byIcon(Icons.cancel_outlined));
      await tester.pumpAndSettle();

      expect(find.text(genericDeniedMessage), findsOneWidget);
    });

    testWidgets('exceção de rede no cancelamento', (tester) async {
      stubGetBookingDetail(() async => [buildBookingDetail()]);
      stubCancelOwnBookingThrows(Exception('falha de rede'));

      await pumpScreen(tester);
      await tester.pumpAndSettle();
      await fillAndSearch(tester);

      await tester.tap(find.byIcon(Icons.cancel_outlined));
      await tester.pumpAndSettle();

      expect(find.text(genericDeniedMessage), findsOneWidget);
    });

    testWidgets(
      'motivo conflito_horario é o único que mostra mensagem específica',
      (tester) async {
        stubGetBookingDetail(() async => [buildBookingDetail()]);
        stubCancelOwnBooking(
          () async => buildCancelBookingResult(
            sucesso: false,
            motivo: WriteMotivo.conflitoHorario,
          ),
        );

        await pumpScreen(tester);
        await tester.pumpAndSettle();
        await fillAndSearch(tester);

        await tester.tap(find.byIcon(Icons.cancel_outlined));
        await tester.pumpAndSettle();

        expect(find.text(conflictMessage), findsOneWidget);
        expect(find.text(genericDeniedMessage), findsNothing);
      },
    );
  });
}
