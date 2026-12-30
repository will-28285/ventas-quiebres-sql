-- ¿Cuáles son las tres tiendas que más venden en cada zona?
-- Técnica: RANK con PARTITION BY
WITH por_tienda AS (
    SELECT t.zona, t.nombre AS tienda, t.cadena, SUM(v.importe) AS venta
    FROM ventas AS v
    JOIN tiendas AS t ON t.tienda_id = v.tienda_id
    WHERE v.semana >= '2025-01-01'
    GROUP BY t.tienda_id, t.zona, t.nombre, t.cadena
),
ranking AS (
    SELECT
        *,
        RANK() OVER (PARTITION BY zona ORDER BY venta DESC) AS puesto,
        100.0 * venta / SUM(venta) OVER (PARTITION BY zona) AS participacion
    FROM por_tienda
)
SELECT zona, puesto, tienda, cadena, ROUND(venta) AS venta,
       ROUND(participacion, 1) AS participacion_zona_pct
FROM ranking
WHERE puesto <= 3
ORDER BY zona, puesto;
