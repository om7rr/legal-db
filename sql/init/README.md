# Init SQL

The database **schema** (tables, indexes, schemas like `tenancy`/`audit`) is owned by **EF Core
migrations in the `legal-back` repo** — not here. Do not duplicate table DDL in this folder.

Use this folder only for database-level bootstrap that is *not* application schema, e.g.:
- creating roles/users with least privilege,
- extensions (`CREATE EXTENSION IF NOT EXISTS ...`),
- database-level grants.

Files here can be mounted into the Postgres container's `/docker-entrypoint-initdb.d/` for local dev
(they run once on an empty data volume).
