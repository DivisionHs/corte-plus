// Testes de widget de `TimeSlotButtonGrid`/`TimeSlotButton`
// (`lib/shared/widgets/time_slot_button_grid.dart`) — substituem a antiga
// `TimeSlotGrid` (`ChoiceChip`-based, removida na Fase 2 do redesign
// visual). Mesma cobertura de comportamento da suíte anterior
// (`time_slot_grid_test.dart`), adaptada ao novo widget.
import 'package:corte_plus/core/theme/app_theme.dart';
import 'package:corte_plus/shared/widgets/time_slot_button_grid.dart';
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
      theme: AppTheme.dark,
      home: Scaffold(
        body: TimeSlotButtonGrid(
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

  testWidgets('renderiza um TimeSlotButton por slot', (tester) async {
    await _pump(
      tester,
      slots: slots,
      busySlots: const {},
      selected: null,
      onSelect: (_) {},
    );

    expect(find.byType(TimeSlotButton), findsNWidgets(3));
    for (final slot in slots) {
      expect(find.text(slot), findsOneWidget);
    }
  });

  testWidgets('slots ocupados ficam desabilitados (onTap nulo)', (
    tester,
  ) async {
    await _pump(
      tester,
      slots: slots,
      busySlots: const {'08:30'},
      selected: null,
      onSelect: (_) {},
    );

    final buttons = tester
        .widgetList<TimeSlotButton>(find.byType(TimeSlotButton))
        .toList();
    final busyButton = buttons.firstWhere((w) => w.slot == '08:30');
    expect(busyButton.busy, isTrue);
    expect(busyButton.onTap, isNull);

    final freeButton = buttons.firstWhere((w) => w.slot == '08:00');
    expect(freeButton.busy, isFalse);
    expect(freeButton.onTap, isNotNull);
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

    final buttons = tester
        .widgetList<TimeSlotButton>(find.byType(TimeSlotButton))
        .toList();
    final selectedButton = buttons.firstWhere((w) => w.slot == '09:00');
    expect(selectedButton.selected, isTrue);

    final otherButton = buttons.firstWhere((w) => w.slot == '08:00');
    expect(otherButton.selected, isFalse);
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

    expect(find.byType(TimeSlotButton), findsNothing);
    expect(
      find.text('Nenhum horário disponível para esta data.'),
      findsOneWidget,
    );
  });
}
