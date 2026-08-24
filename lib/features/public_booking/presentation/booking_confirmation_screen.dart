import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../models/booking.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/gold_gradient_button.dart';
import '../../../shared/widgets/gold_outline_button.dart';
import '../../../shared/widgets/powered_by_footer.dart';
import '../../../shared/widgets/responsive_booking_scaffold.dart';
import '../application/public_booking_providers.dart';

/// Payload de navegação para [BookingConfirmationScreen], passado via
/// `extra` do go_router logo após um `create_public_booking` bem-sucedido.
class BookingConfirmationArgs {
  const BookingConfirmationArgs({
    required this.slug,
    required this.barbeariaId,
    required this.items,
  });

  final String slug;
  final String barbeariaId;

  /// Uma linha por serviço agendado — todas compartilham o mesmo
  /// `codigo_gestao` (ver `create_public_booking`).
  final List<BookingCreatedItem> items;
}

/// Tela de confirmação exibida logo após criar um agendamento.
///
/// Persiste o(s) `codigo_gestao` em `flutter_secure_storage` (nunca em
/// `shared_preferences`) e, além disso, EXIBE o código na tela com um botão
/// "Copiar" — a persistência local é só um apoio, não há recuperação
/// self-service se o usuário trocar de dispositivo, então ele precisa
/// poder guardar/anotar o código manualmente também.
class BookingConfirmationScreen extends ConsumerStatefulWidget {
  const BookingConfirmationScreen({super.key, required this.args});

  final BookingConfirmationArgs args;

  @override
  ConsumerState<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState
    extends ConsumerState<BookingConfirmationScreen> {
  bool _persisted = false;
  bool _persistFailed = false;

  @override
  void initState() {
    super.initState();
    _persistCodes();
  }

  Future<void> _persistCodes() async {
    final storage = ref.read(bookingCodeStorageProvider);
    try {
      for (final item in widget.args.items) {
        await storage.saveCode(
          barbeariaId: widget.args.barbeariaId,
          atendimentoId: item.atendimentoId,
          codigoGestao: item.codigoGestao,
        );
      }
      if (mounted) setState(() => _persisted = true);
    } catch (_) {
      // Falha ao persistir localmente não deve travar a confirmação: o
      // código continua visível na tela para o usuário copiar/anotar.
      if (mounted) setState(() => _persistFailed = true);
    }
  }

  Future<void> _copyCode(String codigo) async {
    await Clipboard.setData(ClipboardData(text: codigo));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Código copiado!')));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<DesignTokens>()!;
    final items = widget.args.items;
    final codigo = items.isNotEmpty ? items.first.codigoGestao : null;
    final total = items.fold<double>(0, (sum, i) => sum + i.valorPago);
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: ResponsiveBookingScaffold(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.lg),
                      Center(
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            gradient: tokens.goldGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            LucideIcons.check,
                            color: AppColors.onGold,
                            size: 36,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Seu agendamento foi registrado.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final item in items)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.xs,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text(item.servicoNome)),
                                    Text(
                                      '${item.horaInicio.substring(0, 5)} • ${currency.format(item.valorPago)}',
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const Divider(),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall,
                                ),
                                Text(
                                  currency.format(total),
                                  style: const TextStyle(
                                    color: AppColors.gold,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (codigo != null)
                        _CodigoGestaoCard(
                          codigo: codigo,
                          persisted: _persisted,
                          persistFailed: _persistFailed,
                          onCopy: () => _copyCode(codigo),
                        ),
                      const SizedBox(height: AppSpacing.xl),
                      GoldGradientButton(
                        label: 'Voltar ao início',
                        icon: LucideIcons.house,
                        onPressed: () => context.go('/${widget.args.slug}'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      GoldOutlineButton(
                        label: 'Gerenciar este agendamento',
                        icon: LucideIcons.keyRound,
                        onPressed: () => context.push(
                          '/${widget.args.slug}/agendamento/manual',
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
      ),
    );
  }
}

class _CodigoGestaoCard extends StatelessWidget {
  const _CodigoGestaoCard({
    required this.codigo,
    required this.persisted,
    required this.persistFailed,
    required this.onCopy,
  });

  final String codigo;
  final bool persisted;
  final bool persistFailed;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.keyRound, size: 16, color: AppColors.gold),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Guarde este código',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'É a única forma de ver os detalhes, cancelar ou alterar '
            'este agendamento depois. Não há recuperação automática se '
            'você perder este código.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  codigo,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, color: AppColors.gold),
                tooltip: 'Copiar',
                onPressed: onCopy,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            persistFailed
                ? 'Não foi possível salvar este código neste dispositivo — copie-o agora.'
                : (persisted
                      ? 'Também salvo neste dispositivo.'
                      : 'Salvando neste dispositivo…'),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
