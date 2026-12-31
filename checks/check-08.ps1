param([string]$Workspace = (Join-Path $PSScriptRoot '..\workspace'))
. (Join-Path $PSScriptRoot '_common.ps1')

$bare = Join-Path $Workspace 'fake-github.git'
$mate = Join-Path $Workspace 'teammate'
Require ((Test-Path (Join-Path $bare 'HEAD')) -and "$(git -C $bare rev-parse --is-bare-repository 2>$null)" -eq 'true') "fake-github.git is a bare repository"
Check (Test-Path (Join-Path $mate '.git')) "teammate clone exists"
Check ("$(G remote get-url origin)" -match 'fake-github\.git') "origin points to fake-github.git"
Check ("$(G rev-parse --abbrev-ref "$Main@{upstream}")" -eq "origin/$Main") "$Main tracks origin/$Main (push -u)"
git -C $bare cat-file -e "$($Main):auto.txt" 2>$null
Check ($LASTEXITCODE -eq 0) "auto.txt was pushed to fake-github.git"
Check (GitOk cat-file -e "$($Main):auto.txt") "auto.txt was pulled into git-practice $Main"
Finish
