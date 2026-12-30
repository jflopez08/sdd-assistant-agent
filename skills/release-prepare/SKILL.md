---
name: release-prepare
description: Use when the user wants to prepare a release, decide the next version, draft release notes, or identify what work has accumulated since the last tag. Trigger for phrases like "prepare a release", "what should the next version be", "draft release notes", "we finished a workstream, time to tag", "what's changed since the last tag", or "/release-prepare". Also use when the user needs to write release-notes/RELEASE_NOTES.md before running /release-publish.
metadata:
  author: "Product Excellence Office"
  version: "1.38.0"
  display_name: Release Prepare
  short_description: Analyzes git history since the last tag, proposes the next version bump, and drafts release-notes/RELEASE_NOTES.md in Keep a Changelog format.
  iconName: document
  example_prompts:
    - "Prepare a release"
    - "What should the next version be?"
    - "Draft release notes for everything since v1.8.0"
    - "We finished a workstream, time to tag a release"
    - "What's changed since the last tag?"
---

# Release Prepare

Guide the user through deciding the next version, validating `release-notes/RELEASE_NOTES.md`,
and prepending the new entry into `CHANGELOG.md` (Stage 1 is the sole owner of `CHANGELOG.md`
updates) before `release-publish` tags, publishes, and cleans up build artifacts.

For file-output, overwrite, and redaction rules, see [`references/file-output.md`](references/file-output.md).
For common failure modes and remediation, see [`references/troubleshooting.md`](references/troubleshooting.md).

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Release Preparation — before tagging and publishing |
| Runs after | task-merge or sdd-rotate-phase |
| Runs before | release-publish |
| Inputs expected | Git tag history, recent commits, and current `VERSION` / project docs |

## Operating Assumptions

- Commands run at the repository root inside an initialized Git repository.
- Release notes are written to `release-notes/RELEASE_NOTES.md` in Keep a Changelog format.
- Format validation runs inline using optional `./scripts/validate-changelog.sh` (Git Bash on Windows) or direct checklist verification if the script is absent.
- `release-prepare` (Stage 1) is the sole owner of updating `CHANGELOG.md`; `release-publish` only verifies it.
- On Windows PowerShell (`pwsh`), `.sh` scripts require Git Bash; use `Get-ChildItem` (`find`/`ls`), `Select-String` (`grep`), `Get-Content` (`cat`), `Get-Date -Format yyyy-MM-dd` (`date +%Y-%m-%d`), and `Set-Content` (`echo >`) for inline checks below.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Never advance to Step 6 with unresolved `RELEASE_NOTES.md` format errors or duplicate version headings. | Do not skip validation or ignore a `FAIL` result. |
| Never update `VERSION` or hand off to `release-publish` before confirming the proposed version bump with the user. | Do not assume a SemVer bump without explicit user approval. |

---

## Step 0 — Detect Project Type, Scripts, and VERSION File

Run the detection algorithm from [`references/project-detection.md`](references/project-detection.md)
(first-match wins) to assign `PROJECT_TYPE`:

```bash
# 1. Skill repo — wins if any SKILL.md exists outside .git/
find . -name 'SKILL.md' -not -path './.git/*' | grep -q . && echo "PROJECT_TYPE=skill-repo"
# PowerShell: if (Get-ChildItem -Recurse -Filter SKILL.md | Where-Object FullName -notmatch '\\\.git\\') { "PROJECT_TYPE=skill-repo" }

# 2. Go binary
[ -f go.mod ] && echo "PROJECT_TYPE=go"

# 3. Node.js
[ -f package.json ] && echo "PROJECT_TYPE=node"

# 4. Python
{ [ -f pyproject.toml ] || [ -f setup.py ] || [ -f setup.cfg ]; } && echo "PROJECT_TYPE=python"

# 5. Docs-only / fallback (none of the above)
echo "PROJECT_TYPE=docs-only"
```

If two or more signals of equal priority conflict, do not guess — use `ask_followup_question`
to ask the user which type best describes the project (see
[`references/project-detection.md §Fallback`](references/project-detection.md#fallback-for-unknownmixed-projects)).

Record `PROJECT_TYPE` and carry it through Steps 1–8.

Also check for the standard release scripts and `VERSION` file:

```bash
ls scripts/release.sh scripts/ci-release.sh scripts/cleanup.sh scripts/ci-test.sh \
   scripts/sync-skill-versions.sh 2>/dev/null
cat VERSION 2>/dev/null || echo "VERSION file absent"
# PowerShell: Get-ChildItem scripts/*.sh -ErrorAction SilentlyContinue; if (Test-Path VERSION) { Get-Content VERSION } else { "VERSION file absent" }
```

Record:
- `PROJECT_TYPE` (set above — used to branch behavior in Steps 2–8)
- Which scripts are present (used conditionally in steps below)
- Whether a `VERSION` file exists and its current value
- If `scripts/release.sh` is present — this is the **primary** release pipeline entry point

See [`references/script-reference.md`](references/script-reference.md) for each script's
interface, environment variables, and exit codes.

## Optional Scripts & Consumer-Repo Fallbacks

All scripts under `scripts/` are optional. When a script is absent in a consumer repository,
use the inline fallback (Bash / PowerShell):

| Script | Role in Stage 1 | Inline fallback (Bash / PowerShell) |
|---|---|---|
| `scripts/validate-changelog.sh` | Validate `RELEASE_NOTES.md` format | Check every rule in [`references/changelog-format.md`](references/changelog-format.md) and confirm no duplicate heading: `grep -qE '^## \[v<VER>\]' CHANGELOG.md` / `Select-String -Path CHANGELOG.md -Pattern '^## \[v<VER>\]' -Quiet` |
| `scripts/cleanup.sh` | Idempotent prepend into `CHANGELOG.md` | Prepend `RELEASE_NOTES.md` before the first `^## [` line (date via `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`); skip if `## [v<VER>]` already exists |
| `scripts/sync-skill-versions.sh` | Sync `metadata.version` (skill-repo) | Replace quoted 3-part semver across `*/SKILL.md` (`version: "<OLD>"` → `"<NEW>"`) |
| `scripts/release.sh` | Canonical publish pipeline (Stage 2) | Hand off to `release-publish` manual path (tag, push, `gh release create`) |
| `scripts/ci-test.sh` | Pre-release validation suite | Run project test command (e.g. `go test ./...`, `pytest`, `npm test`) |

## Step 1 — Read the Last Tag and Git Log

```bash
git tag --sort=-version:refname | head -5
# PowerShell: git tag --sort=-version:refname | Select-Object -First 5
```

```bash
git log --oneline $(git tag --sort=-version:refname | head -1)..HEAD
# PowerShell: $t = git tag --sort=-version:refname | Select-Object -First 1; git log --oneline "$t..HEAD"
```

If there are no tags yet, run `git log --oneline` to get all commits.

Record: the most recent tag (e.g. `v1.8.2`) and the list of commits since that tag.

## Step 2 — Read the Project Docs

Resolve the target phase directory `specs/phases/phase-<NN>/` deterministically per **`D-25`**:

1. **Step 1 (explicit target):** Use `--phase <NN>` (or a task/gate ID prefix) if supplied.
1.5. **Step 1.5 (branch inference):** Inspect `git branch --show-current`; if it matches
   `^(feature/)?phase[-/]?0*([0-9]+)`, zero-pad the number to `specs/phases/phase-<NN>/`.
2. **Step 2 (active header scan):** Scan `specs/phases/phase-*/{tasks,plan}.md` for
   `Status: 🔵 Active` or `Status: 🔵 In Progress` (prompt via `ask_followup_question` if `> 1`).
3. **Step 3 (legacy fallback):** Only when no phase directory matches, fall back to root
   `specs/tasks.md` and `specs/plan.md` (or `docs/tasks.md` and `docs/plan.md`). If no `specs/`
   docs exist at all, derive scope from the git log only.

```bash
# D-25 Step 1.5 + Step 2 helper (Bash)
BRANCH=$(git branch --show-current 2>/dev/null || true)
if [[ "$BRANCH" =~ ^(feature/)?phase[-/]?0*([0-9]+) ]]; then
  printf 'specs/phases/phase-%02d/\n' "$((10#${BASH_REMATCH[2]}))"
else
  grep -lE '^\*\*Status:\*\*.*(🔵 Active|🔵 In Progress)' \
    specs/phases/phase-*/tasks.md specs/phases/phase-*/plan.md 2>/dev/null | cut -d/ -f1-3 | sort -u
fi
```

```powershell
# D-25 Step 1.5 + Step 2 helper (PowerShell)
$Branch = (git branch --show-current 2>$null)
if ($Branch -match '^(feature/)?phase[-/]?0*([0-9]+)') {
  "specs/phases/phase-{0:D2}/" -f [int]$Matches[2]
} else {
  Get-ChildItem specs/phases/phase-*/tasks.md, specs/phases/phase-*/plan.md -ErrorAction SilentlyContinue |
    Where-Object { Select-String -Path $_.FullName -Pattern '^\*\*Status:\*\*.*(Active|In Progress)' -Quiet } |
    ForEach-Object { $_.Directory.FullName } | Sort-Object -Unique
}
```

Read the resolved `specs/phases/phase-<NN>/{plan,tasks}.md` (plus root `specs/plan.md` roadmap
if present; first 80 lines each is usually sufficient):
- Which workstreams / task groups are marked ✅ Complete since the last tag
- The current phase and the version range listed in the roadmap
- Any maintenance or security fixes in the commit log

**Optional closed-issue / milestone enrichment (non-fatal):** When `gh` is available,
authenticated, and the release maps to a GitHub milestone, cross-check closed issues to enrich
Step 5 bullets (skip gracefully with `N/A — skipped (offline or no milestone)` if `gh` is absent,
unauthenticated, or no milestone is set; never fabricate issue numbers):

```bash
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
  gh issue list --state closed --milestone "<milestone>" --limit 200 --json number,title,labels,url
else
  echo "Closed-issue enrichment: N/A — skipped (offline or no milestone)"
fi
```

```powershell
if ((Get-Command gh -ErrorAction SilentlyContinue) -and (gh auth status 2>$null)) {
  gh issue list --state closed --milestone "<milestone>" --limit 200 --json number,title,labels,url
} else {
  Write-Output "Closed-issue enrichment: N/A — skipped (offline or no milestone)"
}
```

## Step 3 — Read the Current Version

The source of truth for the current version depends on `PROJECT_TYPE`
(see [`references/project-detection.md §Version file priority rules`](references/project-detection.md#version-file-priority-rules)):

| PROJECT_TYPE | Version source |
|---|---|
| **skill-repo** | `VERSION` file (plain text, repo root) |
| **go** | `VERSION` file if present; otherwise latest `git tag` |
| **node** | `VERSION` file if present; otherwise `package.json` `.version` |
| **python** | `VERSION` file if present; otherwise `pyproject.toml` `[project] version` |
| **docs-only** | `VERSION` file if present; otherwise latest `git tag` |

```bash
cat VERSION 2>/dev/null || git describe --tags --abbrev=0
# PowerShell: if (Test-Path VERSION) { Get-Content VERSION } else { git describe --tags --abbrev=0 }
```

The version in `VERSION` is the **current** version (no `v` prefix, e.g. `1.8.2`).
The new release version should be higher. Cross-check with the latest git tag for consistency:
- Tag `v1.8.2` → `VERSION` should contain `1.8.2`
- If they diverge, flag it to the user

## Step 4 — Propose the Version Bump

Apply semantic versioning rules against the commits and completed work:

| Change type | Bump |
|-------------|------|
| Breaking API change | MAJOR |
| New tool, new capability, new public behaviour | MINOR |
| Bug fix, security patch, doc/test/chore only | PATCH |

Present the proposed new version (e.g. `v1.9.0`) and one-sentence justification.
Ask for confirmation with `ask_followup_question` before proceeding.

## Step 5 — Draft Release Notes

Write `release-notes/RELEASE_NOTES.md` using `write_file`.

> **Directory convention:**
> - `release-notes/` — human-authored notes file (tracked in git). Write the notes here.
> - `release/` — generated build artifacts (gitignored). Do NOT write notes here.

**Format:** Keep a Changelog (`https://keepachangelog.com/en/1.0.0/`).

This file is consumed by two things:
1. Stage 1 `CHANGELOG.md` update — prepended into `CHANGELOG.md` in this skill (inline or via optional idempotent `scripts/cleanup.sh`)
2. `gh release create --notes-file` — populates the GitHub release description in `release-publish`

The format must therefore match the `CHANGELOG.md` entry structure exactly.

### CHANGELOG Entry Format

`CHANGELOG.md` uses this exact structure — every new entry **must** follow it:

```markdown
## [v<VERSION>] - <YYYY-MM-DD>

### Added
- <new capability> (`<package or file>`)

### Changed
- <behaviour change or improvement> (`<package or file>`)

### Fixed
- <bug fix description> (`<package or file>`)

### Security
- <dependency bump or vulnerability fix>
```

Rules:
- **Only include sections that have entries** — omit `### Security` if no security changes.
- `cleanup.sh` anchors insertion on the first `^## [` version heading in `CHANGELOG.md` (do not end `RELEASE_NOTES.md` with trailing blank lines).
- Version headings use the full `v` prefix: `## [v1.9.0]`.
- Date format is ISO 8601: `YYYY-MM-DD` (`date +%Y-%m-%d`; PowerShell: `Get-Date -Format yyyy-MM-dd`).
- Each bullet is one line. No padding with boilerplate.
- Source file/package references in backtick parentheses: `(`scripts/build.sh`)`

**Write `release-notes/RELEASE_NOTES.md` with the same structure** — a single entry for the
new version. Use today's date. Populate bullets from git log commits, resolved phase `tasks.md`
(or legacy `specs/tasks.md`) deliverables, and optional closed milestone issues.

### RELEASE_NOTES.md Format Requirements

`release-notes/RELEASE_NOTES.md` must conform to the rules in
[`references/changelog-format.md`](references/changelog-format.md). Key constraints:

- The file must begin with a conforming version heading — no preamble, no `# Changelog` header:
  ```text
  ## [vX.Y.Z] - YYYY-MM-DD
  ```
- Only these six `### <Section>` headings are permitted: `Added`, `Changed`, `Deprecated`,
  `Removed`, `Fixed`, `Security`. Omit sections that have no entries.
- One blank line between the version heading and the first section; one blank line between
  consecutive sections; no blank line between a section heading and its first bullet.
- Each bullet follows the `` **`path/to/file`** — description (scope, T-ID). `` pattern.

Refer to [`references/changelog-format.md`](references/changelog-format.md) for the full
rules, conforming/non-conforming examples, and the quick-validation checklist.

**Validate `release-notes/RELEASE_NOTES.md` and check for duplicate version in `CHANGELOG.md`:**

```bash
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md   # optional; Git Bash on Windows
grep -qE '^## \[v<NEW_VERSION_WITHOUT_V>\]' CHANGELOG.md && echo "DUPLICATE" || echo "OK"
# PowerShell: if (Select-String -Path CHANGELOG.md -Pattern '^## \[v<NEW_VERSION_WITHOUT_V>\]' -Quiet) { "DUPLICATE" } else { "OK" }
```

This exits non-zero if the heading is malformed or a section heading is invalid, and flags if
the version already exists in `CHANGELOG.md`. If `./scripts/validate-changelog.sh` is absent,
verify every rule in the [`references/changelog-format.md`](references/changelog-format.md)
checklist inline. Fix any reported issues and re-validate before updating `CHANGELOG.md`.

### Prepend Entry into `CHANGELOG.md` (Stage 1 Owner)

`release-prepare` is the **sole owner** of updating `CHANGELOG.md` (`release-publish` only
verifies it). After validation and the duplicate-version check pass:

- **With optional idempotent helper (`scripts/cleanup.sh`):**
  ```bash
  ./scripts/cleanup.sh --dry-run   # preview (Git Bash on Windows)
  ./scripts/cleanup.sh             # prepends RELEASE_NOTES.md; exits 0 no-op if already present
  ```
- **Inline fallback (no `scripts/cleanup.sh`):** Prepend `release-notes/RELEASE_NOTES.md`
  immediately before the first `^## [` heading in `CHANGELOG.md` (preserving the existing
  header block, or scaffolding a generic Keep a Changelog header if `CHANGELOG.md` does not
  exist yet — see [`references/changelog-format.md`](references/changelog-format.md)). Use
  `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) if populating the heading date.

`release-notes/RELEASE_NOTES.md` is preserved as the tracked per-release notes artifact.

### Example RELEASE_NOTES.md

```markdown
## [v1.9.0] - 2026-07-02

### Added
- Streaming export for large JQL result sets with configurable batch size (`internal/export`)
- JQL search result cache with configurable TTL (`internal/cache`)
- 5 new Prometheus metric families for export and cache operations (`internal/metrics`)

### Changed
- Default batch size for export increased from 100 to 500 (`internal/export`)

### Fixed
- Rate limiter now respects per-tool burst limits correctly (`internal/ratelimit`)

---
```

## Step 6 — Update the Version Source

Update the version before tagging. The correct target depends on `PROJECT_TYPE`:

| PROJECT_TYPE | Action |
|---|---|
| **skill-repo** | `echo "<VERSION>" > VERSION` |
| **go** | `echo "<VERSION>" > VERSION` (if present); ensure the tag itself is the Go version |
| **node** | `echo "<VERSION>" > VERSION` (if present) **and** update `package.json` `.version` to keep them in sync |
| **python** | `echo "<VERSION>" > VERSION` (if present) **and** update `pyproject.toml` `[project] version` |
| **docs-only** | `echo "<VERSION>" > VERSION` (if present); otherwise the tag alone is sufficient |

```bash
echo "<NEW_VERSION_WITHOUT_V>" > VERSION
# PowerShell: Set-Content -Path VERSION -Value "<NEW_VERSION_WITHOUT_V>"
```

For example, for release `v1.9.0`: `echo "1.9.0" > VERSION`

**Optional (when present):** if `README.md` contains a `| **Current Version** |` table row,
update it to match `v<VERSION>` so `VERSION` and tag consistency are verified across release
docs (skip if absent for consumer-repo portability).

Stage 1 commits `VERSION`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`, optional
`README.md`, and synced `*/SKILL.md` together before Stage 2 PR landing (run Step 7 first if
`PROJECT_TYPE=skill-repo`).

## Step 7 — Sync Skill Metadata Versions (skill-repo only)

Skip this step if `PROJECT_TYPE` is not `skill-repo`.

For skill-repo projects, update the `metadata.version` field in every `SKILL.md` to the exact
quoted three-part semver matching `VERSION` (no `v` prefix):
- Tag `v1.9.0` → `metadata.version: "1.9.0"`
- Tag `v2.0.0` → `metadata.version: "2.0.0"`

If `scripts/sync-skill-versions.sh` is present, run it (it reads `VERSION` automatically; Git Bash on Windows):
```bash
./scripts/sync-skill-versions.sh
```

Otherwise use search-and-replace across all `*/SKILL.md` files:
```text
search:  version: "1.8.0"
replace: version: "1.9.0"
```

After syncing, commit `VERSION`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`, optional
`README.md`, and synced `*/SKILL.md` together in Stage 1 before Stage 2 PR landing.

## Step 8 — Hand Off to release-publish

Tell the user:

> Release notes are at `release-notes/RELEASE_NOTES.md`. Review and edit them if needed,
> then run `/release-publish <VERSION>` to tag, build, and publish.
>
> If `scripts/release.sh` is present, `/release-publish` will use it as the canonical
> pipeline (version sync → validate → commit → tag → push → GitHub release) in a single command.

Include a `PROJECT_TYPE`-specific note:

| PROJECT_TYPE | Note for the user |
|---|---|
| **skill-repo** | `release.sh` handles everything including `sync-skill-versions.sh` and `ci-validate.sh`. |
| **go** | The publish step will need `go build` / `goreleaser` — confirm the build step before tagging. |
| **node** | Confirm `npm run build` (if applicable) and `npm publish` (if publishing to a registry) before tagging. |
| **python** | Confirm `hatch build` / `python -m build` and any registry publish step before tagging. |
| **docs-only** | No build step required; the tag + GitHub release with notes is the full publish. |

Print the proposed version prominently so it is easy to copy.

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Approved `release-notes/RELEASE_NOTES.md`, updated `CHANGELOG.md`, updated `VERSION`, and synced metadata |
| Next skill | release-publish |
| Hand-off condition | User approved the version bump, `release-notes/RELEASE_NOTES.md` passed validation, and `CHANGELOG.md` contains the new entry |

## References

- [Script Reference](references/script-reference.md) — interfaces, env vars, and exit codes for every script in `scripts/`
- [Project Detection Guide](references/project-detection.md) — detection algorithm and adaptation table
- [CHANGELOG Format](references/changelog-format.md) — version heading, section headings, blank-line rules
