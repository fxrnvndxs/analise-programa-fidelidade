CREATE OR REPLACE VIEW projetogab.fidelidade_mix_pre_pos AS
WITH cad AS (
  SELECT id_cliente, MIN(data_cadastro_programa) AS dt_cad
  FROM projetogab.fidelidade
  WHERE data_cadastro_programa IS NOT NULL
  GROUP BY id_cliente
),
base AS (
  SELECT
    CASE WHEN f.data_compra < c.dt_cad THEN 'pre' ELSE 'pos' END AS periodo,
    f.tipo_produto,
    SUM(f.valor_gasto) AS receita
  FROM projetogab.fidelidade f
  JOIN cad c USING (id_cliente)
  GROUP BY 1,2
)
SELECT
  periodo,
  tipo_produto,
  receita,
  100.0 * receita / NULLIF(SUM(receita) OVER (PARTITION BY periodo), 0) AS share_pct
FROM base
ORDER BY tipo_produto, periodo;
