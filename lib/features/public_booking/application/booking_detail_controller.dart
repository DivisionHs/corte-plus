import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/booking_detail.dart';
import '../data/public_booking_repository.dart';
import 'booking_error_messages.dart';
import 'phone_utils.dart';
import 'public_booking_providers.dart';

class BookingDetailState {
  const BookingDetailState({
    this.isLoading = false,
    this.hasSearched = false,
    this.rows,
    this.errorMessage,
    this.isCancelling = false,
  });

  final bool isLoading;
  final bool hasSearched;
  final List<BookingDetail>? rows;
  final String? errorMessage;
  final bool isCancelling;

  BookingDetailState copyWith({
    bool? isLoading,
    bool? hasSearched,
    List<BookingDetail>? rows,
    String? errorMessage,
    bool clearError = false,
    bool? isCancelling,
  }) {
    return BookingDetailState(
      isLoading: isLoading ?? this.isLoading,
      hasSearched: hasSearched ?? this.hasSearched,
      rows: rows ?? this.rows,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isCancelling: isCancelling ?? this.isCancelling,
    );
  }
}

/// Detalhe + cancelamento de um agendamento existente, exigindo telefone
/// **e** `codigo_gestao` juntos (`get_booking_detail`,
/// `cancel_own_booking`). Zero linhas retornadas por `get_booking_detail` é
/// deliberadamente indistinguível entre "telefone errado", "código errado"
/// e "não existe" — sempre [genericDeniedMessage], nunca diferenciar.
class BookingDetailController extends StateNotifier<BookingDetailState> {
  BookingDetailController(this._repository, this._barbeariaId)
    : super(const BookingDetailState());

  final PublicBookingRepository _repository;
  final String _barbeariaId;

  String? _whatsappDigits;
  String? _codigoGestao;

  Future<void> search({
    required String whatsapp,
    required String codigoGestao,
  }) async {
    if (!isValidWhatsapp(whatsapp) || codigoGestao.trim().isEmpty) {
      state = state.copyWith(
        errorMessage:
            'Informe seu WhatsApp e o código de gestão recebido na confirmação.',
      );
      return;
    }
    _whatsappDigits = onlyDigits(whatsapp);
    _codigoGestao = codigoGestao.trim();

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final rows = await _repository.getBookingDetail(
        barbeariaId: _barbeariaId,
        whatsappDigits: _whatsappDigits!,
        codigoGestao: _codigoGestao!,
      );
      state = state.copyWith(
        isLoading: false,
        hasSearched: true,
        rows: rows,
        errorMessage: rows.isEmpty ? genericDeniedMessage : null,
        clearError: rows.isNotEmpty,
      );
    } catch (_) {
      // Erro de rede/servidor também cai na mensagem genérica: nunca expor
      // se a causa foi telefone errado, código errado, agendamento
      // inexistente ou falha técnica.
      state = state.copyWith(
        isLoading: false,
        hasSearched: true,
        rows: const [],
        errorMessage: genericDeniedMessage,
      );
    }
  }

  Future<void> cancel(BookingDetail row) async {
    final whatsapp = _whatsappDigits;
    final codigo = _codigoGestao;
    if (whatsapp == null || codigo == null) return;

    state = state.copyWith(isCancelling: true, clearError: true);
    try {
      final result = await _repository.cancelOwnBooking(
        barbeariaId: _barbeariaId,
        atendimentoId: row.id,
        whatsappDigits: whatsapp,
        codigoGestao: codigo,
      );
      if (!result.sucesso) {
        state = state.copyWith(
          isCancelling: false,
          errorMessage: writeMotivoMessage(result.motivo),
        );
        return;
      }
      final updated = state.rows
          ?.map((r) => r.id == row.id ? r.copyWithStatus('cancelado') : r)
          .toList();
      state = state.copyWith(
        isCancelling: false,
        rows: updated,
        clearError: true,
      );
    } catch (_) {
      state = state.copyWith(
        isCancelling: false,
        errorMessage: genericDeniedMessage,
      );
    }
  }
}

final bookingDetailControllerProvider =
    StateNotifierProvider.family<
      BookingDetailController,
      BookingDetailState,
      String
    >((ref, barbeariaId) {
      return BookingDetailController(
        ref.watch(publicBookingRepositoryProvider),
        barbeariaId,
      );
    });
