-- Sirius 60 — PASSO 15: conferência SÓ DE LEITURA (rodar antes ou depois do 15-indiretos-projeto-registro-itbi.sql)
-- Esperado DEPOIS: 19.1.1 15.000,00 S01–S04 | 19.1.12 28.110,12 | 19.1.13 32.000,00 | indireto orçado 2.786.833,72
--                  pagos: 19.1.1 15.000,00 (ago) | 19.1.12 28.110,12 (ago, 3 lançamentos) | 19.1.13 32.000,00 (ago)
--                  sirius60 137 linhas / 2.636.807,30 (ago 2.259.261,04; set 123.907,98; out 117.984,20; nov 135.654,08)

-- 1. orçado das 3 linhas e total do indireto
select codigo_eap, categoria, valor_total, semana_desembolso, semana_fim, recorrente
  from public.custos_indiretos_planejados where obra_id = 'sirius60' and codigo_eap in ('19.1.1', '19.1.12', '19.1.13')
 order by codigo_eap;
select round(sum(valor_total), 2) as indireto_orcado from public.custos_indiretos_planejados where obra_id = 'sirius60';

-- 2. pagos das 3 linhas
select id, competencia, data_emissao, codigo_eap, valor, fornecedor, num_documento, lancado_por
  from public.custos_lancamentos where obra_id = 'sirius60' and codigo_eap in ('19.1.1', '19.1.12', '19.1.13')
 order by codigo_eap, id;

-- 3. totais por mês (direto e indireto)
select to_char(competencia, 'YYYY-MM') as competencia,
       round(sum(valor) filter (where codigo_eap not like '19.%'), 2) as direto,
       round(sum(valor) filter (where codigo_eap like '19.%'), 2) as indireto,
       round(sum(valor), 2) as total, count(*) as linhas
  from public.custos_lancamentos where obra_id = 'sirius60' group by 1 order by 1;
