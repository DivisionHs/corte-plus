import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../../models/barbearia.dart';
import '../../../models/servico.dart';
import '../data/public_booking_repository.dart';
import 'booking_code_storage.dart';

final publicBookingRepositoryProvider = Provider<PublicBookingRepository>((
  ref,
) {
  return PublicBookingRepository(ref.watch(supabaseClientProvider));
});

/// Dados de uma barbearia a partir do slug na URL/rota (ex. `/:slug`).
/// Leitura pública direta, ver
/// `PublicBookingRepository.fetchBarbeariaBySlug`.
final barbeariaBySlugProvider = FutureProvider.family<Barbearia, String>((
  ref,
  slug,
) {
  return ref.watch(publicBookingRepositoryProvider).fetchBarbeariaBySlug(slug);
});

/// Catálogo de serviços de uma barbearia (chave: `barbearia.id`).
final servicosByBarbeariaProvider = FutureProvider.family<List<Servico>, String>((
  ref,
  barbeariaId,
) {
  return ref.watch(publicBookingRepositoryProvider).fetchServicos(barbeariaId);
});

final bookingCodeStorageProvider = Provider<BookingCodeStorage>((ref) {
  return BookingCodeStorage();
});
