CREATE OR REPLACE VIEW projetogab.fidelidade_clientes_metrics_v2 AS
WITH cad AS (
  SELECT id_cliente, MIN(data_cadastro_programa) AS dt_cad
  FROM projetogab.fidelidade
  WHERE data_cadastro_programa IS NOT NULL
  GROUP BY id_cliente
),
pre AS (
  SELECT
    f.id_cliente,
    COUNT(*)                                                   AS tx_pre,
    SUM(f.valor_gasto)                                         AS rc_pre,
    COUNT(DISTINCT date_trunc('month', f.data_compra))         AS m_pre
  FROM projetogab.fidelidade f
  JOIN cad c USING (id_cliente)
  WHERE f.data_compra < c.dt_cad
  GROUP BY 1
),
pos AS (
  SELECT
    f.id_cliente,
    COUNT(*)                                                   AS tx_pos,
    SUM(f.valor_gasto)                                         AS rc_pos,
    COUNT(DISTINCT date_trunc('month', f.data_compra))         AS m_pos
  FROM projetogab.fidelidade f
  JOIN cad c USING (id_cliente)
  WHERE f.data_compra >= c.dt_cad
  GROUP BY 1
)
SELECT
  p.id_cliente,
  p.tx_pre, p.rc_pre, p.m_pre,
  s.tx_pos, s.rc_pos, s.m_pos,
  ROUND(p.tx_pre::numeric / NULLIF(p.m_pre,0), 2) AS freq_pre_mes,
  ROUND(s.tx_pos::numeric / NULLIF(s.m_pos,0), 2) AS freq_pos_mes,
  ROUND(p.rc_pre::numeric / NULLIF(p.tx_pre,0), 2) AS ticket_pre,
  ROUND(s.rc_pos::numeric / NULLIF(s.tx_pos,0), 2) AS ticket_pos,
  ROUND((
      (s.tx_pos::numeric/NULLIF(s.m_pos,0))*(s.rc_pos::numeric/NULLIF(s.tx_pos,0))
      / NULLIF( (p.tx_pre::numeric/NULLIF(p.m_pre,0))*(p.rc_pre::numeric/NULLIF(p.tx_pre,0)), 0)
      - 1
  )*100, 2) AS arcf_mensal_pct
FROM pre p
JOIN pos s USING (id_cliente);
