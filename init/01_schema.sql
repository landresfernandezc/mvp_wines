-- =========================================================
-- Esquema de base de datos - Monitoreo de precios de vinos CR
-- Motor: PostgreSQL 16
-- Asignatura 6 - SGBD - MVP del modelo físico
-- =========================================================

BEGIN;

-- ---------------------------------------------------------
-- Tabla: retailer
-- Dimensión: supermercados/tiendas de donde se extraen precios
-- ---------------------------------------------------------
CREATE TABLE retailer (
    retailer_id          SERIAL PRIMARY KEY,
    nombre_retailer      VARCHAR(150) NOT NULL,
    retailer_normalizado VARCHAR(150) NOT NULL,
    url_base             VARCHAR(300),
    CONSTRAINT uq_retailer_normalizado UNIQUE (retailer_normalizado)
);

COMMENT ON TABLE retailer IS 'Tiendas/retailers de los que se extraen los precios (Walmart, Masxmenos, PriceSmart, etc.)';

-- ---------------------------------------------------------
-- Tabla: categoria
-- Dimensión: categoría/sección bajo la que el retailer publica el producto
-- ---------------------------------------------------------
CREATE TABLE categoria (
    categoria_id     SERIAL PRIMARY KEY,
    nombre_categoria VARCHAR(100) NOT NULL,
    CONSTRAINT uq_categoria_nombre UNIQUE (nombre_categoria)
);

COMMENT ON TABLE categoria IS 'Categoría bajo la que el retailer clasifica el producto (vino tinto, blanco, rosado, etc.)';

-- ---------------------------------------------------------
-- Tabla: producto
-- Dimensión: catálogo de vinos, deduplicado por nombre normalizado
-- ---------------------------------------------------------
CREATE TABLE producto (
    producto_id          SERIAL PRIMARY KEY,
    nombre_producto      VARCHAR(300) NOT NULL,
    producto_normalizado VARCHAR(300) NOT NULL,
    presentacion_ml      NUMERIC(8,2) CHECK (presentacion_ml > 0),
    CONSTRAINT uq_producto_normalizado_presentacion UNIQUE (producto_normalizado, presentacion_ml)
);

COMMENT ON TABLE producto IS 'Catálogo de productos (vinos) deduplicados por nombre normalizado y presentación';

-- ---------------------------------------------------------
-- Tabla: captura_precio
-- Hechos: cada fila es una observación de precio de un producto
-- en un retailer, en una fecha determinada
-- ---------------------------------------------------------
CREATE TABLE captura_precio (
    captura_id                   BIGSERIAL PRIMARY KEY,
    fecha_extraccion             DATE NOT NULL,
    retailer_id                  INTEGER NOT NULL REFERENCES retailer(retailer_id),
    producto_id                  INTEGER NOT NULL REFERENCES producto(producto_id),
    categoria_id                 INTEGER NOT NULL REFERENCES categoria(categoria_id),
    precio_lista_crc             NUMERIC(10,2) NOT NULL CHECK (precio_lista_crc >= 0),
    precio_oferta_crc            NUMERIC(10,2) CHECK (precio_oferta_crc >= 0),
    descuento_pct                NUMERIC(5,2) DEFAULT 0 CHECK (descuento_pct BETWEEN 0 AND 100),
    precio_final_crc             NUMERIC(10,2) NOT NULL CHECK (precio_final_crc >= 0),
    precio_equivalente_750ml_crc NUMERIC(10,2) CHECK (precio_equivalente_750ml_crc >= 0),
    segmento_precio               VARCHAR(20) CHECK (segmento_precio IN ('económico','medio','premium','super premium')),
    tipo_extraccion               VARCHAR(50) NOT NULL DEFAULT 'web_scraping_live',
    url_fuente                    VARCHAR(500),
    CONSTRAINT uq_captura UNIQUE (fecha_extraccion, retailer_id, producto_id, url_fuente)
);

COMMENT ON TABLE captura_precio IS 'Tabla de hechos: observación de precio de un producto en un retailer en una fecha dada';

-- ---------------------------------------------------------
-- Índices para patrones de acceso previstos
-- (comparar precios por producto, por retailer, por fecha, por segmento)
-- ---------------------------------------------------------
CREATE INDEX idx_captura_fecha     ON captura_precio (fecha_extraccion);
CREATE INDEX idx_captura_producto  ON captura_precio (producto_id);
CREATE INDEX idx_captura_retailer  ON captura_precio (retailer_id);
CREATE INDEX idx_captura_categoria ON captura_precio (categoria_id);
CREATE INDEX idx_captura_segmento  ON captura_precio (segmento_precio);

COMMIT;
