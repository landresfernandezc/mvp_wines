# MVP - Monitoreo de precios de vinos en Costa Rica

![Arquitectura - Base de Datos con Docker Compose y PostgreSQL](docs/arquitectura-postgres-docker-compose.png)

## Requisitos previos
- Docker y Docker Compose instalados (no requiere ninguna otra dependencia ni licencia).

## Cómo levantar el entorno
Si es la primera vez que se ejecuta el proyecto, basta con:

```bash
docker compose up -d
```

Esto:
1. Descarga la imagen oficial `postgres:16-alpine`.
2. Crea la base de datos `vinos_cr`.
3. Ejecuta automáticamente, en orden, los scripts de `init/`:
   - `01_schema.sql` → crea las tablas, restricciones e índices.
   - `02_seed.sql` → carga los datos de ejemplo del dataset.

> Nota: PostgreSQL solo ejecuta los scripts de `init/` cuando el volumen de datos se crea por primera vez.

Si ya habías levantado el proyecto antes y necesitas volver a ejecutar el schema y el seed desde cero:

En PowerShell:
```powershell
docker compose down -v
docker rm -f vinos_cr_db
docker compose up -d
```

En Bash/Git Bash:
```bash
docker compose down -v
docker rm -f vinos_cr_db
docker compose up -d
```

## Validar que schema y seed se cargaron
Confirmar que el contenedor está healthy:

En PowerShell o Bash/Git Bash:
```bash
docker compose ps
```

Validar conteos esperados:

En PowerShell o Bash/Git Bash:
```bash
docker exec -it vinos_cr_db psql -U vinos_user -d vinos_cr -c "SELECT COUNT(*) AS retailers FROM retailer;"
docker exec -it vinos_cr_db psql -U vinos_user -d vinos_cr -c "SELECT COUNT(*) AS categorias FROM categoria;"
docker exec -it vinos_cr_db psql -U vinos_user -d vinos_cr -c "SELECT COUNT(*) AS productos FROM producto;"
docker exec -it vinos_cr_db psql -U vinos_user -d vinos_cr -c "SELECT COUNT(*) AS capturas FROM captura_precio;"
```

Valores esperados con el seed incluido:

```text
retailers: 3
categorias: 5
productos: 189
capturas: 197
```

## Ejecutar consultas representativas
En PowerShell:
```powershell
Get-Content -Raw queries.sql | docker exec -i vinos_cr_db psql -U vinos_user -d vinos_cr
```

En Bash/Git Bash:
```bash
docker exec -i vinos_cr_db psql -U vinos_user -d vinos_cr < queries.sql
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
│   ├── arquitectura-postgres-docker-compose.png
│   ├── modelo_entidad_relacion.dia
│   └── modelo_relacional.dia
└── README.md
```

## Apagar y limpiar
En PowerShell o Bash/Git Bash:
```bash
docker compose down        # detiene el contenedor, conserva los datos
docker compose down -v     # detiene el contenedor y borra el volumen de datos
```

## Notas
- Los scripts en `init/` solo se ejecutan la primera vez que se crea el volumen `db_data`. Si necesitas volver a correrlos, usa `docker compose down -v` antes de `docker compose up -d`.
- Los diagramas `.dia` se abren con [Dia](https://wiki.gnome.org/Apps/Dia) (herramienta libre y gratuita, disponible para Windows/macOS/Linux).
