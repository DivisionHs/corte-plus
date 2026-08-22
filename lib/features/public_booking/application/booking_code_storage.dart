import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persiste localmente, de forma segura (Keychain no iOS, Keystore/
/// EncryptedSharedPreferences no Android, via `flutter_secure_storage`), os
/// `codigo_gestao` recebidos na criação de agendamentos — **nunca** em
/// `shared_preferences` nem em log/print/analytics em texto plano (nenhum
/// método desta classe imprime o valor).
///
/// É só um apoio local: não há recuperação self-service se o dispositivo
/// for trocado/perdido, então a tela de confirmação também exibe o código
/// para o usuário copiar/anotar manualmente (ver
/// `presentation/booking_confirmation_screen.dart`) — nunca depender só
/// deste armazenamento.
class BookingCodeStorage {
  BookingCodeStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _storageKey = 'public_booking_codes_v1';

  final FlutterSecureStorage _storage;

  Future<void> saveCode({
    required String barbeariaId,
    required String atendimentoId,
    required String codigoGestao,
  }) async {
    final entries = await _readEntries();
    entries.add({
      'barbeariaId': barbeariaId,
      'atendimentoId': atendimentoId,
      'codigoGestao': codigoGestao,
      'salvoEm': DateTime.now().toIso8601String(),
    });
    await _storage.write(key: _storageKey, value: jsonEncode(entries));
  }

  /// Lê todas as entradas salvas localmente.
  Future<List<Map<String, dynamic>>> readAll() => _readEntries();

  Future<List<Map<String, dynamic>>> _readEntries() async {
    final raw = await _storage.read(key: _storageKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded.whereType<Map<String, dynamic>>().toList();
  }
}
