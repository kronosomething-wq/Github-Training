param([string]$Workspace = (Join-Path $PSScriptRoot '..\workspace'))
. (Join-Path $PSScriptRoot '_common.ps1')

$branch = Get-Branch 'practice'
Require $branch "A practice/<name> branch exists"
$notes = Get-NotesFile $Main
Require $notes "The notes file is on $Main"
Check (@(G show "$($Main):$notes").Count -ge 2) "$notes on $Main contains the new line"
Check (GitOk merge-base --is-ancestor $branch $Main) "$branch is merged into $Main"
Finish
