CREATE OR REPLACE VIEW projetogab.fidelidade_mensal AS
WITH base AS (
  SELECT
    date_trunc('month', data_compra)::date AS mes,
    SUM(valor_gasto)                        AS receita_total,
    COUNT(*)                                AS transacoes,
    COUNT(DISTINCT id_cliente)              AS clientes_ativos
  FROM projetogab.fidelidade
  GROUP BY 1
)
SELECT
  b.mes,
  b.receita_total,
  b.transacoes,
  b.clientes_ativos,
  ROUND(b.receita_total / NULLIF(b.transacoes,0), 2) AS ticket_medio,
  ROUND((b.receita_total / LAG(b.receita_total) OVER (ORDER BY b.mes) - 1) * 100, 2) AS variacao_mom_pct,
  ROUND(AVG(b.receita_total) OVER (ORDER BY b.mes ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS media_movel_3m
FROM base b
ORDER BY b.mes;