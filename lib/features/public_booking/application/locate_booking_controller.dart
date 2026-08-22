import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/booking_locate_result.dart';
import '../data/public_booking_repository.dart';
import 'phone_utils.dart';
import 'public_booking_providers.dart';

class LocateBookingState {
  const LocateBookingState({
    this.isLoading = false,
    this.hasSearched = false,
    this.result,
    this.errorMessage,
  });

  final bool isLoading;
  final bool hasSearched;
  final BookingLocateResult? result;
  final String? errorMessage;

  LocateBookingState copyWith({
    bool? isLoading,
    bool? hasSearched,
    BookingLocateResult? result,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LocateBookingState(
      isLoading: isLoading ?? this.isLoading,
      hasSearched: hasSearched ?? this.hasSearched,
      result: result ?? this.result,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Tela "tenho algo marcado?" — `locate_own_bookings`, só telefone, sem
/// exigir `codigo_gestao`. Retorna exclusivamente `pendente_count`,
/// `proxima_data`, `tem_historico`.
class LocateBookingController extends StateNotifier<LocateBookingState> {
  LocateBookingController(this._repository, this._barbeariaId)
    : super(const LocateBookingState());

  final PublicBookingRepository _repository;
  final String _barbeariaId;

  Future<void> search(String whatsapp) async {
    if (!isValidWhatsapp(whatsapp)) {
      state = state.copyWith(errorMessage: 'Informe seu WhatsApp completo.');
      return;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await _repository.locateOwnBookings(
        barbeariaId: _barbeariaId,
        whatsappDigits: onlyDigits(whatsapp),
      );
      state = state.copyWith(
        isLoading: false,
        hasSearched: true,
        result: result,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        hasSearched: true,
        errorMessage: 'Erro ao buscar. Tente novamente.',
      );
    }
  }
}

final locateBookingControllerProvider =
    StateNotifierProvider.family<
      LocateBookingController,
      LocateBookingState,
      String
    >((ref, barbeariaId) {
      return LocateBookingController(
        ref.watch(publicBookingRepositoryProvider),
        barbeariaId,
      );
    });
