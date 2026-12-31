# Shared helpers for the exercise checks. Dot-sourced by each check script.
$script:Failed = 0
$script:Repo = Join-Path $Workspace 'git-practice'

# Redo support: passing exercise N saves the workspace as the starting point of N+1.
$script:Exercise = [int]((Split-Path $MyInvocation.PSCommandPath -Leaf) -replace '^check-(\d+)\.ps1$', '$1')
$script:WorkspacePath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Workspace)
$script:Snapshots = Join-Path (Split-Path $script:WorkspacePath) '.snapshots'

function Get-Snapshot($Number) { Join-Path $script:Snapshots "start-$Number" }

function Copy-Contents($From, $To) {
    New-Item -ItemType Directory -Force $To -ErrorAction Stop | Out-Null
    Get-ChildItem -LiteralPath $From -Force | Copy-Item -Destination $To -Recurse -Force -ErrorAction Stop
}

# An existing snapshot is kept, so re-running an old check later cannot overwrite it.
function Save-NextStart {
    $snapshot = Get-Snapshot ($script:Exercise + 1)
    if ($script:Exercise -ge 8 -or (Test-Path $snapshot)) { return }
    try {
        if (Test-Path "$snapshot.tmp") { Remove-Item "$snapshot.tmp" -Recurse -Force -ErrorAction Stop }
        Copy-Contents $script:WorkspacePath "$snapshot.tmp"
        Rename-Item "$snapshot.tmp" (Split-Path $snapshot -Leaf) -ErrorAction Stop
    } catch {
        Write-Warning "Could not save a redo point: $_"
    }
}

function Invoke-Redo {
    $n = $script:Exercise
    $snapshot = Get-Snapshot $n
    # Exercise 1 starts from an empty workspace, so it needs no snapshot.
    if ($n -gt 1 -and -not (Test-Path $snapshot)) {
        Write-Host "No saved starting point for exercise $n, so it cannot be reset automatically."
        return
    }
    Write-Host "Redo resets the workspace folder to how it was before exercise $n. Later work is deleted." -ForegroundColor Yellow
    try { $answer = Read-Host "Redo exercise $($n)? (y/N)" } catch { return }
    if ($answer -notmatch '^\s*y') { return }
    try {
        if (Test-Path $script:WorkspacePath) {
            Get-ChildItem -LiteralPath $script:WorkspacePath -Force | Remove-Item -Recurse -Force -ErrorAction Stop
        }
        if ($n -gt 1) { Copy-Contents $snapshot $script:WorkspacePath }
        # Snapshots after this exercise are now out of date.
        foreach ($later in ($n + 1)..9) {
            if (Test-Path (Get-Snapshot $later)) { Remove-Item (Get-Snapshot $later) -Recurse -Force }
        }
        Write-Host "Exercise $n was reset. Do it again, then run the check." -ForegroundColor Green
    } catch {
        Write-Host "Reset did not finish: $_" -ForegroundColor Red
        Write-Host "Close anything using the workspace folder (cd back to Github-Training), then run the check again."
    }
}

function G { git -C $script:Repo @args 2>$null }

# True when the git command exits with code 0.
function GitOk { git -C $script:Repo @args 2>$null | Out-Null; return ($LASTEXITCODE -eq 0) }

# Accept 'master' when there is no 'main' branch.
$script:Main = 'main'
if (-not (GitOk rev-parse --verify -q refs/heads/main) -and (GitOk rev-parse --verify -q refs/heads/master)) { $script:Main = 'master' }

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
        Save-NextStart
        exit 0
    }
    Write-Host "Exercise not passed: $($script:Failed) check(s) failed." -ForegroundColor Red
    Invoke-Redo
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
