-- Postgres Row-Level Security (RLS) — defense-in-depth for tenant isolation (legal-back ADR-0002).
--
-- STATUS: documented, NOT YET ENABLED. Enabling RLS requires the application to set a
-- per-connection tenant GUC (`app.current_tenant`) on every checked-out connection. That is wired
-- alongside authentication (when the verified tenant claim is available). Until then, tenant
-- isolation is enforced at the application layer by the EF Core global query filter (AppDbContext in
-- the legal-back repo) and proven by its TenantIsolationTests.
--
-- The schema itself (tables/indexes) is owned by EF Core migrations in legal-back — this repo does
-- NOT define tables. Apply this script only after the schema exists.
--
-- When enabling: run the statements below in a migration/job, and set the GUC per request:
--   SET LOCAL app.current_tenant = '<tenant-guid>';

-- Example for the audit context's tenant-owned table:
ALTER TABLE audit.audit_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit.audit_entries FORCE ROW LEVEL SECURITY;

CREATE POLICY tenant_isolation ON audit.audit_entries
    USING ("TenantId" = current_setting('app.current_tenant')::uuid);

-- Repeat ENABLE/FORCE + POLICY for every tenant-owned table as modules add them.
