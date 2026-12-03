-- rodar o arquivo INTEIRO de uma vez (Ctrl+A e Run)
-- =====================================================================
-- Sirius 60 — DESFAZER o PASSO 15 (indiretos 19.1.1, 19.1.12, 19.1.13; Rafael 03/12/2026). Um ÚNICO bloco (DO):
-- volta o orçado/semanas das 3 linhas e os lançamentos 23 e 24 dos backups e apaga o lançamento manual de 24.000,00
-- da 19.1.12 (REGISTRO-LOTES-2026). Os backups ficam (apagar à mão no fim, se quiser).
-- =====================================================================
do $$
declare v_n int; v_v numeric;
begin
  if to_regclass('public.indiretos_15_bkp_20261203') is null or to_regclass('public.custos_15_bkp_20261203') is null then
    raise exception 'backups do passo 15 não encontrados: nada foi feito';
  end if;
  if (select count(*) from public.indiretos_15_bkp_20261203) <> 3 or (select count(*) from public.custos_15_bkp_20261203) <> 2 then
    raise exception 'backups incompletos: nada foi feito';
  end if;
  if (select count(*) from public.custos_lancamentos where obra_id = 'sirius60' and codigo_eap = '19.1.12'
        and num_documento = 'REGISTRO-LOTES-2026' and valor = 24000 and lancado_por = 'Rafael') <> 1 then
    raise exception 'lançamento REGISTRO-LOTES-2026 (24.000,00) não encontrado como o passo 15 deixou: nada foi feito';
  end if;
  if not exists (select 1 from public.custos_lancamentos where obra_id = 'sirius60' and id = 24 and valor = 15000)
  or not exists (select 1 from public.custos_lancamentos where obra_id = 'sirius60' and id = 23 and valor = 32000) then
    raise exception 'os lançamentos 23 e 24 não estão como o passo 15 deixou (alguém mexeu depois?): nada foi feito';
  end if;

  update public.custos_indiretos_planejados i set valor_total = b.valor_total, semana_desembolso = b.semana_desembolso,
         semana_fim = b.semana_fim
    from public.indiretos_15_bkp_20261203 b where i.id = b.id and i.obra_id = 'sirius60';
  update public.custos_lancamentos l set valor = b.valor, competencia = b.competencia, data_emissao = b.data_emissao,
         historico = b.historico
    from public.custos_15_bkp_20261203 b where l.id = b.id and l.obra_id = 'sirius60';
  delete from public.custos_lancamentos where obra_id = 'sirius60' and codigo_eap = '19.1.12'
     and num_documento = 'REGISTRO-LOTES-2026' and valor = 24000 and lancado_por = 'Rafael';

  select round(sum(valor_total), 2) into v_v from public.custos_indiretos_planejados where obra_id = 'sirius60';
  if v_v <> 2874508.08 then raise exception 'indireto orçado ficaria R$ %: nada foi desfeito', v_v; end if;
  select count(*), round(sum(valor), 2) into v_n, v_v from public.custos_lancamentos where obra_id = 'sirius60';
  if v_n <> 136 or v_v <> 2667104.30 then
    raise exception 'custos sirius60 ficariam com % linhas e R$ %: nada foi desfeito', v_n, v_v;
  end if;
  raise notice 'passo 15 desfeito: indireto orçado R$ 2.874.508,08; custos sirius60 136 linhas / R$ 2.667.104,30';
end $$;

-- Depois de conferir, se quiser apagar os backups (rodar à parte):
-- drop table public.indiretos_15_bkp_20261203;
-- drop table public.custos_15_bkp_20261203;
