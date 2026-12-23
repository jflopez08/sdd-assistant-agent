# Companion Skills — `sdd-validate`

Catalogue of companion skills and personas that work alongside `sdd-validate` in common
workflows. Each entry describes when the companion is relevant and provides at least one
invocation pattern so agents can delegate appropriately.

---

## Contents

- [`git-workflows`](#git-workflows)
- [`github-cli`](#github-cli)
- [Quick-Reference: When to Invoke Which Companion](#quick-reference-when-to-invoke-which-companion)

---

## `git-workflows`

**What it is:** A skill covering Git commit conventions, branch naming, and commit message
formatting — including the specific conventions for documentation-fix commits that follow a
validation failure.

**When it is relevant to sdd-validate workflows:**
- After `sdd-validate` reports a structural gap (missing section, wrong placement, failed
  gate), the fix is typically a small documentation edit. `git-workflows` provides the
  correct conventional-commit format for doc-fix commits so the history remains clean and
  machine-parseable.
- When deciding whether a doc fix should land on `main` directly or go through a short-lived
  branch (`fix/spec-*`), the branch naming rules in `git-workflows` are authoritative.

**Example invocation patterns:**
```
# After fixing a missing section flagged by sdd-validate:
git-workflows — what commit message format should I use for a docs fix?

# Checking branch naming convention before creating a fix branch:
git-workflows — what is the correct branch name for a spec correction?
```

---

## `github-cli`

**What it is:** A skill providing `gh` CLI usage for GitHub operations — including checking
CI workflow status, listing recent runs, and interpreting pass/fail results.

**When it is relevant to sdd-validate workflows:**
- `sdd-validate` flags structural issues but cannot check whether CI gates have passed.
  Before declaring a spec document set merge-ready, use `github-cli` to confirm that the
  most recent workflow run is green.
- When a `validate` gate requires that a specific GitHub Actions workflow (e.g.,
  `validate-skill.sh` in CI) passes, `github-cli` provides the commands to query run status
  without leaving the terminal.

**Example invocation patterns:**
```
# Check whether the latest CI run on the current branch passed:
github-cli — show me the status of the most recent Actions run on this branch

# List failed jobs from the last workflow run:
gh run view --log-failed
```

---

## Quick-Reference: When to Invoke Which Companion

| Situation | Companion to invoke |
|-----------|---------------------|
| Need to commit a doc fix after a validation failure | `git-workflows` (for conventions) |
| Need to check CI gate status before marking a doc set merge-ready | `github-cli` |
| Need to confirm correct commit message format for a spec edit | `git-workflows` |
