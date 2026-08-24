// Testes de widget da tela de confirmação de agendamento
// (`BookingConfirmationScreen`). `BookingCodeStorage` é substituída por
// [FakeBookingCodeStorage] (em memória, ver `support/mocks.dart`) via
// override de `bookingCodeStorageProvider` — evita depender do plugin real
// de `flutter_secure_storage` (sem implementação de plataforma disponível
// em teste de widget puro).
import 'package:corte_plus/features/public_booking/application/public_booking_providers.dart';
import 'package:corte_plus/features/public_booking/presentation/booking_confirmation_screen.dart';
import 'package:corte_plus/models/booking.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  late FakeBookingCodeStorage storage;
  late MockPublicBookingRepository repo;

  setUp(() {
    storage = FakeBookingCodeStorage();
    // `PublicBookingRepository` real depende do client Supabase global
    // (nunca inicializado em teste de widget) — mockado aqui só para os
    // botões "Voltar ao início"/"Gerenciar este agendamento" poderem
    // navegar para telas que watcham `barbeariaBySlugProvider` sem
    // derrubar o teste; os testes deste arquivo não fazem asserção sobre o
    // repositório em si (isso é coberto por
    // `public_booking_screen_test.dart`/`booking_detail_screen_test.dart`).
    repo = MockPublicBookingRepository();
    when(
      () => repo.fetchBarbeariaBySlug('barbearia-teste'),
    ).thenAnswer((_) async => buildBarbearia());
    when(
      () => repo.fetchServicos(fixtureBarbeariaId),
    ).thenAnswer((_) async => buildServicos());
  });

  List<Override> overrides() => [
    bookingCodeStorageProvider.overrideWithValue(storage),
    publicBookingRepositoryProvider.overrideWithValue(repo),
  ];

  BookingConfirmationArgs buildArgs({List<BookingCreatedItem>? items}) {
    return BookingConfirmationArgs(
      slug: 'barbearia-teste',
      barbeariaId: fixtureBarbeariaId,
      items:
          items ??
          [
            buildBookingCreatedItem(
              atendimentoId: 'cccccccc-0000-0000-0000-000000000001',
              servicoNome: 'Corte',
              valorPago: 40,
              horaInicio: '10:00:00',
              codigoGestao: 'ABC123',
            ),
            buildBookingCreatedItem(
              atendimentoId: 'cccccccc-0000-0000-0000-000000000002',
              servicoNome: 'Barba',
              valorPago: 25,
              horaInicio: '10:30:00',
              codigoGestao: 'ABC123',
            ),
          ],
    );
  }

  Future<void> pumpConfirmation(
    WidgetTester tester, {
    BookingConfirmationArgs? args,
  }) {
    return pumpApp(
      tester,
      overrides: overrides(),
      initialLocation: '/barbearia-teste/confirmacao',
      initialExtra: args ?? buildArgs(),
    );
  }

  testWidgets('mostra a lista de itens agendados e o total', (tester) async {
    await pumpConfirmation(tester);
    await tester.pumpAndSettle();

    expect(find.text('Corte'), findsOneWidget);
    expect(find.text('Barba'), findsOneWidget);
    expect(find.textContaining('10:00'), findsOneWidget);
    expect(find.textContaining('10:30'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    // 40 + 25 = 65.
    expect(find.textContaining('65,00'), findsOneWidget);
  });

  testWidgets('exibe o código de gestão compartilhado pelos itens', (
    tester,
  ) async {
    await pumpConfirmation(tester);
    await tester.pumpAndSettle();

    expect(find.text('ABC123'), findsOneWidget);
    expect(find.text('Guarde este código'), findsOneWidget);
  });

  testWidgets('botão copiar chama Clipboard.setData com o código e mostra snackbar', (
    tester,
  ) async {
    final copiedValues = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedValues.add((call.arguments as Map)['text'] as String);
          }
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await pumpConfirmation(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.copy));
    await tester.pump();

    expect(copiedValues, ['ABC123']);
    expect(find.text('Código copiado!'), findsOneWidget);
  });

  testWidgets('persistência bem-sucedida atualiza a mensagem de status', (
    tester,
  ) async {
    await pumpConfirmation(tester);
    await tester.pumpAndSettle();

    expect(find.text('Também salvo neste dispositivo.'), findsOneWidget);
    expect(storage.savedEntries, hasLength(2));
    expect(
      storage.savedEntries.every((e) => e['codigoGestao'] == 'ABC123'),
      isTrue,
    );
  });

  testWidgets(
    'falha ao persistir localmente mostra aviso mas não trava a tela',
    (tester) async {
      storage.shouldThrow = true;

      await pumpConfirmation(tester);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Não foi possível salvar este código neste dispositivo — copie-o agora.',
        ),
        findsOneWidget,
      );
      // A tela continua plenamente utilizável: código visível, botões
      // de navegação presentes.
      expect(find.text('ABC123'), findsOneWidget);
      expect(find.text('Voltar ao início'), findsOneWidget);
      expect(find.text('Gerenciar este agendamento'), findsOneWidget);
    },
  );

  testWidgets('botão "Voltar ao início" navega para a tela de agendamento', (
    tester,
  ) async {
    await pumpConfirmation(tester);
    await tester.pumpAndSettle();

    // O redesign visual (ícone de sucesso + cards com mais respiro) empurra
    // o botão para fora da viewport fixa do teste (800x600) — precisa
    // rolar até ele antes de tocar, como já é feito em outros testes deste
    // fluxo (ver `public_booking_screen_test.dart`).
    await tester.ensureVisible(find.text('Voltar ao início'));
    await tester.pump();
    await tester.tap(find.text('Voltar ao início'));
    await tester.pumpAndSettle();

    // Volta para a tela de entrada do fluxo público (`/:slug`), que
    // recarrega a barbearia e o formulário do zero.
    expect(find.text('Barbearia Teste'), findsOneWidget);
    expect(find.text('Seus dados'), findsOneWidget);
  });

  testWidgets(
    'botão "Gerenciar este agendamento" navega para a tela de gestão manual',
    (tester) async {
      await pumpConfirmation(tester);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Gerenciar este agendamento'));
      await tester.pump();
      await tester.tap(find.text('Gerenciar este agendamento'));
      await tester.pumpAndSettle();

      expect(find.text('Gerenciar agendamento'), findsOneWidget);
    },
  );
}
