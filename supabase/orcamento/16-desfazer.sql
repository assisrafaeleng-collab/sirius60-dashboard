-- rodar o arquivo INTEIRO de uma vez, SOZINHO. SÓ se quiser voltar atrás o passo 16.
-- =====================================================================
-- Sirius 60 — DESFAZER o PASSO 16 (19.1.12 e 19.1.13 finais; Rafael 03/12/2026): volta orçado e lançamentos dos
-- backups (19.1.12 28.110,12 / ITBI 32.000,00). Os backups ficam.
-- =====================================================================
do $$
declare v_n int; v_v numeric;
begin
  if to_regclass('public.indiretos_16_bkp_20261203') is null or to_regclass('public.custos_16_bkp_20261203') is null then
    raise exception 'backups do passo 16 não encontrados: nada foi feito';
  end if;
  if (select count(*) from public.indiretos_16_bkp_20261203) <> 2 or (select count(*) from public.custos_16_bkp_20261203) <> 2 then
    raise exception 'backups incompletos: nada foi feito';
  end if;
  if (select round(sum(valor_total), 2) from public.custos_indiretos_planejados where obra_id = 'sirius60') <> 2760163.14 then
    raise exception 'o indireto não está como o passo 16 deixou (alguém mexeu depois?): nada foi feito';
  end if;

  update public.custos_indiretos_planejados i set valor_total = b.valor_total
    from public.indiretos_16_bkp_20261203 b where i.id = b.id and i.obra_id = 'sirius60';
  update public.custos_lancamentos l set valor = b.valor, historico = b.historico
    from public.custos_16_bkp_20261203 b where l.id = b.id and l.obra_id = 'sirius60';

  if (select round(sum(valor_total), 2) from public.custos_indiretos_planejados where obra_id = 'sirius60') <> 2786833.72 then
    raise exception 'indireto orçado não voltaria a 2.786.833,72: nada foi desfeito';
  end if;
  select count(*), round(sum(valor), 2) into v_n, v_v from public.custos_lancamentos where obra_id = 'sirius60';
  if v_n <> 137 or v_v <> 2636807.30 then
    raise exception 'custos sirius60 ficariam com % linhas e R$ %: nada foi desfeito', v_n, v_v;
  end if;
  raise notice 'passo 16 desfeito: 19.1.12 28.110,12; ITBI 32.000,00';
end $$;
