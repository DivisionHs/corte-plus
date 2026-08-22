import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../models/booking.dart';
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
    final items = widget.args.items;
    final codigo = items.isNotEmpty ? items.first.codigoGestao : null;
    final total = items.fold<double>(0, (sum, i) => sum + i.valorPago);
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return Scaffold(
      appBar: AppBar(title: const Text('Agendamento confirmado')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Seu agendamento foi registrado.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final item in items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text(item.servicoNome)),
                              Text(
                                '${item.horaInicio.substring(0, 5)} • ${currency.format(item.valorPago)}',
                              ),
                            ],
                          ),
                        ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            currency.format(total),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (codigo != null) _CodigoGestaoCard(
                codigo: codigo,
                persisted: _persisted,
                persistFailed: _persistFailed,
                onCopy: () => _copyCode(codigo),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.go('/${widget.args.slug}'),
                child: const Text('Voltar ao início'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () =>
                    context.push('/${widget.args.slug}/agendamento/manual'),
                child: const Text('Gerenciar este agendamento'),
              ),
            ],
          ),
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
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Guarde este código',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'É a única forma de ver os detalhes, cancelar ou alterar '
              'este agendamento depois. Não há recuperação automática se '
              'você perder este código.',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SelectableText(
                    codigo,
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy),
                  tooltip: 'Copiar',
                  onPressed: onCopy,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              persistFailed
                  ? 'Não foi possível salvar este código neste dispositivo — copie-o agora.'
                  : (persisted
                        ? 'Também salvo neste dispositivo.'
                        : 'Salvando neste dispositivo…'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
