// Testes de widget de `ServiceSelectableCard`
// (`lib/shared/widgets/service_selectable_card.dart`) — substitui o antigo
// `CheckboxListTile` de `ServiceMultiSelect` (removida na Fase 2 do
// redesign visual). Mesma cobertura de comportamento da suíte anterior
// (`service_multi_select_test.dart`), adaptada ao novo widget: um card por
// serviço, numa grade externa (montada por quem usa o widget — a própria
// tela), em vez de uma lista de `CheckboxListTile`.
import 'package:corte_plus/core/theme/app_theme.dart';
import 'package:corte_plus/models/servico.dart';
import 'package:corte_plus/shared/widgets/service_selectable_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Servico _servico(String id, String nome) =>
    Servico(id: id, nome: nome, preco: 40, duracaoMinutos: 30);

Future<void> _pump(
  WidgetTester tester, {
  required List<Servico> servicos,
  required Set<String> selectedIds,
  required ValueChanged<String> onToggle,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: Column(
          children: servicos
              .map(
                (s) => ServiceSelectableCard(
                  servico: s,
                  selected: selectedIds.contains(s.id),
                  onTap: () => onToggle(s.id),
                ),
              )
              .toList(),
        ),
      ),
    ),
  );
}

void main() {
  final servicos = [_servico('1', 'Corte'), _servico('2', 'Barba')];

  testWidgets('renderiza um ServiceSelectableCard por serviço', (
    tester,
  ) async {
    await _pump(
      tester,
      servicos: servicos,
      selectedIds: const {},
      onToggle: (_) {},
    );

    expect(find.byType(ServiceSelectableCard), findsNWidgets(2));
    expect(find.text('Corte'), findsOneWidget);
    expect(find.text('Barba'), findsOneWidget);
  });

  testWidgets(
    'toque em um serviço chama onTap exatamente uma vez com o id certo',
    (tester) async {
      final calls = <String>[];
      await _pump(
        tester,
        servicos: servicos,
        selectedIds: const {},
        onToggle: calls.add,
      );

      await tester.tap(find.text('Corte'));
      await tester.pump();

      expect(calls, ['1']);
    },
  );

  testWidgets('mostra múltiplos serviços selecionados simultaneamente', (
    tester,
  ) async {
    await _pump(
      tester,
      servicos: servicos,
      selectedIds: const {'1', '2'},
      onToggle: (_) {},
    );

    final cards = tester
        .widgetList<ServiceSelectableCard>(find.byType(ServiceSelectableCard))
        .toList();
    expect(cards, hasLength(2));
    expect(cards.every((c) => c.selected), isTrue);
  });

  testWidgets(
    'serviço não selecionado aparece desmarcado mesmo com outro selecionado',
    (tester) async {
      await _pump(
        tester,
        servicos: servicos,
        selectedIds: const {'1'},
        onToggle: (_) {},
      );

      final cards = tester
          .widgetList<ServiceSelectableCard>(
            find.byType(ServiceSelectableCard),
          )
          .toList();
      final corte = cards.firstWhere((c) => c.servico.id == '1');
      final barba = cards.firstWhere((c) => c.servico.id == '2');
      expect(corte.selected, isTrue);
      expect(barba.selected, isFalse);
    },
  );
}
