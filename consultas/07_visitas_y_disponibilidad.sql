-- ¿Las rutas con menos visitas cumplidas tienen menor disponibilidad?
-- Técnica: agregar cada tabla por separado antes de unirlas, para no duplicar visitas
WITH cumplimiento AS (
    SELECT t.mercaderista_id, 100.0 * SUM(v.realizadas) / SUM(v.programadas) AS visitas_pct
    FROM visitas AS v
    JOIN tiendas AS t ON t.tienda_id = v.tienda_id
    WHERE v.semana >= '2025-01-01'
    GROUP BY t.mercaderista_id
),
disponibilidad AS (
    SELECT t.mercaderista_id, 100.0 * AVG(r.en_gondola) AS osa_pct
    FROM relevos AS r
    JOIN tiendas AS t ON t.tienda_id = r.tienda_id
    WHERE r.semana >= '2025-01-01'
    GROUP BY t.mercaderista_id
)
SELECT
    m.codigo AS mercaderista,
    ROUND(c.visitas_pct, 1) AS visitas_cumplidas_pct,
    ROUND(d.osa_pct, 1) AS osa_pct,
    RANK() OVER (ORDER BY c.visitas_pct DESC) AS puesto_visitas,
    RANK() OVER (ORDER BY d.osa_pct DESC) AS puesto_osa
FROM cumplimiento AS c
JOIN disponibilidad AS d ON d.mercaderista_id = c.mercaderista_id
JOIN mercaderistas AS m ON m.mercaderista_id = c.mercaderista_id
ORDER BY c.visitas_pct DESC;
