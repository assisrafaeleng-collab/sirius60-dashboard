-- rodar o arquivo INTEIRO de uma vez (Ctrl+A e Run), SOZINHO numa consulta
-- =====================================================================
-- Sirius 60 — PASSO 15: preparar para rodar de novo (03/12/2026)
-- O passo 15 foi gravado e depois DESFEITO (15-desfazer.sql), que mantém os backups. Com os backups lá, o
-- 15-indiretos-projeto-registro-itbi.sql para na trava "backup já existe".
-- Este bloco: confere que o banco está EXATAMENTE como antes do passo 15 (igual aos backups) e RENOMEIA os backups
-- para *_desfeito (nada é apagado). Depois: rodar 15-indiretos-projeto-registro-itbi.sql, sozinho.
-- =====================================================================
do $$
begin
  if to_regclass('public.indiretos_15_bkp_20261203') is null or to_regclass('public.custos_15_bkp_20261203') is null then
    raise exception 'backups do passo 15 não encontrados: nada foi feito';
  end if;
  if to_regclass('public.indiretos_15_bkp_20261203_desfeito') is not null or to_regclass('public.custos_15_bkp_20261203_desfeito') is not null then
    raise exception 'já existe *_desfeito: nada foi feito';
  end if;
  -- banco igual ao estado de antes do passo 15
  if (select round(sum(valor_total), 2) from public.custos_indiretos_planejados where obra_id = 'sirius60') <> 2874508.08 then
    raise exception 'indireto orçado diferente de 2.874.508,08: o passo 15 não está desfeito. Nada foi feito';
  end if;
  if exists (select 1 from public.custos_lancamentos where obra_id = 'sirius60' and num_documento = 'REGISTRO-LOTES-2026') then
    raise exception 'o lançamento REGISTRO-LOTES-2026 ainda existe: o passo 15 não está desfeito. Nada foi feito';
  end if;
  if exists (select 1 from public.custos_indiretos_planejados i join public.indiretos_15_bkp_20261203 b on b.id = i.id
              where (i.valor_total, i.semana_desembolso, i.semana_fim) is distinct from (b.valor_total, b.semana_desembolso, b.semana_fim))
  or exists (select 1 from public.custos_lancamentos l join public.custos_15_bkp_20261203 b on b.id = l.id
              where (l.valor, l.competencia, l.data_emissao, l.historico) is distinct from (b.valor, b.competencia, b.data_emissao, b.historico)) then
    raise exception 'as linhas não estão iguais aos backups: nada foi feito';
  end if;

  alter table public.indiretos_15_bkp_20261203 rename to indiretos_15_bkp_20261203_desfeito;
  alter table public.custos_15_bkp_20261203 rename to custos_15_bkp_20261203_desfeito;
  raise notice 'backups renomeados para *_desfeito; agora rode 15-indiretos-projeto-registro-itbi.sql sozinho';
end $$;
