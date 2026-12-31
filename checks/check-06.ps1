param([string]$Workspace = (Join-Path $PSScriptRoot '..\workspace'))
. (Join-Path $PSScriptRoot '_common.ps1')

$current = "$(G branch --show-current)"
Check ($current -like 'practice/*') "You are back on your practice branch (now on '$current')"
Check ([bool](@(G status --porcelain) -match '^( M|M |MM) notes-')) "The notes file shows as modified"
Check (@(G stash list).Count -eq 0) "The stash is empty (you popped it)"

# A popped stash leaves an unreachable commit named 'WIP on <branch>'.
$used = $false
foreach ($line in @(G fsck --unreachable --no-reflogs)) {
    if ($line -match '^unreachable commit (\w+)') {
        if ("$(G log -1 '--format=%s' $Matches[1])" -match '^(WIP on|On) practice/') { $used = $true }
    }
}
Check $used "git stash was used on the practice branch"
Finish
