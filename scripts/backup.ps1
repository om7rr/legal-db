<#
  backup.ps1 — local/dev logical backup of the Postgres database.
  Production backups are managed by the cloud provider (automated, encrypted, in-KSA,
  point-in-time recovery) per the DR targets RPO <= 15 min / RTO <= 1 hr — see legal-back/docs/dr.md.
  This script is for local snapshots and restore drills.
#>
param(
  [string]$Container = "legal-db-postgres-1",
  [string]$Database  = "legalplatform",
  [string]$User      = "postgres",
  [string]$OutDir    = "$PSScriptRoot\..\backups"
)
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$file  = Join-Path $OutDir "$Database-$stamp.dump"
Write-Host "Dumping $Database from container $Container -> $file"
docker exec $Container pg_dump -U $User -F c -d $Database | Out-File -FilePath $file -Encoding byte
Write-Host "Done. (Encrypt + ship off-box for anything beyond local use.)"
