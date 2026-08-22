import 'package:corte_plus/features/public_booking/application/time_slot_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildTimeSlots', () {
    test('gera slots de 30 em 30 minutos entre abertura e fechamento', () {
      final slots = buildTimeSlots(abertura: '08:00', fechamento: '09:30');
      expect(slots, ['08:00', '08:30', '09:00']);
    });

    test('aceita horários no formato HH:mm:ss (tipo time do Postgres)', () {
      final slots = buildTimeSlots(
        abertura: '08:00:00',
        fechamento: '09:00:00',
      );
      expect(slots, ['08:00', '08:30']);
    });

    test('não inclui o horário de fechamento na grade', () {
      final slots = buildTimeSlots(abertura: '08:00', fechamento: '08:30');
      expect(slots, ['08:00']);
    });
  });

  group('computeBusySlots', () {
    final grade = buildTimeSlots(abertura: '08:00', fechamento: '10:00');

    test('marca só o slot exato como ocupado quando a duração é 30 min', () {
      final busy = computeBusySlots(
        horariosOcupados: ['09:00:00'],
        grade: grade,
        duracaoTotalMinutos: 30,
      );
      expect(busy, {'09:00'});
    });

    test(
      'empurra o bloqueio para os slots seguintes quando a duração total '
      'do que está sendo agendado agora é maior que 30 min',
      () {
        // Cliente está tentando agendar 90 min a partir de qualquer slot;
        // um agendamento já ocupado às 09:00 deve bloquear também os slots
        // que colidiriam com esse bloco de 90 min.
        final busy = computeBusySlots(
          horariosOcupados: ['09:00:00'],
          grade: grade,
          duracaoTotalMinutos: 90,
        );
        // 08:00 (90min) cobre até 09:30 -> colide com 09:00 -> ocupado.
        // 08:30 (90min) cobre até 10:00 -> colide -> ocupado.
        // 09:00 é o próprio ocupado.
        expect(busy, {'08:00', '08:30', '09:00'});
      },
    );

    test('não marca nada como ocupado quando não há horários ocupados', () {
      final busy = computeBusySlots(
        horariosOcupados: const [],
        grade: grade,
        duracaoTotalMinutos: 30,
      );
      expect(busy, isEmpty);
    });
  });

  group('isDataSelecionavel', () {
    test('rejeita datas passadas', () {
      final ontem = DateTime.now().subtract(const Duration(days: 1));
      expect(
        isDataSelecionavel(
          ontem,
          diasTrabalho: {1, 2, 3, 4, 5, 6, 7},
          diasFolga: const {},
        ),
        isFalse,
      );
    });

    test('rejeita dias fora de diasTrabalho', () {
      final domingo = DateTime(2026, 8, 23); // domingo
      expect(domingo.weekday, DateTime.sunday);
      expect(
        isDataSelecionavel(
          domingo,
          diasTrabalho: {
            DateTime.monday,
            DateTime.tuesday,
            DateTime.wednesday,
            DateTime.thursday,
            DateTime.friday,
            DateTime.saturday,
          },
          diasFolga: const {},
        ),
        isFalse,
      );
    });

    test('rejeita datas em diasFolga', () {
      final data = DateTime(2026, 9, 7);
      expect(
        isDataSelecionavel(
          data,
          diasTrabalho: {data.weekday},
          diasFolga: {'2026-09-07'},
        ),
        isFalse,
      );
    });

    test('aceita data futura, em dia útil, fora de diasFolga', () {
      final data = DateTime(2026, 9, 7);
      expect(
        isDataSelecionavel(
          data,
          diasTrabalho: {data.weekday},
          diasFolga: const {},
        ),
        isTrue,
      );
    });
  });

  test('formatDateYmd formata como yyyy-MM-dd', () {
    expect(formatDateYmd(DateTime(2026, 3, 5)), '2026-03-05');
  });
}
