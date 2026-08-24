import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../models/booking_detail.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gold_gradient_button.dart';
import '../../../shared/widgets/powered_by_footer.dart';
import '../../../shared/widgets/responsive_booking_scaffold.dart';
import '../../../shared/widgets/status_badge.dart';
import '../application/booking_detail_controller.dart';
import '../application/phone_utils.dart';
import '../application/public_booking_providers.dart';

/// Tela de gestão manual de um agendamento: exige telefone **e**
/// `codigo_gestao` juntos (`get_booking_detail`), e permite cancelar via
/// `cancel_own_booking`. Reagendar/trocar serviço/adicionar serviço estão
/// fora de escopo desta tarefa.
///
/// Zero linhas retornadas por `get_booking_detail` mostra uma única
/// mensagem genérica — nunca diferenciar "telefone errado" de "código
/// errado" de "não existe" (regra de segurança do produto).
class BookingDetailScreen extends ConsumerStatefulWidget {
  const BookingDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<BookingDetailScreen> createState() =>
      _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  final _whatsappController = TextEditingController();
  final _codigoController = TextEditingController();
  final MaskTextInputFormatter _whatsappFormatter =
      buildWhatsappMaskFormatter();

  @override
  void dispose() {
    _whatsappController.dispose();
    _codigoController.dispose();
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
            bookingDetailControllerProvider(barbearia.id),
          );
          final controller = ref.read(
            bookingDetailControllerProvider(barbearia.id).notifier,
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
                                LucideIcons.keyRound,
                                color: AppColors.onGold,
                                size: 28,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Gerenciar agendamento',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'Informe o WhatsApp usado no agendamento e o código de '
                                  'gestão recebido na confirmação.',
                                  style: TextStyle(color: AppColors.textMuted),
                                ),
                                const SizedBox(height: AppSpacing.md),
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
                                TextField(
                                  controller: _codigoController,
                                  decoration: const InputDecoration(
                                    labelText: 'Código de gestão',
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                GoldGradientButton(
                                  label: 'Ver meu agendamento',
                                  icon: LucideIcons.search,
                                  isLoading: state.isLoading,
                                  onPressed: () => controller.search(
                                    whatsapp: _whatsappController.text,
                                    codigoGestao: _codigoController.text,
                                  ),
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
                          if (state.hasSearched &&
                              state.rows != null &&
                              state.rows!.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.lg),
                            for (final row in state.rows!)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: _BookingDetailCard(
                                  row: row,
                                  isCancelling: state.isCancelling,
                                  onCancel: row.status == 'pendente'
                                      ? () => controller.cancel(row)
                                      : null,
                                ),
                              ),
                          ],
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

class _BookingDetailCard extends StatelessWidget {
  const _BookingDetailCard({
    required this.row,
    required this.isCancelling,
    required this.onCancel,
  });

  final BookingDetail row;
  final bool isCancelling;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return GlassCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.servicoNome,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    StatusBadge.fromRaw(row.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${DateFormat('dd/MM/yyyy', 'pt_BR').format(row.dataAtendimento)} '
                  '• ${row.horaInicio.substring(0, 5)}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  currency.format(row.valorPago),
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (onCancel != null)
            IconButton(
              icon: isCancelling
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cancel_outlined, color: AppColors.error),
              tooltip: 'Cancelar',
              onPressed: isCancelling ? null : onCancel,
            ),
        ],
      ),
    );
  }
}
