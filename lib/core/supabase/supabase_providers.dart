import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_init.dart';

/// Client Supabase global (`anon key`), exposto via Riverpod para as
/// camadas de dados das features. Assume que [initSupabase] já rodou em
/// `main.dart` antes do primeiro uso.
final supabaseClientProvider = Provider<SupabaseClient>((ref) => supabase);
