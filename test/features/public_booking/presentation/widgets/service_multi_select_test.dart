import 'package:corte_plus/features/public_booking/presentation/widgets/service_multi_select.dart';
import 'package:corte_plus/models/servico.dart';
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
      home: Scaffold(
        body: ServiceMultiSelect(
          servicos: servicos,
          selectedIds: selectedIds,
          onToggle: onToggle,
        ),
      ),
    ),
  );
}

void main() {
  final servicos = [_servico('1', 'Corte'), _servico('2', 'Barba')];

  testWidgets('renderiza um CheckboxListTile por serviço', (tester) async {
    await _pump(
      tester,
      servicos: servicos,
      selectedIds: const {},
      onToggle: (_) {},
    );

    expect(find.byType(CheckboxListTile), findsNWidgets(2));
    expect(find.text('Corte'), findsOneWidget);
    expect(find.text('Barba'), findsOneWidget);
  });

  testWidgets('toggle de um serviço chama onToggle exatamente uma vez com o id certo', (
    tester,
  ) async {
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
  });

  testWidgets('mostra múltiplos serviços selecionados simultaneamente', (
    tester,
  ) async {
    await _pump(
      tester,
      servicos: servicos,
      selectedIds: const {'1', '2'},
      onToggle: (_) {},
    );

    final checkboxes = tester
        .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
        .toList();
    expect(checkboxes, hasLength(2));
    expect(checkboxes.every((c) => c.value == true), isTrue);
  });

  testWidgets('serviço não selecionado aparece desmarcado mesmo com outro selecionado', (
    tester,
  ) async {
    await _pump(
      tester,
      servicos: servicos,
      selectedIds: const {'1'},
      onToggle: (_) {},
    );

    final checkboxes = tester
        .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
        .toList();
    expect(checkboxes[0].value, isTrue);
    expect(checkboxes[1].value, isFalse);
  });
}
