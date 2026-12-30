-- ¿Qué cadena tiene menor disponibilidad (OSA)? ¿En cuántos quiebres el sistema decía que sí había stock?
-- Técnica: indicadores con agregación condicional y NULLIF
SELECT
    t.cadena,
    COUNT(*) AS relevos,
    ROUND(100.0 * AVG(r.en_gondola), 1) AS osa_pct,
    SUM(r.en_gondola = 0) AS quiebres,
    SUM(r.en_gondola = 0 AND r.stock_sistema > 0) AS con_stock_en_sistema,
    ROUND(100.0 * SUM(r.en_gondola = 0 AND r.stock_sistema > 0)
        / NULLIF(SUM(r.en_gondola = 0), 0), 1) AS stock_fantasma_pct
FROM relevos AS r
JOIN tiendas AS t ON t.tienda_id = r.tienda_id
WHERE r.semana >= '2025-01-01'
GROUP BY t.cadena
ORDER BY osa_pct;
