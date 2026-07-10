-- =========================================================
-- Consultas representativas del MVP
-- =========================================================

-- 1. Precio promedio por categoría y retailer
-- Necesidad: comparar el nivel de precios entre tiendas por tipo de vino
SELECT r.nombre_retailer,
       c.nombre_categoria,
       ROUND(AVG(cp.precio_final_crc), 2) AS precio_promedio_crc,
       COUNT(*) AS num_productos
FROM captura_precio cp
JOIN retailer  r ON r.retailer_id  = cp.retailer_id
JOIN categoria c ON c.categoria_id = cp.categoria_id
GROUP BY r.nombre_retailer, c.nombre_categoria
ORDER BY r.nombre_retailer, c.nombre_categoria;

-- 2. Producto más barato por segmento de precio
-- Necesidad: identificar mejores ofertas dentro de cada segmento
SELECT DISTINCT ON (cp.segmento_precio)
       cp.segmento_precio,
       p.nombre_producto,
       r.nombre_retailer,
       cp.precio_final_crc
FROM captura_precio cp
JOIN producto  p ON p.producto_id  = cp.producto_id
JOIN retailer  r ON r.retailer_id  = cp.retailer_id
ORDER BY cp.segmento_precio, cp.precio_final_crc ASC;

-- 3. Comparación de precio equivalente (750ml) del mismo producto entre retailers
-- Necesidad: comparar "manzanas con manzanas" sin importar la presentación
SELECT p.producto_normalizado,
       r.nombre_retailer,
       cp.precio_equivalente_750ml_crc
FROM captura_precio cp
JOIN producto p ON p.producto_id = cp.producto_id
JOIN retailer r ON r.retailer_id = cp.retailer_id
WHERE p.producto_normalizado IN (
    SELECT producto_normalizado
    FROM producto
    GROUP BY producto_normalizado
    HAVING COUNT(DISTINCT producto_id) > 1
)
ORDER BY p.producto_normalizado, cp.precio_equivalente_750ml_crc;

-- 4. Evolución de precio de un producto en el tiempo
-- Necesidad: detectar variaciones de precio conforme se acumulen más fechas de scraping
SELECT p.nombre_producto,
       r.nombre_retailer,
       cp.fecha_extraccion,
       cp.precio_final_crc
FROM captura_precio cp
JOIN producto p ON p.producto_id = cp.producto_id
JOIN retailer r ON r.retailer_id = cp.retailer_id
WHERE p.producto_normalizado = 'vino tinto don simón tempranillo -750 ml'
ORDER BY cp.fecha_extraccion;

-- 5. Retailer con más productos en el segmento "premium" o "super premium"
-- Necesidad: perfilar el posicionamiento de cada tienda
SELECT r.nombre_retailer,
       COUNT(*) AS num_productos_premium
FROM captura_precio cp
JOIN retailer r ON r.retailer_id = cp.retailer_id
WHERE cp.segmento_precio IN ('premium', 'super premium')
GROUP BY r.nombre_retailer
ORDER BY num_productos_premium DESC;
