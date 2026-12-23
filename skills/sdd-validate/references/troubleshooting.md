# Troubleshooting — `sdd-validate`

Common failure modes encountered when running `sdd-validate`, with diagnostic steps and
remediation paths for each.

---

## Contents

- [Failure Mode 1 — `constitution.md` Not Found](#failure-mode-1--constitutionmd-not-found)
- [Failure Mode 2 — Unknown Document Type](#failure-mode-2--unknown-document-type)
- [Failure Mode 3 — Rule-Match False Positive](#failure-mode-3--rule-match-false-positive)
- [Failure Mode 4 — Partial `specs/` Folder (Missing Documents)](#failure-mode-4--partial-specs-folder-missing-documents)
- [Failure Mode 5 — Validation Run on a Snapshot Folder Instead of Root](#failure-mode-5--validation-run-on-a-snapshot-folder-instead-of-root)
- [See Also](#see-also)

---

## Failure Mode 1 — `constitution.md` Not Found

### Symptom

`sdd-validate` exits early with an error such as:

```
❌ FATAL: specs/constitution.md not found. Cannot proceed.
```

All subsequent rule checks are skipped.

### Diagnostic steps

1. Confirm the project root. The skill expects `specs/constitution.md` relative to the workspace
   root, not relative to any subfolder. Run:
   ```bash
   ls specs/constitution.md
   ```
2. Check whether the file exists under a different path (e.g. `docs/constitution.md` or
   `constitution.md` at the project root):
   ```bash
   find . -name "constitution.md" -not -path "*/node_modules/*"
   ```
3. Verify the filename casing — file systems on macOS are case-insensitive by default, but
   Linux (CI) is not. `Constitution.md` will fail on Linux.

### Remediation

| Root cause | Fix |
|------------|-----|
| File is missing entirely | Create `specs/constitution.md` using the project constitution template or by copying an existing one from a neighbouring project. |
| File is at the wrong path | Move it to `specs/constitution.md`. |
| File has wrong casing | Rename it (on Linux: `mv Constitution.md constitution.md`). |
| Running skill in a subdirectory | Re-run `sdd-validate` from the workspace root. |

---

## Failure Mode 2 — Unknown Document Type

### Symptom

`sdd-validate` reports a warning or skips a file with output such as:

```
⚠️ SKIP: specs/foo-bar.md — document type not recognised. No rules applied.
```

### Diagnostic steps

1. Check the filename against the list of recognised document types in
   [`validation-rules.md`](./validation-rules.md). Only the following filenames are covered by
   structural rules: `requirements.md`, `plan.md`, `tasks.md`, `validation.md`,
   `constitution.md`, `decisions.md`, `risk-register.md`, `spec-index.md`.
2. Confirm the file is in the `specs/` folder, not a subfolder (e.g. `specs/phases/`).
3. Check for typos in the filename: `requirments.md`, `plann.md`, etc.

### Remediation

| Root cause | Fix |
|------------|-----|
| Custom document that is intentionally non-standard | No action needed — `sdd-validate` only checks known types; custom files are skipped silently. |
| Misnamed file | Rename the file to the canonical name (e.g. `requirements.md`). |
| File placed in wrong folder | Move it to `specs/` at the project root. |
| New document type needed | Add the type to `validation-rules.md` and update the skill's rule table accordingly. |

---

## Failure Mode 3 — Rule-Match False Positive

### Symptom

A rule is reported as ❌ FAIL or ⚠️ WARN even though the required section appears to be
present in the document.

```
❌ VR-REQ-01 FAIL: "## Problem Statement" not found in specs/requirements.md
```

Yet the heading is clearly there when the file is opened.

### Diagnostic steps

1. Check the exact heading casing and whitespace. The skill performs a **case-insensitive
   substring match** on each line of the file. Look for:
   - Extra leading or trailing spaces around the `##` marker.
   - Smart/curly quotes instead of straight quotes if the section title contains them.
   - A non-breaking space (`\u00a0`) instead of a regular space after `##`.
   Inspect with:
   ```bash
   cat -A specs/requirements.md | grep -i "problem"
   ```
2. Check for HTML comment wrappers or front-matter fences that hide the heading from the
   line-by-line reader.
3. Verify the heading level. `sdd-validate` matches on `##` (H2); an H3 (`###`) or H1 (`#`)
   will not satisfy the rule unless the rule explicitly permits it.

### Remediation

| Root cause | Fix |
|------------|-----|
| Non-breaking space after `##` | Re-type the heading using a regular space. |
| Wrong heading level | Change `#` or `###` to `##`. |
| Heading inside an HTML comment block | Move the heading outside the comment. |
| Curly quotes in heading title | Replace with straight quotes. |

---

## Failure Mode 4 — Partial `specs/` Folder (Missing Documents)

### Symptom

`sdd-validate` reports multiple FAIL results across different documents because several
core files are absent:

```
❌ FATAL: specs/requirements.md not found.
❌ FATAL: specs/plan.md not found.
```

### Diagnostic steps

1. List the actual contents of `specs/`:
   ```bash
   ls -1 specs/
   ```
2. Compare against the required core document set:
   - `constitution.md` ← must always exist
   - `requirements.md`
   - `plan.md`
   - `tasks.md`
   - `validation.md`
3. Determine the project phase. Early-stage projects (before Phase 1 delivery) may legitimately
   not have all documents yet. Check `specs/plan.md` for the phase roadmap.
4. Check whether documents were accidentally deleted or never created:
   ```bash
   git log --oneline --diff-filter=D -- specs/
   ```

### Remediation

| Root cause | Fix |
|------------|-----|
| Project is pre-Phase 1 and documents haven't been created yet | Create the missing documents using the relevant SDD templates (`sdd-docs` skill). Only `constitution.md` is required at project start; others are created as the phase progresses. |
| Files were accidentally deleted | Restore from git: `git checkout HEAD -- specs/<filename>.md` |
| Files were moved out of `specs/` | Move them back; `sdd-validate` enforces the placement policy. |

---

## Failure Mode 5 — Validation Run on a Snapshot Folder Instead of Root

### Symptom

`sdd-validate` runs but reports unexpected failures — rules that should pass are failing,
or the document count is much lower than expected. On inspection, the skill is reading files
from a phase snapshot directory such as `specs/phases/phase-01/` instead of `specs/`:

```
⚠️ WARNING: Running against snapshot path specs/phases/phase-01/ — live documents may differ.
```

Or validation simply gives incorrect results with no warning, because the snapshot documents
are outdated.

### Diagnostic steps

1. Check the path that was passed to `sdd-validate` at invocation time. The skill should be
   invoked from the **project workspace root**, not from within a snapshot folder.
2. Confirm the working directory:
   ```bash
   pwd
   ```
3. Check whether a path argument was inadvertently passed pointing to a snapshot:
   - Correct: `sdd-validate` (no argument, runs against `specs/`)
   - Incorrect: `sdd-validate specs/phases/phase-02/`
4. Note that snapshot folders are **read-only audit artefacts** — they are created by
   `sdd-rotate-phase` and should never be the target of a live validation run.

### Remediation

| Root cause | Fix |
|------------|-----|
| Wrong path argument passed | Re-run `sdd-validate` from the workspace root with no path argument (or with `specs/` as the target). |
| Working directory is inside a snapshot folder | `cd` back to the project root and re-run. |
| Intentional validation of a historical snapshot | This is a legitimate use case for auditing, but be aware results reflect the state at snapshot time, not the current project state. Compare results against a fresh run from the root. |

---

## See Also

- [`validation-rules.md`](./validation-rules.md) — full normative rule listing with rule IDs and `constitution.md` references
- [`quick-reference.md`](./quick-reference.md) — per-document section checklists
- [`companion-skills.md`](./companion-skills.md) — related skills (`sdd-docs`, `sdd-rotate-phase`, `sdd-status`)
