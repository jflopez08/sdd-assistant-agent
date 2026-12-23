# Subagent Guide — `release-prepare`

Full call pattern, output schema, and failure modes for the `release-changelog-validator` persona used in Step 5 of the `release-prepare` workflow.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`release-changelog-validator`](#release-changelog-validator)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `release-changelog-validator` | Release changelog format validator | Read-only | Validate `release-notes/RELEASE_NOTES.md` against `changelog-format.md` and check for duplicate version headings |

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
./scripts/validate-skill.sh skills/release-prepare
./scripts/ci-validate-openers.sh
```

---

## `release-changelog-validator`

Validates `release-notes/RELEASE_NOTES.md` format compliance and checks that the target version heading does not already appear in `CHANGELOG.md` before handing off to `release-publish`.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when validating `release-notes/RELEASE_NOTES.md` at Step 5 of `release-prepare` (after writing the release notes and before handing off to `release-publish`). Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
// Spawn the validator after writing release-notes/RELEASE_NOTES.md
spawn_subagent({
  name: "general",
  description: `
    **Act as the release-changelog-validator agent persona.**

    Validate the release notes file for format compliance.

    File to validate: release-notes/RELEASE_NOTES.md
    Format reference: release-prepare/references/changelog-format.md
    Also check that the version heading does not already appear in CHANGELOG.md.

    Target version being prepared: ${VERSION}

    Return one of:
    - PASS — if the file is valid and the version heading is not a duplicate.
    - FAIL: <list of specific issues> — if any rule is violated.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `VERSION` | Target version string being prepared for release |

### Expected Outputs

| Result | Meaning | Action |
|--------|---------|--------|
| `PASS` | File conforms to all format rules; version heading not a duplicate | Continue to Step 6 |
| `FAIL: ...` | One or more format violations found | Fix each reported error; re-spawn to confirm before proceeding |

### Failure Modes

Do not advance to Step 6 with unresolved format errors. Only as the failure fallback (if the persona is not installed, or the subagent failed or returned a malformed result twice), run the validation script directly and report the failure and its reason to the user:

```bash
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md
```

This script exits non-zero if the heading is malformed or the version already exists in `CHANGELOG.md`.
