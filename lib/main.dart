import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/env/env.dart';
import 'core/router/app_router.dart';
import 'core/supabase/supabase_init.dart';

/// Bootstrap do app.
///
/// Inicializa o client Supabase (a partir de `--dart-define-from-file`, ver
/// `dart_defines/`) e os dados de formatação de data pt-BR (`intl`, usados
/// pelo `DatePicker` do fluxo de agendamento) antes de subir a árvore de
/// widgets, envolvida num `ProviderScope` (Riverpod) e nas rotas de
/// `core/router/app_router.dart`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('pt_BR');

  if (Env.isConfigured) {
    await initSupabase();
  } else {
    // Sem SUPABASE_URL/SUPABASE_ANON_KEY (nenhum --dart-define-from-file
    // foi passado): o app sobe mesmo assim, só sem client Supabase
    // inicializado. Qualquer tela que dependa de dados do backend (todo o
    // fluxo público de agendamento) não vai funcionar até rodar com
    // `--dart-define-from-file=dart_defines/<ambiente>.json` preenchido
    // localmente (nunca commitado).
    debugPrint(
      'Aviso: SUPABASE_URL/SUPABASE_ANON_KEY não configurados. '
      'Rode com --dart-define-from-file=dart_defines/<ambiente>.json.',
    );
  }

  runApp(const ProviderScope(child: CortePlusApp()));
}

class CortePlusApp extends StatelessWidget {
  const CortePlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Corte+',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('pt', 'BR')],
      locale: const Locale('pt', 'BR'),
      routerConfig: appRouter,
    );
  }
}
