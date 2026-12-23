# Troubleshooting — `sdd-docs`

Common failure modes encountered when working with the `sdd-docs` skill, with diagnostic steps
and remediation actions for each.

---

## Contents

- [Failure Mode 1 — Missing `specs/` Folder](#failure-mode-1--missing-specs-folder)
- [Failure Mode 2 — `constitution.md` Not Found](#failure-mode-2--constitutionmd-not-found)
- [Failure Mode 3 — Circular Task Dependency Detected](#failure-mode-3--circular-task-dependency-detected)
- [Failure Mode 4 — `plan.md` Phase Section Incomplete](#failure-mode-4--planmd-phase-section-incomplete)
- [Failure Mode 5 — Rotation Attempted Before Snapshot](#failure-mode-5--rotation-attempted-before-snapshot)
- [See Also](#see-also)

---

## Failure Mode 1 — Missing `specs/` Folder

**Symptom**

Running any `sdd-docs` command (e.g., phase rotation, plan update, task generation) fails with
a file-not-found error, or the skill reports it cannot locate `specs/plan.md`, `specs/tasks.md`,
or similar files.

**Diagnosis**

1. Check whether the `specs/` folder exists at the project root:
   ```bash
   ls specs/
   ```
2. Confirm the working directory is the project root, not a subdirectory:
   ```bash
   pwd
   ```
3. Check for a misnamed folder (e.g., `spec/`, `Specs/`, `.specs/`):
   ```bash
   ls -d */ | grep -i spec
   ```

**Remediation**

- If the folder is simply absent, initialise the project first using the `sdd-docs` skill's
  init workflow. The skill will create the required folder structure.
- If the folder exists under a different name, rename it:
  ```bash
  mv spec specs
  ```
- If the working directory is wrong, `cd` to the project root and re-run the command.

---

## Failure Mode 2 — `constitution.md` Not Found

**Symptom**

The skill stops and reports it cannot read `specs/constitution.md`, or validation checks that
require the constitution fail with a missing-file error.

**Diagnosis**

1. Confirm the file is present:
   ```bash
   ls specs/constitution.md
   ```
2. Check for the file under an alternate path or name:
   ```bash
   find . -name "constitution*" -not -path "./.git/*"
   ```
3. Check git history to determine whether the file was accidentally deleted:
   ```bash
   git log --oneline -- specs/constitution.md
   ```

**Remediation**

- If the file was never created: use the `sdd-docs` skill to re-generate a default
  `constitution.md` for the project. Commit it before proceeding.
- If the file was accidentally deleted: restore it from git history:
  ```bash
  git checkout <commit-sha> -- specs/constitution.md
  ```
- If it was intentionally renamed or moved: update all skill references accordingly and
  add a note to `specs/decisions.md` recording the divergence.

---

## Failure Mode 3 — Circular Task Dependency Detected

**Symptom**

The skill reports a circular dependency error when validating or ordering tasks, such as:
> "Circular dependency detected: T-03 → T-05 → T-03"

**Diagnosis**

1. Open `specs/tasks.md` and locate the **Dependencies** fields for the tasks named in
   the error.
2. Draw the dependency chain on paper or in a scratch file, following each task's declared
   dependencies until you either reach a Tier-0 task (no deps) or loop back to an earlier task.
3. Confirm the cycle by tracing in reverse — if following deps eventually returns to the
   starting task, the cycle is confirmed.

**Remediation**

- Break the cycle by identifying which dependency edge is incorrect or unnecessary.
  Common causes:
  - A task mistakenly lists a later task as a dependency instead of an earlier one.
  - Two tasks both depend on each other when only one direction is needed.
- Remove the offending dependency from one of the tasks.
- If the tasks genuinely need outputs from each other, split the shared work into a new
  Tier-0 task and make both original tasks depend on that instead.
- After fixing, re-validate task ordering using the guidance in
  [`task-ordering-guide.md`](task-ordering-guide.md).

---

## Failure Mode 4 — `plan.md` Phase Section Incomplete

**Symptom**

Phase rotation fails or the skill warns that the current phase section in `specs/plan.md` is
missing required fields, such as:
> "Phase section incomplete: missing 'Goal' or 'Success Criteria'"

**Diagnosis**

1. Open `specs/plan.md` and locate the section for the current phase (e.g., `## Phase 19`).
2. Check that all required sub-sections are present and non-empty:
   - `### Goal`
   - `### Success Criteria`
   - `### Tasks` (or a reference to `specs/tasks.md`)
   - `### Deliverables`
3. Look for placeholder text such as `<!-- TODO -->` or `TBD` left from a prior draft.

**Remediation**

- Fill in the missing or placeholder sub-sections before retrying rotation.
- If the phase section was accidentally deleted: check git history:
  ```bash
  git log --oneline -- specs/plan.md
  git diff <commit-sha> -- specs/plan.md
  ```
  Restore the missing content from the appropriate commit.
- If the file structure has diverged from the expected schema: refer to
  [`doc-conventions.md`](doc-conventions.md) for the canonical `plan.md` structure and
  update accordingly.

---

## Failure Mode 5 — Rotation Attempted Before Snapshot

**Symptom**

Phase rotation is rejected with a message indicating no snapshot exists for the current phase:
> "Cannot rotate: phase snapshot not found at specs/phases/phase-XX/"

**Diagnosis**

1. Check whether the snapshot folder exists:
   ```bash
   ls specs/phases/
   ```
2. Confirm the expected phase folder is present (e.g., `phase-19/`):
   ```bash
   ls specs/phases/phase-19/
   ```
3. Verify the snapshot contains the required frozen files:
   - `plan.md`
   - `tasks.md`
   - `validation.md`
   - `notes.md` (optional but expected)

**Remediation**

- If the snapshot folder is missing entirely: do **not** rotate first. Run the snapshot step
  using the `sdd-rotate-phase` skill to create the snapshot, then retry rotation.
- If the folder exists but is incomplete: add the missing files by copying the current live
  versions, then commit:
  ```bash
  cp specs/plan.md specs/phases/phase-19/plan.md
  cp specs/tasks.md specs/phases/phase-19/tasks.md
  cp specs/validation.md specs/phases/phase-19/validation.md
  git add specs/phases/phase-19/
  git commit -m "chore: complete phase-19 snapshot before rotation"
  ```
- After the snapshot is confirmed complete, re-run the rotation command.

---

## See Also

- [`doc-conventions.md`](doc-conventions.md) — canonical folder layout and file schemas
- [`task-ordering-guide.md`](task-ordering-guide.md) — dependency ordering rules and tier model
- [`testing-workflow.md`](testing-workflow.md) — how to run and interpret validation checks
