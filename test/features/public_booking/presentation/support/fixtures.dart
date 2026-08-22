// Infraestrutura de teste (não é código de produção).
//
// Builders com defaults razoáveis para os modelos de domínio do fluxo
// público de agendamento — reduz repetição nos testes de widget e mantém
// os IDs alinhados ao fixture já seedado localmente/em staging (ver
// `buzz-metrics/supabase/seed.sql`: barbearia
// `aaaaaaaa-0000-0000-0000-000000000001`, serviço
// `bbbbbbbb-0000-0000-0000-000000000001`), embora nenhum destes testes de
// widget bata de fato no backend.
library;

import 'package:corte_plus/models/barbearia.dart';
import 'package:corte_plus/models/booking.dart';
import 'package:corte_plus/models/booking_detail.dart';
import 'package:corte_plus/models/booking_locate_result.dart';
import 'package:corte_plus/models/booking_write_result.dart';
import 'package:corte_plus/models/servico.dart';

const fixtureBarbeariaId = 'aaaaaaaa-0000-0000-0000-000000000001';
const fixtureServicoId = 'bbbbbbbb-0000-0000-0000-000000000001';
const fixtureServicoId2 = 'bbbbbbbb-0000-0000-0000-000000000002';

Barbearia buildBarbearia({
  String id = fixtureBarbeariaId,
  String nome = 'Barbearia Teste',
  String? slug = 'barbearia-teste',
  String horarioAbertura = '08:00:00',
  String horarioFechamento = '19:00:00',
  Set<int>? diasTrabalho,
  Set<String> diasFolga = const {},
}) {
  return Barbearia(
    id: id,
    nome: nome,
    slug: slug,
    horarioAbertura: horarioAbertura,
    horarioFechamento: horarioFechamento,
    diasTrabalho:
        diasTrabalho ??
        {
          DateTime.monday,
          DateTime.tuesday,
          DateTime.wednesday,
          DateTime.thursday,
          DateTime.friday,
          DateTime.saturday,
          DateTime.sunday,
        },
    diasFolga: diasFolga,
  );
}

Servico buildServico({
  String id = fixtureServicoId,
  String nome = 'Corte',
  double preco = 40,
  int duracaoMinutos = 30,
}) {
  return Servico(
    id: id,
    nome: nome,
    preco: preco,
    duracaoMinutos: duracaoMinutos,
  );
}

List<Servico> buildServicos() => [
  buildServico(),
  buildServico(
    id: fixtureServicoId2,
    nome: 'Barba',
    preco: 25,
    duracaoMinutos: 30,
  ),
];

BookingCreatedItem buildBookingCreatedItem({
  String atendimentoId = 'cccccccc-0000-0000-0000-000000000001',
  String servicoNome = 'Corte',
  double valorPago = 40,
  String horaInicio = '10:00:00',
  String codigoGestao = 'ABC123',
}) {
  return BookingCreatedItem(
    atendimentoId: atendimentoId,
    servicoNome: servicoNome,
    valorPago: valorPago,
    horaInicio: horaInicio,
    codigoGestao: codigoGestao,
  );
}

BookingLocateResult buildBookingLocateResult({
  int pendenteCount = 1,
  DateTime? proximaData,
  bool temHistorico = true,
}) {
  return BookingLocateResult(
    pendenteCount: pendenteCount,
    proximaData: proximaData ?? DateTime(2026, 9, 1),
    temHistorico: temHistorico,
  );
}

BookingDetail buildBookingDetail({
  String id = 'cccccccc-0000-0000-0000-000000000001',
  String servicoNome = 'Corte',
  double valorPago = 40,
  DateTime? dataAtendimento,
  String horaInicio = '10:00:00',
  String? status = 'pendente',
  String nomeCliente = 'Cliente Teste',
}) {
  return BookingDetail(
    id: id,
    servicoNome: servicoNome,
    valorPago: valorPago,
    dataAtendimento: dataAtendimento ?? DateTime(2026, 9, 1),
    horaInicio: horaInicio,
    status: status,
    nomeCliente: nomeCliente,
  );
}

CancelBookingResult buildCancelBookingResult({
  bool sucesso = true,
  WriteMotivo motivo = WriteMotivo.ok,
}) {
  return CancelBookingResult(sucesso: sucesso, motivo: motivo);
}
