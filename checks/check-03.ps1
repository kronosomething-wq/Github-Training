param([string]$Workspace = (Join-Path $PSScriptRoot '..\workspace'))
. (Join-Path $PSScriptRoot '_common.ps1')

$branch = Get-Branch 'practice'
Require $branch "A practice/<name> branch exists"
$notes = Get-NotesFile 'main'
Require $notes "The notes file is on main"
Check (@(G show "main:$notes").Count -ge 2) "$notes on main contains the new line"
Check (GitOk merge-base --is-ancestor $branch main) "$branch is merged into main"
Finish
