# Companion Skills — `quick-commit`

Catalogue of skills that work alongside `quick-commit` in common ad-hoc commit workflows.
Each entry describes when the companion is relevant and provides example invocation patterns.

---

## Contents

- [`git-workflows`](#git-workflows)
- [`task-commit`](#task-commit)
- [`github-cli`](#github-cli)
- [Quick Reference](#quick-reference)

---

## `git-workflows`

**Purpose:** Provides Conventional Commits conventions, branch-naming rules, rebase guidance,
and push-failure recovery patterns.

**When relevant to `quick-commit` workflows:**
- `quick-commit` references `git-workflows/reference/commits.md` for the full Conventional
  Commits type taxonomy (type, scope, subject format, body, footer).
- `quick-commit` references `git-workflows/reference/branching.md` for the list of branch
  patterns that trigger the protected-branch advisory warning.
- When a push fails with a non-fast-forward rejection, `git-workflows/reference/troubleshooting.md`
  has the recovery pattern.

**Example invocation pattern:**
```
use_skill("git-workflows")
# Look up the Conventional Commits type list when writing the commit message
# or recover from a non-fast-forward push rejection
```

---

## `task-commit`

**Purpose:** Commits task-scoped changes and opens PRs via the full task pipeline (feature
branch → verify → commit → PR). Use `task-commit` instead of `quick-commit` when the change
belongs to a tracked task in `tasks.md`.

**When relevant to `quick-commit` workflows:**
- `quick-commit` surfaces a note to switch to `task-commit` when the user's changes appear
  to belong to a tracked task (e.g., the branch name matches `feature/<task-id>`).
- When a PR is also required after the commit, `task-commit` is the correct skill to use.

**Example invocation pattern:**
```
# If the change belongs to a tracked task, use task-commit instead:
use_skill("task-commit")
```

---

## `github-cli`

**Purpose:** Provides `gh` CLI usage for GitHub operations — including opening a PR after a
push when the standard quick-commit flow (no PR) needs to be extended.

**When relevant to `quick-commit` workflows:**
- When the user decides after a `quick-commit` push that a PR is also needed, `github-cli`
  provides the `gh pr create` command and flag reference.

**Example invocation pattern:**
```
use_skill("github-cli")
# Open a PR for the branch that was just pushed by quick-commit:
gh pr create --head <branch> --base main --title "fix: quick-commit change"
```

---

## Quick Reference

| Companion | Relationship to `quick-commit` |
|-----------|-------------------------------|
| `git-workflows` | Reference source for commit conventions, branch naming, push recovery |
| `task-commit` | Alternative skill — use when the change belongs to a tracked task and a PR is needed |
| `github-cli` | Optional extension — use when a PR is also required after the quick-commit push |
