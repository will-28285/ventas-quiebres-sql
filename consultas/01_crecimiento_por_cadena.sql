-- ¿Qué cadena creció más en 2025 frente a 2024?
-- 2024 tuvo 53 lunes y 2025 tuvo 52: se excluye el 30/12/2024 para comparar 52 semanas contra 52.
-- Técnica: agregación condicional
WITH por_cadena AS (
    SELECT
        t.cadena,
        SUM(CASE WHEN v.semana <  '2024-12-30' THEN v.importe ELSE 0 END) AS ventas_2024,
        SUM(CASE WHEN v.semana >= '2025-01-01' THEN v.importe ELSE 0 END) AS ventas_2025
    FROM ventas AS v
    JOIN tiendas AS t ON t.tienda_id = v.tienda_id
    GROUP BY t.cadena
)
SELECT
    cadena,
    ROUND(ventas_2024) AS ventas_2024,
    ROUND(ventas_2025) AS ventas_2025,
    ROUND(100.0 * ventas_2025 / ventas_2024 - 100, 1) AS crecimiento_pct
FROM por_cadena
ORDER BY crecimiento_pct DESC;
