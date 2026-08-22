// Infraestrutura de teste (não é código de produção).
//
// [MockPublicBookingRepository] mocka a única fronteira com o backend usada
// pelas telas do fluxo público (`PublicBookingRepository`, ver
// `lib/features/public_booking/data/public_booking_repository.dart`) — os
// providers Riverpod que dependem dela (`barbeariaBySlugProvider`,
// `servicosByBarbeariaProvider`, os `StateNotifierProvider.family` de cada
// controller) são exercitados de verdade nos testes de widget, só a camada
// de I/O é substituída.
library;

import 'package:corte_plus/features/public_booking/application/booking_code_storage.dart';
import 'package:corte_plus/features/public_booking/data/public_booking_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockPublicBookingRepository extends Mock
    implements PublicBookingRepository {}

/// Registra os valores de fallback usados por `mocktail` para argumentos
/// posicionais/nomeados que não têm um valor "zero" óbvio — necessário
/// antes de usar `any()`/`captureAny()` para um parâmetro `DateTime`
/// (`fetchHorariosOcupados(data: ...)`). Chamar uma vez, em `setUpAll`.
void registerPublicBookingFallbackValues() {
  registerFallbackValue(DateTime(2026, 1, 1));
}

/// Fake em memória de [BookingCodeStorage] — evita depender da
/// implementação real de `flutter_secure_storage` (sem plugin de
/// plataforma disponível em testes de widget puro). [shouldThrow] simula
/// falha de persistência local, usada em
/// `booking_confirmation_screen_test.dart` para confirmar que a tela de
/// confirmação continua utilizável mesmo quando salvar o código falha.
class FakeBookingCodeStorage extends BookingCodeStorage {
  FakeBookingCodeStorage();

  bool shouldThrow = false;

  final List<Map<String, dynamic>> _entries = [];

  /// Cópia das entradas salvas até agora — só para asserção em teste, a
  /// classe real não expõe isso.
  List<Map<String, dynamic>> get savedEntries => List.unmodifiable(_entries);

  @override
  Future<void> saveCode({
    required String barbeariaId,
    required String atendimentoId,
    required String codigoGestao,
  }) async {
    if (shouldThrow) {
      throw Exception('Falha simulada ao salvar código localmente.');
    }
    _entries.add({
      'barbeariaId': barbeariaId,
      'atendimentoId': atendimentoId,
      'codigoGestao': codigoGestao,
    });
  }

  @override
  Future<List<Map<String, dynamic>>> readAll() async {
    if (shouldThrow) {
      throw Exception('Falha simulada ao ler códigos localmente.');
    }
    return savedEntries;
  }
}
