/// Leitura de configuração de ambiente injetada via
/// `--dart-define-from-file=dart_defines/<ambiente>.json` na hora do build/run.
///
/// Nenhum valor real é lido em tempo de compilação a partir deste arquivo:
/// os valores vêm exclusivamente do arquivo de defines passado na linha de
/// comando. Veja `dart_defines/staging.example.json` para o formato esperado.
class Env {
  const Env._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Indica se as defines obrigatórias foram fornecidas no build atual.
  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
