# Subagent Guide — `release-publish`

Full call patterns, expected outputs, and failure handling for the three preflight-check subagent personas used in Step B2 of the manual release path and the post-publish QA reviewer used in Step A5 and Step B9.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`release-preflight-clean-tree`](#release-preflight-clean-tree)
- [`release-preflight-tag-check`](#release-preflight-tag-check)
- [`release-preflight-test-suite`](#release-preflight-test-suite)
- [`release-qa-reviewer`](#release-qa-reviewer)
- [Collecting results](#collecting-results)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `release-preflight-clean-tree` | Working tree check specialist | Execute-only (read-only on files) | Run `git status --short` to verify a clean tree before tagging |
| `release-preflight-tag-check` | Tag existence check specialist | Execute-only (read-only on files) | Run `git tag --list "${VERSION}"` to confirm the target tag does not exist |
| `release-preflight-test-suite` | Preflight test-suite runner | Read and execute (read-only on files) | Run `scripts/ci-test.sh all` (or `go test ./...`) before tagging |
| `release-qa-reviewer` | Post-publish QA reviewer | Read and execute (read-only on files) | Verify remote git tag, GitHub release visibility, `CHANGELOG.md` head entry, and install script version references after publishing |

---

## Required opener format

The first non-blank line of every `spawn_subagent` `description` block must be exactly one of:

```text
**Act as the <persona-name> agent persona.**
Act as the <persona-name> agent persona.
```

- `<persona-name>` is lowercase letters, digits, and hyphens, starting with a letter
  (regex fragment: `[a-z][a-z0-9-]+`).
- The sentence ends with a period; nothing else may share the line.
- The named persona must exist as a persona definition file in the `agent_personas` directory.

---

## Validation

Two scripts enforce the opener rules. Run both before committing changes to this guide.

| Script | What it checks |
|--------|----------------|
| `scripts/validate-skill.sh` (check 10) | Every `description` block in the skill's `references/subagent-guide.md` starts with the canonical opener and names an existing persona |
| `scripts/ci-validate-openers.sh` | The same opener rule, swept across every `subagent-guide.md` under `skills/` (used in CI) |

A guide whose body is only the line `Not applicable` is skipped by both scripts.

```bash
./scripts/validate-skill.sh skills/release-publish
./scripts/ci-validate-openers.sh
```

---

## `release-preflight-clean-tree`

Checks that the git working tree is clean before tagging a release.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when running Step B2 — Preflight Checks (when `scripts/build-release.sh` is absent and the manual path is being followed), in parallel with `release-preflight-tag-check` and `release-preflight-test-suite`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the release-preflight-clean-tree agent persona.**

    Run: git status --short
    Expected: Empty output (clean working tree).
    Report the exit code and exact output.
    Do not modify any files.
  `
})
```

### Expected Output and Failure Action

- **Expected output:** Empty string.
- **Failure action:** Stop and ask the user to commit or stash uncommitted changes.

---

## `release-preflight-tag-check`

Checks whether the target release tag already exists in the repository before tagging.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when running Step B2 — Preflight Checks (when `scripts/build-release.sh` is absent and the manual path is being followed), in parallel with `release-preflight-clean-tree` and `release-preflight-test-suite`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the release-preflight-tag-check agent persona.**

    Run: git tag --list "${VERSION}"
    Expected: Empty output (tag does not exist).
    Report the exit code and exact output.
    Do not modify any files.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `VERSION` | Target release tag version (e.g. `v1.2.3`) |

### Expected Output and Failure Action

- **Expected output:** Empty string (no matching tag).
- **Failure action:** Stop — the tag already exists; ask the user whether to use a different version or delete the existing tag.

---

## `release-preflight-test-suite`

Runs the project test suite before tagging a release to confirm all tests pass.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when running Step B2 — Preflight Checks (when `scripts/build-release.sh` is absent and the manual path is being followed), in parallel with `release-preflight-clean-tree` and `release-preflight-tag-check`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the release-preflight-test-suite agent persona.**

    Run the test suite:
    - If scripts/ci-test.sh exists: Run ./scripts/ci-test.sh all
    - Otherwise: Run go test ./... 2>&1 | tail -20
    Expected: All tests pass (exit code 0).
    Report the exit code and last 20 lines of output.
    Do not modify any files.
  `
})
```

### Expected Output and Failure Action

- **Expected output:** Exit code 0 with no test failures.
- **Failure action:** Stop and report failing tests to the user before proceeding.

---

## `release-qa-reviewer`

Verifies post-publish release integrity: remote git tag reachability, GitHub release visibility, `CHANGELOG.md` head entry, and install script version references.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` after post-release cleanup completes — in both Path A (Step A5) and Path B (Step B9). Do not run post-publish QA verification inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the release-qa-reviewer agent persona.**

    Verify the published release:
    - Target version: ${VERSION}
    - Project type: ${PROJECT_TYPE}
    - Install scripts present: ${INSTALL_SCRIPTS}

    Run the four post-publish checks in order (git tag reachable on origin, GitHub release
    visible via gh, CHANGELOG.md head entry matches [${VERSION}], and present install scripts
    reference ${VERSION}).
    Return all three Output Constraints sections: Check Results, Summary, and Failures.
    Do not modify any files.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `VERSION` | Published release tag version (e.g. `v1.9.0`) |
| `PROJECT_TYPE` | Project type detected in Step 0 / Step B5 (e.g. `Go binary`, `Docs / Skill repo`) |
| `INSTALL_SCRIPTS` | Result of `ls install.sh install.ps1 2>/dev/null` (e.g. `install.sh, install.ps1` or `none`) |

### Expected Output and Failure Action

- **Expected output:** Structured report containing all three Output Constraints sections (`Check Results` with `[PASS]`/`[FAIL]`/`[SKIP]` lines, `Summary`, and `Failures` set to `None.`).
- **Failure action:** If any check returns `[FAIL]`, surface the failing check(s) and one-line remediation(s) from the `Failures` section to the user before closing the release.

---

## Collecting results

In Step B2, all three preflight subagents are spawned in the same turn and run concurrently. Collect all three results before continuing; if any preflight subagent returns a non-zero exit code or unexpected output, stop and report the reason.

In Step A5 / Step B9, `release-qa-reviewer` runs after post-release cleanup completes. Verify all three Output Constraints sections (`Check Results`, `Summary`, `Failures`) are present; include the `Summary` in the completion report or surface any `[FAIL]` items with remediation steps.
