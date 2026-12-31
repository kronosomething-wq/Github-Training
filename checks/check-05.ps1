param([string]$Workspace = (Join-Path $PSScriptRoot '..\workspace'))
. (Join-Path $PSScriptRoot '_common.ps1')

$team = Get-Branch 'team'
$rebase = Get-Branch 'rebase'
Require ($team -and $rebase) "team/<name> and rebase/<name> branches exist"
Check (GitOk cat-file -e "$($team):b.txt") "b.txt is committed on $team"
Check (GitOk cat-file -e "$($rebase):a.txt") "a.txt is committed on $rebase"
Check (GitOk merge-base --is-ancestor $team $rebase) "$rebase sits on top of $team"
Check (@(G rev-list --merges "$team..$rebase").Count -eq 0) "History above $team is a straight line (no merge commits)"
Check ([bool](@(G reflog show $rebase) -match 'rebase')) "$rebase was moved with git rebase"
Finish
