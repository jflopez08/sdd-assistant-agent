# Troubleshooting Guide

Diagnostics and remediation for common `sdd-rotate-phase` failures. Each entry includes observable
symptoms, likely cause, safe remediation, and a verification check.

---

## Contents

- [1 — Snapshot Folder Already Exists](#1--snapshot-folder-already-exists)
- [2 — Root `tasks.md` Not Yet Completed](#2--root-tasksmd-not-yet-completed)
- [3 — Exit Criteria Unchecked Before Rotation](#3--exit-criteria-unchecked-before-rotation)
- [4 — `plan.md` Phase Status Not Updated](#4--planmd-phase-status-not-updated)
- [5 — `VERSION` File Not Incremented](#5--version-file-not-incremented)
- [6 — Root `plan.md` Not Trimmed (Completed Detail Section Still Present)](#6--root-planmd-not-trimmed-completed-detail-section-still-present)
- [Quick Reference Table](#quick-reference-table)
- [General Debugging Tips](#general-debugging-tips)

---

## 1 — Snapshot Folder Already Exists

### Symptoms
- `mkdir -p specs/phases/phase-XX` succeeds but subsequent file writes fail with "File exists"
- `specs/phases/phase-XX/` already contains `plan.md`, `tasks.md`, or `validation.md` from a prior
  incomplete rotation attempt
- Running the snapshot completeness check (Section 4 of `rotation-checklist.md`) shows `OK` for
  some files but the phase is not marked complete in `specs/plan.md`

### Likely Cause
A previous rotation was started but interrupted before completion — the snapshot directory was
created and partially populated, but the root files were never cleared and the rotation commit was
never made.

### Safe Remediation
1. **Verify the incomplete snapshot is not needed** — check `specs/plan.md` to confirm the phase
   is still marked `🔵 In Progress` (not `✅ Complete`).
2. **Remove the stale directory**:
   ```bash
   rm -rf specs/phases/phase-XX/
   ```
3. **Re-run the rotation** from the beginning (Snapshot Artifacts → Rotation Steps).

### Verification Check
```bash
test ! -d specs/phases/phase-XX && echo "PASS: No stale snapshot directory" || echo "FAIL: Stale directory exists"
```

---

## 2 — Root `tasks.md` Not Yet Completed

### Symptoms
- Attempting to rotate shows incomplete tasks (`[ ]` or `[-]`) in `specs/tasks.md`
- The rotation checklist Step 1 (Snapshot Artifacts) passes but Step 2 (Rotation Steps) feels
  premature
- `grep -c "\[x\]" specs/tasks.md` returns fewer matches than `grep -c "^- \[.\]" specs/tasks.md`

### Likely Cause
The user initiated rotation before all tasks in the current phase reached `[x]`. This can happen
when:
- A task was implicitly assumed complete but never marked
- Work was done but the checkbox wasn't updated
- A task was descoped but not explicitly documented as such

### Safe Remediation
1. **Audit incomplete tasks**:
   ```bash
   grep -n "\[ \]\|\[-\]" specs/tasks.md
   ```
2. **For each incomplete task, decide**:
   - **Complete it now** — do the work, mark `[x]`
   - **Descope explicitly** — change to `[ ]` and add a note in `specs/phases/phase-XX/notes.md`
     under "Carryover Items" explaining why
   - **Carry over** — keep as `[-]` with a progress note, add to next phase's `tasks.md`
3. **Do not rotate** until every task shows `[x]` or has an explicit carryover/descope decision
   recorded in `notes.md`.

### Verification Check
```bash
# No unchecked or in-progress tasks should remain without explicit carryover note
INCOMPLETE=$(grep -c "\[ \]\|\[-\]" specs/tasks.md)
if [ "$INCOMPLETE" -eq 0 ]; then
  echo "PASS: All tasks complete"
else
  echo "FAIL: $INCOMPLETE incomplete tasks — resolve before rotation"
fi
```

---

## 3 — Exit Criteria Unchecked Before Rotation

### Symptoms
- `specs/validation.md` contains unchecked acceptance criteria (`[ ]`) for the current phase
- Running the validation commands manually passes, but the checkboxes in `validation.md` are
  still empty
- The snapshot completeness check (Section 4 of `rotation-checklist.md`) shows `FAIL` for
  `validation.md` because it "contains the acceptance criteria that were active at phase close
  (not a blank template)"

### Likely Cause
The verification commands were run successfully but the results were not recorded in
`specs/validation.md`. The file still shows the pre-verification state.

### Safe Remediation
1. **Run each verification command** from `specs/validation.md` and confirm it passes.
2. **Update `specs/validation.md`** — change each `[ ]` to `[x]` for criteria that pass.
3. **Re-verify** by running the automated check:
   ```bash
   PHASE=XX
   for f in specs/phases/phase-${PHASE}/validation.md; do
     [ -s "$f" ] && echo "OK: $f" || echo "FAIL: $f"
   done
   ```

### Verification Check
```bash
# All validation criteria for current phase must be checked
UNCHECKED=$(grep -c "\[ \]" specs/validation.md)
if [ "$UNCHECKED" -eq 0 ]; then
  echo "PASS: All validation criteria checked"
else
  echo "FAIL: $UNCHECKED unchecked criteria — run verification and update validation.md"
fi
```

---

## 4 — `plan.md` Phase Status Not Updated

### Symptoms
- After rotation commit, `specs/plan.md` still shows the phase as `🔵 In Progress` in the
  Roadmap Overview table
- `specs/phases/README.md` was not updated with the completed phase row
- `grep "🔵 In Progress" specs/plan.md` returns the just-rotated phase

### Likely Cause
The rotation steps (Section 2 of `rotation-checklist.md`) were executed out of order or skipped:
- The snapshot was created but the root `plan.md` status row was never updated
- The phase detail section was not annotated with a completion note
- `specs/phases/README.md` append was omitted

### Safe Remediation
1. **Update the Roadmap Overview table** in `specs/plan.md` — change the phase status from
   `🔵 In Progress` to `✅ Complete` and add the completion date.
2. **Annotate the phase detail section** — add a completion note after the `### Phase XX —`
   heading:
   ```markdown
   ### Phase XX — <Name> ✅ Complete (YYYY-MM-DD)
   ```
3. **Append to `specs/phases/README.md`**:
   ```markdown
   | Phase XX | YYYY-MM-DD | <summary of deliverables> |
   ```
4. **Verify** the status change is reflected.

### Verification Check
```bash
# Phase must show as Complete in Roadmap Overview
PHASE_NUM=XX  # zero-padded, e.g. 24
if grep -q "| Phase ${PHASE_NUM} |.*✅ Complete" specs/plan.md; then
  echo "PASS: Phase status updated to Complete"
else
  echo "FAIL: Phase status not updated in plan.md"
fi

# Phase detail section must have completion annotation
if grep -q "^### Phase ${PHASE_NUM} —.*✅ Complete" specs/plan.md; then
  echo "PASS: Phase detail annotated"
else
  echo "FAIL: Phase detail missing completion annotation"
fi

# README must have the phase row
if grep -q "| Phase ${PHASE_NUM} |" specs/phases/README.md; then
  echo "PASS: README updated"
else
  echo "FAIL: README missing phase row"
fi
```

---

## 5 — `VERSION` File Not Incremented

### Symptoms
- `specs/plan.md` Roadmap Overview specifies a version for the phase (e.g. `v1.2.0`)
- After rotation, `cat VERSION` (or `cat specs/VERSION`) shows the old version
- The git tag `v<new-version>` was not created or pushed
- Downstream consumers report version mismatch

### Likely Cause
The version bump step was skipped during rotation. This happens when:
- The phase specifies a version in `plan.md` but the rotation workflow didn't execute the tag
  steps (Pattern 3 in `phase-rotation-patterns.md`)
- The `VERSION` file update was separated from the rotation commit
- A manual version bump was done but not committed as part of the rotation

### Safe Remediation
1. **Read the target version** from `specs/plan.md` Roadmap Overview for the completed phase.
2. **Update the `VERSION` file**:
   ```bash
   echo "v1.2.0" > VERSION  # replace with actual version from plan.md
   ```
3. **Stage and commit** the version change as part of the rotation commit (or as a follow-up
   commit if rotation is already pushed).
4. **Create and push the annotated tag** (if this is a tagged phase):
   ```bash
   git tag -a v1.2.0 -m "Phase XX complete — v1.2.0"
   git push origin v1.2.0
   ```

### Verification Check
```bash
# VERSION file matches plan.md for completed phase
TARGET_VERSION=$(grep "| Phase XX |" specs/plan.md | sed -n 's/.*| \(v[0-9.]*\) |.*/\1/p')
CURRENT_VERSION=$(cat VERSION 2>/dev/null || echo "missing")
if [ "$TARGET_VERSION" = "$CURRENT_VERSION" ]; then
  echo "PASS: VERSION matches plan.md ($CURRENT_VERSION)"
else
  echo "FAIL: VERSION ($CURRENT_VERSION) != plan.md ($TARGET_VERSION)"
fi

# Tag exists if phase specifies a version
if [ -n "$TARGET_VERSION" ] && [ "$TARGET_VERSION" != "—" ]; then
  git rev-parse "$TARGET_VERSION" >/dev/null 2>&1 && echo "PASS: Tag exists" || echo "FAIL: Tag missing"
fi
```

---

## 6 — Root `plan.md` Not Trimmed (Completed Detail Section Still Present)

### Symptoms
- After rotation, `grep "^### Phase" specs/plan.md` still shows the detail section for the
  just-completed phase
- The idempotency check in Section 6 of `rotation-checklist.md` fails:
  ```bash
  grep -n "^### Phase" specs/plan.md
  ```
  Output includes the completed phase's `### Phase XX —` block
- Snapshot `specs/phases/phase-XX/plan.md` correctly contains only the completed phase detail,
  but root `specs/plan.md` still has it too (duplication)

### Likely Cause
The root plan trimming step (Section 6 of `rotation-checklist.md`, Step 2 of the rotation) was
not executed. The snapshot was composed correctly (Section 5), but the root file was not
cleaned up afterward.

### Safe Remediation
1. **Identify completed phases** in the Roadmap Overview table (all `✅ Complete` rows).
2. **Remove each completed phase's detail section** from root `specs/plan.md` — delete from
   `### Phase XX —` heading up to (but not including) the next `### Phase` heading or end of
   file.
3. **Preserve**:
   - Roadmap Overview table (all rows)
   - Phase Dependencies (all entries)
   - Architecture, Data Model, Interfaces, Failure Modes, Security, Observability, Risks
     sections (verbatim)
   - Detail sections for `🔲 Planned` and `🔵 In Progress` phases only
4. **Verify** with the idempotency check.

### Verification Check
```bash
# No ✅ Complete phase should have a detail section in root plan
FAIL=0
while IFS= read -r line; do
  PHASE_NUM=$(echo "$line" | sed -n 's/.*| Phase \([0-9]*\) |.*✅ Complete.*/\1/p')
  if [ -n "$PHASE_NUM" ]; then
    # Zero-pad for grep
    PHASE_PAD=$(printf "%02d" "$PHASE_NUM")
    if grep -q "^### Phase ${PHASE_PAD} —" specs/plan.md; then
      echo "FAIL: Completed phase ${PHASE_PAD} detail still present in root plan.md"
      FAIL=1
    fi
  fi
done < <(grep "✅ Complete" specs/plan.md)

if [ "$FAIL" -eq 0 ]; then
  echo "PASS: All completed phase details trimmed from root plan.md"
fi
```

---

## Quick Reference Table

| # | Failure Mode | Key Symptom | Primary Fix |
|---|--------------|-------------|-------------|
| 1 | Snapshot folder already exists | Stale `specs/phases/phase-XX/` directory | `rm -rf specs/phases/phase-XX/` and restart |
| 2 | Root `tasks.md` not completed | Unchecked tasks in `tasks.md` | Complete, descope, or carryover each task |
| 3 | Exit criteria unchecked | `[ ]` in `validation.md` | Run verification, update checkboxes to `[x]` |
| 4 | `plan.md` phase status not updated | Phase still `🔵 In Progress` | Update table, annotate detail, append README |
| 5 | `VERSION` file not incremented | `VERSION` ≠ `plan.md` version | Update `VERSION`, commit, tag if applicable |
| 6 | Root `plan.md` not trimmed | Completed phase detail still in root | Remove `### Phase XX —` blocks for ✅ phases |

---

## General Debugging Tips

### Run the Full Validation Suite
```bash
# From the project root
python3 sdd-rotate-phase/scripts/validate_skill.py
```

### Check All Validation Gates
```bash
# Each gate in specs/validation.md has a verification command
# Run them all to see which pass/fail
bash -c "$(grep -o '`[^`]*' specs/validation.md | sed 's/`//g' | paste -sd ' && ' -)"
```

### Inspect the Snapshot
```bash
PHASE=XX
ls -la specs/phases/phase-${PHASE}/
cat specs/phases/phase-${PHASE}/plan.md
cat specs/phases/phase-${PHASE}/tasks.md
cat specs/phases/phase-${PHASE}/validation.md
cat specs/phases/phase-${PHASE}/notes.md
```

### Verify Git State
```bash
git status
git log --oneline -5
git branch -v
```