-- =========================================================
-- Datos de ejemplo (seed) para validar el MVP
-- =========================================================

BEGIN;

INSERT INTO retailer (nombre_retailer, retailer_normalizado, url_base) VALUES
('Walmart Costa Rica', 'walmart costa rica', 'https://www.walmart.co.cr'),
('Masxmenos Costa Rica', 'masxmenos costa rica', 'https://www.masxmenos.cr'),
('PriceSmart Costa Rica', 'pricesmart costa rica', 'https://www.pricesmart.com/es-cr');

INSERT INTO categoria (nombre_categoria) VALUES
('Vino tinto'),
('Vino blanco'),
('Vino rosado'),
('Vinos general');

INSERT INTO producto (nombre_producto, producto_normalizado, presentacion_ml) VALUES
('Vino tinto Don Simón Tempranillo -750 ml', 'vino tinto don simón tempranillo -750 ml', 750.0),
('Vino Casillero Del Diablo Merlot - 750Ml', 'vino casillero del diablo merlot - 750ml', 750.0),
('Vino Frontera Merlot -1500 ml', 'vino frontera merlot -1500 ml', 1500.0),
('Protos Verdejo Vino Blanco 750 mL', 'protos verdejo vino blanco 750 ml', 750.0),
('Vino Marques De Caceres Rosado Rioja - 750Ml', 'vino marques de caceres rosado rioja - 750ml', 750.0);

INSERT INTO captura_precio
(fecha_extraccion, retailer_id, producto_id, categoria_id,
 precio_lista_crc, precio_oferta_crc, descuento_pct, precio_final_crc,
 precio_equivalente_750ml_crc, segmento_precio, tipo_extraccion, url_fuente)
VALUES
('2026-05-31', 1, 1, 1, 1980.0, NULL, 0, 1980.0, 1980.0, 'económico', 'web_scraping_live',
 'https://www.walmart.co.cr/cervezas-vinos-y-licores/vinos/vino-tinto'),
('2026-05-31', 1, 2, 1, 8120.0, NULL, 0, 8120.0, 8120.0, 'medio', 'web_scraping_live',
 'https://www.walmart.co.cr/cervezas-vinos-y-licores/vinos/vino-tinto'),
('2026-05-31', 2, 3, 4, 7500.0, NULL, 0, 7500.0, 3750.0, 'económico', 'web_scraping_live',
 'https://www.masxmenos.cr/frontera'),
('2026-05-31', 3, 4, 2, 7395.0, NULL, 0, 7395.0, 7395.0, 'medio', 'web_scraping_live',
 'https://www.pricesmart.com/es-cr/categoria/Licor-cerveza-y-vino-G10D08014/Vino-blanco-G10D08014019/G10D08014019'),
('2026-05-31', 2, 5, 3, 8810.0, NULL, 0, 8810.0, 8810.0, 'medio', 'web_scraping_live',
 'https://www.masxmenos.cr/cervezas-vinos-y-licores/vinos/vino-rosado');

COMMIT;
