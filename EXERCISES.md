# Git Exercises

Based on "Git and GitHub for FRC teams".

## Before you start

1. Open PowerShell in the `Github-Training` folder, then run `cd workspace`.
   All practice happens in `workspace`, which this repository ignores.
2. Do Exercise 1 first. Until `git init` has run inside `git-practice`, Git commands there act on `Github-Training` itself.
3. Replace `john-pork` with your own name.
4. Run each check right after its exercise, from the `Github-Training` folder:

       powershell -ExecutionPolicy Bypass -File .\checks\check-01.ps1

   Later exercises change the repository, so an older check may fail afterwards. That is expected.
5. If Git asks who you are, set `git config --global user.name` and `user.email`.
   If `git log` or `git diff` fills the screen, press `q`. When stuck, run `git status`.

## 1. Your first commit

1. Create `git-practice` inside `workspace` and make it a repository with branch `main`.
2. Create `notes-john-pork.txt` with one line.
3. Commit it with a title and a description.
4. Find the commit in the log.

Commands: `init`, `status`, `add`, `commit`, `log`

<details><summary>Solution</summary>

    mkdir git-practice
    cd git-practice
    git init -b main
    Set-Content notes-john-pork.txt "first line"
    git add notes-john-pork.txt
    git commit -m "Add notes" -m "My first commit."
    git log --oneline
</details>

## 2. Ignore and undo

1. Create `secret.txt` and make Git ignore it.
2. Commit `.gitignore`.
3. Type nonsense into the notes file and inspect the difference.
4. Discard the nonsense.

Commands: `.gitignore`, `status`, `add`, `commit`, `diff`, `restore`

<details><summary>Solution</summary>

    Set-Content secret.txt "password"
    Set-Content .gitignore "secret.txt"
    git add .gitignore
    git commit -m "Ignore secret.txt"
    Add-Content notes-john-pork.txt "nonsense"
    git diff
    git restore notes-john-pork.txt
</details>

## 3. Branch and merge

1. Create and switch to `practice/john-pork`.
2. Add a line to the notes file and commit.
3. Switch to `main` and confirm the line is absent.
4. Merge `practice/john-pork` into `main`.

Commands: `switch -c`, `commit -am`, `switch`, `merge`

<details><summary>Solution</summary>

    git switch -c practice/john-pork
    Add-Content notes-john-pork.txt "second line"
    git commit -am "Add second line"
    git switch main
    git merge practice/john-pork
</details>

## 4. Fix a merge conflict

1. From `main`, create `base/john-pork` and commit `speed.txt` containing `speed = 0.5`.
2. Create `fast/john-pork` from it, change the value to `0.8`, and commit.
3. Return to `base/john-pork`, change the value to `0.3`, and commit.
4. Merge `fast/john-pork` into `base/john-pork` and resolve the conflict.

Commands: `switch`, `commit -am`, `merge`, `add`

<details><summary>Solution</summary>

    git switch main
    git switch -c base/john-pork
    Set-Content speed.txt "speed = 0.5"
    git add speed.txt
    git commit -m "Add speed"
    git switch -c fast/john-pork
    Set-Content speed.txt "speed = 0.8"
    git commit -am "Faster"
    git switch base/john-pork
    Set-Content speed.txt "speed = 0.3"
    git commit -am "Slower"
    git merge fast/john-pork
    # keep one value and delete the marker lines
    Set-Content speed.txt "speed = 0.8"
    git add speed.txt
    git commit -m "Merge fast/john-pork"
</details>

## 5. Rebase

1. Create `team/john-pork` from `main`.
2. Create `rebase/john-pork` from it and commit a new file `a.txt`.
3. Switch to `team/john-pork` and commit a new file `b.txt`.
4. Rebase `rebase/john-pork` onto `team/john-pork`.
5. Inspect the graph.

Commands: `switch -c`, `rebase`, `log --oneline --graph`

<details><summary>Solution</summary>

    git switch -c team/john-pork main
    git switch -c rebase/john-pork team/john-pork
    Set-Content a.txt "a"
    git add a.txt
    git commit -m "Add a"
    git switch team/john-pork
    Set-Content b.txt "b"
    git add b.txt
    git commit -m "Add b"
    git switch rebase/john-pork
    git rebase team/john-pork
    git log --oneline --graph -n 3
</details>

## 6. Stash

1. On `practice/john-pork`, add a line to the notes file without committing.
2. Stash the edit and switch to `main`.
3. Return to the branch and restore the edit.

Commands: `stash`, `switch`, `stash pop`

<details><summary>Solution</summary>

    git switch practice/john-pork
    Add-Content notes-john-pork.txt "unfinished line"
    git stash
    git switch main
    git switch practice/john-pork
    git stash pop
</details>

## 7. Competition rescue

1. Commit the latest change.
2. Tag this good version with an annotated tag named `good-john-pork`.
3. Add the line `BROKEN` to the notes file and commit it.
4. Undo that commit with a new commit, keeping history.

Commands: `commit -am`, `tag -a`, `revert`, `log`

<details><summary>Solution</summary>

    git commit -am "Good change"
    git tag -a good-john-pork -m "Works"
    Add-Content notes-john-pork.txt "BROKEN"
    git commit -am "Break it"
    git revert --no-edit HEAD
    git log --oneline -n 3
</details>

## 8. Share with a teammate

1. Switch to `main`.
2. Create a bare repository `fake-github.git` next to `git-practice`.
3. Add it as `origin` and push `main`.
4. Clone it as `teammate`, commit `auto.txt` there, and push.
5. Back in `git-practice`, fetch, check status, then pull.

Commands: `init --bare`, `remote add`, `push`, `clone`, `fetch`, `pull`

<details><summary>Solution</summary>

    git switch main
    git init --bare -b main ../fake-github.git
    git remote add origin ../fake-github.git
    git push -u origin main
    cd ..
    git clone fake-github.git teammate
    cd teammate
    Set-Content auto.txt "drive forward"
    git add auto.txt
    git commit -m "Add auto"
    git push
    cd ../git-practice
    git fetch
    git status
    git pull
</details>

Note: `git push -u origin main` takes the remote and the branch as two words. `origin/main` with a slash is read as a single remote name and fails.
