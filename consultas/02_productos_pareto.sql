-- ¿Qué productos concentran el 80 % de la venta de 2025?
-- Técnica: CTE y suma acumulada con función de ventana
WITH por_producto AS (
    SELECT p.nombre AS producto, SUM(v.importe) AS venta
    FROM ventas AS v
    JOIN productos AS p ON p.producto_id = v.producto_id
    WHERE v.semana >= '2025-01-01'
    GROUP BY p.producto_id, p.nombre
),
acumulado AS (
    SELECT
        producto,
        venta,
        100.0 * venta / SUM(venta) OVER () AS participacion,
        100.0 * SUM(venta) OVER (ORDER BY venta DESC, producto ROWS UNBOUNDED PRECEDING)
            / SUM(venta) OVER () AS acumulado
    FROM por_producto
)
SELECT
    producto,
    ROUND(venta) AS venta,
    ROUND(participacion, 1) AS participacion_pct,
    ROUND(acumulado, 1) AS acumulado_pct,
    -- Se incluye el producto con el que se cruza el 80 %
    CASE WHEN acumulado - participacion < 80 THEN 'Prioritario' ELSE 'Resto' END AS grupo
FROM acumulado
ORDER BY venta DESC;
