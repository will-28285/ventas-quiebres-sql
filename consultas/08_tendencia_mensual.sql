-- ¿Cómo evolucionó la venta mensual de 2025 frente al mismo mes de 2024?
-- Se usa el promedio por semana porque un mes puede tener cuatro o cinco lunes.
-- Técnica: LAG de 12 meses
WITH mensual AS (
    SELECT STRFTIME('%Y-%m', semana) AS mes,
           SUM(importe) / COUNT(DISTINCT semana) AS venta_semanal
    FROM ventas
    GROUP BY mes
),
comparado AS (
    SELECT mes, venta_semanal, LAG(venta_semanal, 12) OVER (ORDER BY mes) AS anio_anterior
    FROM mensual
)
SELECT
    mes,
    ROUND(venta_semanal) AS venta_semanal_promedio,
    ROUND(anio_anterior) AS mismo_mes_2024,
    ROUND(100.0 * venta_semanal / anio_anterior - 100, 1) AS variacion_pct
FROM comparado
WHERE anio_anterior IS NOT NULL
ORDER BY mes;
