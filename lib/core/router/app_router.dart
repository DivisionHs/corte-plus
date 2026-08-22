import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/public_booking/presentation/booking_confirmation_screen.dart';
import '../../features/public_booking/presentation/booking_detail_screen.dart';
import '../../features/public_booking/presentation/locate_booking_screen.dart';
import '../../features/public_booking/presentation/public_booking_screen.dart';

/// Configuração de rotas do app.
///
/// A entrada do fluxo público de agendamento é sempre por slug da
/// barbearia (`/:slug`), consistente com o link que o cliente recebe (ver
/// `docs/FLUTTER_HANDOFF.md`). Fora do fluxo público (reagendar, trocar
/// serviço, adicionar serviço, Realtime, dono/barbeiro, login) está fora de
/// escopo desta tarefa — sem rotas aqui ainda.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const _PlaceholderHomeScreen(),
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
          return const _InvalidNavigationScreen();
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

class _PlaceholderHomeScreen extends StatelessWidget {
  const _PlaceholderHomeScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Corte+\n\nAcesse pelo link da sua barbearia (ex.: /minha-barbearia).',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _InvalidNavigationScreen extends StatelessWidget {
  const _InvalidNavigationScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Navegação inválida.')),
    );
  }
}
