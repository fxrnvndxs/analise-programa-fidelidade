CREATE OR REPLACE VIEW projetogab.fidelidade_repeat_30d AS
WITH cad AS (
  SELECT id_cliente, MIN(data_cadastro_programa) AS dt_cad
  FROM projetogab.fidelidade
  WHERE data_cadastro_programa IS NOT NULL
  GROUP BY id_cliente
),
janela AS (
  SELECT f.id_cliente, COUNT(*) AS compras_30d
  FROM projetogab.fidelidade f
  JOIN cad c USING (id_cliente)
  WHERE f.data_compra >= c.dt_cad
    AND f.data_compra <  c.dt_cad + INTERVAL '30 days'
  GROUP BY f.id_cliente
),
base AS (
  SELECT c.id_cliente, COALESCE(j.compras_30d,0) AS compras_30d
  FROM cad c
  LEFT JOIN janela j USING (id_cliente)
)
SELECT
  ROUND(100.0 * SUM(CASE WHEN compras_30d >= 2 THEN 1 ELSE 0 END) / COUNT(*),2) AS repeat_30d_pct,
  ROUND(100.0 * SUM(CASE WHEN compras_30d = 1 THEN 1 ELSE 0 END) / COUNT(*),2)  AS one_and_done_pct,
  ROUND(100.0 * SUM(CASE WHEN compras_30d = 0 THEN 1 ELSE 0 END) / COUNT(*),2)  AS no_purchase_30d_pct,
  COUNT(*)                                                                         AS clientes_cadastrados
FROM base;
