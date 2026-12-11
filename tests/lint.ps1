$ErrorActionPreference = 'Stop'
& "$PSScriptRoot/check.ps1"
Import-Module PSScriptAnalyzer -RequiredVersion 1.25.0
$root = Split-Path -Parent $PSScriptRoot
$findings = @(Invoke-ScriptAnalyzer -Path $root -Recurse)
$findings | Format-Table RuleName, Severity, ScriptName, Line -AutoSize
if (@($findings | Where-Object Severity -eq 'Error').Count -gt 0) { throw 'PSScriptAnalyzer errors found' }
Write-Output 'PASS: parser and PSScriptAnalyzer error-level gate'
