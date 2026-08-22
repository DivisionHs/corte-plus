import '../../../models/booking_write_result.dart';
import '../../../models/create_booking_error.dart';

/// Mensagens genéricas e uniformes: nunca diferenciar "telefone errado" de
/// "código errado" de "agendamento inexistente" — qualquer rejeição de
/// identidade/posse usa exatamente a mesma frase, para não servir de
/// oráculo que permita atacar cada fator separadamente (mesma regra de
/// `buzz-metrics/src/lib/bookingSecurity.ts`, `GENERIC_DENIED_MESSAGE`).
const String genericDeniedMessage =
    'Não foi possível verificar este agendamento. Confira o WhatsApp e o '
    'código informados e tente novamente.';

const String conflictMessage = 'Este horário já está ocupado. Escolha outro.';

const String duplicateMessage =
    'Você já tem um agendamento pendente nesta data.';

/// Funções puras (sem dependência de Flutter/Supabase) para interpretar os
/// erros conhecidos das RPCs do fluxo público de agendamento. Mantidas
/// separadas da camada de dados para serem testáveis isoladamente.
///
/// Traduz o texto de uma exceção lançada por `create_public_booking`
/// (`RAISE EXCEPTION 'codigo_curto'`) para um [CreateBookingErrorCode].
CreateBookingErrorCode parseCreateBookingErrorCode(String? rawMessage) {
  final msg = rawMessage ?? '';
  if (msg.contains('agendamento_duplicado')) {
    return CreateBookingErrorCode.agendamentoDuplicado;
  }
  if (msg.contains('horario_indisponivel')) {
    return CreateBookingErrorCode.horarioIndisponivel;
  }
  if (msg.contains('telefone_invalido')) {
    return CreateBookingErrorCode.telefoneInvalido;
  }
  if (msg.contains('nome_invalido')) {
    return CreateBookingErrorCode.nomeInvalido;
  }
  if (msg.contains('servico_invalido')) {
    return CreateBookingErrorCode.servicoInvalido;
  }
  return CreateBookingErrorCode.desconhecido;
}

String createBookingErrorMessage(CreateBookingErrorCode code) {
  switch (code) {
    case CreateBookingErrorCode.agendamentoDuplicado:
      return duplicateMessage;
    case CreateBookingErrorCode.horarioIndisponivel:
      return conflictMessage;
    case CreateBookingErrorCode.telefoneInvalido:
      return 'Preencha seu WhatsApp corretamente.';
    case CreateBookingErrorCode.nomeInvalido:
      return 'Preencha seu nome.';
    case CreateBookingErrorCode.servicoInvalido:
      return 'Selecione pelo menos um serviço.';
    case CreateBookingErrorCode.desconhecido:
      return 'Erro ao enviar agendamento. Tente novamente.';
  }
}

/// Mapeia o `motivo` das RPCs de mutação (`{ sucesso, motivo }`) para uma
/// mensagem de usuário. Só `conflito_horario` é seguro de diferenciar (é
/// regra de negócio disclosable); qualquer outro valor — incluindo
/// [WriteMotivo.desconhecido], nunca visto na prática mas tratado sem
/// lançar exceção — cai na mensagem genérica única.
String writeMotivoMessage(WriteMotivo motivo) {
  if (motivo == WriteMotivo.conflitoHorario) return conflictMessage;
  return genericDeniedMessage;
}
