---
name: release-prepare
description: >-
  Use when the user wants to prepare a release, decide the next version, draft release notes, or
  identify what work has accumulated since the last tag. Trigger for phrases like "prepare a
  release", "what should the next version be", "draft release notes", "we finished a workstream,
  time to tag", "what's changed since the last tag", or "/release-prepare". Also use when the
  user needs to write release-notes/RELEASE_NOTES.md before running /release-publish.
metadata:
  author: "Product Excellence Office"
  version: "1.22.2"
  display_name: Release Prepare
  short_description: Analyzes git history since the last tag, proposes the next version bump, and drafts release-notes/RELEASE_NOTES.md in Keep a Changelog format.
  iconName: document
  example_prompts:
    - "Prepare a release"
    - "What should the next version be?"
    - "Draft release notes for everything since v1.8.0"
    - "We finished a workstream, time to tag a release"
    - "What's changed since the last tag?"
  uses_subagents: true
---

# Release Prepare

Guide the user through deciding the next version and producing a `release-notes/RELEASE_NOTES.md`
ready for `release-publish` to consume.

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
- Format validation is delegated to `release-changelog-validator` via `spawn_subagent`.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| **YOU MUST ALWAYS OFFLOAD AND DELEGATE RELEASE NOTES FORMAT VALIDATION TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL, using the `release-changelog-validator` agent persona, as a NON-NEGOTIABLE requirement.** | **NEVER do the release notes format validation inline on the parent thread when input is valid and the persona is available. Never bypass `spawn_subagent`.** |
| Never advance to Step 6 with unresolved `RELEASE_NOTES.md` format errors or duplicate version headings. | Do not skip validation or ignore a `FAIL` result. |
| Never update `VERSION` or hand off to `release-publish` before confirming the proposed version bump with the user. | Do not assume a SemVer bump without explicit user approval. |

---

## Step 0 — Detect Project Type, Scripts, and VERSION File

Run the detection algorithm from [`references/project-detection.md`](references/project-detection.md)
(first-match wins) to assign `PROJECT_TYPE`:

```bash
# 1. Skill repo — wins if any SKILL.md exists outside .git/
find . -name 'SKILL.md' -not -path './.git/*' | grep -q . && echo "PROJECT_TYPE=skill-repo"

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
```

Record:
- `PROJECT_TYPE` (set above — used to branch behavior in Steps 2–8)
- Which scripts are present (used conditionally in steps below)
- Whether a `VERSION` file exists and its current value
- If `scripts/release.sh` is present — this is the **primary** release pipeline entry point

See [`references/script-reference.md`](references/script-reference.md) for each script's
interface, environment variables, and exit codes.

## Step 1 — Read the Last Tag and Git Log

```bash
git tag --sort=-version:refname | head -5
```

```bash
git log --oneline $(git tag --sort=-version:refname | head -1)..HEAD
```

If there are no tags yet, run `git log --oneline` to get all commits.

Record: the most recent tag (e.g. `v1.8.2`) and the list of commits since that tag.

## Step 2 — Read the Project Docs

Read `specs/tasks.md` and `specs/plan.md` (first 80 lines each is usually sufficient):
- Which workstreams / task groups are marked ✅ Complete since the last tag
- The current phase and the version range listed in the roadmap
- Any maintenance or security fixes in the commit log

If neither file exists at `specs/`, try `docs/tasks.md` and `docs/plan.md` (legacy layout).
If no SDD docs exist at all, derive the scope from the git log only.

### Optional: Parallelize Document Reads

For large docs or slow filesystems, spawn subagents to read `specs/tasks.md` and `specs/plan.md`
in parallel, then combine results.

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
1. `scripts/cleanup.sh` — prepends it verbatim into `CHANGELOG.md` after a release
2. `gh release create --notes-file` — populates the GitHub release description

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

---
```

Rules:
- **Only include sections that have entries** — omit `### Security` if no security changes.
- The `---` separator after each entry is required. It marks the boundary for `cleanup.sh`.
- Version headings use the full `v` prefix: `## [v1.9.0]`.
- Date format is ISO 8601: `YYYY-MM-DD`.
- Each bullet is one line. No padding with boilerplate.
- Source file/package references in backtick parentheses: `(`scripts/build.sh`)`

**Write `release-notes/RELEASE_NOTES.md` with the same structure** — a single entry for the
new version. Use today's date. Populate bullets from git log commits and `specs/tasks.md` deliverables.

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

**Before running `release-publish`, validate the file using the `release-changelog-validator`
subagent.** See [`references/subagent-guide.md`](references/subagent-guide.md) for the full
call pattern, output schema, and failure modes.

If the subagent returns **PASS**: continue to Step 6.
If the subagent returns **FAIL**: fix each reported error, then re-spawn to confirm before
proceeding. Do not advance to Step 6 with unresolved format errors.

Alternatively, the validation script can be run directly:

```bash
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md
```

This script exits non-zero if the heading is malformed or the version already exists in
`CHANGELOG.md`. Fix any reported issues before proceeding.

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
```

For example, for release `v1.9.0`: `echo "1.9.0" > VERSION`

Also update any version references in `README.md` (the `| **Current Version** |` table row)
to match `v<VERSION>`. See `specs/root-files-conventions.md` for the CI consistency requirement.

## Step 7 — Sync Skill Metadata Versions (skill-repo only)

Skip this step if `PROJECT_TYPE` is not `skill-repo`.

For skill-repo projects, update the `metadata.version` field in every `SKILL.md` to the new
MAJOR.MINOR version (strip the patch segment):
- Tag `v1.9.0` → metadata version `"1.9"`
- Tag `v2.0.0` → metadata version `"2.0"`

If `scripts/sync-skill-versions.sh` is present, run it (it reads `VERSION` automatically):
```bash
./scripts/sync-skill-versions.sh
```

Otherwise use `search_and_replace` across all `*/SKILL.md` files:
```text
search:  version: "1.8"
replace: version: "1.9"
```

Commit the version bump before tagging.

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
| Produces | Approved `release-notes/RELEASE_NOTES.md`, updated `VERSION`, and synced metadata |
| Next skill | release-publish |
| Hand-off condition | User approved the version bump and `release-changelog-validator` returned `PASS` |

## References

- [Script Reference](references/script-reference.md) — interfaces, env vars, and exit codes for every script in `scripts/`
- [Project Detection Guide](references/project-detection.md) — detection algorithm and adaptation table
- [CHANGELOG Format](references/changelog-format.md) — version heading, section headings, blank-line rules
- [Subagent Guide](references/subagent-guide.md) — when and how to spawn `release-changelog-validator`; output schema and failure modes

## Subagent Delegation

`uses_subagents` is `true`. Subagent delegation is a **STRICT, NON-NEGOTIABLE MANDATORY RULE**,
on equal footing with the mandatory use of `ask_followup_question`.

**This skill MUST ALWAYS OFFLOAD AND DELEGATE RELEASE NOTES FORMAT VALIDATION TO SUBAGENTS
THROUGH THE `spawn_subagent` TOOL.** Run one persona run per release notes validation using
the `release-changelog-validator` agent persona. The call pattern, variables, and failure
handling are in [`references/subagent-guide.md`](references/subagent-guide.md).

Doing the release notes format validation inline on the parent thread is strictly prohibited
when the input is valid and the persona is available. The parent thread only detects project
type, reads git log and SDD docs, asks questions with `ask_followup_question`, drafts
`release-notes/RELEASE_NOTES.md`, spawns subagents, verifies results, and hands off to
`release-publish`.

```text
spawn_subagent(name: "general", description:
  Act as the release-changelog-validator agent persona.
  Validate release-notes/RELEASE_NOTES.md against release-prepare/references/changelog-format.md.
  Verify the version heading does not already appear in CHANGELOG.md.
  Return PASS if valid and unique, or FAIL: followed by specific issues.)
```

Check that `release-changelog-validator.md` exists in `~/.bob/agents/` before the spawn.
Verify each returned result against the output contract (`PASS` or `FAIL: ...`) before using
it. On a failed check, re-delegate once with the specific corrections. The only permitted
inline execution is the failure fallback. It applies when the persona is not installed, or
when a subagent failed or returned a malformed result twice. In that case, run
`./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` inline with the
same rules and checks, and tell the user that delegation did not complete, with the reason.
Never make a third attempt.

---

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `release-prepare` throughout the release preparation workflow. For comprehensive details, see [`references/companion-skills.md`](references/companion-skills.md) and [`references/subagent-guide.md`](references/subagent-guide.md).

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| release-publish | After `RELEASE_NOTES.md` is approved — tag, build, and publish the release |
| git-workflows | Version bump commit conventions and tag naming before cutting the release |
| github-cli | Open a pre-release PR or check CI status before tagging |
| sdd-rotate-phase | When this release concludes an SDD phase boundary |

### Delegatable Agent Personas

One agent persona can be spawned via `spawn_subagent` to offload RELEASE_NOTES.md validation: `release-changelog-validator` (validates the changelog format, checks for conforming version headings and section names, and exits non-zero on any format error).

For detailed call patterns, output schema, and failure modes, see [`references/subagent-guide.md`](references/subagent-guide.md).

### Subagent Usage Patterns

For invocation examples covering parallel `specs/tasks.md` + `specs/plan.md` reads and changelog validation, see [`references/subagent-guide.md`](references/subagent-guide.md).
