// Testes de widget da tela "tenho algo marcado?"
// (`LocateBookingScreen`, `locate_own_bookings`).
import 'dart:async';

import 'package:corte_plus/features/public_booking/application/public_booking_providers.dart';
import 'package:corte_plus/models/booking_locate_result.dart';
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
      initialLocation: '/barbearia-teste/meus-agendamentos',
    );
  }

  testWidgets('validação: WhatsApp incompleto não chama a RPC', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '(11) 999');
    await tester.tap(find.text('Conferir'));
    await tester.pump();

    expect(find.text('Informe seu WhatsApp completo.'), findsOneWidget);
    verifyNever(
      () => repo.locateOwnBookings(
        barbeariaId: any(named: 'barbeariaId'),
        whatsappDigits: any(named: 'whatsappDigits'),
      ),
    );
  });

  testWidgets('mostra loading enquanto busca e depois some', (tester) async {
    final completer = Completer<BookingLocateResult>();
    when(
      () => repo.locateOwnBookings(
        barbeariaId: any(named: 'barbeariaId'),
        whatsappDigits: any(named: 'whatsappDigits'),
      ),
    ).thenAnswer((_) => completer.future);

    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '(11) 99999-9999');
    await tester.tap(find.text('Conferir'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(buildBookingLocateResult());
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('sucesso com histórico mostra pendentes e próxima data', (
    tester,
  ) async {
    when(
      () => repo.locateOwnBookings(
        barbeariaId: any(named: 'barbeariaId'),
        whatsappDigits: any(named: 'whatsappDigits'),
      ),
    ).thenAnswer(
      (_) async => buildBookingLocateResult(
        pendenteCount: 2,
        proximaData: DateTime(2026, 9, 10),
        temHistorico: true,
      ),
    );

    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '(11) 99999-9999');
    await tester.tap(find.text('Conferir'));
    await tester.pumpAndSettle();

    expect(
      find.text('Você tem 2 agendamento(s) pendente(s).'),
      findsOneWidget,
    );
    expect(find.textContaining('10/09/2026'), findsOneWidget);
  });

  testWidgets('sucesso sem histórico mostra mensagem de nada encontrado', (
    tester,
  ) async {
    when(
      () => repo.locateOwnBookings(
        barbeariaId: any(named: 'barbeariaId'),
        whatsappDigits: any(named: 'whatsappDigits'),
      ),
    ).thenAnswer((_) async => buildBookingLocateResult(temHistorico: false));

    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '(11) 99999-9999');
    await tester.tap(find.text('Conferir'));
    await tester.pumpAndSettle();

    expect(
      find.text('Nenhum agendamento encontrado para este WhatsApp.'),
      findsOneWidget,
    );
  });

  testWidgets('proximaData nula não renderiza a linha de próxima data', (
    tester,
  ) async {
    when(
      () => repo.locateOwnBookings(
        barbeariaId: any(named: 'barbeariaId'),
        whatsappDigits: any(named: 'whatsappDigits'),
      ),
    ).thenAnswer(
      (_) async => buildBookingLocateResult(
        pendenteCount: 0,
        proximaData: null,
        temHistorico: true,
      ),
    );

    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '(11) 99999-9999');
    await tester.tap(find.text('Conferir'));
    await tester.pumpAndSettle();

    expect(
      find.text('Você tem 0 agendamento(s) pendente(s).'),
      findsOneWidget,
    );
    expect(find.textContaining('O mais próximo é em'), findsNothing);
  });

  testWidgets('erro de rede mostra mensagem genérica', (tester) async {
    when(
      () => repo.locateOwnBookings(
        barbeariaId: any(named: 'barbeariaId'),
        whatsappDigits: any(named: 'whatsappDigits'),
      ),
    ).thenThrow(Exception('falha de rede'));

    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '(11) 99999-9999');
    await tester.tap(find.text('Conferir'));
    await tester.pumpAndSettle();

    expect(find.text('Erro ao buscar. Tente novamente.'), findsOneWidget);
  });

  testWidgets('navega para a tela de detalhe manual', (tester) async {
    await pumpScreen(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Já tenho meu código de gestão'));
    await tester.pumpAndSettle();

    expect(find.text('Gerenciar agendamento'), findsOneWidget);
  });
}
