import 'package:supabase_flutter/supabase_flutter.dart';

import '../env/env.dart';

/// Inicializa o client global do `supabase_flutter` usando as credenciais
/// lidas de [Env]. Deve ser chamado uma única vez, em `main.dart`, antes de
/// `runApp`.
///
/// Nenhuma chave é embarcada aqui: `Env.supabaseUrl`/`Env.supabaseAnonKey`
/// só existem se fornecidas via `--dart-define-from-file` no momento do
/// build/run.
Future<void> initSupabase() async {
  await Supabase.initialize(
    url: Env.supabaseUrl,
    // `publishableKey` é o novo nome do parâmetro na API do
    // supabase_flutter (`anonKey` está deprecado); o valor continua sendo
    // a mesma anon key documentada em docs/FLUTTER_HANDOFF.md §3.3.
    publishableKey: Env.supabaseAnonKey,
  );
}

/// Atalho para o client Supabase inicializado.
SupabaseClient get supabase => Supabase.instance.client;
