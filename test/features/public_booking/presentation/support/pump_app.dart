// Infraestrutura de teste (não é código de produção) para os testes de
// widget do fluxo público de agendamento.
//
// [pumpApp] monta uma árvore equivalente à de `CortePlusApp`
// (`lib/main.dart`): mesmo `theme: AppTheme.dark` (as telas redesenhadas
// leem `Theme.of(context).extension<DesignTokens>()!`, que só existe nesse
// tema), mesmos `localizationsDelegates`/`locale: Locale('pt', 'BR')`,
// dentro de um `ProviderScope` com [overrides] (tipicamente
// `publicBookingRepositoryProvider` mockado, ver `support/mocks.dart`).
//
// Decisão técnica: em vez de importar o `appRouter` global de
// `core/router/app_router.dart` (um singleton `GoRouter`), este helper
// monta um router local com as mesmas rotas. Um `GoRouter` é stateful
// (mantém pilha de navegação) — reusar o singleton de produção entre testes
// vazaria histórico de navegação de um teste para o outro. Duplicar a
// declaração de rotas aqui também evita qualquer tentação de alterar
// `app_router.dart` só para viabilizar teste (fora do escopo desta tarefa:
// não tocar em lógica/tela de produção).
library;

import 'package:corte_plus/core/theme/app_theme.dart';
import 'package:corte_plus/features/public_booking/presentation/booking_confirmation_screen.dart';
import 'package:corte_plus/features/public_booking/presentation/booking_detail_screen.dart';
import 'package:corte_plus/features/public_booking/presentation/locate_booking_screen.dart';
import 'package:corte_plus/features/public_booking/presentation/public_booking_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Chamar em `setUpAll` de cada arquivo de teste que use [pumpApp] — mesma
/// inicialização de `intl` feita em `main()` (`lib/main.dart`), necessária
/// para `DateFormat(..., 'pt_BR')` e para o `DatePicker` em português.
Future<void> initPumpAppTestBindings() async {
  await initializeDateFormatting('pt_BR');
}

GoRouter _buildTestRouter(String initialLocation, Object? initialExtra) {
  return GoRouter(
    initialLocation: initialLocation,
    initialExtra: initialExtra,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('Corte+'))),
      ),
      GoRoute(
        path: '/:slug',
        builder: (context, state) =>
            PublicBookingScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: '/:slug/confirmacao',
        builder: (context, state) {
          final args = state.extra;
          if (args is! BookingConfirmationArgs) {
            return const Scaffold(
              body: Center(child: Text('Navegação inválida.')),
            );
          }
          return BookingConfirmationScreen(args: args);
        },
      ),
      GoRoute(
        path: '/:slug/meus-agendamentos',
        builder: (context, state) =>
            LocateBookingScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: '/:slug/agendamento/manual',
        builder: (context, state) =>
            BookingDetailScreen(slug: state.pathParameters['slug']!),
      ),
    ],
  );
}

/// Monta a árvore de widgets padrão para os testes de widget do fluxo
/// público de agendamento. Ver comentário de topo de arquivo para o
/// racional do router local.
Future<void> pumpApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
  String initialLocation = '/',
  Object? initialExtra,
}) async {
  final router = _buildTestRouter(initialLocation, initialExtra);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        theme: AppTheme.dark,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('pt', 'BR')],
        locale: const Locale('pt', 'BR'),
        routerConfig: router,
      ),
    ),
  );
}
