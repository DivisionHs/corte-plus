import 'package:corte_plus/models/barbearia.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Barbearia.fromMap parseia dias_trabalho para DateTime.weekday', () {
    final barbearia = Barbearia.fromMap({
      'id': 'b1',
      'nome_barbearia': 'Barbearia do Jhow',
      'slug': 'jhow',
      'horario_abertura': '08:00:00',
      'horario_fechamento': '19:00:00',
      'dias_trabalho': 'Segunda,Terça,Quarta,Quinta,Sexta,Sábado',
      'dias_folga': '',
    });

    expect(
      barbearia.diasTrabalho,
      {
        DateTime.monday,
        DateTime.tuesday,
        DateTime.wednesday,
        DateTime.thursday,
        DateTime.friday,
        DateTime.saturday,
      },
    );
    expect(barbearia.diasTrabalho.contains(DateTime.sunday), isFalse);
    expect(barbearia.diasFolga, isEmpty);
  });

  test('Barbearia.fromMap parseia dias_folga como conjunto de datas', () {
    final barbearia = Barbearia.fromMap({
      'id': 'b1',
      'nome_barbearia': 'Barbearia do Jhow',
      'slug': 'jhow',
      'horario_abertura': '08:00:00',
      'horario_fechamento': '19:00:00',
      'dias_trabalho': 'Segunda,Terça,Quarta,Quinta,Sexta,Sábado',
      'dias_folga': '2026-12-25, 2027-01-01',
    });

    expect(barbearia.diasFolga, {'2026-12-25', '2027-01-01'});
  });

  test('usa defaults sensatos quando dias_trabalho/dias_folga são nulos', () {
    final barbearia = Barbearia.fromMap({
      'id': 'b1',
      'nome_barbearia': 'Barbearia do Jhow',
      'slug': null,
      'horario_abertura': null,
      'horario_fechamento': null,
      'dias_trabalho': null,
      'dias_folga': null,
    });

    expect(barbearia.diasTrabalho, isNotEmpty);
    expect(barbearia.diasTrabalho.contains(DateTime.sunday), isFalse);
    expect(barbearia.diasFolga, isEmpty);
    expect(barbearia.horarioAbertura, '08:00:00');
    expect(barbearia.horarioFechamento, '19:00:00');
  });
}
