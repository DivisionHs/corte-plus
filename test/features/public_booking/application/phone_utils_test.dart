import 'package:corte_plus/features/public_booking/application/phone_utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('onlyDigits', () {
    test('remove tudo que não for dígito', () {
      expect(onlyDigits('(11) 99999-9999'), '11999999999');
    });

    test('mantém string vazia como vazia', () {
      expect(onlyDigits(''), '');
    });
  });

  group('isValidWhatsapp', () {
    test('exige no mínimo 10 dígitos, mesmo mínimo das RPCs no servidor', () {
      expect(isValidWhatsapp('999999999'), isFalse); // 9 dígitos
      expect(isValidWhatsapp('(11) 3333-4444'), isTrue); // 10 dígitos (fixo)
      expect(isValidWhatsapp('(11) 99999-9999'), isTrue); // 11 dígitos (celular)
    });
  });

  group('buildWhatsappMaskFormatter', () {
    test('formata dígitos digitados no padrão (XX) XXXXX-XXXX', () {
      final formatter = buildWhatsappMaskFormatter();
      var value = const TextEditingValue();
      for (final digit in '11999999999'.split('')) {
        final newValue = TextEditingValue(
          text: value.text + digit,
          selection: TextSelection.collapsed(offset: value.text.length + 1),
        );
        value = formatter.formatEditUpdate(value, newValue);
      }
      expect(value.text, '(11) 99999-9999');
    });
  });
}
