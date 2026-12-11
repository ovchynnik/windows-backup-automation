[CmdletBinding(SupportsShouldProcess)]
param()
$ErrorActionPreference = 'Stop'
if (-not $env:BACKUP_DIR -or -not (Test-Path -LiteralPath $env:BACKUP_DIR -PathType Container)) { throw 'Set BACKUP_DIR to an existing directory' }
if ($env:BACKUP_S3_URI -notmatch '^s3://[a-z0-9][a-z0-9.-]+/.+') { throw 'Set BACKUP_S3_URI to a dedicated S3 prefix' }
$aws = Get-Command aws -ErrorAction Stop
if ($PSCmdlet.ShouldProcess($env:BACKUP_S3_URI, 'Sync verified backup archives (no deletion)')) {
    & $aws.Source s3 sync $env:BACKUP_DIR $env:BACKUP_S3_URI --exclude '*' --include '*.backup' --include '*.dt' --only-show-errors
    if ($LASTEXITCODE -ne 0) { throw 'S3 sync failed; local backups retained' }
}
