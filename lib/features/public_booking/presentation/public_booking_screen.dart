import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../models/barbearia.dart';
import '../../../models/create_booking_error.dart';
import '../../../models/servico.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gold_gradient_button.dart';
import '../../../shared/widgets/powered_by_footer.dart';
import '../../../shared/widgets/responsive_booking_scaffold.dart';
import '../../../shared/widgets/service_selectable_card.dart';
import '../../../shared/widgets/time_slot_button_grid.dart';
import '../application/create_booking_controller.dart';
import '../application/phone_utils.dart';
import '../application/public_booking_providers.dart';
import '../application/time_slot_calculator.dart';
import 'booking_confirmation_screen.dart';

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
      body: barbeariaAsync.when(
        data: (barbearia) => _BookingScreenBody(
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

/// Header + formulário, exibidos juntos assim que a barbearia carrega —
/// réplica visual da faixa dourada + card sobreposto de `BookingPage.tsx`
/// (`buzz-metrics`).
class _BookingScreenBody extends ConsumerWidget {
  const _BookingScreenBody({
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = Theme.of(context).extension<DesignTokens>()!;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(slug: slug, barbearia: barbearia, tokens: tokens),
                // Nota: o design de referência (`BookingPage.tsx`) sobrepõe
                // o primeiro card ao header via margem negativa em CSS
                // (`-mt-5`). Em Flutter, `Container.margin` exige valores
                // não negativos (`isNonNegative`, ver
                // `flutter/widgets/container.dart`) — em vez de recorrer a
                // `Transform.translate` (que desloca visualmente mas não
                // reduz o espaço reservado no layout, deixando um vão em
                // branco), os cards simplesmente começam logo abaixo do
                // header, sem sobreposição.
                ResponsiveBookingScaffold(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: _BookingForm(
                    slug: slug,
                    barbearia: barbearia,
                    nomeController: nomeController,
                    whatsappController: whatsappController,
                    whatsappFormatter: whatsappFormatter,
                  ),
                ),
              ],
            ),
          ),
        ),
        const PoweredByFooter(),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.slug,
    required this.barbearia,
    required this.tokens,
  });

  final String slug;
  final Barbearia barbearia;
  final DesignTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      decoration: BoxDecoration(gradient: tokens.goldGradient),
      child: SafeArea(
        bottom: false,
        child: ResponsiveBookingScaffold(
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.onGold.withValues(alpha: 0.15),
                  borderRadius: AppRadius.mdRadius,
                ),
                child: const Icon(LucideIcons.scissors, color: AppColors.onGold),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      barbearia.nome,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.onGold,
                      ),
                    ),
                    Text(
                      'Agende seu horário',
                      style: TextStyle(
                        color: AppColors.onGold.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Material(
                color: AppColors.onGold.withValues(alpha: 0.15),
                shape: const CircleBorder(),
                child: IconButton(
                  icon: const Icon(LucideIcons.search, color: AppColors.onGold),
                  tooltip: 'Meus agendamentos',
                  onPressed: () => context.push('/$slug/meus-agendamentos'),
                ),
              ),
            ],
          ),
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

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Seus dados',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: nomeController,
                    decoration: const InputDecoration(labelText: 'Seu nome'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: whatsappController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [whatsappFormatter],
                    decoration: const InputDecoration(
                      labelText: 'WhatsApp',
                      hintText: '(11) 99999-9999',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel(icon: LucideIcons.calendarDays, label: 'Escolha a data'),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () => _pickDate(context, ref),
                    icon: const Icon(LucideIcons.calendarDays, size: 18),
                    label: Text(
                      createState.selectedDate != null
                          ? DateFormat(
                              'dd/MM/yyyy',
                              'pt_BR',
                            ).format(createState.selectedDate!)
                          : 'Selecionar data',
                    ),
                  ),
                ],
              ),
            ),
            if (createState.selectedDate != null) ...[
              const SizedBox(height: AppSpacing.md),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel(icon: LucideIcons.clock, label: 'Escolha um horário'),
                    const SizedBox(height: AppSpacing.sm),
                    if (createState.isLoadingBusy)
                      const Center(child: CircularProgressIndicator())
                    else
                      TimeSlotButtonGrid(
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
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel(icon: LucideIcons.scissors, label: 'O que você quer fazer?'),
                  const SizedBox(height: AppSpacing.sm),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth =
                          (constraints.maxWidth - AppSpacing.sm) / 2;
                      return Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: servicos.map((servico) {
                          final isSelected = createState.selectedServiceIds
                              .contains(servico.id);
                          return SizedBox(
                            width: cardWidth,
                            child: ServiceSelectableCard(
                              servico: servico,
                              selected: isSelected,
                              onTap: () => ref
                                  .read(
                                    createBookingControllerProvider(
                                      barbearia.id,
                                    ).notifier,
                                  )
                                  .toggleService(servico.id),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
            if (selected.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              GlassCard(
                child: Text(
                  'Total: ${currency.format(totalPreco)} • '
                  'Duração estimada: $totalDuracao min',
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            if (createState.errorMessage != null &&
                createState.errorCode !=
                    CreateBookingErrorCode.agendamentoDuplicado)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(
                  createState.errorMessage!,
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            GoldGradientButton(
              label: 'Enviar agendamento',
              icon: LucideIcons.send,
              isLoading: createState.isSubmitting,
              onPressed: () => _submit(context, ref, selected),
            ),
          ],
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text('Não foi possível carregar os serviços desta barbearia.'),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
