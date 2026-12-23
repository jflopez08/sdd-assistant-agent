# Subagent Guide — `release-publish`

Full call patterns, expected outputs, and failure handling for the three preflight-check subagent personas used in Step B2 of the manual release path.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`release-preflight-clean-tree`](#release-preflight-clean-tree)
- [`release-preflight-tag-check`](#release-preflight-tag-check)
- [`release-preflight-test-suite`](#release-preflight-test-suite)
- [Collecting results](#collecting-results)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `release-preflight-clean-tree` | Working tree check specialist | Execute-only (read-only on files) | Run `git status --short` to verify a clean tree before tagging |
| `release-preflight-tag-check` | Tag existence check specialist | Execute-only (read-only on files) | Run `git tag --list "${VERSION}"` to confirm the target tag does not exist |
| `release-preflight-test-suite` | Preflight test-suite runner | Read and execute (read-only on files) | Run `scripts/ci-test.sh all` (or `go test ./...`) before tagging |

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

## Collecting results

All three subagents are spawned in the same turn and run concurrently. Collect all three results before continuing. If any subagent returns a non-zero exit code or unexpected output, stop and report the reason.
