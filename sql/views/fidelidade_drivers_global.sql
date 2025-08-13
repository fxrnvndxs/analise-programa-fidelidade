CREATE OR REPLACE VIEW projetogab.fidelidade_drivers_global AS
WITH cad AS (
  SELECT id_cliente, MIN(data_cadastro_programa) AS dt_cad
  FROM projetogab.fidelidade
  WHERE data_cadastro_programa IS NOT NULL
  GROUP BY id_cliente
),
pre AS (
  SELECT f.id_cliente,
         COUNT(*) AS tx_pre,
         SUM(f.valor_gasto) AS rc_pre,
         COUNT(DISTINCT date_trunc('month', f.data_compra)) AS m_pre
  FROM projetogab.fidelidade f
  JOIN cad c USING(id_cliente)
  WHERE f.data_compra < c.dt_cad
  GROUP BY f.id_cliente
),
pos AS (
  SELECT f.id_cliente,
         COUNT(*) AS tx_pos,
         SUM(f.valor_gasto) AS rc_pos,
         COUNT(DISTINCT date_trunc('month', f.data_compra)) AS m_pos
  FROM projetogab.fidelidade f
  JOIN cad c USING(id_cliente)
  WHERE f.data_compra >= c.dt_cad
  GROUP BY f.id_cliente
),
agg AS (
  SELECT
    SUM(tx_pre) AS tx_pre, SUM(rc_pre) AS rc_pre, SUM(m_pre) AS m_pre,
    SUM(tx_pos) AS tx_pos, SUM(rc_pos) AS rc_pos, SUM(m_pos) AS m_pos
  FROM pre JOIN pos USING (id_cliente)
)
SELECT
  ROUND(tx_pre::numeric/NULLIF(m_pre,0),2) AS freq_pre_mes,
  ROUND(tx_pos::numeric/NULLIF(m_pos,0),2) AS freq_pos_mes,
  ROUND(rc_pre::numeric/NULLIF(tx_pre,0),2) AS ticket_pre,
  ROUND(rc_pos::numeric/NULLIF(tx_pos,0),2) AS ticket_pos,
  ROUND(((tx_pos::numeric/NULLIF(m_pos,0))/(tx_pre::numeric/NULLIF(m_pre,0)) - 1)*100,2) AS delta_freq_pct,
  ROUND(((rc_pos::numeric/NULLIF(tx_pos,0))/(rc_pre::numeric/NULLIF(tx_pre,0)) - 1)*100,2) AS delta_ticket_pct
FROM agg;
