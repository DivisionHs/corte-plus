import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../../../models/booking_locate_result.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Meus agendamentos')),
      body: barbeariaAsync.when(
        data: (barbearia) {
          final state = ref.watch(
            locateBookingControllerProvider(barbearia.id),
          );
          final controller = ref.read(
            locateBookingControllerProvider(barbearia.id).notifier,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Informe seu WhatsApp para conferir.'),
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
                FilledButton(
                  onPressed: state.isLoading
                      ? null
                      : () => controller.search(_whatsappController.text),
                  child: state.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Conferir'),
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
                if (state.hasSearched && state.result != null) ...[
                  const SizedBox(height: 24),
                  _LocateResultCard(result: state.result!),
                ],
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 12),
                const Text(
                  'Para ver o serviço, valor, horário exato ou para '
                  'cancelar, use o código de gestão recebido na confirmação '
                  'do seu agendamento.',
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () =>
                      context.push('/${widget.slug}/agendamento/manual'),
                  child: const Text('Já tenho meu código de gestão'),
                ),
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
      return const Text('Nenhum agendamento encontrado para este WhatsApp.');
    }
    final pendenteCount = result.pendenteCount;
    final proximaData = result.proximaData;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Você tem $pendenteCount agendamento(s) pendente(s).'),
            if (proximaData != null) ...[
              const SizedBox(height: 4),
              Text(
                'O mais próximo é em '
                '${DateFormat('dd/MM/yyyy', 'pt_BR').format(proximaData)}.',
              ),
            ],
          ],
        ),
      ),
    );
  }
}
