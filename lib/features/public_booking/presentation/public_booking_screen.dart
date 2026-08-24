import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../models/barbearia.dart';
import '../../../models/create_booking_error.dart';
import '../../../models/servico.dart';
import '../application/create_booking_controller.dart';
import '../application/phone_utils.dart';
import '../application/public_booking_providers.dart';
import '../application/time_slot_calculator.dart';
import 'booking_confirmation_screen.dart';
import 'widgets/service_multi_select.dart';
import 'widgets/time_slot_grid.dart';

/// Tela de entrada do fluxo público de agendamento, por slug da barbearia
/// (`/:slug`). Carrega barbearia + catálogo de serviços via leitura pública
/// direta (`.from('barbearias')`/`.from('servicos')`, sem RPC — não existe
/// RPC para isso) e conduz o cliente até `create_public_booking`.
class PublicBookingScreen extends ConsumerStatefulWidget {
  const PublicBookingScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<PublicBookingScreen> createState() =>
      _PublicBookingScreenState();
}

class _PublicBookingScreenState extends ConsumerState<PublicBookingScreen> {
  final _nomeController = TextEditingController();
  final _whatsappController = TextEditingController();
  final MaskTextInputFormatter _whatsappFormatter = buildWhatsappMaskFormatter();

  @override
  void dispose() {
    _nomeController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barbeariaAsync = ref.watch(barbeariaBySlugProvider(widget.slug));

    return Scaffold(
      appBar: AppBar(
        title: barbeariaAsync.maybeWhen(
          data: (b) => Text(b.nome),
          orElse: () => const Text('Corte+'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Meus agendamentos',
            onPressed: () => context.push('/${widget.slug}/meus-agendamentos'),
          ),
        ],
      ),
      body: barbeariaAsync.when(
        data: (barbearia) => _BookingForm(
          slug: widget.slug,
          barbearia: barbearia,
          nomeController: _nomeController,
          whatsappController: _whatsappController,
          whatsappFormatter: _whatsappFormatter,
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const _LoadErrorState(),
      ),
    );
  }
}

class _LoadErrorState extends StatelessWidget {
  const _LoadErrorState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Não foi possível carregar esta barbearia. Confira o link e tente novamente.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _BookingForm extends ConsumerWidget {
  const _BookingForm({
    required this.slug,
    required this.barbearia,
    required this.nomeController,
    required this.whatsappController,
    required this.whatsappFormatter,
  });

  final String slug;
  final Barbearia barbearia;
  final TextEditingController nomeController;
  final TextEditingController whatsappController;
  final MaskTextInputFormatter whatsappFormatter;

  Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
    final hoje = DateTime.now();
    final hojeSemHora = DateTime(hoje.year, hoje.month, hoje.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: hojeSemHora,
      firstDate: hojeSemHora,
      lastDate: hojeSemHora.add(const Duration(days: 90)),
      helpText: 'Escolha a data',
      selectableDayPredicate: (date) => isDataSelecionavel(
        date,
        diasTrabalho: barbearia.diasTrabalho,
        diasFolga: barbearia.diasFolga,
      ),
    );
    if (picked != null) {
      await ref
          .read(createBookingControllerProvider(barbearia.id).notifier)
          .selectDate(picked);
    }
  }

  Future<void> _submit(
    BuildContext context,
    WidgetRef ref,
    List<Servico> orderedSelected,
  ) async {
    final controller = ref.read(
      createBookingControllerProvider(barbearia.id).notifier,
    );
    final ok = await controller.submit(
      nome: nomeController.text,
      whatsapp: whatsappController.text,
      orderedServiceIds: orderedSelected.map((s) => s.id).toList(),
    );

    if (!context.mounted) return;

    final state = ref.read(createBookingControllerProvider(barbearia.id));

    if (ok) {
      final result = state.result;
      if (result != null) {
        context.push(
          '/$slug/confirmacao',
          extra: BookingConfirmationArgs(
            slug: slug,
            barbeariaId: barbearia.id,
            items: result,
          ),
        );
      }
      return;
    }

    if (state.errorCode == CreateBookingErrorCode.agendamentoDuplicado) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Você já tem um agendamento'),
          content: Text(state.errorMessage ?? ''),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fechar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.push('/$slug/meus-agendamentos');
              },
              child: const Text('Ver meus agendamentos'),
            ),
          ],
        ),
      );
      return;
    }

    // Para os demais códigos de erro (validação, rede genérica,
    // horario_indisponivel), a mensagem já é exibida como texto inline
    // logo acima do botão de envio (ver `build`, condicionado a
    // `errorCode != agendamentoDuplicado`). Não disparamos SnackBar aqui
    // para não duplicar a mesma mensagem em duas UIs simultâneas.
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicosAsync = ref.watch(
      servicosByBarbeariaProvider(barbearia.id),
    );
    final createState = ref.watch(createBookingControllerProvider(barbearia.id));
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return servicosAsync.when(
      data: (servicos) {
        // Preserva a ordem do catálogo — é a ordem usada pelo servidor para
        // encadear os horários de início de cada serviço selecionado.
        final selected = servicos
            .where((s) => createState.selectedServiceIds.contains(s.id))
            .toList();
        final totalPreco = selected.fold<double>(
          0,
          (sum, s) => sum + s.preco,
        );
        final totalDuracao = selected.fold<int>(
          0,
          (sum, s) => sum + s.duracaoMinutos,
        );
        final slots = buildTimeSlots(
          abertura: barbearia.horarioAbertura,
          fechamento: barbearia.horarioFechamento,
        );
        final busySlots = computeBusySlots(
          horariosOcupados: createState.busyStartTimes,
          grade: slots,
          duracaoTotalMinutos: totalDuracao,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Seus dados',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nomeController,
                decoration: const InputDecoration(
                  labelText: 'Seu nome',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: whatsappController,
                keyboardType: TextInputType.phone,
                inputFormatters: [whatsappFormatter],
                decoration: const InputDecoration(
                  labelText: 'WhatsApp',
                  hintText: '(11) 99999-9999',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'O que você quer fazer?',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ServiceMultiSelect(
                servicos: servicos,
                selectedIds: createState.selectedServiceIds,
                onToggle: (id) => ref
                    .read(createBookingControllerProvider(barbearia.id).notifier)
                    .toggleService(id),
              ),
              if (selected.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Total: ${currency.format(totalPreco)} • '
                  'Duração estimada: $totalDuracao min',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'Escolha a data',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _pickDate(context, ref),
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  createState.selectedDate != null
                      ? DateFormat(
                          'dd/MM/yyyy',
                          'pt_BR',
                        ).format(createState.selectedDate!)
                      : 'Selecionar data',
                ),
              ),
              if (createState.selectedDate != null) ...[
                const SizedBox(height: 24),
                Text(
                  'Escolha um horário',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (createState.isLoadingBusy)
                  const Center(child: CircularProgressIndicator())
                else
                  TimeSlotGrid(
                    slots: slots,
                    busySlots: busySlots,
                    selected: createState.selectedTime,
                    onSelect: (time) => ref
                        .read(
                          createBookingControllerProvider(
                            barbearia.id,
                          ).notifier,
                        )
                        .selectTime(time),
                  ),
              ],
              const SizedBox(height: 24),
              if (createState.errorMessage != null &&
                  createState.errorCode !=
                      CreateBookingErrorCode.agendamentoDuplicado)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    createState.errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              FilledButton(
                onPressed: createState.isSubmitting
                    ? null
                    : () => _submit(context, ref, selected),
                child: createState.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Enviar agendamento'),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => const Center(
        child: Text('Não foi possível carregar os serviços desta barbearia.'),
      ),
    );
  }
}
