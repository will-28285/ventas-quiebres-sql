-- ¿Cuánta venta se perdió por quiebres en 2025?
-- Supuesto: sin quiebre, el producto habría vendido su promedio de ese trimestre en esa tienda.
-- Técnica: CTE encadenadas y MAX(0, x) para no restar cuando se vendió más que el promedio
WITH base AS (
    SELECT
        v.tienda_id, v.producto_id, v.importe, r.en_gondola,
        (CAST(STRFTIME('%m', v.semana) AS INTEGER) + 2) / 3 AS trimestre
    FROM ventas AS v
    JOIN relevos AS r
      ON r.semana = v.semana AND r.tienda_id = v.tienda_id AND r.producto_id = v.producto_id
    WHERE v.semana >= '2025-01-01'
),
venta_normal AS (
    SELECT tienda_id, producto_id, trimestre, AVG(importe) AS promedio
    FROM base
    WHERE en_gondola = 1
    GROUP BY tienda_id, producto_id, trimestre
),
perdida AS (
    SELECT b.producto_id, COUNT(*) AS quiebres, SUM(MAX(0, n.promedio - b.importe)) AS perdida
    FROM base AS b
    JOIN venta_normal AS n
      ON n.tienda_id = b.tienda_id AND n.producto_id = b.producto_id AND n.trimestre = b.trimestre
    WHERE b.en_gondola = 0
    GROUP BY b.producto_id
)
SELECT
    p.nombre AS producto,
    d.quiebres,
    ROUND(d.perdida) AS venta_perdida_estimada,
    ROUND(100.0 * d.perdida / SUM(d.perdida) OVER (), 1) AS del_total_pct
FROM perdida AS d
JOIN productos AS p ON p.producto_id = d.producto_id
ORDER BY d.perdida DESC;
