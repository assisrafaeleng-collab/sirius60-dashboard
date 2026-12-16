// Situação dos custos indiretos PONTUAIS (pedido 015, Rafael 16/12/2026). Vale no servidor e no navegador.
//
// Pontual = nem recorrente nem reserva (terreno, ITBI, projetos, registros, taxas).
//   1. sem pagamento nem a pagar                      → "a realizar" (todo o planejado até a semana)
//   2. pago + a pagar MENOR que o total               → "em andamento": desvio 0; a diferença
//                                                       (planejado até a semana − pago − a pagar) vai para "a realizar"
//   3. pago + a pagar ≥ total                         → "concluído": desvio normal (estouro ou zero)
//   4. código na lista INDIRETOS_CONCLUIDOS_COM_ECONOMIA → "concluído com economia": o desvio é economia real
// Recorrentes e reservas não mudam (a realizar = 0).
// "A realizar" NÃO é economia: fica fora da economia real do indireto (cards, % de desvio e saldo total da obra).
// Para pontual cujo mês previsto já passou, planejado até a semana = total, então a realizar = total − pago − a pagar.

// ─── LISTA DE EXCEÇÃO ───────────────────────────────────────────────────────────────────────────
// Pontuais CONCLUÍDOS COM ECONOMIA: pagou menos que o total e NÃO vai pagar mais. Só o Rafael inclui itens aqui.
// Use o código EAP da linha (ex.: '19.1.22'). Para esses itens, planejado − (pago + a pagar) é economia real.
export const INDIRETOS_CONCLUIDOS_COM_ECONOMIA = [
  // (vazia — pedido 015, 16/12/2026)
]

const n = (v) => {
  const x = parseFloat(v)
  return Number.isFinite(x) ? x : 0
}

// c: { codigo_eap, recorrente, reserva, valor_total, acumulado (planejado até a semana), pago, a_pagar }
// devolve { situacao, a_realizar } — a_realizar em R$ (≥ 0), parte do saldo que ainda não é economia
export function situacaoIndireto(c) {
  if (!c || c.recorrente || c.reserva) return { situacao: c && c.reserva ? 'reserva' : 'recorrente', a_realizar: 0 }
  const total = n(c.valor_total), plan = n(c.acumulado), real = n(c.pago) + n(c.a_pagar)
  if (INDIRETOS_CONCLUIDOS_COM_ECONOMIA.includes(c.codigo_eap)) return { situacao: 'concluído com economia', a_realizar: 0 }
  if (real < 0.005) return { situacao: 'a realizar', a_realizar: plan > 0.005 ? plan : 0 }
  if (real < total - 0.005) return { situacao: 'em andamento', a_realizar: Math.max(plan - real, 0) }
  return { situacao: 'concluído', a_realizar: 0 }
}
