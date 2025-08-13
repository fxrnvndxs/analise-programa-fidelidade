CREATE OR REPLACE VIEW projetogab.clientes_arcf_3m AS
WITH cad AS (
  SELECT id_cliente, MIN(data_cadastro_programa) AS dt_cad
  FROM projetogab.fidelidade
  WHERE data_cadastro_programa IS NOT NULL
  GROUP BY id_cliente
),
pre AS (
  SELECT f.id_cliente,
         COUNT(*) AS tx_pre,
         SUM(valor_gasto) AS rc_pre
  FROM projetogab.fidelidade f
  JOIN cad c USING (id_cliente)
  WHERE f.data_compra >= c.dt_cad - INTERVAL '3 months'
    AND f.data_compra <  c.dt_cad
  GROUP BY 1
),
pos AS (
  SELECT f.id_cliente,
         COUNT(*) AS tx_pos,
         SUM(valor_gasto) AS rc_pos
  FROM projetogab.fidelidade f
  JOIN cad c USING (id_cliente)
  WHERE f.data_compra >= c.dt_cad
    AND f.data_compra <  c.dt_cad + INTERVAL '3 months'
  GROUP BY 1
)
SELECT
  p.id_cliente,
  ROUND( ((s.rc_pos::numeric/NULLIF(s.tx_pos,0)) / NULLIF(p.rc_pre::numeric/NULLIF(p.tx_pre,0),0) - 1) * 100, 2 ) AS arcf_3m_pct
FROM pre p
JOIN pos s USING (id_cliente);
