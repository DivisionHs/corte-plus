import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

/// Remove tudo que não for dígito. É o formato exigido pelos parâmetros
/// `_whatsapp` das RPCs (elas mesmas normalizam com
/// `regexp_replace(..., '\D', '', 'g')` no servidor, mas o app já envia
/// normalizado).
String onlyDigits(String value) => value.replaceAll(RegExp(r'\D'), '');

/// As RPCs exigem no mínimo 10 dígitos (`length(_digits) < 10` em
/// `create_public_booking`, `locate_own_bookings`, `get_booking_detail`) —
/// mesmo mínimo validado aqui antes de habilitar os botões de ação.
bool isValidWhatsapp(String value) => onlyDigits(value).length >= 10;

/// Máscara de exibição para o campo de WhatsApp, no padrão brasileiro de
/// celular: `(11) 99999-9999`.
MaskTextInputFormatter buildWhatsappMaskFormatter() {
  return MaskTextInputFormatter(
    mask: '(##) #####-####',
    filter: {'#': RegExp(r'[0-9]')},
  );
}
