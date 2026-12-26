# Script Reference — Publish Phase

Reference for the scripts involved in the publish phase of the release workflow.
Covers the execution path decision tree, per-script interfaces, and the
post-release cleanup behavior specific to the `sdd-assistant-agent` source repository.

---

## Contents

- [Execution Path Decision Tree](#execution-path-decision-tree)
- [Scripts](#scripts)
- [Project-Type Adaptation Table](#project-type-adaptation-table)

---

## Execution Path Decision Tree

The publish phase has two paths: the **automated path** via `release.sh`, and the
**manual path** used when scripted automation is not appropriate.

```
Stage 1 (release-prepare) already updated CHANGELOG.md (inline or via optional idempotent ./scripts/cleanup.sh).

Is release.sh available and suitable?
├── YES → Automated path
│         Run: ./scripts/release.sh <version>
│         Sequence: preflight → version sync → validate → commit → tag → push → GitHub release
│         Post-publish: verify CHANGELOG.md contains [v<VERSION>]; remove dist/ & release/ if present
│
└── NO  → Manual path
          When to use manual:
            • Hotfix that skips normal pipeline steps
            • CI system with its own git operations
            • Platform where bash scripts are unavailable
          Steps:
            1. Ensure working tree is clean (git status --short)
            2. Update VERSION file to the target version
            3. Run: ./scripts/sync-skill-versions.sh
            4. Run: ./scripts/ci-validate.sh
            5. Commit: git add */SKILL.md VERSION && git commit -m "chore: sync skill versions to v<VERSION>"
            6. Tag:    git tag -a v<VERSION> -m "Release v<VERSION>"
            7. Push:   git push origin v<VERSION>
            8. Create GitHub release (gh CLI or GitHub UI) using release-notes/RELEASE_NOTES.md
            9. Post-publish: verify CHANGELOG.md contains [v<VERSION>]; remove dist/ & release/ if present
```

### When Each Path Applies

| Condition | Automated (`release.sh`) | Manual |
|-----------|--------------------------|--------|
| Normal release from local workstation | ✅ Default | — |
| `gh` CLI not installed | ⚠️ Works; prints manual `gh` command at end | — |
| `DRY_RUN=true` needed to preview | ✅ `DRY_RUN=true ./scripts/release.sh <ver>` | — |
| CI pipeline with native git/tagging steps | — | ✅ Preferred |
| Hotfix or out-of-band tag | — | ✅ Required |
| Non-bash platform | — | ✅ Required |

---

## Scripts

### `scripts/release.sh`

Full release pipeline. Orchestrates all publish steps in a fixed order.

**Usage**

```bash
./scripts/release.sh <version>
DRY_RUN=true ./scripts/release.sh <version>   # preview mode
```

**Arguments**

| Argument | Required | Description |
|----------|----------|-------------|
| `<version>` | Yes | Version to release (e.g. `1.3.0`). Leading `v` is stripped automatically. |

**Environment variables**

| Variable | Default | Description |
|----------|---------|-------------|
| `DRY_RUN` | `false` | When `true`, skips commit, tag, push, and GitHub release creation. Logs what would run. |
| `GH_HOST` | `github.ibm.com` | GitHub host used for `gh release create`. |
| `GITHUB_TOKEN` | _(unset)_ | Optional PAT for `gh` CLI authentication. Exported if set. |

**Exit codes**

| Code | Meaning |
|------|---------|
| 0 | All steps completed successfully. |
| 1 | Preflight failure (dirty tree, tag exists, missing VERSION file) or user aborted version mismatch prompt. |
| 2 | `sync-skill-versions.sh` failed. |
| 3 | `git push origin <tag>` failed. |
| 4 | `gh release create` failed. |

**What it does — pipeline steps**

1. **Preflight** — Confirms `git` is available, working tree is clean (no staged/modified tracked files), the tag does not already exist, and `VERSION` file is present. If `VERSION` mismatches the argument, prompts the user (skipped in `DRY_RUN`).
2. **Version sync** — Runs `sync-skill-versions.sh` to patch `metadata.version` in all `SKILL.md` files to match the target version.
3. **Validate** — Runs `ci-validate.sh` to confirm all `SKILL.md` files have valid frontmatter and correct versions.
4. **Commit** — Stages only `SKILL.md` files and `VERSION`, then commits with message `chore: sync skill versions to v<VERSION>`. No-op if nothing changed.
5. **Tag** — Creates an annotated git tag `v<VERSION>` with message `Release v<VERSION>`.
6. **Push tag** — Pushes the tag to `origin`.
7. **GitHub release** — Creates a GitHub release for the tag. Uses `release-notes/RELEASE_NOTES.md` as release notes if present; falls back to `--generate-notes`. If `gh` is not installed, prints the equivalent command.

**What it does NOT do**

- Does not push commits to `main` — only the tag is pushed.
- Does not delete `dist/`, `release/`, or any build output — the `sdd-assistant-agent` source repository has no compiled artifacts.
- Does not modify `CHANGELOG.md` — that is handled in Stage 1 (`release-prepare`, inline or via optional idempotent `cleanup.sh`).
- Does not open pull requests.

---

### `scripts/cleanup.sh`

Optional, idempotent Stage 1 (`release-prepare`) changelog helper. **Not** required during
`release-publish` (which only verifies `CHANGELOG.md` and performs OS-aware artifact cleanup).

**Usage**

```bash
./scripts/cleanup.sh
./scripts/cleanup.sh --dry-run   # preview without writing
```

**Arguments**

| Argument | Required | Description |
|----------|----------|-------------|
| `--dry-run` | No | Prints what would happen without modifying any files. |

**Exit codes**

| Code | Meaning |
|------|---------|
| 0 | Completed, already up to date (idempotent skip), or dry-run completed without errors. |
| 1 | `validate-changelog.sh` failed before prepending. |

**What it does**

Extracts the `[vX.Y.Z]` token from the first non-blank line of
`release-notes/RELEASE_NOTES.md`. If `CHANGELOG.md` already contains that version heading, it
logs an `[INFO]` (or `[DRY-RUN]`) message and exits `0` without re-validating or prepending.
Otherwise it runs `validate-changelog.sh` and prepends `release-notes/RELEASE_NOTES.md` before
the first existing `## [` version entry (or appends at the end if none exists).

`release-notes/RELEASE_NOTES.md` is intentionally **preserved** after the operation — it is
human-authored content tracked in git, not a temporary build artifact.

**What it does NOT do**

- Does **not** remove `dist/` or `release/` directories. In `release-publish`, remove build
  artifacts explicitly when present (`rm -rf dist release` on macOS/Linux;
  `Remove-Item -Recurse -Force -ErrorAction SilentlyContinue dist, release` on Windows
  PowerShell).
- Does not delete or reset `release-notes/RELEASE_NOTES.md`.
- Does not commit the changelog update — you must `git add CHANGELOG.md && git commit` manually.
- Does not interact with git tags or GitHub releases.

---

### `scripts/ci-validate.sh`

Validates `metadata` completeness and YAML validity for every `SKILL.md` in the repository.
Called automatically by `release.sh` (step 3). Can also be run standalone in CI or locally.

**Usage**

```bash
./scripts/ci-validate.sh
./scripts/ci-validate.sh --fix   # auto-correct version-only mismatches
```

**Arguments**

| Argument | Required | Description |
|----------|----------|-------------|
| `--fix` | No | If all failures are version-only mismatches, runs `sync-skill-versions.sh` automatically. Has no effect when other types of failure are present. |

**Exit codes**

| Code | Meaning |
|------|---------|
| 0 | All `SKILL.md` files passed metadata completeness, YAML validity, and structure checks. |
| 1 | One or more `SKILL.md` files have missing required fields, invalid YAML, or structure violations. |
| 2 | `VERSION` file not found. |

**Required frontmatter fields** (must all be present and non-empty)

`name`, `description`, `metadata.author`, `metadata.version`, `metadata.display_name`,
`metadata.short_description`, `metadata.iconName`, `metadata.example_prompts`

**Structure checks** (SDD skills only: `sdd-docs`, `sdd-rotate-phase`, `sdd-status`)

- `references/` subdirectory must exist inside the skill directory.
- Skill body must be ≤ 500 lines.

**What it does NOT do**

- Does not modify any files (unless `--fix` triggers `sync-skill-versions.sh`).
- Does not validate skills outside the repository root.

---

### `scripts/sync-skill-versions.sh`

Patches `metadata.version` in every `SKILL.md` to match the value in the `VERSION` file.
Called automatically by `release.sh` (step 2). Can be run standalone.

**Usage**

```bash
./scripts/sync-skill-versions.sh
./scripts/sync-skill-versions.sh --dry-run   # preview only
```

**Arguments**

| Argument | Required | Description |
|----------|----------|-------------|
| `--dry-run` | No | Prints which files would be updated without writing changes. |

**Exit codes**

| Code | Meaning |
|------|---------|
| 0 | All `SKILL.md` files updated (or already current). |
| 1 | `VERSION` file not found or empty. |
| 2 | Post-patch YAML validation failed on one or more files. |

**What it does**

Reads the version string from `VERSION` (trimming whitespace). For each `SKILL.md` found
under the repository root (excluding `.git/`), uses an inline Python regex to find the
`metadata.version: "..."` line and replace the quoted value. After each write, re-reads
the file to confirm the patch was applied correctly.

Files where no `metadata.version` field is detected are skipped with a log message.

**What it does NOT do**

- Does not modify any fields other than `metadata.version`.
- Does not validate other frontmatter fields.
- Does not commit changes — caller (`release.sh`) handles the commit.

---

## Project-Type Adaptation Table

The scripts in the `sdd-assistant-agent` source repository are written for a **skills/documentation** project
(no compiled artifacts). Teams adapting this pipeline for other project types should
note the following:

| Project type | Additional publish steps | Cleanup differences |
|---|---|---|
| **Skills / documentation** (`sdd-assistant-agent` source repo) | None — no build output | `cleanup.sh` updates `CHANGELOG.md` only. No `dist/` or `release/` to remove. |
| **Binary / compiled** | Build artifacts before tagging. Attach binaries (`.tar.gz`, `.zip`, `SHA256SUMS.txt`) to the GitHub release via `gh release upload`. | Cleanup may delete `dist/` or `build/` after upload. |
| **npm package** | Run `npm pack` or `npm publish` after tagging. | Cleanup may remove `*.tgz` local build artifacts. |
| **Docker image** | `docker build && docker push` after tagging. | Cleanup may prune local image layers. |
| **Python package** | `python -m build && twine upload dist/` after tagging. | Cleanup should remove `dist/` after upload. |

> **Note:** When adding binary artifact steps, update `release.sh` to call `gh release upload`
> after `gh release create`, and remove local build artifacts during `release-publish`
> post-publish cleanup (`rm -rf dist release` on macOS/Linux;
> `Remove-Item -Recurse -Force -ErrorAction SilentlyContinue dist, release` on Windows
> PowerShell). `cleanup.sh` remains an idempotent Stage 1 `CHANGELOG.md` helper.

---

*Part of the `release-publish` skill — see [`SKILL.md`](../SKILL.md) for the full publish workflow.*
