# Git Troubleshooting Reference

A practical guide to diagnosing and recovering from common Git failure modes with runnable resolution commands and safety rules.

---

## Contents

- [Detached HEAD Recovery](#detached-head-recovery)
- [Protected Branch Push Blocked or Missing Confirmation](#protected-branch-push-blocked-or-missing-confirmation)
- [Commit Message Fails Conventional Commits Validation](#commit-message-fails-conventional-commits-validation)
- [No Upstream Set — Push Rejected](#no-upstream-set--push-rejected)
- [Non-Fast-Forward Push Rejection](#non-fast-forward-push-rejection)
- [`create_pull_request` Tool Unavailable](#create_pull_request-tool-unavailable)
- [Unexpected Files in Diff](#unexpected-files-in-diff)
- [Worktree Cleanup & Branch-Already-Checked-Out Errors](#worktree-cleanup--branch-already-checked-out-errors)
- [Undoing Commits (`--soft`, `--mixed`, `--hard`)](#undoing-commits---soft---mixed---hard)
- [Reflog-Based Branch and Commit Recovery](#reflog-based-branch-and-commit-recovery)
- [Conflict Resolution (Rebase and Merge)](#conflict-resolution-rebase-and-merge)
- [Lost Stash Recovery](#lost-stash-recovery)
- [Submodule Sync and Troubleshooting](#submodule-sync-and-troubleshooting)
- [Quick Reference Summary Table](#quick-reference-summary-table)

---

## Detached HEAD Recovery

### What Happened

`HEAD` points directly to a specific commit SHA or tag rather than to a named branch pointer. Any new commits made in this state are not referenced by any branch and will eventually be garbage-collected by `git gc` once `HEAD` moves away.

```
Normal state:
HEAD -> main -> [Commit C] -> [Commit B] -> [Commit A]

Detached HEAD state:
HEAD ------------------------> [Commit B]
main ---------> [Commit C] --/
```

Common triggers:
- Checking out a commit SHA directly: `git checkout a1b2c3d`
- Checking out a tag: `git checkout v1.0.0`
- Checking out a remote tracking branch directly: `git checkout origin/main`
- Aborted or paused interactive rebases/bisects

### Diagnosis

```bash
# Check current HEAD state and branch
git status

# Sample output when detached:
# HEAD detached at a1b2c3d
# nothing to commit, working tree clean
```

### Resolution Patterns

#### Pattern 1: No commits made yet — simply return to a branch

If you only inspected code and made no changes:

```bash
git switch main
# or on older Git versions:
git checkout main
```

#### Pattern 2: Made new commits in detached HEAD — save them into a new branch

If you made one or more commits while detached:

```bash
# 1. Create a branch referencing the current detached commit
git switch -c feature/my-saved-work
# or on older Git versions:
git checkout -b feature/my-saved-work

# 2. Verify all commits are now safely attached to the new branch
git log --oneline -n 5
```

#### Pattern 3: Left detached HEAD and commits appear lost

If you switched branches before creating a new branch for detached commits:

```bash
# 1. Find the commit SHA from reflog
git reflog

# Look for entries like:
# abc1234 HEAD@{1}: commit: Add missing error handling
# def5678 HEAD@{2}: checkout: moving from feature/xyz to abc1234

# 2. Create a branch pointing to that commit SHA
git branch feature/recovered-work abc1234

# 3. Switch to the newly created branch
git switch feature/recovered-work
```

---

## Protected Branch Push Blocked or Missing Confirmation

**Symptom:** A direct ad-hoc push (Workflow 2) targets `main`, `master`, or `develop` without explicit user
confirmation, or the remote rejects the push due to branch-protection rules.

**Diagnosis:**

```bash
git branch --show-current
git status --short --branch
```

**Remediation:**

- **Missing local confirmation:** Stop, surface the advisory warning block, and ask explicitly via `ask_followup_question`. Only proceed if the user confirms **yes**.
- **Remote branch-protection rejection:** Never retry with `--force` (`C-02`). Keep the local commit intact, offer to create a feature branch (`git checkout -b fix/<slug>`), push it, and open a PR.

---

## Commit Message Fails Conventional Commits Validation

**Symptom:** `validate_commit.sh` or `validate_commit.py` rejects the proposed subject due to an
invalid type, missing colon/space, bad scope characters, or description exceeding 72 characters.

**Diagnosis:**

```bash
printf '%s\n' "docs(readme): fix install typo" | bash skills/git-workflows/scripts/validate_commit.sh
python3 skills/git-workflows/scripts/validate_commit.py "docs(readme): fix install typo"
printf '%s' "docs(readme): fix install typo" | wc -c
```

**Remediation:**

- Revise the subject to `<type>(<scope>): <imperative summary>` (≤ 50 chars ideal, ≤ 72 chars hard cap, no trailing period; see [`commits.md`](./commits.md)).
- Confirm the revised message via `ask_followup_question` (`C-15`) and re-validate before committing. Never bypass validation.

---

## No Upstream Set — Push Rejected

**Symptom:** `git push origin <branch>` fails with `fatal: The current branch has no upstream branch`.

**Resolution:**

```bash
git push --set-upstream origin <branch>
```

Subsequent pushes can use `git push` or `git push origin <branch>`.

---

## Non-Fast-Forward Push Rejection

**Symptom:** Push fails with `! [rejected] ... (non-fast-forward)` because the remote contains
commits not present locally.

**Resolution (`C-02` — never force-push):**

1. Stop immediately and inspect divergence:
   ```bash
   git fetch origin
   git log --oneline --left-right HEAD...origin/<branch>
   ```
2. Present options to the user via `ask_followup_question`: integrate manually via `git pull --rebase origin <branch>` (or `git merge origin/<branch>`), resolve any conflicts, re-run verification, and push cleanly. Never retry with `--force` or `--force-with-lease` without explicit approval.

---

## `create_pull_request` Tool Unavailable

**Symptom:** Built-in `create_pull_request` tool is unavailable after committing and pushing.

**Resolution (`C-14`):** Detect `<base-branch>` (`--base` flag → existing PR `baseRefName` →
`origin/main`/`origin/master`), then output the equivalent `gh pr create` command:

```bash
gh pr create \
  --head <branch> \
  --base <base-branch> \
  --title "<commit subject>" \
  --body "<task/phase ID, goal, summary of changes, verification status>"
```

If neither `origin/main` nor `origin/master` exists and no `--base` was given, ask the user via
`ask_followup_question`.

---

## Unexpected Files in Diff

**Symptom:** `git status` or `git diff --stat` lists untracked files, secrets, build artifacts, or
changes unrelated to the task.

**Resolution:** Stop before staging. Inspect paths with `git status --short` and `git diff`. Stage
only files belonging to the task (`git add <file1> <file2> ...`). Leave unrelated edits untouched
and ask the user via `ask_followup_question` how to handle them. Never run `git add .` blindly
when flagged files appear.

---

## Worktree Cleanup & Branch-Already-Checked-Out Errors

**Symptom A:** `fatal: '<branch>' is already checked out at '<path>'`.
- Git allows each branch in only one worktree at a time. Switch to `<path>` or create a separate branch (`git worktree add -b <new-branch> <new-path> origin/<base-branch>`).

**Symptom B:** Stale or manually deleted worktree directory still appears in `git worktree list`.
```bash
git worktree prune --dry-run
git worktree prune
```

**Symptom C:** `git worktree remove` refuses because of modified/untracked files or lock.
- Inspect `git -C <path> status` before deciding. Never pass `--force` without explicit user confirmation via `ask_followup_question`. For an intentionally locked worktree: `git worktree unlock <path>` then `git worktree remove <path>`.

---

## Undoing Commits (`--soft`, `--mixed`, `--hard`)

### Understanding Reset Modes

`git reset` adjusts `HEAD`, the staging index (`Index`), and the working tree to match a target commit.

| Mode | `HEAD` Moved | Index (Staged) | Working Tree (Files on Disk) | Best Used For |
|---|---|---|---|---|
| `--soft` | Yes | Unchanged (keeps staged) | Unchanged (preserved) | Redoing a commit message or squashing last N commits |
| `--mixed` (default) | Yes | Reset to target | Unchanged (untracked/modified) | Splitting a commit or re-staging changes selectively |
| `--hard` | Yes | Reset to target | **Overwritten / Discarded** | Discarding uncommitted work and resetting to clean commit state |

```mermaid
flowchart LR
    WorkingTree[Working Tree] -->|git add| Index[Staging Index]
    Index -->|git commit| History[Commit History / HEAD]

    History -.->|--soft| Index
    History -.->|--mixed| WorkingTree
    History -.->|--hard: wipes changes| Discarded[(Discarded)]
```

### Resolution Patterns

#### Pattern 1: Undo the last commit, keep changes staged (`--soft`)

Ideal when you committed too early, need to fix a commit message, or want to add another file into the same commit.

```bash
# Undo the last commit; all changes remain staged
git reset --soft HEAD~1

# Make additional edits if needed, stage them, and re-commit
git add .
git commit -m "feat(auth): complete token refresh logic"
```

#### Pattern 2: Undo the last commit, unstage changes, keep file edits (`--mixed`)

Ideal when you want to split a large commit into smaller logical units.

```bash
# Undo commit and unstage changes
git reset HEAD~1

# Selectively stage parts and commit separately
git add -p
git commit -m "feat(auth): add login handler"

git add -p
git commit -m "feat(auth): add token validation"
```

#### Pattern 3: Discard the last commit and all associated edits (`--hard`)

> ⚠️ **Danger:** `--hard` permanently overwrites uncommitted modifications in tracked files. Ensure you do not have uncommitted work you want to preserve.

```bash
# Verify working tree status before destructive reset
git status

# Discard the last commit and all uncommitted file modifications
git reset --hard HEAD~1
```

#### Pattern 4: Undo a published/shared commit safely (`git revert`)

If the commit has already been pushed to a shared remote branch, **never** use `git reset` (which requires force-pushing). Use `git revert` to create an inverse commit:

```bash
# Create a new commit that inverts changes from commit <commit-sha>
git revert <commit-sha>

# Revert without automatically committing (allows reviewing the diff)
git revert -n <commit-sha>
git commit -m "revert: rollback broken session timeout logic"
```

---

## Reflog-Based Branch and Commit Recovery

### How Reflog Works

The reference log (`reflog`) records every time `HEAD` or a branch tip updates locally (via commit, checkout, switch, pull, merge, rebase, reset). Git retains reflog entries for 30 to 90 days before running `git prune`.

Even if you run `git branch -D` or `git reset --hard`, your commits are not immediately destroyed; they can be recovered via `reflog`.

### Resolution Patterns

#### Pattern 1: Recover a deleted local branch

```bash
# 1. View reflog history for checkout / branch operations
git reflog

# Sample output:
# 7f8a9b0 HEAD@{0}: checkout: moving from feature/payments to main
# 1a2b3c4 HEAD@{1}: commit: Implement Stripe webhook handler
# e5f6a7b HEAD@{2}: commit: Add payment intent schema

# 2. Identify the last commit SHA on the deleted branch (e.g. 1a2b3c4)
# 3. Re-create the branch pointing directly to that SHA:
git branch feature/payments 1a2b3c4

# 4. Verify branch contents
git log feature/payments --oneline -n 5
```

#### Pattern 2: Recover from an accidental `git reset --hard`

```bash
# 1. Inspect reflog to find state before the reset
git reflog

# Sample output:
# c3d4e5f HEAD@{0}: reset: moving to HEAD~1
# a1b2c3d HEAD@{1}: commit: Important work in progress

# 2. Reset HEAD back to the commit before the reset
git reset --hard HEAD@{1}
# or explicitly using the commit SHA:
git reset --hard a1b2c3d
```

#### Pattern 3: Recover lost dangling commits with `fsck`

If `git reflog` has expired or the commit was detached without explicit reflog trace:

```bash
# Find unreachable/dangling commits
git fsck --lost-found

# Inspect each dangling commit to find the required content
git show <dangling-commit-sha>

# Create a recovery branch
git branch recovered-feature <dangling-commit-sha>
```

---

## Conflict Resolution (Rebase and Merge)

### Anatomy of Conflict Markers

When Git cannot automatically reconcile diverging edits in the same file region, it injects conflict markers:

```
<<<<<<< HEAD (current branch / destination)
const API_URL = "https://api.staging.example.com";
=======
const API_URL = "https://api.production.example.com";
>>>>>>> feature/update-endpoints (incoming commit)
```

- `<<<<<<<`: Beginning of conflict block and marker for your local/current version (`HEAD`).
- `=======`: Separator between conflicting versions.
- `>>>>>>>`: End of conflict block and marker for the incoming change.

With diff3 style enabled (`git config merge.conflictstyle zdiff3`), Git also displays the common base ancestor between `||||||| base` and `=======`.

### Resolution Workflow: Merge Conflicts

```bash
# 1. Start merge
git merge feature/new-api

# If conflicts occur:
git status

# 2. Open conflicting files and edit manually to resolve markers
# Or choose specific versions directly:
git checkout --ours path/to/file.ext    # Keep current branch version
git checkout --theirs path/to/file.ext  # Accept incoming version

# 3. Stage the resolved files
git add path/to/file.ext

# 4. Complete the merge
git merge --continue
# or: git commit

# If you want to cancel the entire merge and return to the pre-merge state:
git merge --abort
```

### Resolution Workflow: Rebase Conflicts

During an interactive or standard rebase (`git rebase main`), commits are replayed one by one onto the new base.

```bash
# 1. Start rebase
git rebase main

# If Git pauses on a conflicting commit:
git status

# 2. Open conflicting files and resolve conflict markers
# 3. Stage resolved files
git add path/to/file.ext

# 4. Continue rebase (DO NOT run git commit!)
git rebase --continue

# If a patch was already applied upstream or has become redundant:
git rebase --skip

# If you want to abort the rebase and return cleanly to your initial state:
git rebase --abort
```

### Safety Rules During Conflict Resolution

- Always run your test suite (`npm test`, `go test ./...`, `pytest`) before finalizing merge/rebase commits.
- Use `git diff --check` to catch leftover conflict marker artifacts (`<<<<<<<`, `=======`, `>>>>>>>`).
- Enable `zdiff3` for better context during complex merges:
  ```bash
  git config --global merge.conflictstyle zdiff3
  ```

---

## Lost Stash Recovery

### How Stashes Are Stored

A stash entry created via `git stash` is actually a pair (or triplet) of commits representing the index and working tree states, referenced by `.git/refs/stash`.

When you run `git stash drop` or `git stash pop` on a stash, Git removes the reference pointer, but the underlying commits remain in the repository object store until garbage collection occurs.

### Resolution Patterns

#### Pattern 1: Recover a dropped stash from drop output

When you execute `git stash drop`, Git outputs the dropped commit SHA:
```
Dropped refs/stash@{0} (7f2a1b9c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a)
```

You can immediately re-apply or re-stash that commit:

```bash
# Apply the dropped stash directly using its SHA
git stash apply 7f2a1b9c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a

# Or create a branch containing the dropped stash state:
git stash branch recovery-branch 7f2a1b9c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a
```

#### Pattern 2: Locate dropped stashes via `fsck`

If the drop message was cleared from the terminal:

```bash
# 1. Search for unreachable commit objects
git fsck --unreachable | grep commit | cut -d' ' -f3 | xargs git log --merges --no-walk --oneline

# 2. Inspect candidate commit messages (stashes have messages like 'WIP on branch: ...')
git log --graph --oneline --full-history $(git fsck --unreachable | grep commit | cut -d' ' -f3)

# 3. View the stash diff to confirm the contents
git show <stash-commit-sha>

# 4. Apply the recovered stash
git stash apply <stash-commit-sha>
```

#### Pattern 3: Prevent stash loss

- Use descriptive messages when stashing:
  ```bash
  git stash push -m "wip: auth middleware refactor before rebase"
  ```
- Use `git stash branch <branchname>` instead of `git stash pop` if you suspect conflicts with current branch state.

---

## Submodule Sync and Troubleshooting

### Common Submodule Failure Modes

1. Submodule folder is empty after clone.
2. `fatal: reference is not a tree` when pulling a branch referencing a submodule commit that was never pushed to the submodule remote.
3. Submodule in detached HEAD state after checkout.
4. Dirty submodule working tree blocking checkout or pull.

### Resolution Patterns

#### Pattern 1: Initialize and clone missing submodules

If submodules show up as empty directories after cloning the root repository:

```bash
# Initialize and fetch all registered submodules recursively
git submodule update --init --recursive
```

#### Pattern 2: Synchronize updated submodule remote URLs (`.gitmodules`)

If a submodule remote URL changed in `.gitmodules`:

```bash
# Sync new URLs from .gitmodules into local .git/config
git submodule sync --recursive

# Update the submodule pointers to match the repository commitments
git submodule update --init --recursive
```

#### Pattern 3: Submodule detached HEAD or tracking branch updates

By default, `git submodule update` checks out a detached commit. To track and pull updates from submodule upstream branches:

```bash
# Fetch and merge updates from each submodule's tracked branch
git submodule update --remote --merge

# Or rebase submodule local commits onto updated upstream:
git submodule update --remote --rebase
```

#### Pattern 4: Fix `fatal: reference is not a tree`

This error occurs when the parent repository commits a pointer to a submodule commit SHA that hasn't been pushed to the submodule's remote repository.

```bash
# 1. Enter the submodule directory
cd path/to/submodule

# 2. Fetch all commits and tags from the submodule remote
git fetch origin

# 3. If the commit was created locally in the submodule, push it to remote:
git push origin <submodule-branch>

# 4. Return to parent repo and update
cd -
git submodule update --init --recursive
```

#### Pattern 5: Resetting a dirty submodule

If accidental modifications or untracked files in a submodule block repository operations:

```bash
# Clean submodule working tree and reset to committed state
git submodule foreach --recursive 'git reset --hard && git clean -fdx'
git submodule update --init --recursive --force
```

---

## Quick Reference Summary Table

| Scenario | Command | Safety Level |
|---|---|---|
| Return from detached HEAD | `git switch <branch>` | Safe |
| Save detached HEAD commits | `git switch -c <new-branch>` | Safe |
| Undo commit (keep staged) | `git reset --soft HEAD~1` | Safe |
| Undo commit (keep unstaged) | `git reset HEAD~1` | Safe |
| Undo commit (discard changes) | `git reset --hard HEAD~1` | ⚠️ Destructive |
| Undo published commit | `git revert <commit-sha>` | Safe |
| Find lost commits/branches | `git reflog` | Safe |
| Abort conflicted merge | `git merge --abort` | Safe |
| Abort conflicted rebase | `git rebase --abort` | Safe |
| Recover dropped stash | `git stash apply <stash-commit-sha>` | Safe |
| Init missing submodules | `git submodule update --init --recursive` | Safe |
| Set upstream on first push | `git push --set-upstream origin <branch>` | Safe |
| Inspect non-fast-forward divergence | `git log --oneline --left-right HEAD...origin/<branch>` | Safe |
| Remove clean worktree / prune stale | `git worktree remove <path>` / `git worktree prune` | Safe |
