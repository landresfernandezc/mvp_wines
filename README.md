# MVP - Monitoreo de precios de vinos en Costa Rica

![Arquitectura - Base de Datos con Docker Compose y PostgreSQL](docs/arquitectura-postgres-docker-compose.png)

## Requisitos previos
- Docker y Docker Compose instalados (no requiere ninguna otra dependencia ni licencia).

## Cómo levantar el entorno (un solo comando)
```bash
docker compose up -d
```

Esto:
1. Descarga la imagen oficial `postgres:16-alpine`.
2. Crea la base de datos `vinos_cr`.
3. Ejecuta automáticamente, en orden, los scripts de `init/`:
   - `01_schema.sql` → crea las tablas, restricciones e índices.
   - `02_seed.sql` → carga datos de ejemplo.

## Validación mínima
```bash
docker exec -it vinos_cr_db psql -U vinos_user -d vinos_cr -f /docker-entrypoint-initdb.d/../queries.sql
```
o, de forma más simple, conectarse y correr una consulta de comprobación:
```bash
docker exec -it vinos_cr_db psql -U vinos_user -d vinos_cr -c "SELECT COUNT(*) FROM captura_precio;"
```
Si la validación mínima falla, empezar por confirmar que el contenedor está healthy:
```bash
docker compose ps
```

## Estructura del repositorio
```
├── docker-compose.yml       # Orquestación del entorno
├── init/
│   ├── 01_schema.sql        # DDL (se autoejecuta al crear el contenedor)
│   └── 02_seed.sql          # Datos de ejemplo (se autoejecuta al crear el contenedor)
├── schema.sql               # Copia de referencia del DDL
├── seed.sql                 # Copia de referencia del seed
├── queries.sql              # Consultas representativas del TFM
├── docs/
│   ├── modelo_entidad_relacion.dia
│   └── modelo_relacional.dia
└── README.md
```

## Apagar y limpiar
```bash
docker compose down        # detiene el contenedor, conserva los datos
docker compose down -v     # detiene el contenedor y borra el volumen de datos
```

## Notas
- Los scripts en `init/` solo se ejecutan la primera vez que se crea el volumen `db_data`. Si necesitas volver a correrlos, usa `docker compose down -v` antes de `docker compose up -d`.
- Los diagramas `.dia` se abren con [Dia](https://wiki.gnome.org/Apps/Dia) (herramienta libre y gratuita, disponible para Windows/macOS/Linux).
