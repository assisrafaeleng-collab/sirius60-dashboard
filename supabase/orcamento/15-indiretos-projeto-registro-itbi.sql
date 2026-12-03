-- rodar o arquivo INTEIRO de uma vez (Ctrl+A e Run)
-- =====================================================================
-- Sirius 60 — ORÇAMENTO, PASSO 15: indiretos 19.1.1, 19.1.12 e 19.1.13 (Rafael 03/12/2026)
-- Valores reais informados pelo Rafael; pagamento no 1º mês de obra (competência 2026-08, data 03/08/2026).
--
--   19.1.1  Projeto Arquitetônico   orçado 47.196,00 → 15.000,00 | pago: id 24 (manual Rafael) 41.297,00 em 2026-09
--                                   (15/09) → 15.000,00 em 2026-08 (03/08) | planejado S01–S08 → S01–S04 (agosto)
--   19.1.12 Registro dos lotes      orçado 55.588,48 → 28.110,12 | pago: os 4.110,12 já gravados (cartório 4.044,81 +
--                                   65,31, carga da Fonseca, ids 174 e 176) FICAM; entra 1 lançamento manual de
--                                   24.000,00 em 2026-08 → pago = 28.110,12 (Rafael: "atualizar o número para 28110.12")
--   19.1.13 ITBI                    orçado 60.000,00 → 32.000,00 | pago: id 23 (manual Rafael) 60.000,00 → 32.000,00
--                                   (já em 2026-08)
--
-- Indireto orçado 2.874.508,08 → 2.786.833,72 (−87.674,36); total da obra 9.664.957,43 → 9.577.283,07.
-- Custos sirius60 136 linhas / 2.667.104,30 → 137 / 2.636.807,30 (ago 2.248.261,04 → 2.259.261,04; set 165.204,98 →
-- 123.907,98; out e nov iguais). Direto não muda. Outras obras (bouganville-b1 …) não mudam (trava).
-- Backups (RLS, sem permissão para anon/authenticated): indiretos_15_bkp_20261203, custos_15_bkp_20261203.
-- Desfazer: 15-desfazer.sql. Conferência só de leitura: 15-conferir-estado.sql.
-- Um ÚNICO bloco (DO), sem tabela temporária: ou grava tudo, ou nada.
-- =====================================================================
do $$
declare v_n int; v_v numeric; v_outras numeric; v_outras_n int;
begin
  -- ===== TRAVAS ANTES =====
  if to_regclass('public.indiretos_15_bkp_20261203') is not null or to_regclass('public.custos_15_bkp_20261203') is not null then
    raise exception 'backup já existe: este arquivo já foi rodado? Nada foi gravado';
  end if;
  select count(*), round(sum(valor_total), 2) into v_n, v_v from public.custos_indiretos_planejados where obra_id = 'sirius60';
  if v_v <> 2874508.08 then raise exception 'indireto orçado R$ % (esperado 2874508.08): nada foi gravado', v_v; end if;
  if (select count(*) from public.custos_indiretos_planejados where obra_id = 'sirius60' and codigo_eap = '19.1.1'
        and valor_total = 47196 and semana_desembolso = 1 and semana_fim = 8) <> 1
  or (select count(*) from public.custos_indiretos_planejados where obra_id = 'sirius60' and codigo_eap = '19.1.12'
        and valor_total = 55588.48) <> 1
  or (select count(*) from public.custos_indiretos_planejados where obra_id = 'sirius60' and codigo_eap = '19.1.13'
        and valor_total = 60000) <> 1 then
    raise exception '19.1.1 / 19.1.12 / 19.1.13 do orçamento não estão como esperado (47.196,00 S01–S08 / 55.588,48 / 60.000,00): nada foi gravado';
  end if;
  if not exists (select 1 from public.custos_lancamentos where obra_id = 'sirius60' and id = 24 and codigo_eap = '19.1.1'
                   and valor = 41297 and competencia = '2026-09-01' and lancado_por = 'Rafael')
  or not exists (select 1 from public.custos_lancamentos where obra_id = 'sirius60' and id = 23 and codigo_eap = '19.1.13'
                   and valor = 60000 and competencia = '2026-08-01' and lancado_por = 'Rafael') then
    raise exception 'lançamentos id 24 (19.1.1, 41.297,00, set) e id 23 (19.1.13, 60.000,00, ago) não estão como esperado: nada foi gravado';
  end if;
  if (select count(*) from public.custos_lancamentos where obra_id = 'sirius60' and codigo_eap = '19.1.1') <> 1
  or (select count(*) from public.custos_lancamentos where obra_id = 'sirius60' and codigo_eap = '19.1.13') <> 1
  or (select round(sum(valor), 2) from public.custos_lancamentos where obra_id = 'sirius60' and codigo_eap = '19.1.12') <> 4110.12 then
    raise exception 'pagos de 19.1.1 / 19.1.13 / 19.1.12 diferentes do esperado (1 lançamento / 1 lançamento / 4.110,12): nada foi gravado';
  end if;
  select count(*), round(sum(valor), 2) into v_n, v_v from public.custos_lancamentos where obra_id = 'sirius60';
  if v_n <> 136 or v_v <> 2667104.30 then
    raise exception 'custos sirius60 com % linhas e R$ % (esperado 136 e 2667104.30): nada foi gravado', v_n, v_v;
  end if;
  select count(*), coalesce(round(sum(valor), 2), 0) into v_outras_n, v_outras from public.custos_lancamentos where obra_id <> 'sirius60';

  -- ===== BACKUP =====
  create table public.indiretos_15_bkp_20261203 as
    select * from public.custos_indiretos_planejados where obra_id = 'sirius60' and codigo_eap in ('19.1.1', '19.1.12', '19.1.13');
  create table public.custos_15_bkp_20261203 as
    select * from public.custos_lancamentos where obra_id = 'sirius60' and id in (23, 24);
  alter table public.indiretos_15_bkp_20261203 enable row level security;
  alter table public.custos_15_bkp_20261203 enable row level security;
  revoke all on public.indiretos_15_bkp_20261203 from anon, authenticated;
  revoke all on public.custos_15_bkp_20261203 from anon, authenticated;

  -- ===== ORÇAMENTO DO INDIRETO =====
  update public.custos_indiretos_planejados set valor_total = 15000, semana_fim = 4
   where obra_id = 'sirius60' and codigo_eap = '19.1.1';
  update public.custos_indiretos_planejados set valor_total = 28110.12
   where obra_id = 'sirius60' and codigo_eap = '19.1.12';
  update public.custos_indiretos_planejados set valor_total = 32000
   where obra_id = 'sirius60' and codigo_eap = '19.1.13';

  -- ===== PAGOS (histórico manual do Rafael) =====
  update public.custos_lancamentos
     set valor = 15000, competencia = '2026-08-01', data_emissao = '2026-08-03',
         historico = historico || ' [valor real 15.000,00 pago no 1º mês de obra; antes 41.297,00 em 15/09/2026 — Rafael 03/12/2026]'
   where obra_id = 'sirius60' and id = 24;
  update public.custos_lancamentos
     set valor = 32000,
         historico = historico || ' [valor real 32.000,00; antes 60.000,00 — Rafael 03/12/2026]'
   where obra_id = 'sirius60' and id = 23;
  insert into public.custos_lancamentos (obra_id, competencia, data_emissao, codigo_eap, valor, status, fornecedor, historico,
                                         pavimento, num_documento, grupo_custo, lancado_por)
  values ('sirius60', '2026-08-01', '2026-08-03', '19.1.12', 24000, 'pago', 'Registro dos lotes',
          'Custo de registro dos lotes (2 lotes), pago no 1º mês de obra; com os 4.110,12 do cartório = 28.110,12 (Rafael 03/12/2026)',
          'Edifício', 'REGISTRO-LOTES-2026', 'Custos Indiretos', 'Rafael');

  -- ===== TRAVAS DEPOIS =====
  select round(sum(valor_total), 2) into v_v from public.custos_indiretos_planejados where obra_id = 'sirius60';
  if v_v <> 2786833.72 then raise exception 'indireto orçado ficaria R$ % (esperado 2786833.72): nada foi gravado', v_v; end if;
  select count(*), round(sum(valor), 2) into v_n, v_v from public.custos_lancamentos where obra_id = 'sirius60';
  if v_n <> 137 or v_v <> 2636807.30 then
    raise exception 'custos sirius60 ficariam com % linhas e R$ % (esperado 137 e 2636807.30): nada foi gravado', v_n, v_v;
  end if;
  if (select round(sum(valor), 2) from public.custos_lancamentos where obra_id = 'sirius60' and competencia = '2026-08-01') <> 2259261.04
  or (select round(sum(valor), 2) from public.custos_lancamentos where obra_id = 'sirius60' and competencia = '2026-09-01') <> 123907.98 then
    raise exception 'ago/set não ficariam 2.259.261,04 / 123.907,98: nada foi gravado';
  end if;
  if (select round(sum(valor), 2) from public.custos_lancamentos where obra_id = 'sirius60' and codigo_eap like '19.%') <> 2078307.74 then
    raise exception 'indireto pago não ficaria 2.078.307,74: nada foi gravado';
  end if;
  if (select count(*) from public.custos_lancamentos where obra_id <> 'sirius60') <> v_outras_n
  or (select coalesce(round(sum(valor), 2), 0) from public.custos_lancamentos where obra_id <> 'sirius60') <> v_outras then
    raise exception 'as outras obras mudariam: nada foi gravado';
  end if;
  raise notice 'passo 15 gravado: indireto orçado R$ 2.786.833,72; pago sirius60 137 linhas / R$ 2.636.807,30 (indireto 2.078.307,74)';
end $$;
