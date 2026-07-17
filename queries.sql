-- =========================================================
-- Consultas representativas del MVP
-- Monitoreo de precios de vinos en Costa Rica
-- =========================================================

-- 1. Resumen general del dataset cargado
-- Necesidad: validar rápidamente que el seed cargó todas las dimensiones y hechos esperados
SELECT 'retailers' AS entidad, COUNT(*) AS total FROM retailer
UNION ALL
SELECT 'categorias' AS entidad, COUNT(*) AS total FROM categoria
UNION ALL
SELECT 'productos' AS entidad, COUNT(*) AS total FROM producto
UNION ALL
SELECT 'capturas_precio' AS entidad, COUNT(*) AS total FROM captura_precio
ORDER BY entidad;

-- 2. Cobertura por retailer
-- Necesidad: medir cuántos productos y observaciones aporta cada tienda al monitoreo
SELECT r.nombre_retailer,
       COUNT(*) AS capturas,
       COUNT(DISTINCT cp.producto_id) AS productos_distintos,
       COUNT(DISTINCT cp.categoria_id) AS categorias_distintas,
       MIN(cp.fecha_extraccion) AS primera_captura,
       MAX(cp.fecha_extraccion) AS ultima_captura
FROM captura_precio cp
JOIN retailer r ON r.retailer_id = cp.retailer_id
GROUP BY r.nombre_retailer
ORDER BY capturas DESC;

-- 3. Precio promedio, mínimo y máximo por categoría y retailer
-- Necesidad: comparar el nivel de precios entre tiendas por tipo de vino
SELECT r.nombre_retailer,
       c.nombre_categoria,
       COUNT(*) AS num_productos,
       ROUND(AVG(cp.precio_final_crc), 2) AS precio_promedio_crc,
       MIN(cp.precio_final_crc) AS precio_minimo_crc,
       MAX(cp.precio_final_crc) AS precio_maximo_crc
FROM captura_precio cp
JOIN retailer  r ON r.retailer_id  = cp.retailer_id
JOIN categoria c ON c.categoria_id = cp.categoria_id
GROUP BY r.nombre_retailer, c.nombre_categoria
ORDER BY r.nombre_retailer, c.nombre_categoria;

-- 4. Distribución de productos por segmento de precio y retailer
-- Necesidad: perfilar si cada tienda concentra su oferta en vinos económicos, medios o premium
SELECT r.nombre_retailer,
       cp.segmento_precio,
       COUNT(*) AS num_productos,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY r.retailer_id), 2) AS porcentaje_retailer
FROM captura_precio cp
JOIN retailer r ON r.retailer_id = cp.retailer_id
GROUP BY r.retailer_id, r.nombre_retailer, cp.segmento_precio
ORDER BY r.nombre_retailer, cp.segmento_precio;

-- 5. Producto más barato por segmento de precio
-- Necesidad: identificar la mejor opción disponible dentro de cada rango de precio
SELECT DISTINCT ON (cp.segmento_precio)
       cp.segmento_precio,
       p.nombre_producto,
       r.nombre_retailer,
       cp.precio_final_crc,
       cp.precio_equivalente_750ml_crc
FROM captura_precio cp
JOIN producto p ON p.producto_id = cp.producto_id
JOIN retailer r ON r.retailer_id = cp.retailer_id
ORDER BY cp.segmento_precio, cp.precio_final_crc ASC, p.nombre_producto;

-- 6. Top 10 vinos más baratos normalizados a 750 ml
-- Necesidad: comparar presentaciones distintas en una unidad común
SELECT p.nombre_producto,
       p.presentacion_ml,
       r.nombre_retailer,
       c.nombre_categoria,
       cp.precio_final_crc,
       cp.precio_equivalente_750ml_crc
FROM captura_precio cp
JOIN producto p ON p.producto_id = cp.producto_id
JOIN retailer r ON r.retailer_id = cp.retailer_id
JOIN categoria c ON c.categoria_id = cp.categoria_id
ORDER BY cp.precio_equivalente_750ml_crc ASC
LIMIT 10;

-- 7. Comparación del mismo producto entre retailers
-- Necesidad: detectar diferencias de precio para productos presentes en más de una tienda
WITH productos_comparables AS (
    SELECT cp.producto_id
    FROM captura_precio cp
    GROUP BY cp.producto_id
    HAVING COUNT(DISTINCT cp.retailer_id) > 1
)
SELECT p.producto_normalizado,
       r.nombre_retailer,
       cp.precio_final_crc,
       cp.precio_equivalente_750ml_crc,
       cp.url_fuente
FROM captura_precio cp
JOIN productos_comparables pc ON pc.producto_id = cp.producto_id
JOIN producto p ON p.producto_id = cp.producto_id
JOIN retailer r ON r.retailer_id = cp.retailer_id
ORDER BY p.producto_normalizado, cp.precio_equivalente_750ml_crc ASC;

-- 8. Brecha de precio entre tiendas para productos comparables
-- Necesidad: cuantificar cuánto varía el precio del mismo producto entre retailers
SELECT p.producto_normalizado,
       COUNT(DISTINCT cp.retailer_id) AS retailers_con_producto,
       MIN(cp.precio_equivalente_750ml_crc) AS menor_precio_750ml_crc,
       MAX(cp.precio_equivalente_750ml_crc) AS mayor_precio_750ml_crc,
       MAX(cp.precio_equivalente_750ml_crc) - MIN(cp.precio_equivalente_750ml_crc) AS brecha_crc
FROM captura_precio cp
JOIN producto p ON p.producto_id = cp.producto_id
GROUP BY p.producto_id, p.producto_normalizado
HAVING COUNT(DISTINCT cp.retailer_id) > 1
ORDER BY brecha_crc DESC, p.producto_normalizado
LIMIT 15;

-- 9. Retailer con mayor presencia en segmentos premium y super premium
-- Necesidad: perfilar el posicionamiento de tiendas con oferta de mayor valor
SELECT r.nombre_retailer,
       COUNT(*) AS productos_premium_o_super_premium,
       ROUND(AVG(cp.precio_final_crc), 2) AS precio_promedio_crc,
       MIN(cp.precio_final_crc) AS precio_minimo_crc,
       MAX(cp.precio_final_crc) AS precio_maximo_crc
FROM captura_precio cp
JOIN retailer r ON r.retailer_id = cp.retailer_id
WHERE cp.segmento_precio IN ('premium', 'super premium')
GROUP BY r.nombre_retailer
ORDER BY productos_premium_o_super_premium DESC, precio_promedio_crc DESC;

-- 10. Resumen de descuentos detectados por retailer
-- Necesidad: validar si el scraper está capturando ofertas o si todos los precios son de lista
SELECT r.nombre_retailer,
       COUNT(*) AS productos_monitoreados,
       COUNT(*) FILTER (
           WHERE cp.precio_oferta_crc IS NOT NULL OR cp.descuento_pct > 0
       ) AS productos_con_descuento,
       ROUND(AVG(cp.descuento_pct), 2) AS descuento_promedio_pct,
       SUM(cp.precio_lista_crc - cp.precio_final_crc) AS ahorro_total_detectado_crc
FROM captura_precio cp
JOIN retailer r ON r.retailer_id = cp.retailer_id
GROUP BY r.nombre_retailer
ORDER BY productos_con_descuento DESC, r.nombre_retailer;

-- 11. Evolución de precio de un producto en el tiempo
-- Necesidad: preparar el análisis histórico cuando existan múltiples fechas de scraping
SELECT p.nombre_producto,
       r.nombre_retailer,
       cp.fecha_extraccion,
       cp.precio_final_crc,
       LAG(cp.precio_final_crc) OVER (
           PARTITION BY cp.retailer_id, cp.producto_id
           ORDER BY cp.fecha_extraccion
       ) AS precio_anterior_crc,
       cp.precio_final_crc - LAG(cp.precio_final_crc) OVER (
           PARTITION BY cp.retailer_id, cp.producto_id
           ORDER BY cp.fecha_extraccion
       ) AS variacion_crc
FROM captura_precio cp
JOIN producto p ON p.producto_id = cp.producto_id
JOIN retailer r ON r.retailer_id = cp.retailer_id
WHERE p.producto_normalizado = 'vino frontera merlot -1500 ml'
ORDER BY r.nombre_retailer, cp.fecha_extraccion;

-- 12. Control de calidad: productos con presentación sospechosa
-- Necesidad: detectar datos que requieren revisión antes de análisis fino
SELECT p.producto_id,
       p.nombre_producto,
       p.presentacion_ml,
       cp.precio_final_crc,
       cp.precio_equivalente_750ml_crc,
       r.nombre_retailer,
       cp.url_fuente
FROM producto p
JOIN captura_precio cp ON cp.producto_id = p.producto_id
JOIN retailer r ON r.retailer_id = cp.retailer_id
WHERE p.presentacion_ml IS NULL
   OR p.presentacion_ml <= 0
   OR p.presentacion_ml > 2000
   OR (LOWER(p.nombre_producto) LIKE '%2000%' AND p.presentacion_ml <> 2000)
   OR (LOWER(p.nombre_producto) LIKE '%1500%' AND p.presentacion_ml <> 1500)
   OR (LOWER(p.nombre_producto) LIKE '%1000%' AND p.presentacion_ml <> 1000)
   OR (LOWER(p.nombre_producto) LIKE '%750%' AND p.presentacion_ml <> 750)
ORDER BY p.nombre_producto;

-- 13. Categorías atípicas provenientes del scraping
-- Necesidad: evidenciar posibles valores de categoría que en realidad parecen marcas o secciones comerciales
SELECT c.nombre_categoria,
       COUNT(*) AS capturas,
       COUNT(DISTINCT cp.producto_id) AS productos_distintos,
       STRING_AGG(DISTINCT r.nombre_retailer, ', ' ORDER BY r.nombre_retailer) AS retailers
FROM captura_precio cp
JOIN categoria c ON c.categoria_id = cp.categoria_id
JOIN retailer r ON r.retailer_id = cp.retailer_id
GROUP BY c.nombre_categoria
ORDER BY capturas DESC, c.nombre_categoria;
