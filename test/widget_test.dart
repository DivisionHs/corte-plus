// Smoke test do bootstrap do app.
//
// Nesta etapa não há nenhuma lógica de domínio para testar — só confirma
// que `CortePlusApp` sobe e renderiza a rota placeholder (`/`) sem lançar
// exceção. As telas do fluxo público de agendamento (`/:slug`, ...)
// dependem do client Supabase inicializado (não acontece em teste sem
// `--dart-define-from-file`), então não são exercitadas por este smoke
// test — a lógica pura delas é testada isoladamente em
// `test/features/public_booking/`.

import 'package:corte_plus/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CortePlusApp sobe e mostra a tela placeholder', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: CortePlusApp()),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Corte+'), findsOneWidget);
  });
}
