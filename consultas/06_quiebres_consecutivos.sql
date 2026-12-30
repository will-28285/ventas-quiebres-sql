-- ¿Dónde hubo quiebres de tres o más semanas seguidas en 2025?
-- Técnica: "gaps and islands". En una racha, semana menos número de fila da siempre la misma fecha.
WITH numerados AS (
    SELECT
        tienda_id, producto_id, semana,
        ROW_NUMBER() OVER (PARTITION BY tienda_id, producto_id ORDER BY semana) AS fila
    FROM relevos
    WHERE en_gondola = 0 AND semana >= '2025-01-01'
),
rachas AS (
    SELECT
        tienda_id, producto_id,
        MIN(semana) AS desde, MAX(semana) AS hasta, COUNT(*) AS semanas
    FROM numerados
    GROUP BY tienda_id, producto_id, DATE(semana, '-' || (fila * 7) || ' days')
    HAVING COUNT(*) >= 3
)
SELECT t.nombre AS tienda, t.cadena, p.nombre AS producto, r.desde, r.hasta, r.semanas
FROM rachas AS r
JOIN tiendas AS t ON t.tienda_id = r.tienda_id
JOIN productos AS p ON p.producto_id = r.producto_id
ORDER BY r.semanas DESC, r.desde, tienda, producto;
