import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../models/booking_locate_result.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gold_gradient_button.dart';
import '../../../shared/widgets/gold_outline_button.dart';
import '../../../shared/widgets/powered_by_footer.dart';
import '../../../shared/widgets/responsive_booking_scaffold.dart';
import '../application/locate_booking_controller.dart';
import '../application/phone_utils.dart';
import '../application/public_booking_providers.dart';

/// Tela "tenho algo marcado?" — busca mínima por telefone via
/// `locate_own_bookings`. Exibe exclusivamente os 3 campos que a RPC
/// retorna (`pendente_count`, `proxima_data`, `tem_historico`) — nunca
/// nome/valor/serviço/`id`, que essa RPC não devolve por desenho.
class LocateBookingScreen extends ConsumerStatefulWidget {
  const LocateBookingScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<LocateBookingScreen> createState() =>
      _LocateBookingScreenState();
}

class _LocateBookingScreenState extends ConsumerState<LocateBookingScreen> {
  final _whatsappController = TextEditingController();
  final MaskTextInputFormatter _whatsappFormatter =
      buildWhatsappMaskFormatter();

  @override
  void dispose() {
    _whatsappController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barbeariaAsync = ref.watch(barbeariaBySlugProvider(widget.slug));
    final tokens = Theme.of(context).extension<DesignTokens>()!;

    return Scaffold(
      body: barbeariaAsync.when(
        data: (barbearia) {
          final state = ref.watch(
            locateBookingControllerProvider(barbearia.id),
          );
          final controller = ref.read(
            locateBookingControllerProvider(barbearia.id).notifier,
          );

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: ResponsiveBookingScaffold(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: AppSpacing.md),
                          Center(
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: tokens.goldGradient,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                LucideIcons.calendarDays,
                                color: AppColors.onGold,
                                size: 28,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Meus agendamentos',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          const Text(
                            'Informe seu WhatsApp para conferir.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textMuted),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextField(
                                  controller: _whatsappController,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [_whatsappFormatter],
                                  decoration: const InputDecoration(
                                    labelText: 'WhatsApp',
                                    hintText: '(11) 99999-9999',
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                GoldGradientButton(
                                  label: 'Conferir',
                                  icon: LucideIcons.search,
                                  isLoading: state.isLoading,
                                  onPressed: () =>
                                      controller.search(_whatsappController.text),
                                ),
                              ],
                            ),
                          ),
                          if (state.errorMessage != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              state.errorMessage!,
                              style: const TextStyle(color: AppColors.error),
                            ),
                          ],
                          if (state.hasSearched && state.result != null) ...[
                            const SizedBox(height: AppSpacing.lg),
                            _LocateResultCard(result: state.result!),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      LucideIcons.keyRound,
                                      size: 16,
                                      color: AppColors.gold,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      'Ver detalhes ou alterar',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(color: AppColors.gold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                const Text(
                                  'Para ver o serviço, valor, horário exato ou para '
                                  'cancelar, use o código de gestão recebido na confirmação '
                                  'do seu agendamento.',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                GoldOutlineButton(
                                  label: 'Já tenho meu código de gestão',
                                  onPressed: () => context.push(
                                    '/${widget.slug}/agendamento/manual',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const PoweredByFooter(),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Não foi possível carregar esta barbearia.'),
          ),
        ),
      ),
    );
  }
}

class _LocateResultCard extends StatelessWidget {
  const _LocateResultCard({required this.result});

  final BookingLocateResult result;

  @override
  Widget build(BuildContext context) {
    if (!result.temHistorico) {
      return const GlassCard(
        child: Text(
          'Nenhum agendamento encontrado para este WhatsApp.',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }
    final pendenteCount = result.pendenteCount;
    final proximaData = result.proximaData;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Você tem $pendenteCount agendamento(s) pendente(s).'),
          if (proximaData != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'O mais próximo é em '
              '${DateFormat('dd/MM/yyyy', 'pt_BR').format(proximaData)}.',
              style: const TextStyle(color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}
