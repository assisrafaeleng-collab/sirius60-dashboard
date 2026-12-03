-- rodar o arquivo INTEIRO de uma vez (Ctrl+A e Run), SOZINHO numa consulta
-- =====================================================================
-- Sirius 60 — ORÇAMENTO, PASSO 16: 19.1.12 e 19.1.13 com os valores finais (Rafael 03/12/2026). Depois do passo 15.
--   19.1.12 Registro dos lotes  orçado 28.110,12 → 17.349,94 | pago: cartório 4.110,12 (ids 174/176, ficam) + lançamento
--                               manual REGISTRO-LOTES-2026 24.000,00 → 13.239,82 → pago 17.349,94
--   19.1.13 ITBI                orçado 32.000,00 → 16.089,60 | pago id 23 32.000,00 → 16.089,60
-- Indireto orçado 2.786.833,72 → 2.760.163,14 (−26.670,58); total da obra 9.577.283,07 → 9.550.612,49.
-- Custos sirius60 137 linhas / 2.636.807,30 → 137 / 2.610.136,72 (ago 2.259.261,04 → 2.232.590,46; indireto pago
-- 2.078.307,74 → 2.051.637,16). Direto e outras obras não mudam (trava).
-- Backups (RLS, sem permissão): indiretos_16_bkp_20261203, custos_16_bkp_20261203.
-- Desfazer: 16-desfazer.sql (NÃO rodar junto). Conferência: 15-conferir-estado.sql (só leitura).
-- =====================================================================
do $$
declare v_n int; v_v numeric; v_outras numeric; v_outras_n int; v_id bigint;
begin
  -- ===== TRAVAS ANTES =====
  if to_regclass('public.indiretos_16_bkp_20261203') is not null or to_regclass('public.custos_16_bkp_20261203') is not null then
    raise exception 'backup já existe: este arquivo já foi rodado? Nada foi gravado';
  end if;
  if (select round(sum(valor_total), 2) from public.custos_indiretos_planejados where obra_id = 'sirius60') <> 2786833.72
  or (select count(*) from public.custos_indiretos_planejados where obra_id = 'sirius60' and codigo_eap = '19.1.12' and valor_total = 28110.12) <> 1
  or (select count(*) from public.custos_indiretos_planejados where obra_id = 'sirius60' and codigo_eap = '19.1.13' and valor_total = 32000) <> 1 then
    raise exception 'orçamento do indireto não está como o passo 15 deixou (2.786.833,72; 19.1.12 28.110,12; 19.1.13 32.000,00): nada foi gravado';
  end if;
  select count(*), min(id) into v_n, v_id from public.custos_lancamentos
   where obra_id = 'sirius60' and codigo_eap = '19.1.12' and num_documento = 'REGISTRO-LOTES-2026' and valor = 24000 and lancado_por = 'Rafael';
  if v_n <> 1 then raise exception 'lançamento REGISTRO-LOTES-2026 de 24.000,00 não encontrado (achei %): nada foi gravado', v_n; end if;
  if not exists (select 1 from public.custos_lancamentos where obra_id = 'sirius60' and id = 23 and codigo_eap = '19.1.13'
                   and valor = 32000 and lancado_por = 'Rafael') then
    raise exception 'lançamento id 23 (ITBI 32.000,00) não está como esperado: nada foi gravado';
  end if;
  if (select round(sum(valor), 2) from public.custos_lancamentos where obra_id = 'sirius60' and codigo_eap = '19.1.12') <> 28110.12 then
    raise exception 'pago da 19.1.12 diferente de 28.110,12: nada foi gravado';
  end if;
  select count(*), round(sum(valor), 2) into v_n, v_v from public.custos_lancamentos where obra_id = 'sirius60';
  if v_n <> 137 or v_v <> 2636807.30 then
    raise exception 'custos sirius60 com % linhas e R$ % (esperado 137 e 2636807.30): nada foi gravado', v_n, v_v;
  end if;
  select count(*), coalesce(round(sum(valor), 2), 0) into v_outras_n, v_outras from public.custos_lancamentos where obra_id <> 'sirius60';

  -- ===== BACKUP =====
  create table public.indiretos_16_bkp_20261203 as
    select * from public.custos_indiretos_planejados where obra_id = 'sirius60' and codigo_eap in ('19.1.12', '19.1.13');
  create table public.custos_16_bkp_20261203 as
    select * from public.custos_lancamentos where obra_id = 'sirius60' and id in (23, v_id);
  alter table public.indiretos_16_bkp_20261203 enable row level security;
  alter table public.custos_16_bkp_20261203 enable row level security;
  revoke all on public.indiretos_16_bkp_20261203 from anon, authenticated;
  revoke all on public.custos_16_bkp_20261203 from anon, authenticated;

  -- ===== ORÇAMENTO =====
  update public.custos_indiretos_planejados set valor_total = 17349.94 where obra_id = 'sirius60' and codigo_eap = '19.1.12';
  update public.custos_indiretos_planejados set valor_total = 16089.60 where obra_id = 'sirius60' and codigo_eap = '19.1.13';

  -- ===== PAGOS =====
  update public.custos_lancamentos
     set valor = 13239.82,
         historico = 'Custo de registro dos lotes (2 lotes), pago no 1º mês de obra; com os 4.110,12 do cartório = 17.349,94 (Rafael 03/12/2026; antes 24.000,00)'
   where obra_id = 'sirius60' and id = v_id;
  update public.custos_lancamentos
     set valor = 16089.60,
         historico = historico || ' [valor final 16.089,60; antes 32.000,00 — Rafael 03/12/2026]'
   where obra_id = 'sirius60' and id = 23;

  -- ===== TRAVAS DEPOIS =====
  if (select round(sum(valor_total), 2) from public.custos_indiretos_planejados where obra_id = 'sirius60') <> 2760163.14 then
    raise exception 'indireto orçado não ficaria 2.760.163,14: nada foi gravado';
  end if;
  select count(*), round(sum(valor), 2) into v_n, v_v from public.custos_lancamentos where obra_id = 'sirius60';
  if v_n <> 137 or v_v <> 2610136.72 then
    raise exception 'custos sirius60 ficariam com % linhas e R$ % (esperado 137 e 2610136.72): nada foi gravado', v_n, v_v;
  end if;
  if (select round(sum(valor), 2) from public.custos_lancamentos where obra_id = 'sirius60' and competencia = '2026-08-01') <> 2232590.46
  or (select round(sum(valor), 2) from public.custos_lancamentos where obra_id = 'sirius60' and codigo_eap like '19.%') <> 2051637.16
  or (select round(sum(valor), 2) from public.custos_lancamentos where obra_id = 'sirius60' and codigo_eap = '19.1.12') <> 17349.94 then
    raise exception 'ago / indireto pago / 19.1.12 não ficariam 2.232.590,46 / 2.051.637,16 / 17.349,94: nada foi gravado';
  end if;
  if (select count(*) from public.custos_lancamentos where obra_id <> 'sirius60') <> v_outras_n
  or (select coalesce(round(sum(valor), 2), 0) from public.custos_lancamentos where obra_id <> 'sirius60') <> v_outras then
    raise exception 'as outras obras mudariam: nada foi gravado';
  end if;
  raise notice 'passo 16 gravado: indireto orçado R$ 2.760.163,14; pago sirius60 R$ 2.610.136,72 (indireto 2.051.637,16)';
end $$;
