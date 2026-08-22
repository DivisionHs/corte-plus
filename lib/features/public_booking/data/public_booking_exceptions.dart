import '../../../core/errors/app_exception.dart';
import '../../../models/create_booking_error.dart';
import '../application/booking_error_messages.dart';

/// Lançada quando `.from('barbearias').eq('slug', slug)` não encontra
/// nenhuma linha — link de agendamento inválido/desatualizado.
class BarbeariaNaoEncontradaException extends AppException {
  const BarbeariaNaoEncontradaException()
    : super('Barbearia não encontrada. Confira o link.');
}

/// Traduz uma falha de `create_public_booking` (`PostgrestException`, ver
/// `PublicBookingRepository.createPublicBooking`) para um dos códigos de
/// negócio conhecidos (`nome_invalido`, `telefone_invalido`,
/// `servico_invalido`, `agendamento_duplicado`, `horario_indisponivel`).
class CreatePublicBookingException extends AppException {
  CreatePublicBookingException(this.code) : super(createBookingErrorMessage(code));

  final CreateBookingErrorCode code;

  factory CreatePublicBookingException.fromPostgrestMessage(
    String? rawMessage,
  ) {
    return CreatePublicBookingException(
      parseCreateBookingErrorCode(rawMessage),
    );
  }
}
