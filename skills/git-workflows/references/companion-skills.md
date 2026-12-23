# Companion Skills — `git-workflows`

Catalogue of skills that invoke or work alongside `git-workflows` in common workflows. Each
entry describes when the companion is relevant and provides example invocation patterns.

---

## Contents

- [`github-cli`](#github-cli)
- [`quick-commit`](#quick-commit)
- [`task-commit`](#task-commit)
- [`task-implement`](#task-implement)
- [`task-merge`](#task-merge)
- [`sdd-docs`](#sdd-docs)
- [Quick Reference](#quick-reference)

---

## `github-cli`

**Purpose:** Provides `gh` CLI usage for GitHub remote operations — PR creation, CI status
checks, release management, and issue operations.

**When relevant to `git-workflows` workflows:**
- After `git-workflows` completes local branch management and commit operations, `github-cli`
  handles the remote GitHub steps (opening a PR, checking CI, merging via `gh pr merge`).
- `github-cli` picks up exactly where `git-workflows` hands off: local is clean → remote
  operations begin.

**Example invocation pattern:**
```
use_skill("git-workflows")
# Local work done — branch created, commits clean
use_skill("github-cli")
gh pr create --head feature/t17-03 --base main --title "feat: add companion-skills reference"
```

---

## `quick-commit`

**Purpose:** Stages, commits, and pushes miscellaneous out-of-band changes (no task context,
no PR). References `git-workflows` for Conventional Commits conventions and branch-naming rules.

**When relevant to `git-workflows` workflows:**
- `quick-commit` reads `git-workflows/reference/commits.md` for the full Conventional Commits
  type taxonomy and `git-workflows/reference/branching.md` for protected-branch guidance.
- When a `quick-commit` user needs deep Git guidance (rebase, conflict resolution, stash
  patterns), `git-workflows` is the authoritative source.

**Example invocation pattern:**
```
use_skill("git-workflows")
# When quick-commit encounters a non-fast-forward push rejection:
# git-workflows/reference/troubleshooting.md has the recovery pattern
```

---

## `task-commit`

**Purpose:** Commits task-scoped changes and opens PRs. Invokes `git-workflows` at Phase 0
(branch creation) and Phase 3 (commit, push, cleanup) of the task pipeline.

**When relevant to `git-workflows` workflows:**
- `task-commit` uses `git-workflows` for feature branch creation, rebasing before push,
  and resolving non-fast-forward push failures.
- When `task-commit` encounters an unexpected Git error (diverged history, detached HEAD,
  lost stash), `git-workflows` provides the recovery path.

**Example invocation pattern:**
```
use_skill("git-workflows")
# Rebase the feature branch onto origin/main before pushing:
git fetch origin
git rebase origin/main
git rebase --continue
```

---

## `task-implement`

**Purpose:** Implements tasks from `tasks.md`. Uses `git-workflows` at Phase 0 to ensure
the working tree is clean and the correct branch is checked out before implementation begins.

**When relevant to `git-workflows` workflows:**
- `task-implement` calls `git-workflows` when the working tree has uncommitted changes that
  need stashing before branching, or when the feature branch needs rebasing.

**Example invocation pattern:**
```
use_skill("git-workflows")
# Check for uncommitted changes before branching:
git status --short
git stash push -m "pre-task stash"
git checkout -b feature/t17-03
```

---

## `task-merge`

**Purpose:** Reviews and merges PRs. Invokes `git-workflows` at Phase 4 (rebase and push)
when the feature branch needs rebasing onto `main` before the merge.

**When relevant to `git-workflows` workflows:**
- `task-merge` uses `git-workflows` for interactive rebase, conflict resolution, and
  `--force-with-lease` push patterns when the feature branch has diverged from `main`.

**Example invocation pattern:**
```
use_skill("git-workflows")
# Rebase and force-with-lease push for the pre-merge rebase:
git rebase origin/main
git push --force-with-lease origin feature/t17-03
```

---

## `sdd-docs`

**Purpose:** Creates and manages SDD spec documents. Uses `git-workflows` for branching
strategy, commit conventions, and pre-merge hygiene at phase boundaries.

**When relevant to `git-workflows` workflows:**
- `sdd-docs` references `git-workflows` when deciding the branching model for a new phase
  (feature branch vs. direct commit to `main`) and for writing conventional commit messages
  for task and phase-close commits.

**Example invocation pattern:**
```
use_skill("git-workflows")
# Write a phase-close commit message:
git commit -m "chore(sdd): close phase 5" -m "All tasks complete; validation passed."
```

---

## Quick Reference

| Companion | When it invokes `git-workflows` |
|-----------|--------------------------------|
| `github-cli` | Downstream handoff — after local Git work is done |
| `quick-commit` | Reference lookup — commit conventions and branch naming |
| `task-commit` | Phase 0 (branching) and Phase 3 (push/cleanup) |
| `task-implement` | Phase 0 (clean tree check before branching) |
| `task-merge` | Phase 4 (rebase before merge) |
| `sdd-docs` | Phase boundaries (commit conventions, branching strategy) |
