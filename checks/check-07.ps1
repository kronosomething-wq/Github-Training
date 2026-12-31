param([string]$Workspace = (Join-Path $PSScriptRoot '..\workspace'))
. (Join-Path $PSScriptRoot '_common.ps1')

$tag = @(G tag -l 'good-*') | Select-Object -First 1
Require $tag "A good-<name> tag exists"
Check ("$(G cat-file -t $tag)" -eq 'tag') "$tag is an annotated tag (tag -a)"

# Find a revert, made after the tag, that removes the BROKEN line.
$found = $false
foreach ($c in @(G log --all '--format=%H' '--grep=^Revert' "^$tag")) {
    foreach ($file in @(G diff --name-only "$($c)^" $c)) {
        $before = @(G show "$($c)^:$file")
        $after = @(G show "$($c):$file")
        if (($before -ccontains 'BROKEN') -and -not ($after -ccontains 'BROKEN')) { $found = $true }
    }
}
Check $found "A Revert commit removes BROKEN and keeps history"

$notes = Get-NotesFile 'HEAD'
Check ($notes -and -not (@(G show "HEAD:$notes") -ccontains 'BROKEN')) "BROKEN is absent from the current notes file"
Check (Test-Clean) "Working tree is clean"
Finish
