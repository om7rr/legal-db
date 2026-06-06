# legal-db — Database infrastructure & ops

Runtime and operations for the Legal Platform's data stores. **This repo does not contain
application schema** — tables/indexes are owned by EF Core migrations in **`legal-back`**. This repo
provides *how the database runs and is operated*.

## Contents
| Path | Purpose |
|---|---|
| `docker-compose.yml` | Local Postgres 16 + Redis 7 (mirrors CI service containers) |
| `.env.example` | Local env template (copy to `.env`; never commit real secrets) |
| `sql/rls-policies.sql` | Row-Level Security policies (defense-in-depth; enabled with auth — legal-back ADR-0002) |
| `sql/init/` | Database-level bootstrap (roles, extensions) — **not** app schema |
| `scripts/backup.ps1` · `restore.ps1` | Local backup / restore-drill helpers |

## Local usage
```bash
cp .env.example .env          # adjust if needed
docker compose up -d          # Postgres :5432, Redis :6379
# then, from the legal-back repo, apply schema:
#   dotnet dotnet-ef database update -p src/...Infrastructure -s src/...Api
docker compose down           # add -v to also drop the data volume
```

## Ownership boundary
- **Schema (DDL):** `legal-back` (EF Core migrations).
- **Runtime, RLS, backups, DR:** here. DR targets (RPO ≤ 15 min / RTO ≤ 1 hr) and cloud-managed
  backups are documented in `legal-back/docs/dr.md`; production provisioning lives in IaC.

## Compliance
All data is KSA-resident (PDPL). Backups encrypted and kept in-KSA. See `legal-back/SECURITY.md`.
