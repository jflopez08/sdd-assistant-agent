# Script Reference — `release-prepare` skill

Complete catalog of every script in `scripts/` (located at the `sdd-assistant-agent` source repository root; not present in installed workspaces) as seen from the release-prepare phase:
interfaces, environment variables, exit codes, and their role in the release pipeline.

---

## Contents

- [release.sh](#releasesh)
- [ci-release.sh](#ci-releasesh)
- [cleanup.sh](#cleanupsh)
- [ci-validate.sh](#ci-validatesh)
- [ci-lint.sh](#ci-lintsh)
- [ci-test.sh](#ci-testsh)
- [sync-skill-versions.sh](#sync-skill-versionssh)
- [validate-skill.sh](#validate-skillsh)
- [Execution order in the release pipeline](#execution-order-in-the-release-pipeline)
- [Script presence matrix by project type](#script-presence-matrix-by-project-type)
- [VERSION file and release-notes/ conventions](#version-file-and-release-notes-conventions)

---

## release.sh

**Location:** `scripts/release.sh`  
**Role:** Primary release pipeline entry point. Orchestrates the full release sequence:
preflight → version sync → metadata validation → commit → tag → push tag → GitHub release.

### Usage

```bash
./scripts/release.sh <version>
# Example:
./scripts/release.sh 1.3.0
DRY_RUN=true ./scripts/release.sh 1.3.0   # skip commit/tag/push/release
```

### Arguments

| Argument | Required | Description |
|---|---|---|
| `<version>` | Yes | Version to release (e.g. `1.3.0`). Leading `v` is stripped automatically. |

### Environment variables

| Variable | Default | Description |
|---|---|---|
| `DRY_RUN` | `false` | When `true`, skips commit, tag, push, and GitHub release creation. All steps still log what they would do. |
| `GH_HOST` | `github.ibm.com` | GitHub hostname for `gh` CLI calls. |
| `GITHUB_TOKEN` | _(unset)_ | Optional PAT forwarded to the `gh` CLI for authentication. |

### Pipeline steps

| Step | Action |
|---|---|
| Preflight | Verifies git, clean working tree, tag absence, VERSION file match |
| 1 — Version sync | Calls `sync-skill-versions.sh` |
| 2 — Validate | Calls `ci-validate.sh` |
| 3 — Commit | Stages `SKILL.md` files + `VERSION`, commits with `chore: sync skill versions to v<VERSION>` |
| 4 — Tag | Creates annotated tag `v<VERSION>` |
| 5 — Push | Pushes tag to origin |
| GitHub release | Creates GitHub release from `release-notes/RELEASE_NOTES.md` (falls back to `--generate-notes`) |

### Exit codes

| Code | Meaning |
|---|---|
| `0` | Release completed successfully |
| `1` | Missing version argument or preflight failure |
| `2` | `sync-skill-versions.sh` failed |
| `3` | `git push origin <tag>` failed |
| `4` | `gh release create` failed |

---

## ci-release.sh

**Location:** `scripts/ci-release.sh`  
**Role:** Backward-compatibility shim that delegates directly to `release.sh`. Exists so CI
pipelines that call `ci-release.sh` continue to work after `release.sh` became the canonical
entry point.

### Usage

```bash
./scripts/ci-release.sh <version>
```

Accepts the same arguments, environment variables, and exit codes as `release.sh` — it is a
transparent pass-through via `exec`.

---

## cleanup.sh

**Location:** `scripts/cleanup.sh`  
**Role:** Optional, idempotent Stage 1 (`release-prepare`) changelog helper. Validates and
prepends `release-notes/RELEASE_NOTES.md` into `CHANGELOG.md` before the first `## [` version
heading. Extracts the `[vX.Y.Z]` token from the first non-blank line of
`release-notes/RELEASE_NOTES.md`; if `CHANGELOG.md` already contains that version heading, it
logs an `[INFO]` (or `[DRY-RUN]`) message and exits `0` without re-validating or prepending.

### Usage

```bash
./scripts/cleanup.sh             # live run
./scripts/cleanup.sh --dry-run   # preview without modifying files
```

### Arguments

| Argument | Required | Description |
|---|---|---|
| `--dry-run` | No | Print what would change without writing any files. |

### Environment variables

None.

### Exit codes

| Code | Meaning |
|---|---|
| `0` | Changelog updated, already up to date (idempotent skip), or dry-run preview complete |
| `1` | `validate-changelog.sh` failed before prepending |

### Notes

- `release-prepare` (Stage 1) is the sole owner of updating `CHANGELOG.md`; `release-publish`
  only verifies that `[vX.Y.Z]` is present and performs OS-aware build artifact cleanup.
- `release-notes/RELEASE_NOTES.md` is intentionally **preserved** after prepending — it is
  human-authored content tracked in git and not deleted by this script.
- If `CHANGELOG.md` has no existing `## [` version heading, the notes are appended at the end.

---

## ci-validate.sh

**Location:** `scripts/ci-validate.sh`  
**Role:** Validates SKILL.md metadata completeness and YAML validity for every SKILL.md in the
repository. Also invokes `validate-skill.sh` for a fixed set of SDD skills that must meet
additional structural requirements (see [validate-skill.sh](#validate-skillsh)).

### Usage

```bash
./scripts/ci-validate.sh          # check only
./scripts/ci-validate.sh --fix    # check, then auto-run sync-skill-versions.sh if all failures are version-only
```

### Arguments

| Flag | Description |
|---|---|
| `--fix` | When all detected failures are `metadata.version` mismatches, automatically runs `sync-skill-versions.sh` to correct them. |

### Environment variables

None. Requires `python3` in `PATH`.

### Validated fields (required in every SKILL.md)

`name`, `description`, `metadata.author`, `metadata.version`, `metadata.display_name`,
`metadata.short_description`, `metadata.iconName`, `metadata.example_prompts`

### Output format

```
OK:   git-workflows/SKILL.md
FAIL: some-skill/SKILL.md — missing: metadata.iconName, metadata.example_prompts
FAIL_VERSION_ONLY: other-skill/SKILL.md — version mismatch (got '1.2.0', want '1.5.0')
```

### Exit codes

| Code | Meaning |
|---|---|
| `0` | All SKILL.md files pass metadata completeness and YAML validity checks |
| `1` | One or more SKILL.md files have missing required fields or invalid YAML |
| `2` | `VERSION` file not found |

---

## ci-lint.sh

**Location:** `scripts/ci-lint.sh`  
**Role:** Functionally equivalent to `ci-validate.sh` — validates SKILL.md metadata completeness
and YAML validity for every SKILL.md. The two scripts share the same logic; `ci-lint.sh` is the
linting alias used in some CI targets while `ci-validate.sh` is called from within `release.sh`.

### Usage

```bash
./scripts/ci-lint.sh
./scripts/ci-lint.sh --fix
```

### Arguments, environment variables, output format, and exit codes

Identical to [`ci-validate.sh`](#ci-validatesh). The only behavioral difference is that
`ci-lint.sh` does **not** invoke `validate-skill.sh` for structural checks; it covers YAML
lint only.

---

## ci-test.sh

**Location:** `scripts/ci-test.sh`  
**Role:** CI test runner. Orchestrates all automated checks: SKILL.md metadata validation (via
`ci-validate.sh`) and shell script syntax checking (via `bash -n`).

### Usage

```bash
./scripts/ci-test.sh              # run all checks (default)
./scripts/ci-test.sh validate     # metadata validation only
./scripts/ci-test.sh syntax       # shell syntax check only
./scripts/ci-test.sh all          # explicit full run
```

### Arguments

| Test type | Description |
|---|---|
| `all` (default) | Run `validate` then `syntax` |
| `validate` | Run `ci-validate.sh` only |
| `syntax` | Run `bash -n` on every `.sh` file under `scripts/` |

### Environment variables

None. Requires `python3` in `PATH` (inherited by `ci-validate.sh`).

### Exit codes

| Code | Meaning |
|---|---|
| `0` | All selected checks pass |
| `1` | One or more checks fail |

---

## sync-skill-versions.sh

**Location:** `scripts/sync-skill-versions.sh`  
**Role:** Reads the `VERSION` file and patches `metadata.version` in every `SKILL.md` found in
the repository to match. Called as Step 1 inside `release.sh` and optionally via `--fix` in
`ci-validate.sh` / `ci-lint.sh`.

### Usage

```bash
./scripts/sync-skill-versions.sh             # live run
./scripts/sync-skill-versions.sh --dry-run   # preview only (no writes)
```

### Arguments

| Argument | Description |
|---|---|
| `--dry-run` | Print what would change without modifying any file. |

### Environment variables

None. Requires `python3` in `PATH`.

### Behavior

1. Reads `VERSION` from repo root.
2. Finds every `SKILL.md` (excluding `.git/`) via `find … -print0`.
3. For each file: skips if already at target version, otherwise patches the
   `version: "…"` line in the YAML frontmatter using a `re.sub` via inline Python.
4. After each patch, validates the written version line; sets `YAML_ERROR=true` if it
   cannot be confirmed.

### Exit codes

| Code | Meaning |
|---|---|
| `0` | All SKILL.md files updated (or already at target version) |
| `1` | `VERSION` file not found or is empty |
| `2` | Post-patch YAML validation failed on one or more files |

---

## validate-skill.sh

**Location:** `scripts/validate-skill.sh`  
**Role:** Validates a single skill directory for structural compliance. Called by `ci-validate.sh`
for the SDD skills (`sdd-docs`, `sdd-rotate-phase`, `sdd-status`). Can also be run directly for
ad-hoc checks.

### Usage

```bash
./scripts/validate-skill.sh <skill-directory>
# Examples:
./scripts/validate-skill.sh sdd-docs
./scripts/validate-skill.sh /path/to/some-skill
```

### Arguments

| Argument | Required | Description |
|---|---|---|
| `<skill-directory>` | Yes | Path to the skill directory (relative or absolute). |

### Checks performed

1. `SKILL.md` exists in the given directory.
2. `SKILL.md` has valid YAML frontmatter and all required metadata fields.
3. `SKILL.md` is ≤ 500 lines.
4. `references/` subdirectory exists.

### Output format

```
PASS: sdd-docs
FAIL: bad-skill — SKILL.md not found
```

### Exit codes

| Code | Meaning |
|---|---|
| `0` | All checks pass |
| `1` | One or more checks failed |

---

## Execution order in the release pipeline

The following shows which scripts are called and in what order when `release.sh` runs:

```
Stage 1 (`release-prepare` — before `release.sh`):
  validate-changelog.sh (optional) → cleanup.sh (optional, idempotent)
        validates release-notes/RELEASE_NOTES.md and prepends into CHANGELOG.md
        (exits 0 no-op if [vX.Y.Z] is already present)

Stage 2 (`release-publish`):
  release.sh <version>
  │
  ├─ Preflight  (inline — no sub-script)
  │     checks: git, clean working tree, tag absent, VERSION file match
  │
  ├─ Step 1: sync-skill-versions.sh
  │     patches metadata.version in every SKILL.md to match <version>
  │
  ├─ Step 2: ci-validate.sh
  │     validates all SKILL.md frontmatter; also runs validate-skill.sh for SDD skills
  │
  ├─ Step 3: git commit   (inline — no sub-script)
  │     stages SKILL.md files + VERSION; commits with chore: sync skill versions to v<VERSION>
  │     (skipped if no changes)
  │
  ├─ Step 4: git tag      (inline — no sub-script)
  │     creates annotated tag v<version>
  │
  ├─ Step 5: git push     (inline — no sub-script)
  │     pushes tag to origin
  │
  ├─ GitHub release       (inline via gh CLI)
  │     uses release-notes/RELEASE_NOTES.md if present; falls back to --generate-notes
  │
  └─ Verify & cleanup     (inline — never prepends CHANGELOG.md)
        verifies CHANGELOG.md contains [v<version>]; removes dist/ & release/ if present
```

`ci-test.sh` is the CI entry point that runs before a release is cut:

```
ci-test.sh [all|validate|syntax]
  ├─ validate → ci-validate.sh
  └─ syntax   → bash -n on each scripts/*.sh
```

---

## Script presence matrix by project type

The `scripts/` directory in the `sdd-assistant-agent` source repository root (not present in installed workspaces) is purpose-built for the `sdd-assistant-agent` **skill repository** project
type. The table below shows which scripts are relevant (✅), not applicable (—), or could be
adapted (⚙️) for each of the five project archetypes.

| Script | Skill repo | Go binary | Node.js | Python | Docs-only |
|---|:---:|:---:|:---:|:---:|:---:|
| `release.sh` | ✅ | ⚙️ | ⚙️ | ⚙️ | ⚙️ |
| `ci-release.sh` | ✅ | ⚙️ | ⚙️ | ⚙️ | ⚙️ |
| `cleanup.sh` | ✅ | ✅ | ✅ | ✅ | ✅ |
| `ci-validate.sh` | ✅ | — | — | — | — |
| `ci-lint.sh` | ✅ | — | — | — | — |
| `ci-test.sh` | ✅ | — | — | — | — |
| `sync-skill-versions.sh` | ✅ | — | — | — | — |
| `validate-skill.sh` | ✅ | — | — | — | — |

**Legend:**

- ✅ Used as-is in this project type.
- ⚙️ Exists and runs, but the pipeline internals (test command, build step, archive step)
  would need adaptation for this project type. The `release-prepare` skill uses project
  detection to guide which pipeline steps apply.
- — Not applicable; skill-repo-specific logic has no counterpart in this project type.

### Notes by project type

**Skill repo** — the current project type. All scripts are used. `ci-validate.sh`,
`ci-lint.sh`, `ci-test.sh`, and `sync-skill-versions.sh` exist solely to manage `SKILL.md`
frontmatter, which is specific to Bob skill repositories.

**Go binary** — `release.sh` / `ci-release.sh` can serve as a template, but the pipeline
steps differ: `go build`, `go test ./...`, and `go vet ./...` replace the SKILL.md checks;
`goreleaser` or a custom archive step replaces the GitHub release section. `cleanup.sh` works
unchanged (CHANGELOG-only concern).

**Node.js** — Same pattern: `npm test` / `npm run build` replace SKILL.md steps. `cleanup.sh`
works unchanged.

**Python** — `pytest` / `hatch build` replace SKILL.md steps. `cleanup.sh` works unchanged.

**Docs-only** — No build or test step; `release.sh` reduces to a tag + GitHub release with
release notes. `cleanup.sh` works unchanged.

---

## VERSION file and release-notes/ conventions

### VERSION file

- **Location:** repo root `VERSION` (plain text, no trailing newline).
- **Format:** bare semver, e.g. `1.5.0`. Do **not** include a leading `v`.
- **Source of truth:** `release.sh` reads this file and warns (with a prompt) if the CLI
  argument does not match. `sync-skill-versions.sh` reads it unconditionally to determine the
  target version for all SKILL.md patches. `ci-validate.sh` reads it to detect version
  mismatches.
- **Update timing:** bump `VERSION` before running `release.sh`. The `release-prepare` skill
  guides this as part of its pre-release checklist.

### release-notes/ directory

- **Canonical file:** `release-notes/RELEASE_NOTES.md`.
- **Format:** Keep-a-Changelog style — top-level `## [vX.Y.Z] - YYYY-MM-DD` heading followed
  by `### Added`, `### Changed`, `### Fixed`, `### Removed` sections as needed.
- **Lifecycle:**
  1. Author and validate `release-notes/RELEASE_NOTES.md` in Stage 1 (`release-prepare`).
  2. Prepend the validated entry into `CHANGELOG.md` in Stage 1 (inline or via optional
     idempotent `cleanup.sh`).
  3. `release.sh` passes `release-notes/RELEASE_NOTES.md` to `gh release create --notes-file`
     when creating the GitHub release in Stage 2 (`release-publish`).
  4. `release-publish` verifies `CHANGELOG.md` contains `[vX.Y.Z]` and removes any generated
     `dist/` or `release/` build artifacts (skipped for docs/skill/source-only repos).
  5. The file is **preserved** in `release-notes/` — it is tracked in git and serves as the
     canonical per-version notes artifact.
- **Fallback:** If `release-notes/RELEASE_NOTES.md` does not exist when `release.sh` runs,
  the GitHub release is created with `--generate-notes` (auto-generated from commit history).
