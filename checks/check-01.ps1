param([string]$Workspace = (Join-Path $PSScriptRoot '..\workspace'))
. (Join-Path $PSScriptRoot '_common.ps1')

$notes = Get-NotesFile $Main
Require $notes "A notes-<name>.txt file is committed on $Main"
$first = @(G log $Main --diff-filter=A '--format=%H' '--' $notes) | Select-Object -Last 1
$body = (@(G log -1 '--format=%b' $first) -join '').Trim()
Check ($body.Length -gt 0) "The commit that added $notes has a title and a description"
Check (Test-Clean) "Working tree is clean"
Finish
