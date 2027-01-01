---
name: release-publish
description: Use when the user wants to cut a release, tag and publish binaries, run the release pipeline, or push a version tag. Trigger for phrases like "cut the release", "tag and publish", "run the release pipeline for v1.9.0", "publish the release", "/release-publish v1.9.0", or "push the release tag". Also use after /release-prepare has produced release-notes/RELEASE_NOTES.md.
metadata:
  author: "Product Excellence Office"
  version: "1.38.0"
  display_name: Release Publish
  short_description: Executes the full release pipeline — git tag, build, package, GitHub release, post-publish verification, and artifact cleanup — using build-release.sh when available.
  iconName: deploy
  example_prompts:
    - "/release-publish v1.9.0"
    - "Cut the release for v2.0.0"
    - "Tag and publish the release binaries"
    - "Run the release pipeline for v1.9.0"
    - "Publish the release to GitHub"
  argument-hint: "[version, e.g. v1.9.0]"
---

# Release Publish

Execute the full mechanical release pipeline: git tag → build → package → GitHub release → verify & cleanup.

**Prerequisite:** `release-notes/RELEASE_NOTES.md` must exist and `CHANGELOG.md` must already
contain the `[<VERSION>]` entry (both produced in Stage 1 by `release-prepare`).
If either is missing, stop and tell the user to run `/release-prepare` first.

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

- Commands run at the repository root with Git remote access (and `gh` for GitHub Releases). On Windows PowerShell (`pwsh`), `.sh` scripts require Git Bash (or use the manual `Get-ChildItem`/`Get-Content`/`Select-String`/`py -3` equivalents noted below).
- `release-notes/RELEASE_NOTES.md` already exists and passed validation.
- **Preflight & post-publish QA delegation:** Under `sdd-assistant`, preflight checks delegate to `release-preflight-checker` and post-publish QA delegates to `release-qa-reviewer`; run those checks inline only when invoked standalone.
- **Gate pre-approval handoff:** When invoked by `sdd-assistant` after parent `GATE-RELEASE` (`C-18`) + `GATE-PUSH` (`C-19`) approval with an exact matching version, release notes, scripts/commands, and target remote tag payload, execute without re-prompting; re-prompt via `ask_followup_question` if any part of the payload changes or when invoked standalone.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Never tag, push, or publish a release without explicit user confirmation at the confirmation gate (or matching `GATE-RELEASE` + `GATE-PUSH` exact-payload pre-approval from `sdd-assistant`). | Do not skip Step A2 or Step B3 confirmation prompts in standalone use or when the payload changes. |
| Never force-push or overwrite an existing release tag. | Do not run `git push --force` or `git tag -f` on a release tag. |

---

## Step 0 — Detect Release Scripts and Version Infrastructure

Check which scripts and files are present:

```bash
ls scripts/build.sh scripts/release.sh scripts/build-release.sh scripts/cleanup.sh scripts/ci-test.sh 2>/dev/null
cat VERSION 2>/dev/null || echo "VERSION file absent"
# PowerShell: Get-ChildItem scripts/*.sh -ErrorAction SilentlyContinue; if (Test-Path VERSION) { Get-Content VERSION } else { "VERSION file absent" }
```

**Decision point — preferred pipeline:**
- If `scripts/build-release.sh` is present → use it as the **single orchestrating command**
  (Steps 1–6 are handled by the script). Jump to the `build-release.sh` path below.
- Otherwise → execute each step manually using the individual scripts.

## Optional Scripts & Consumer-Repo Fallbacks

All scripts under `scripts/` are optional. Docs, skill, and source-only repositories skip
binary/archive build steps and have no `dist/` or `release/` artifacts to clean up.

| Script | Role in Stage 2 | Fallback (Bash / PowerShell) |
|---|---|---|
| `scripts/build-release.sh` | Single-command release pipeline | Use Path B manual steps |
| `scripts/build.sh` | Build compiled/packaged artifacts | Project build command; skip for docs/skill/source-only repos |
| `scripts/release.sh` | Package archives or run skill-repo release | Manual archive + `SHA256SUMS.txt` + `gh release create`; skip archives for docs/skill/source-only repos |
| `scripts/ci-test.sh` | Pre-flight test suite | Project test command (e.g. `go test ./...`, `pytest`, `npm test`) |
| `scripts/cleanup.sh` | Optional idempotent Stage 1 helper | Do **not** prepend `CHANGELOG.md` here; verify `CHANGELOG.md` and run OS-aware artifact cleanup only |
| `scripts/sync-skill-versions.sh` | Stage 1 only (`release-prepare`) — never run here | Verify `VERSION` matches target; if out of sync, stop and return to Stage 1 |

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

> If pre-approved at `sdd-assistant` `GATE-RELEASE` + `GATE-PUSH` with an exact matching version, notes, scripts/commands, and tag payload, skip re-prompting; otherwise confirm via `ask_followup_question` below.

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

### Step A4 — Post-Publish Artifact Cleanup

`CHANGELOG.md` is owned by Stage 1 (`release-prepare`) — **never** prepend into `CHANGELOG.md`
during `release-publish`. Confirm the entry is already present in Step A5; remove generated
build artifact directories only if they exist (skip for docs/skill/source-only repos):

```bash
# macOS/Linux
rm -rf dist release
# Windows PowerShell
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue dist, release
```

The `release-notes/RELEASE_NOTES.md` file is preserved.

### Step A5 — Post-Publish QA Check

Under `sdd-assistant`, delegate post-publish QA to `release-qa-reviewer` (do not duplicate these checks inline). When invoked standalone, run all four post-publish verification checks inline after cleanup completes:

1. Git tag `<VERSION>` is reachable on `origin`:
   ```bash
   git ls-remote --tags origin "refs/tags/<VERSION>"
   ```
2. GitHub release `<VERSION>` is visible via `gh`:
   ```bash
   gh release view <VERSION>
   ```
3. `CHANGELOG.md` head entry matches `[<VERSION>]` (if missing, return to Stage 1 `release-prepare` rather than prepending here):
   ```bash
   grep -n -m 1 '^## \[' CHANGELOG.md
   # PowerShell: Select-String -Path CHANGELOG.md -Pattern '^## \[' | Select-Object -First 1
   ```
4. Present install scripts (`install.sh`, `install.ps1`) reference `<VERSION>` (when applicable; check any hardcoded version constant or confirm dynamic tag resolution).

If any check fails, report the full output and remediation steps before closing the release.

### Step A6 — Report Completion

```text
✅ Release <VERSION> published via build-release.sh

  Tag:       <VERSION>
  Binaries:  dist/ (removed if present; skipped for docs/skill/source-only repos)
  Archives:  release/ (removed if present; skipped for docs/skill/source-only repos)
  Notes:     release-notes/RELEASE_NOTES.md (preserved)
  Changelog: CHANGELOG.md verified (updated in Stage 1 by release-prepare)
  QA Check:  <PASS / FAIL summary of post-publish checks>
```

---

## Path B — Manual Steps (No build-release.sh)

If `scripts/build-release.sh` is absent, execute each step individually.

### Step B1 — Determine the Version

Same as Step A1.

### Step B2 — Preflight Checks

Under `sdd-assistant`, delegate preflight checks to `release-preflight-checker` (do not duplicate these checks inline). When invoked standalone, run all three preflight checks inline (read-only) before asking for confirmation:

1. **Clean working tree** — expect empty output:
   ```bash
   git status --short
   ```
2. **Tag does not already exist** — expect empty output both locally and on `origin`:
   ```bash
   git tag --list "<VERSION>"
   git ls-remote --tags origin "refs/tags/<VERSION>"
   ```
3. **Test suite passes** — expect exit code `0`:
   ```bash
   ./scripts/ci-test.sh all    # or project test command, e.g. go test ./...
   ```

If any check fails, stop and report the exact output and reason before proceeding.

### Step B3 — Confirmation Gate

> If pre-approved at `sdd-assistant` `GATE-RELEASE` + `GATE-PUSH` with an exact matching version, notes, scripts/commands, and tag payload, skip re-prompting; otherwise present the summary and confirm via `ask_followup_question`.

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
| **Python** | `pip install build && python -m build` (Windows: `py -3`/`python`) — produces `dist/*.whl` and `dist/*.tar.gz` |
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
# PowerShell: $env:GH_HOST="<github-host>"; gh release create ...
```

If `gh` is not available, print the manual steps and stop.

### Step B8 — Post-Publish Artifact Cleanup

Do **not** prepend into `CHANGELOG.md` in `release-publish` (`CHANGELOG.md` is owned by Stage 1
`release-prepare`). Remove generated build artifact directories only if created in Steps B5–B6
(skip for docs/skill/source-only repos):

```bash
# macOS/Linux
rm -rf dist release
# Windows PowerShell
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue dist, release
```

The `release-notes/RELEASE_NOTES.md` file is preserved.

### Step B9 — Post-Publish QA Check

Same as Step A5 — under `sdd-assistant`, delegate post-publish QA to `release-qa-reviewer`;
when invoked standalone, run the four post-publish verification checks inline to confirm git tag
reachability on `origin`, GitHub release visibility via `gh`, `CHANGELOG.md` head entry, and
install script version references. If any check fails, surface the failures and remediation
steps before closing the release. Otherwise, report completion.

---

## CHANGELOG.md Format

`CHANGELOG.md` is updated in Stage 1 (`release-prepare`), never in `release-publish`.
See [`../release-prepare/references/changelog-format.md`](../release-prepare/references/changelog-format.md)
for the canonical entry format, preamble rules, and validation checklist.

---

## VERSION & Clean-Tree Verification

Stage 1 (`release-prepare`) owns bumping `VERSION`, syncing skill metadata, updating
`CHANGELOG.md`, optional `README.md`, and committing everything on the release branch before
Stage 2 lands it. Never edit files, run `sync-skill-versions.sh`, or create/amend commits in
`release-publish`.

Before tagging, run a **read-only** check confirming `VERSION` matches `<VERSION_WITHOUT_V>`
and the working tree is clean:

```bash
# macOS/Linux
cat VERSION              # expect <VERSION_WITHOUT_V> (e.g. 1.9.0)
git status --short       # expect empty output
# Windows PowerShell
Get-Content VERSION      # expect <VERSION_WITHOUT_V> (e.g. 1.9.0)
git status --short       # expect empty output
```

If `VERSION` is missing, does not match `<VERSION_WITHOUT_V>`, or `git status --short` is
non-empty, **stop** and return to Stage 1 (`release-prepare`) to fix and land the release
preparation changes before retrying `release-publish`.

`build-release.sh` also validates `VERSION` matches the requested version and warns (with a
confirmation prompt) if they differ.

---

## Install Script Awareness

Before creating the GitHub release, check whether installer scripts are present at the
**repository root** (not in `scripts/`):

```bash
ls install.sh install.ps1 2>/dev/null
# PowerShell: Get-ChildItem install.sh, install.ps1 -ErrorAction SilentlyContinue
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
- **Binary project:** use `install.sh` / `install.ps1` from the `sdd-assistant-agent` source repository root (not present in installed workspaces) as a starting point and adapt
  `REPO`, `GHE_HOST`, `BINARY_NAME`, and `INSTALL_DIR` for a binary distribution layout.
- **Skill / docs repo:** copy `install.sh` / `install.ps1` from the `sdd-assistant-agent` source repository root (not present in installed workspaces)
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
- `install.sh` / `install.ps1` at the `sdd-assistant-agent` source repository root (not present in installed workspaces) — Reference implementations of installer patterns for skill and binary projects.

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Annotated git tag, published GitHub Release, verified `CHANGELOG.md`, cleaned build artifacts (if any), and post-publish QA report |
| Next skill | sdd-rotate-phase (at phase boundary) or none — end of flow |
| Hand-off condition | Tag pushed, release created, artifact cleanup completed, and post-publish QA check passed |
