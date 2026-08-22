import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../models/booking_detail.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Gerenciar agendamento')),
      body: barbeariaAsync.when(
        data: (barbearia) {
          final state = ref.watch(
            bookingDetailControllerProvider(barbearia.id),
          );
          final controller = ref.read(
            bookingDetailControllerProvider(barbearia.id).notifier,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Informe o WhatsApp usado no agendamento e o código de '
                  'gestão recebido na confirmação.',
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _whatsappController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [_whatsappFormatter],
                  decoration: const InputDecoration(
                    labelText: 'WhatsApp',
                    hintText: '(11) 99999-9999',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _codigoController,
                  decoration: const InputDecoration(
                    labelText: 'Código de gestão',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: state.isLoading
                      ? null
                      : () => controller.search(
                          whatsapp: _whatsappController.text,
                          codigoGestao: _codigoController.text,
                        ),
                  child: state.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Ver meu agendamento'),
                ),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    state.errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                if (state.hasSearched &&
                    state.rows != null &&
                    state.rows!.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  for (final row in state.rows!)
                    _BookingDetailCard(
                      row: row,
                      isCancelling: state.isCancelling,
                      onCancel: row.status == 'pendente'
                          ? () => controller.cancel(row)
                          : null,
                    ),
                ],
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
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.servicoNome,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${DateFormat('dd/MM/yyyy', 'pt_BR').format(row.dataAtendimento)} '
                    '• ${row.horaInicio.substring(0, 5)}',
                  ),
                  const SizedBox(height: 4),
                  Text(currency.format(row.valorPago)),
                  const SizedBox(height: 4),
                  Text('Status: ${row.status ?? '—'}'),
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
                    : const Icon(Icons.cancel_outlined),
                tooltip: 'Cancelar',
                onPressed: isCancelling ? null : onCancel,
              ),
          ],
        ),
      ),
    );
  }
}
