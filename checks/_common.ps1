# Shared helpers for the exercise checks. Dot-sourced by each check script.
$script:Failed = 0
$script:Repo = Join-Path $Workspace 'git-practice'

function G { git -C $script:Repo @args 2>$null }

# True when the git command exits with code 0.
function GitOk { git -C $script:Repo @args 2>$null | Out-Null; return ($LASTEXITCODE -eq 0) }

function Check($Condition, $Message) {
    if ($Condition) {
        Write-Host "[PASS] $Message" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] $Message" -ForegroundColor Red
        $script:Failed++
    }
}

function Finish {
    if ($script:Failed -eq 0) {
        Write-Host "Exercise passed." -ForegroundColor Green
        exit 0
    }
    Write-Host "Exercise not passed: $($script:Failed) check(s) failed." -ForegroundColor Red
    exit 1
}

function Require($Condition, $Message) {
    Check $Condition $Message
    if (-not $Condition) { Finish }
}

function Get-Branch($Prefix) {
    @(G for-each-ref '--format=%(refname:short)' "refs/heads/$Prefix/") | Select-Object -First 1
}

function Get-NotesFile($Ref) {
    @(G ls-tree --name-only $Ref) | Where-Object { $_ -match '^notes-.+\.txt$' } | Select-Object -First 1
}

function Test-Clean { return (@(G status --porcelain).Count -eq 0) }

Require (Test-Path (Join-Path $script:Repo '.git')) "git-practice is its own repository ($($script:Repo))"
