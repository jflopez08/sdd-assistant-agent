---
name: release-publish
description: >-
  Use when the user wants to cut a release, tag and publish binaries, run the release pipeline,
  or push a version tag. Trigger for phrases like "cut the release", "tag and publish", "run the
  release pipeline for v1.9.0", "publish the release", "/release-publish v1.9.0", or "push the
  release tag". Also use after /release-prepare has produced release-notes/RELEASE_NOTES.md.
metadata:
  author: "Product Excellence Office"
  version: "1.24.0"
  display_name: Release Publish
  short_description: Executes the full release pipeline — git tag, build, package, GitHub release, and changelog update — using build-release.sh when available.
  iconName: deploy
  example_prompts:
    - "/release-publish v1.9.0"
    - "Cut the release for v2.0.0"
    - "Tag and publish the release binaries"
    - "Run the release pipeline for v1.9.0"
    - "Publish the release to GitHub"
  uses_subagents: true
  argument-hint: "[version, e.g. v1.9.0]"
---

# Release Publish

Execute the full mechanical release pipeline: git tag → build → package → GitHub release → cleanup.

**Prerequisite:** `release-notes/RELEASE_NOTES.md` must exist (produced by `release-prepare`).
If it does not exist, stop and tell the user to run `/release-prepare` first.

> **Directory convention:** `release-notes/` = human-authored notes (git-tracked).
> `release/` = generated archives (gitignored, created by `scripts/release.sh`).
> For common failure modes and remediation steps, see [`references/troubleshooting.md`](references/troubleshooting.md).

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Release Publish — final release execution step |
| Runs after | release-prepare |
| Runs before | sdd-rotate-phase (if closing a phase) or end of flow |
| Inputs expected | Validated `release-notes/RELEASE_NOTES.md`, clean tree, and target version `vX.Y.Z` |

## Operating Assumptions

- Commands run at the repository root with Git remote access (and `gh` for GitHub Releases).
- `release-notes/RELEASE_NOTES.md` already exists and passed validation.
- Manual preflight checks are delegated to the three `release-preflight-*` personas.
- Post-publish QA verification is delegated to the `release-qa-reviewer` persona.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| **YOU MUST ALWAYS OFFLOAD AND DELEGATE MANUAL PREFLIGHT CHECKS AND POST-PUBLISH QA VERIFICATION TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL, using the `release-preflight-clean-tree`, `release-preflight-tag-check`, `release-preflight-test-suite`, and `release-qa-reviewer` agent personas, as a NON-NEGOTIABLE requirement.** | **NEVER do the manual preflight checks or post-publish QA verification inline on the parent thread when input is valid and the persona is available. Never bypass `spawn_subagent`.** |
| Never tag, push, or publish a release without explicit user confirmation at the confirmation gate. | Do not skip Step A2 or Step B3 confirmation prompts. |
| Never force-push or overwrite an existing release tag. | Do not run `git push --force` or `git tag -f` on a release tag. |

---

## Step 0 — Detect Release Scripts and Version Infrastructure

Check which scripts and files are present:

```bash
ls scripts/build.sh scripts/release.sh scripts/build-release.sh scripts/cleanup.sh scripts/ci-test.sh 2>/dev/null
cat VERSION 2>/dev/null || echo "VERSION file absent"
```

**Decision point — preferred pipeline:**
- If `scripts/build-release.sh` is present → use it as the **single orchestrating command**
  (Steps 1–6 are handled by the script). Jump to the `build-release.sh` path below.
- Otherwise → execute each step manually using the individual scripts.

---

## Path A — `scripts/build-release.sh` Present (Preferred)

`build-release.sh` runs the complete pipeline in one command:
1. Preflight checks (clean tree, tag absent, `VERSION` matches)
2. Build cross-platform binaries (`scripts/build.sh`)
3. Package archives and checksums (`scripts/release.sh`)
4. Create annotated git tag
5. Push tag to origin
6. Create GitHub release with `release-notes/RELEASE_NOTES.md`

### Step A1 — Determine the Version

If the user supplied a version argument (e.g. `/release-publish v1.9.0`), use it directly.
Otherwise ask with `ask_followup_question`.

Validate the format matches `^v[0-9]+\.[0-9]+\.[0-9]+$`.

### Step A2 — Confirmation Gate

Present a summary before running:

```text
Ready to release:
  Version:       <VERSION>
  Script:        scripts/build-release.sh
  Release notes: release-notes/RELEASE_NOTES.md
  Current HEAD:  <git rev-parse --short HEAD>

This will build binaries, create a git tag, push to GitHub, and publish a release. Proceed?
```

Use `ask_followup_question`. Do not continue without explicit confirmation.

### Step A3 — Run the Pipeline

```bash
DRY_RUN=false ./scripts/build-release.sh <VERSION_WITHOUT_V>
```

The script accepts the version without the `v` prefix (e.g. `1.9.0` not `v1.9.0`).

Set `GH_HOST` if needed for GitHub Enterprise:
```bash
GH_HOST=github.yourcompany.com ./scripts/build-release.sh <VERSION_WITHOUT_V>
```

If the script exits non-zero at any step, report the full output and stop.

### Step A4 — Post-Release Cleanup

`build-release.sh` does NOT run `scripts/cleanup.sh` automatically. Run it after the GitHub
release is confirmed:

```bash
./scripts/cleanup.sh
```

This prepends `release-notes/RELEASE_NOTES.md` into `CHANGELOG.md` (see CHANGELOG format below)
and removes any generated build artifacts. The `release-notes/RELEASE_NOTES.md` file is preserved.

### Step A5 — Post-Publish QA Check

After cleanup completes, spawn the `release-qa-reviewer` subagent via `spawn_subagent` to
verify the published release:

1. Git tag `<VERSION>` is reachable on `origin`
2. GitHub release `<VERSION>` is visible via `gh`
3. `CHANGELOG.md` head entry matches `[<VERSION>]`
4. Present install scripts (`install.sh`, `install.ps1`) reference `<VERSION>`

Pass `<VERSION>` and project context (project type, install script presence) inline in the
subagent `description`. For the full call pattern, expected output, and failure handling, see
[`references/subagent-guide.md`](references/subagent-guide.md#release-qa-reviewer).

If any check returns `[FAIL]`, report the full QA output and remediation steps before closing
the release.

### Step A6 — Report Completion

```text
✅ Release <VERSION> published via build-release.sh

  Tag:       <VERSION>
  Binaries:  dist/ (removed by cleanup)
  Archives:  release/ (removed by cleanup)
  Notes:     release-notes/RELEASE_NOTES.md (preserved)
  Changelog: CHANGELOG.md updated
  QA Check:  <Summary from release-qa-reviewer>
```

---

## Path B — Manual Steps (No build-release.sh)

If `scripts/build-release.sh` is absent, execute each step individually.

### Step B1 — Determine the Version

Same as Step A1.

### Step B2 — Preflight Checks (Parallel Execution)

Spawn three subagents simultaneously to check: (1) clean working tree (`git status --short`), (2) tag does not already exist (`git tag --list "<VERSION>"`), and (3) test suite passes (`./scripts/ci-test.sh all` or `go test ./...`).

For the full subagent call patterns, expected outputs, and failure handling, see [`references/subagent-guide.md`](references/subagent-guide.md).

Collect results. If any fail, stop and report the reason.

### Step B3 — Confirmation Gate

Present a summary. Use `ask_followup_question`. Do not continue without confirmation.

### Step B4 — Create and Push the Git Tag

```bash
git tag -a <VERSION> -m "Release <VERSION>"
git push origin <VERSION>
```

### Step B5 — Build / Package Artifacts

```bash
./scripts/build.sh <VERSION>
```

**Fallback (no build.sh):** Build or package manually based on project type:

| Project type | What to do |
|---|---|
| **Binary (Go, Rust, C)** | `mkdir -p dist && go build -ldflags "-X main.serverVersion=${VERSION#v}" -o dist/<binary>-<VERSION>-$(go env GOOS)-$(go env GOARCH) ./cmd/<binary>` |
| **Python** | `pip install build && python -m build` — produces `dist/*.whl` and `dist/*.tar.gz` |
| **Node.js** | `npm pack` — produces a `.tgz` in the project root; move to `dist/` |
| **Docs / Skill repo** | No build step — release assets are the repository files themselves; proceed directly to Step B6 |

### Step B6 — Package Release Archives

```bash
./scripts/release.sh <VERSION>
```
**Fallback:** Create archives manually and generate `SHA256SUMS.txt`.

### Step B7 — Create the GitHub Release

```bash
GH_HOST=<github-host> gh release create <VERSION> \
  --title "Release <VERSION>" \
  --notes-file release-notes/RELEASE_NOTES.md \
  release/*.tar.gz release/*.zip release/SHA256SUMS.txt
```

If `gh` is not available, print the manual steps and stop.

### Step B8 — Post-Release Cleanup

```bash
./scripts/cleanup.sh
```

**Fallback (no cleanup.sh):** Manually prepend release notes into `CHANGELOG.md` and
remove any generated build artifact directories created in the previous steps.

### Step B9 — Post-Publish QA Check

Same as Step A5 — spawn the `release-qa-reviewer` subagent via `spawn_subagent` to verify
git tag reachability, GitHub release visibility, `CHANGELOG.md` head entry, and install
script version references. See
[`references/subagent-guide.md`](references/subagent-guide.md#release-qa-reviewer) for the
call pattern, expected output, and failure handling.

If any check returns `[FAIL]`, surface the failures and remediation steps before closing the
release. Otherwise, report completion.

---

## CHANGELOG.md Format

The `scripts/cleanup.sh` script prepends `release-notes/RELEASE_NOTES.md` into `CHANGELOG.md`
at the position immediately before the first existing `## [` version heading.

`CHANGELOG.md` follows Keep a Changelog format with this exact structure:

```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [v<NEW_VERSION>] - <YYYY-MM-DD>
<content from release-notes/RELEASE_NOTES.md>

---

## [v<PREVIOUS>] - <DATE>
...
```

The `release-notes/RELEASE_NOTES.md` file must use the same format for the prepend to
produce a valid changelog. If `cleanup.sh` is absent, replicate this insertion manually.

---

## VERSION File Update

Before tagging, ensure `VERSION` is updated to match the release:

```bash
echo "<VERSION_WITHOUT_V>" > VERSION
# e.g. echo "1.9.0" > VERSION
```

Then update `README.md`'s `| **Current Version** |` row to `v<VERSION>`.

Commit both before tagging:
```bash
git add VERSION README.md
git commit -m "chore(release): bump version to v<VERSION>"
```

### Step — Sync skill versions

Run the sync script to update `metadata.version` in all SKILL.md files:

```bash
./scripts/sync-skill-versions.sh
```

Then stage and include in the release commit:

```bash
git add '*/SKILL.md'
git commit --amend --no-edit
```

`build-release.sh` validates `VERSION` matches the requested version and warns (with a
confirmation prompt) if they differ.

---

## Install Script Awareness

Before creating the GitHub release, check whether installer scripts are present at the
**repository root** (not in `scripts/`):

```bash
ls install.sh install.ps1 2>/dev/null
```

### If install scripts are present

Identify which pattern is in use:

| Pattern | Signals | Archive naming requirement |
|---|---|---|
| **Binary installer** | Downloads a platform archive, verifies SHA256, installs a binary | `<binary>-<version>-<os>-<arch>.tar.gz` (Linux/macOS), `<binary>-<version>-windows-<arch>.zip` (Windows), plus `SHA256SUMS.txt` |
| **File / skill installer** | Clones the repo at the release tag or downloads a source tarball; copies directories | Source tarball naming via GitHub API — no special archive naming required |

Verify that the release assets produced in Step B6 (or by `build-release.sh`) match what the
install script expects. A mismatch in archive naming will silently break the installer for users.

See [`references/install-script-guide.md`](references/install-script-guide.md) for the full
archive naming convention, configurable variables, and per-project-type adaptation table.

### If install scripts are absent

Note the absence and suggest one of:

**Option A — Create from template**
Copy the appropriate reference installer and adapt the configuration block:
- **Binary project:** use the root `install.sh` / `install.ps1` as a starting point and adapt
  `REPO`, `GHE_HOST`, `BINARY_NAME`, and `INSTALL_DIR` for a binary distribution layout.
- **Skill / docs repo:** copy from this repository's root `install.sh` / `install.ps1`
  and update `REPO`, `GH_HOST`, `SKILLS_DIR`, `AGENTS_DIR`, and `SKILL_DIRS`.

Place both files at the **repository root** before creating the GitHub release.

**Option B — Document manual install steps in `README.md`**
Add an `## Installation` heading that includes the release download URL or
`gh release download` command, the exact files or directories to copy, and any post-install steps.

---

## References

- [`references/script-reference.md`](references/script-reference.md) — Execution path decision tree,
  per-script interfaces, and cleanup behavior.
- [`references/install-script-guide.md`](references/install-script-guide.md) — Installer patterns,
  archive naming conventions, configurable variables, and per-project-type adaptation.
- Root `install.sh` / `install.ps1` — Reference implementations of installer patterns for skill and binary projects.

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Annotated git tag, published GitHub Release, updated `CHANGELOG.md`, and post-publish QA report |
| Next skill | sdd-rotate-phase (at phase boundary) or none — end of flow |
| Hand-off condition | Tag pushed, release created, post-release cleanup completed, and post-publish QA check passed |

## Subagent Delegation

`uses_subagents` is `true`. Subagent delegation is a **STRICT, NON-NEGOTIABLE MANDATORY RULE**,
on equal footing with the mandatory use of `ask_followup_question`.

**This skill MUST ALWAYS OFFLOAD AND DELEGATE MANUAL PREFLIGHT CHECKS AND POST-PUBLISH QA
VERIFICATION TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL.** Run one persona per preflight
check in parallel using `release-preflight-clean-tree`, `release-preflight-tag-check`, and
`release-preflight-test-suite` (Path B, Step B2), and run `release-qa-reviewer` after
post-release cleanup (Step A5 and Step B9). The call patterns, variables, and failure handling
are in [`references/subagent-guide.md`](references/subagent-guide.md).

Doing the manual preflight checks or post-publish QA verification inline on the parent thread
is strictly prohibited when the input is valid and the persona is available. The parent thread
only detects release scripts, resolves the version, asks confirmation questions with
`ask_followup_question`, spawns the preflight and post-publish QA subagents, verifies their
results, runs the release pipeline, and reports completion.

```text
spawn_subagent(name: "general", description:
  Act as the release-preflight-clean-tree agent persona.
  Run git status --short and expect empty output (clean working tree).
  Report the exit code and exact output. Do not modify any files.)
```

Check that `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`,
`release-preflight-test-suite.md`, and `release-qa-reviewer.md` exist in `~/.bob/agents/`
before spawning. Verify each returned result against the output contract in
`references/subagent-guide.md` before using it. On a failed check, re-delegate once with the
specific corrections. The only permitted inline execution is the failure fallback. It applies
when the persona is not installed, or when a subagent failed or returned a malformed result
twice. In that case, do the delegated check inline with the same rules and checks, and tell
the user that delegation did not complete, with the reason. Never make a third attempt.

---

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `release-publish` throughout the release pipeline. For comprehensive details, see [`references/companion-skills.md`](references/companion-skills.md) and [`references/subagent-guide.md`](references/subagent-guide.md).

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| release-prepare | Prerequisite — must produce `release-notes/RELEASE_NOTES.md` before running this skill |
| git-workflows | Tag naming conventions and commit message format for the version bump commit |
| github-cli | GitHub Release creation and asset upload when `build-release.sh` is unavailable |
| sdd-rotate-phase | When this publish concludes an SDD phase boundary requiring a phase snapshot |

### Delegatable Agent Personas

Four subagent personas are spawned via `spawn_subagent`: three in parallel for the manual Path B preflight checks (clean-tree check, tag-existence check, and test-suite pass), and `release-qa-reviewer` for post-publish QA verification in both Path A (Step A5) and Path B (Step B9).

For detailed call patterns, expected outputs, and failure handling, see [`references/subagent-guide.md`](references/subagent-guide.md).

### Subagent Usage Patterns

For invocation examples covering parallel preflight checks (clean tree, tag absent, tests pass) and post-publish QA verification (`release-qa-reviewer`), see [`references/subagent-guide.md`](references/subagent-guide.md).
