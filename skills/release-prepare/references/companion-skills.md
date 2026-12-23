# Companion Skills — `release-prepare`

Catalogue of skills that invoke or work alongside `release-prepare` in common workflows. Each
entry describes when the companion is relevant and provides example invocation patterns.

---

## Contents

- [`release-publish`](#release-publish)
- [`task-commit`](#task-commit)
- [`task-verify`](#task-verify)
- [`task-merge`](#task-merge)
- [Quick Reference](#quick-reference)

---

## `release-publish`

**Purpose:** Executes the full mechanical release pipeline — git tag, build, package, GitHub
release, and cleanup — after `release-prepare` has produced `release-notes/RELEASE_NOTES.md`.

**When relevant to `release-prepare` workflows:**
- `release-publish` is the direct downstream consumer of `release-prepare`. It must not be
  invoked until `release-prepare` completes and the user has reviewed `RELEASE_NOTES.md`.
- `release-prepare` produces the `release-notes/RELEASE_NOTES.md` that `release-publish`
  reads to create the GitHub release body.

**Dependency:** `release-prepare` → `release-publish` (strict ordering).

**Example invocation pattern:**
```
# After release-prepare finishes and RELEASE_NOTES.md is approved:
use_skill("release-publish")
git tag -a v1.9.0 -m "Release v1.9.0"
git push origin v1.9.0
```

---

## `task-commit`

**Purpose:** Commits individual task changes and opens PRs. After the final task in a
workstream is committed via `task-commit`, `release-prepare` is invoked to determine the
next version and draft the changelog.

**When relevant to `release-prepare` workflows:**
- When the last `task-commit` of a phase or milestone is merged, `release-prepare` analyses
  the accumulated commits since the last tag to decide the version bump.
- `task-commit`'s companion-skills catalogue lists `release-prepare` as the post-commit
  companion for workstream completions.

**Example invocation pattern:**
```
# After the last task-commit of a release milestone is merged:
use_skill("release-prepare")
git log v1.8.0..HEAD --oneline
# Follow release-prepare to draft CHANGELOG.md and bump version files
```

---

## `task-verify`

**Purpose:** Verifies that tasks pass all quality gates. After the final task in a release
milestone is verified, `release-prepare` is the next step.

**When relevant to `release-prepare` workflows:**
- `task-verify` documents `release-prepare` as a post-Step-5 companion for release tasks —
  when the verified task is the last in a release milestone, a version bump is due.

**Example invocation pattern:**
```
# After task-verify confirms all checks passing on the final milestone task:
use_skill("release-prepare")
```

---

## `task-merge`

**Purpose:** Reviews and merges PRs. After a merge confirms the final workstream task is on
`main`, `release-prepare` determines the next version and drafts the changelog.

**When relevant to `release-prepare` workflows:**
- `task-merge` lists `release-prepare` as the post-Phase-5 companion invoked when the merged
  task completes a workstream or milestone.

**Example invocation pattern:**
```
# After task-merge confirms the final workstream PR is merged to main:
use_skill("release-prepare")
# Analyse commits and determine whether to bump major, minor, or patch
```

---

## Quick Reference

| Companion | Relationship to `release-prepare` |
|-----------|-----------------------------------|
| `release-publish` | Downstream consumer — runs after `RELEASE_NOTES.md` is approved |
| `task-commit` | Upstream trigger — final task commit in a workstream prompts version analysis |
| `task-verify` | Upstream trigger — final task verification in a milestone signals release readiness |
| `task-merge` | Upstream trigger — final workstream merge to `main` prompts changelog drafting |
