[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
foreach ($name in 'PGHOST','PGDATABASE','PGUSER','PGPASSFILE','BACKUP_DIR') {
    if (-not [Environment]::GetEnvironmentVariable($name)) { throw "Set $name" }
}
if (-not (Test-Path -LiteralPath $env:PGPASSFILE -PathType Leaf)) { throw 'Missing PGPASSFILE' }
if ($env:PGDATABASE -notmatch '^[a-zA-Z0-9_-]+$') { throw 'Use a simple database name' }
$pgDump = Get-Command pg_dump -ErrorAction Stop
$pgRestore = Get-Command pg_restore -ErrorAction Stop
$dir = (New-Item -ItemType Directory -Force -Path $env:BACKUP_DIR).FullName
$stamp = [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ')
$target = Join-Path $dir "$($env:PGDATABASE)-$stamp.backup"
$partial = "$target.partial"
try {
    & $pgDump.Source --no-password --format=custom --file=$partial
    if ($LASTEXITCODE -ne 0) { throw 'pg_dump failed' }
    & $pgRestore.Source --list $partial | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Invalid dump archive' }
    Move-Item -LiteralPath $partial -Destination $target -ErrorAction Stop
} finally {
    if (Test-Path -LiteralPath $partial) { Remove-Item -LiteralPath $partial -Force }
}
Write-Output "Backup created: $target"
