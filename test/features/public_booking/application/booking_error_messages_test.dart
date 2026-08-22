import 'package:corte_plus/features/public_booking/application/booking_error_messages.dart';
import 'package:corte_plus/models/booking_write_result.dart';
import 'package:corte_plus/models/create_booking_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseCreateBookingErrorCode', () {
    test('reconhece cada código de negócio conhecido', () {
      expect(
        parseCreateBookingErrorCode('agendamento_duplicado'),
        CreateBookingErrorCode.agendamentoDuplicado,
      );
      expect(
        parseCreateBookingErrorCode('horario_indisponivel'),
        CreateBookingErrorCode.horarioIndisponivel,
      );
      expect(
        parseCreateBookingErrorCode('telefone_invalido'),
        CreateBookingErrorCode.telefoneInvalido,
      );
      expect(
        parseCreateBookingErrorCode('nome_invalido'),
        CreateBookingErrorCode.nomeInvalido,
      );
      expect(
        parseCreateBookingErrorCode('servico_invalido'),
        CreateBookingErrorCode.servicoInvalido,
      );
    });

    test('cai em desconhecido para mensagens não mapeadas ou nulas', () {
      expect(
        parseCreateBookingErrorCode('algo totalmente diferente'),
        CreateBookingErrorCode.desconhecido,
      );
      expect(
        parseCreateBookingErrorCode(null),
        CreateBookingErrorCode.desconhecido,
      );
    });
  });

  test('createBookingErrorMessage tem uma mensagem para cada código', () {
    for (final code in CreateBookingErrorCode.values) {
      expect(createBookingErrorMessage(code), isNotEmpty);
    }
  });

  group('parseWriteMotivo', () {
    test('reconhece os três valores conhecidos do backend', () {
      expect(parseWriteMotivo('ok'), WriteMotivo.ok);
      expect(parseWriteMotivo('conflito_horario'), WriteMotivo.conflitoHorario);
      expect(parseWriteMotivo('nao_permitido'), WriteMotivo.naoPermitido);
    });

    test('nunca lança para um motivo fora do conjunto esperado', () {
      expect(
        () => parseWriteMotivo('algo_novo_que_o_backend_um_dia_devolva'),
        returnsNormally,
      );
      expect(
        parseWriteMotivo('algo_novo_que_o_backend_um_dia_devolva'),
        WriteMotivo.desconhecido,
      );
      expect(parseWriteMotivo(null), WriteMotivo.desconhecido);
    });
  });

  group('writeMotivoMessage', () {
    test('só conflito_horario tem mensagem diferenciada', () {
      expect(writeMotivoMessage(WriteMotivo.conflitoHorario), conflictMessage);
    });

    test('qualquer outro motivo cai na mensagem genérica única', () {
      expect(writeMotivoMessage(WriteMotivo.ok), genericDeniedMessage);
      expect(writeMotivoMessage(WriteMotivo.naoPermitido), genericDeniedMessage);
      expect(writeMotivoMessage(WriteMotivo.desconhecido), genericDeniedMessage);
    });
  });
}
