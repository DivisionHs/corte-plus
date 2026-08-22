import 'package:corte_plus/features/public_booking/presentation/widgets/time_slot_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  required List<String> slots,
  required Set<String> busySlots,
  required String? selected,
  required ValueChanged<String> onSelect,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: TimeSlotGrid(
          slots: slots,
          busySlots: busySlots,
          selected: selected,
          onSelect: onSelect,
        ),
      ),
    ),
  );
}

void main() {
  const slots = ['08:00', '08:30', '09:00'];

  testWidgets('renderiza um ChoiceChip por slot', (tester) async {
    await _pump(
      tester,
      slots: slots,
      busySlots: const {},
      selected: null,
      onSelect: (_) {},
    );

    expect(find.byType(ChoiceChip), findsNWidgets(3));
    for (final slot in slots) {
      expect(find.text(slot), findsOneWidget);
    }
  });

  testWidgets('slots ocupados ficam desabilitados (onSelected nulo)', (
    tester,
  ) async {
    await _pump(
      tester,
      slots: slots,
      busySlots: const {'08:30'},
      selected: null,
      onSelect: (_) {},
    );

    final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)).toList();
    final busyChip = chips.firstWhere(
      (c) => (c.label as Text).data == '08:30',
    );
    expect(busyChip.onSelected, isNull);

    final freeChip = chips.firstWhere((c) => (c.label as Text).data == '08:00');
    expect(freeChip.onSelected, isNotNull);
  });

  testWidgets('tocar num slot ocupado não chama onSelect', (tester) async {
    final calls = <String>[];
    await _pump(
      tester,
      slots: slots,
      busySlots: const {'08:30'},
      selected: null,
      onSelect: calls.add,
    );

    await tester.tap(find.text('08:30'), warnIfMissed: false);
    await tester.pump();

    expect(calls, isEmpty);
  });

  testWidgets('slot selecionado aparece marcado como selected', (
    tester,
  ) async {
    await _pump(
      tester,
      slots: slots,
      busySlots: const {},
      selected: '09:00',
      onSelect: (_) {},
    );

    final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)).toList();
    final selectedChip = chips.firstWhere(
      (c) => (c.label as Text).data == '09:00',
    );
    expect(selectedChip.selected, isTrue);

    final otherChip = chips.firstWhere((c) => (c.label as Text).data == '08:00');
    expect(otherChip.selected, isFalse);
  });

  testWidgets('tocar num slot livre chama onSelect com o horário certo', (
    tester,
  ) async {
    final calls = <String>[];
    await _pump(
      tester,
      slots: slots,
      busySlots: const {},
      selected: null,
      onSelect: calls.add,
    );

    await tester.tap(find.text('08:00'));
    await tester.pump();

    expect(calls, ['08:00']);
  });

  testWidgets('lista vazia mostra mensagem de nenhum horário disponível', (
    tester,
  ) async {
    await _pump(
      tester,
      slots: const [],
      busySlots: const {},
      selected: null,
      onSelect: (_) {},
    );

    expect(find.byType(ChoiceChip), findsNothing);
    expect(
      find.text('Nenhum horário disponível para esta data.'),
      findsOneWidget,
    );
  });
}
