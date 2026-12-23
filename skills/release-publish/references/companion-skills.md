# Companion Skills — `release-publish`

Catalogue of skills that invoke or work alongside `release-publish` in common workflows. Each
entry describes when the companion is relevant and provides example invocation patterns.

---

## Contents

- [`release-prepare`](#release-prepare)
- [`github-cli`](#github-cli)
- [`task-commit`](#task-commit)
- [`task-merge`](#task-merge)
- [Quick Reference](#quick-reference)

---

## `release-prepare`

**Purpose:** Analyses git history since the last tag, proposes the next version bump, and
produces `release-notes/RELEASE_NOTES.md` in Keep a Changelog format. This file is the
mandatory input to `release-publish`.

**When relevant to `release-publish` workflows:**
- `release-prepare` must complete — and its output must be reviewed and approved — before
  `release-publish` is invoked. `release-publish` stops immediately if
  `release-notes/RELEASE_NOTES.md` does not exist.
- `release-prepare` records the version string (e.g. `v1.9.0`) that `release-publish` uses
  when creating the git tag and GitHub release.

**Dependency:** `release-prepare` → `release-publish` (strict ordering).

**Example invocation pattern:**
```
# Confirm RELEASE_NOTES.md exists before invoking release-publish:
cat release-notes/RELEASE_NOTES.md
use_skill("release-publish")
```

---

## `github-cli`

**Purpose:** Provides `gh` CLI usage for GitHub operations — including creating GitHub
releases, checking CI workflow status, and managing tags.

**When relevant to `release-publish` workflows:**
- When `scripts/build-release.sh` is absent and the manual release path is followed,
  `release-publish` uses `gh release create` to publish the GitHub release.
- `github-cli` provides the exact `gh` flags, body format, and asset-upload commands used
  in the GitHub release creation step.

**Example invocation pattern:**
```
use_skill("github-cli")
# Create the GitHub release after pushing the tag:
gh release create v1.9.0 \
  --title "v1.9.0" \
  --notes-file release-notes/RELEASE_NOTES.md \
  release/*.tar.gz release/*.zip
```

---

## `task-commit`

**Purpose:** Commits individual task changes and opens PRs. After all tasks in a milestone
are committed and merged, `release-prepare` + `release-publish` complete the release cycle.

**When relevant to `release-publish` workflows:**
- `task-commit`'s companion-skills catalogue lists `release-publish` as the post-commit
  companion invoked after `release-prepare` completes for a workstream milestone.

**Example invocation pattern:**
```
# After task-commit's final PR is merged and release-prepare is done:
use_skill("release-publish")
```

---

## `task-merge`

**Purpose:** Reviews and merges PRs. After the final workstream merge and `release-prepare`
is complete, `release-publish` cuts the tag and publishes.

**When relevant to `release-publish` workflows:**
- `task-merge` lists `release-publish` as the final post-Phase-5 companion — after
  `release-prepare` output has been reviewed and the version is confirmed.

**Example invocation pattern:**
```
# After task-merge confirms the workstream is on main and release-prepare is approved:
use_skill("release-publish")
# Tag and publish:
git tag -a v1.9.0 -m "Release v1.9.0"
git push origin v1.9.0
```

---

## Quick Reference

| Companion | Relationship to `release-publish` |
|-----------|-----------------------------------|
| `release-prepare` | Mandatory upstream — produces `RELEASE_NOTES.md` that `release-publish` consumes |
| `github-cli` | Tool companion — provides `gh release create` commands for the GitHub release step |
| `task-commit` | Upstream trigger — final task commit in a milestone leads to `release-prepare` then `release-publish` |
| `task-merge` | Upstream trigger — final workstream merge to `main` leads to `release-prepare` then `release-publish` |
