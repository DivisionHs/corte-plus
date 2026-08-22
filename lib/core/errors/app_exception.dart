/// Tipos de erro de aplicação, independentes da origem (Supabase, rede,
/// validação local, etc.). As camadas de dados devem traduzir exceções de
/// terceiros (ex.: `PostgrestException`) para estes tipos antes de expor à
/// camada de apresentação.
///
/// `abstract` (não `sealed`) de propósito: os casos concretos de cada
/// feature (ex. `CreatePublicBookingException` em
/// `features/public_booking/data/`) vivem em outros arquivos/camadas, não
/// só nesta biblioteca.
abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Falha de comunicação com o backend (rede, timeout, servidor indisponível).
class NetworkException extends AppException {
  const NetworkException([super.message = 'Falha de conexão.']);
}

/// Falha inesperada, não mapeada para um tipo mais específico.
class UnknownAppException extends AppException {
  const UnknownAppException([super.message = 'Erro inesperado.']);
}
