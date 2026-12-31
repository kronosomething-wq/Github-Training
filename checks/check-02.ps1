param([string]$Workspace = (Join-Path $PSScriptRoot '..\workspace'))
. (Join-Path $PSScriptRoot '_common.ps1')

Check (Test-Path (Join-Path $Repo 'secret.txt')) "secret.txt still exists"
Check (GitOk check-ignore -q secret.txt) "secret.txt is ignored by Git"
Check (@(G log --all '--format=%H' '--' secret.txt).Count -eq 0) "secret.txt was never committed"
Check (GitOk cat-file -e 'HEAD:.gitignore') ".gitignore is committed"
Check (Test-Clean) "Working tree is clean (the nonsense edit is gone)"
Finish
