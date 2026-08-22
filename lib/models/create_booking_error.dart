/// Códigos curtos de exceção lançados por `create_public_booking`
/// (`RAISE EXCEPTION 'codigo'`, ver
/// `20260820120300_booking_write_rpcs.sql`). São regras de negócio da
/// criação (não fatores de identidade de terceiros), por isso é seguro
/// diferenciá-los na UI — ao contrário do `motivo` das RPCs de
/// cancelar/reagendar/trocar, que é deliberadamente genérico para tudo que
/// não seja `conflito_horario`.
enum CreateBookingErrorCode {
  nomeInvalido,
  telefoneInvalido,
  servicoInvalido,
  agendamentoDuplicado,
  horarioIndisponivel,
  desconhecido,
}
