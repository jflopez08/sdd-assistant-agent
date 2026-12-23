# Troubleshooting — `sdd-status`

Diagnostics and remediation guide for common failures and edge cases encountered during `sdd-status` runs.

---

## Contents

- [1. Nothing to Commit](#1-nothing-to-commit)
- [2. `tasks.md` Not Updated Before Status Run](#2-tasksmd-not-updated-before-status-run)
- [3. `CHANGELOG.md` Merge Conflict](#3-changelogmd-merge-conflict)
- [4. Push Rejection Due to Missing Upstream Branch](#4-push-rejection-due-to-missing-upstream-branch)

---

## 1. Nothing to Commit

### Symptom
Running `git status --short` shows no modifications, or `git commit` fails with an exit message similar to:
```text
On branch feature/t23-08
nothing to commit, working tree clean
```

### Likely Cause
- No file modifications were made before running `sdd-status`.
- The modifications were already committed in a previous step or checkpoint.
- Changes were made in untracked files ignored by `.gitignore` or omitted during staging.

### Safe Remediation
1. Inspect the full working tree status including untracked files:
   ```bash
   git status --ignored
   ```
2. Verify recent commits to check if the changes were already recorded:
   ```bash
   git log -1 --stat
   ```
3. If no state changes actually occurred, skip the commit phase and report that the repository is already up to date. Do not create empty commits unless explicitly intended with `git commit --allow-empty`.

### Verification Check
Ensure the working tree is in the expected clean state and the latest commit reflects the desired SDD checkpoint:
```bash
git status --short && git log -1 --oneline
```

---

## 2. `tasks.md` Not Updated Before Status Run

### Symptom
`sdd-status` or the commit validation process reports that task checkboxes in `specs/tasks.md` (or `docs/tasks.md`) remain unchecked (`[ ]`), or `git diff` shows no edits to `specs/tasks.md` even though task work was implemented.

### Likely Cause
- Implementation files were created or modified, but the author forgot to mark the task item `[x]` in `specs/tasks.md` (or update its Task Index status table).
- Edits were made to a local in-memory todo list rather than persisting changes to `specs/tasks.md`.

### Safe Remediation
1. Open the project task index (e.g. `specs/tasks.md`).
2. Locate the active task ID (e.g. `T23-08`).
3. Update the task status checkbox in both the task index table:
   ```markdown
   | T23-08 | Create `sdd-status/references/troubleshooting.md` | C | T23-05 | [x] |
   ```
   and any task-level checklists or status tags.
4. Stage the updated task file:
   ```bash
   git add specs/tasks.md
   ```

### Verification Check
Verify that `specs/tasks.md` is staged with the task marked as completed:
```bash
git diff --cached specs/tasks.md | grep -E "\[x\].*T[0-9]+"
```

---

## 3. `CHANGELOG.md` Merge Conflict

### Symptom
Merging or rebasing the active feature branch with `main` produces merge conflicts in `CHANGELOG.md`:
```text
CONFLICT (content): Merge conflict in CHANGELOG.md
Automatic merge failed; fix conflicts and then commit the result.
```

### Likely Cause
Multiple feature branches or status runs appended entries under `## [Unreleased]` or the latest version section concurrently.

### Safe Remediation
1. Inspect the conflict markers in `CHANGELOG.md`:
   ```bash
   git diff CHANGELOG.md
   ```
2. Resolve the conflict by keeping both change summaries in chronological or categorized order under `## [Unreleased]` (e.g. grouped by `### Added`, `### Changed`, `### Fixed`).
3. Ensure Keep a Changelog syntax is preserved with clean markdown bullet points and valid task references (`Refs TXX-YY`).
4. Stage the resolved changelog file:
   ```bash
   git add CHANGELOG.md
   ```
5. Continue the merge or rebase:
   ```bash
   git merge --continue # or git rebase --continue
   ```

### Verification Check
Verify that no Git conflict markers (`<<<<<<<`, `=======`, `>>>>>>>`) remain in `CHANGELOG.md`:
```bash
! grep -E "^(<<<<<<<|=======|>>>>>>>)" CHANGELOG.md
```

---

## 4. Push Rejection Due to Missing Upstream Branch

### Symptom
Running `git push` fails with an error indicating no upstream tracking branch is configured:
```text
fatal: The current branch feature/t23-08 has no upstream branch.
To push the current branch and set the remote as upstream, use

    git push --set-upstream origin feature/t23-08
```

### Likely Cause
The feature branch was created locally (e.g. `git checkout -b feature/t23-08`) and has not yet been published to the remote repository `origin`.

### Safe Remediation
1. Confirm the current branch name:
   ```bash
   CURRENT_BRANCH=$(git branch --show-current)
   ```
2. Push and establish upstream tracking in one step:
   ```bash
   git push --set-upstream origin "$CURRENT_BRANCH"
   ```
3. If remote push is rejected due to fast-forward constraints (non-fast-forward), pull and rebase with `git pull --rebase origin "$CURRENT_BRANCH"` before attempting to push again. Do **not** use `--force` on shared branches.

### Verification Check
Verify that the upstream tracking branch is properly set:
```bash
git rev-parse --abbrev-ref --symbolic-full-name @{u}
```
