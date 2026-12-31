param([string]$Workspace = (Join-Path $PSScriptRoot '..\workspace'))
. (Join-Path $PSScriptRoot '_common.ps1')

$base = Get-Branch 'base'
$fast = Get-Branch 'fast'
Require ($base -and $fast) "base/<name> and fast/<name> branches exist"
Check (GitOk merge-base --is-ancestor $fast $base) "$fast is merged into $base"

# A real conflict means the two merged commits had different speed.txt contents.
$conflict = $false
foreach ($m in @(G rev-list --merges $base)) {
    $a = (@(G show "$($m)^1:speed.txt") -join "`n")
    $b = (@(G show "$($m)^2:speed.txt") -join "`n")
    if ($a -and $b -and ($a -ne $b)) { $conflict = $true }
}
Check $conflict "A merge commit joins two different versions of speed.txt"

$lines = @(G show "$($base):speed.txt" | Where-Object { $_.Trim() })
Check (-not ($lines -match '^(<<<<<<<|=======|>>>>>>>)')) "speed.txt has no conflict markers"
Check ($lines.Count -eq 1 -and $lines[0] -match 'speed\s*=\s*\d') "speed.txt holds exactly one speed value"
Check (Test-Clean) "Working tree is clean"
Finish
