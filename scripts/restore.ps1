<#
  restore.ps1 — restore a local logical backup into the Postgres container.
  Use for restore drills (DR validation). Destructive: drops & recreates the target database.
#>
param(
  [Parameter(Mandatory = $true)][string]$DumpFile,
  [string]$Container = "legal-db-postgres-1",
  [string]$Database  = "legalplatform",
  [string]$User      = "postgres"
)
if (-not (Test-Path $DumpFile)) { throw "Dump file not found: $DumpFile" }
Write-Host "Recreating database $Database ..."
docker exec $Container psql -U $User -d postgres -c "DROP DATABASE IF EXISTS $Database;"
docker exec $Container psql -U $User -d postgres -c "CREATE DATABASE $Database;"
Write-Host "Restoring $DumpFile ..."
Get-Content $DumpFile -Encoding byte | docker exec -i $Container pg_restore -U $User -d $Database
Write-Host "Done. Verify with legal-back: dotnet dotnet-ef database update (idempotent) + /health/ready."
