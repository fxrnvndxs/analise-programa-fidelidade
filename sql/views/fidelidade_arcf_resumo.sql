CREATE OR REPLACE VIEW projetogab.fidelidade_arcf_resumo AS
WITH cad AS (
  SELECT
    id_cliente,
    MIN(data_cadastro_programa) AS dt_cad,
    to_char(MIN(data_cadastro_programa), 'YYYY-MM') AS grupo
  FROM projetogab.fidelidade
  WHERE data_cadastro_programa IS NOT NULL
  GROUP BY id_cliente
),
m AS (
  SELECT * FROM projetogab.fidelidade_clientes_metrics_v2
),
coortes AS (
  SELECT
    'coorte'::text AS nivel,
    c.grupo,
    COUNT(*) AS clientes,
    ROUND(AVG(m.arcf_mensal_pct),2) AS arcf_media_individual_pct,
    ROUND(( AVG(m.freq_pos_mes * m.ticket_pos)
          / NULLIF(AVG(m.freq_pre_mes * m.ticket_pre),0) - 1 )*100, 2) AS arcf_agg_pct,
    ROUND(( SUM(m.freq_pos_mes * m.ticket_pos)
          / NULLIF(SUM(m.freq_pre_mes * m.ticket_pre),0) - 1 )*100, 2) AS arcf_ponderado_pct
  FROM m
  JOIN cad c USING (id_cliente)
  GROUP BY 1,2
),
overall AS (
  SELECT
    'overall'   AS nivel,
    'todos'     AS grupo,
    COUNT(*)    AS clientes,
    ROUND(AVG(m.arcf_mensal_pct),2) AS arcf_media_individual_pct,
    ROUND(( AVG(m.freq_pos_mes * m.ticket_pos)
          / NULLIF(AVG(m.freq_pre_mes * m.ticket_pre),0) - 1 )*100, 2) AS arcf_agg_pct,
    ROUND(( SUM(m.freq_pos_mes * m.ticket_pos)
          / NULLIF(SUM(m.freq_pre_mes * m.ticket_pre),0) - 1 )*100, 2) AS arcf_ponderado_pct
  FROM m
)
SELECT * FROM coortes
UNION ALL
SELECT * FROM overall
ORDER BY nivel, grupo;
