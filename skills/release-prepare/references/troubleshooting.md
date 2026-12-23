# Troubleshooting — `release-prepare`

Common failure modes encountered when detecting project type, proposing a version bump,
drafting `release-notes/RELEASE_NOTES.md`, and validating it through `release-prepare`, with
diagnostic steps and remediation actions for each.

---

## Contents

- [Failure Mode 1 — `release-changelog-validator` Persona Missing or Fails Validation](#failure-mode-1--release-changelog-validator-persona-missing-or-fails-validation)
- [Failure Mode 2 — Duplicate or Malformed Version Heading in `RELEASE_NOTES.md`](#failure-mode-2--duplicate-or-malformed-version-heading-in-release_notesmd)
- [Failure Mode 3 — `VERSION` File Diverges From Latest Git Tag](#failure-mode-3--version-file-diverges-from-latest-git-tag)
- [Failure Mode 4 — Conflicting or Ambiguous `PROJECT_TYPE` Signals](#failure-mode-4--conflicting-or-ambiguous-project_type-signals)
- [Failure Mode 5 — No Git Tags or Empty Commit Range Since Last Release](#failure-mode-5--no-git-tags-or-empty-commit-range-since-last-release)
- [See Also](#see-also)

---

## Failure Mode 1 — `release-changelog-validator` Persona Missing or Fails Validation

**Symptom**

Delegation fails because `release-changelog-validator.md` is not installed in `~/.bob/agents/`,
or the subagent returns a response that does not conform to `PASS` / `FAIL: ...` as specified in
[`subagent-guide.md`](subagent-guide.md).

**Diagnosis**

1. Verify whether the persona file is installed:
   ```bash
   ls -la "$HOME/.bob/agents/release-changelog-validator.md"
   ```
2. Check whether the validation script exists as the inline fallback:
   ```bash
   ls -la scripts/validate-changelog.sh
   ```

**Remediation**

- On a malformed response or failed validation, fix each reported issue in `release-notes/RELEASE_NOTES.md` and re-delegate **once**.
- If the persona is missing or the second delegation attempt fails, run the fallback inline:
  ```bash
  ./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md
  ```
  Tell the user that delegation did not complete along with the reason.
- Never make a third delegation attempt, and never advance to Step 6 with unresolved format errors.

---

## Failure Mode 2 — Duplicate or Malformed Version Heading in `RELEASE_NOTES.md`

**Symptom**

`release-changelog-validator` returns `FAIL` or `./scripts/validate-changelog.sh` exits non-zero
due to a preamble header (such as `# Changelog`), missing `v` prefix, non-ISO date, unknown
section heading, missing `---` separator, or a version that already exists in `CHANGELOG.md`.

**Diagnosis**

1. Inspect the top lines and section headings of `release-notes/RELEASE_NOTES.md`:
   ```bash
   head -n 25 release-notes/RELEASE_NOTES.md
   grep -n '^##' release-notes/RELEASE_NOTES.md
   ```
2. Check existing version headings in `CHANGELOG.md`:
   ```bash
   grep -n '^## \[v' CHANGELOG.md | head -n 10
   ```

**Remediation**

- Start `release-notes/RELEASE_NOTES.md` directly with `## [vX.Y.Z] - YYYY-MM-DD` (no preamble or `# Changelog` title).
- Use only the six allowed `### ` sections: `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`, omitting empty sections, and end with `---`.
- If the version already exists in `CHANGELOG.md`, return to Step 4 and confirm a higher SemVer version with the user via `ask_followup_question`.
- See [`changelog-format.md`](changelog-format.md) for the full checklist, then re-validate.

---

## Failure Mode 3 — `VERSION` File Diverges From Latest Git Tag

**Symptom**

Step 3 reports that `VERSION` (for example `1.9.0`) does not match the latest Git tag
(for example `v1.8.2`), or `package.json` / `pyproject.toml` carries a third conflicting version.

**Diagnosis**

1. Compare all local version sources:
   ```bash
   cat VERSION 2>/dev/null || echo "VERSION absent"
   git tag --sort=-version:refname | head -5
   git describe --tags --abbrev=0 2>/dev/null || echo "No tags"
   ```
2. For Node.js or Python projects, inspect manifest versions:
   ```bash
   grep -m1 '"version"' package.json 2>/dev/null || true
   grep -m1 '^version' pyproject.toml 2>/dev/null || true
   ```

**Remediation**

- Flag the discrepancy explicitly to the user via `ask_followup_question` before proposing a bump in Step 4.
- Never overwrite `VERSION` or update manifests until the user confirms the target release version.
- For `skill-repo` projects, run `./scripts/sync-skill-versions.sh` in Step 7 after updating `VERSION` so all `SKILL.md` metadata stays aligned.

---

## Failure Mode 4 — Conflicting or Ambiguous `PROJECT_TYPE` Signals

**Symptom**

Step 0 detects multiple manifest markers at the same priority level (for example both `go.mod`
and `package.json`, or a monorepo containing Python and Node.js packages).

**Diagnosis**

1. Inspect top-level detection markers:
   ```bash
   ls -1 go.mod package.json pyproject.toml setup.py setup.cfg VERSION 2>/dev/null || true
   find . -maxdepth 4 -name 'SKILL.md' -not -path './.git/*' | head -n 5
   ```

**Remediation**

- Do not guess when equal-priority signals conflict.
- Ask the user via `ask_followup_question` which `PROJECT_TYPE` governs this release, following [`project-detection.md`](project-detection.md).
- Record the confirmed choice and apply its matching version-source rule consistently through Steps 3–8.

---

## Failure Mode 5 — No Git Tags or Empty Commit Range Since Last Release

**Symptom**

`git log --oneline` returns empty output for the range since the latest tag, or
`git describe --tags --abbrev=0` fails with `fatal: No names found, cannot describe anything`.

**Diagnosis**

1. Check tag existence and recent commits:
   ```bash
   git tag --sort=-version:refname | head -10
   git log --oneline -n 15
   ```
2. Check whether tags exist only on the remote and have not been fetched locally:
   ```bash
   git ls-remote --tags origin | tail -n 10
   ```

**Remediation**

- If remote tags exist locally only because they were never fetched, inform the user and fetch tags (`git fetch --tags`) with confirmation before retrying Step 1.
- If the repository genuinely has no tags yet, derive release scope from `git log --oneline` and confirm the initial release version (such as `v0.1.0` or `v1.0.0`) with the user.
- If zero commits exist since the latest tag, stop and ask the user whether a release is actually needed.

---

## See Also

- [`companion-skills.md`](companion-skills.md) — skills to invoke alongside `release-prepare`
- [`file-output.md`](file-output.md) — output rules, overwrite guards, and redaction for `release-notes/RELEASE_NOTES.md`
- [`changelog-format.md`](changelog-format.md) — Keep a Changelog heading, section, and blank-line rules
- [`project-detection.md`](project-detection.md) — `PROJECT_TYPE` detection and version-source priority
- [`script-reference.md`](script-reference.md) — interfaces and exit codes for release scripts
- [`subagent-guide.md`](subagent-guide.md) — `release-changelog-validator` contract and fallback rules
