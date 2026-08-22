import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/booking.dart';
import '../../../models/create_booking_error.dart';
import '../data/public_booking_exceptions.dart';
import '../data/public_booking_repository.dart';
import 'phone_utils.dart';
import 'public_booking_providers.dart';

class CreateBookingState {
  const CreateBookingState({
    this.selectedServiceIds = const {},
    this.selectedDate,
    this.selectedTime,
    this.busyStartTimes = const [],
    this.isLoadingBusy = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.errorCode,
    this.result,
  });

  final Set<String> selectedServiceIds;
  final DateTime? selectedDate;

  /// Formato `HH:mm`.
  final String? selectedTime;

  /// Horários já ocupados no dia selecionado (`HH:mm:ss`), vindos de
  /// `get_horarios_ocupados`.
  final List<String> busyStartTimes;
  final bool isLoadingBusy;
  final bool isSubmitting;
  final String? errorMessage;
  final CreateBookingErrorCode? errorCode;
  final List<BookingCreatedItem>? result;

  CreateBookingState copyWith({
    Set<String>? selectedServiceIds,
    DateTime? selectedDate,
    bool clearSelectedDate = false,
    String? selectedTime,
    bool clearSelectedTime = false,
    List<String>? busyStartTimes,
    bool? isLoadingBusy,
    bool? isSubmitting,
    String? errorMessage,
    CreateBookingErrorCode? errorCode,
    bool clearError = false,
    List<BookingCreatedItem>? result,
  }) {
    return CreateBookingState(
      selectedServiceIds: selectedServiceIds ?? this.selectedServiceIds,
      selectedDate: clearSelectedDate
          ? null
          : (selectedDate ?? this.selectedDate),
      selectedTime: clearSelectedTime
          ? null
          : (selectedTime ?? this.selectedTime),
      busyStartTimes: busyStartTimes ?? this.busyStartTimes,
      isLoadingBusy: isLoadingBusy ?? this.isLoadingBusy,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorCode: clearError ? null : (errorCode ?? this.errorCode),
      result: result ?? this.result,
    );
  }
}

/// Orquestra o formulário de criação de um agendamento público: seleção de
/// serviços, escolha de data/hora (via `get_horarios_ocupados`) e submissão
/// final (via `create_public_booking`). Uma instância por barbearia (ver
/// [createBookingControllerProvider]).
class CreateBookingController extends StateNotifier<CreateBookingState> {
  CreateBookingController(this._repository, this._barbeariaId)
    : super(const CreateBookingState());

  final PublicBookingRepository _repository;
  final String _barbeariaId;

  void toggleService(String servicoId) {
    final current = {...state.selectedServiceIds};
    if (!current.remove(servicoId)) current.add(servicoId);
    // Muda o horário selecionado invalida o horário: a duração total pode
    // ter mudado, então o slot escolhido pode não caber mais.
    state = state.copyWith(
      selectedServiceIds: current,
      clearSelectedTime: true,
    );
  }

  Future<void> selectDate(DateTime date) async {
    state = state.copyWith(
      selectedDate: date,
      clearSelectedTime: true,
      isLoadingBusy: true,
      clearError: true,
    );
    await _loadBusySlots(date);
  }

  Future<void> _loadBusySlots(DateTime date) async {
    try {
      final busy = await _repository.fetchHorariosOcupados(
        barbeariaId: _barbeariaId,
        data: date,
      );
      state = state.copyWith(busyStartTimes: busy, isLoadingBusy: false);
    } catch (_) {
      state = state.copyWith(
        busyStartTimes: const [],
        isLoadingBusy: false,
        errorMessage:
            'Não foi possível carregar os horários disponíveis. Tente novamente.',
      );
    }
  }

  void selectTime(String time) {
    state = state.copyWith(selectedTime: time, clearError: true);
  }

  /// Envia `create_public_booking`. [orderedServiceIds] deve preservar a
  /// ordem em que os serviços aparecem no catálogo — é essa ordem que o
  /// servidor usa para encadear os horários de início de cada serviço a
  /// partir de [CreateBookingState.selectedTime].
  Future<bool> submit({
    required String nome,
    required String whatsapp,
    required List<String> orderedServiceIds,
  }) async {
    final data = state.selectedDate;
    final hora = state.selectedTime;

    if (nome.trim().isEmpty) {
      state = state.copyWith(
        errorMessage: 'Preencha seu nome.',
        errorCode: CreateBookingErrorCode.nomeInvalido,
      );
      return false;
    }
    if (!isValidWhatsapp(whatsapp)) {
      state = state.copyWith(
        errorMessage: 'Preencha seu WhatsApp corretamente.',
        errorCode: CreateBookingErrorCode.telefoneInvalido,
      );
      return false;
    }
    if (orderedServiceIds.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Selecione pelo menos um serviço.',
        errorCode: CreateBookingErrorCode.servicoInvalido,
      );
      return false;
    }
    if (data == null) {
      state = state.copyWith(errorMessage: 'Selecione uma data.');
      return false;
    }
    if (hora == null) {
      state = state.copyWith(errorMessage: 'Selecione um horário.');
      return false;
    }

    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final result = await _repository.createPublicBooking(
        barbeariaId: _barbeariaId,
        nome: nome.trim(),
        whatsappDigits: onlyDigits(whatsapp),
        servicoIds: orderedServiceIds,
        data: data,
        hora: '$hora:00',
      );
      state = state.copyWith(isSubmitting: false, result: result);
      return true;
    } on CreatePublicBookingException catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: e.message,
        errorCode: e.code,
      );
      if (e.code == CreateBookingErrorCode.horarioIndisponivel) {
        // O slot escolhido acabou de ser tomado por outra pessoa (condição
        // de corrida fechada no servidor, ver `has_schedule_conflict`) — a
        // UI só precisa limpar a hora e recarregar a grade.
        state = state.copyWith(clearSelectedTime: true);
        await _loadBusySlots(data);
      }
      return false;
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Erro ao enviar agendamento. Tente novamente.',
        errorCode: CreateBookingErrorCode.desconhecido,
      );
      return false;
    }
  }
}

final createBookingControllerProvider =
    StateNotifierProvider.family<
      CreateBookingController,
      CreateBookingState,
      String
    >((ref, barbeariaId) {
      return CreateBookingController(
        ref.watch(publicBookingRepositoryProvider),
        barbeariaId,
      );
    });
