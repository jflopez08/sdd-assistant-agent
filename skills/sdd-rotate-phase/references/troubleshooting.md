# Troubleshooting Guide

Diagnostics and remediation for common `sdd-rotate-phase` failures during freeze-in-place
rotation. Each entry lists symptoms, likely cause, safe remediation, and a verification check.

---

## Contents

- [1 — Phase Already Frozen or `notes.md` Already Exists](#1--phase-already-frozen-or-notesmd-already-exists)
- [2 — Multiple Active Phases or Legacy Root Layout](#2--multiple-active-phases-or-legacy-root-layout)
- [3 — Incomplete Tasks in `tasks.md`](#3--incomplete-tasks-in-tasksmd)
- [4 — Pending or Failing Gates in `validation.md`](#4--pending-or-failing-gates-in-validationmd)
- [5 — Active or New Phase Spec Exceeds 1,000 Lines](#5--active-or-new-phase-spec-exceeds-1000-lines)
- [6 — Living Docs (`specs/plan.md`, `specs/phases/README.md`) Not Updated](#6--living-docs-specsplanmd-specsphasesreadmemd-not-updated)
- [7 — `VERSION` or Tag Mismatch on a Release Phase](#7--version-or-tag-mismatch-on-a-release-phase)
- [Quick Reference Table](#quick-reference-table)
- [General Debugging Tips](#general-debugging-tips)

---

## 1 — Phase Already Frozen or `notes.md` Already Exists

### Symptoms
- Step 1 halts reporting `Status: 🔒 Frozen` on one or more files in
  `specs/phases/phase-<NN>/`, or reporting that `specs/phases/phase-<NN>/notes.md` already
  exists.

### Likely Cause
- The phase was already closed in an earlier run.
- A prior closeout was interrupted after freezing headers or writing `notes.md`, before living
  docs were updated.

### Safe Remediation
1. Inspect `specs/phases/phase-<NN>/{plan,tasks,validation,notes}.md`, `specs/plan.md`, and
   `specs/phases/README.md` to confirm whether closeout finished.
2. Call `ask_followup_question` before modifying anything:
   - If closeout already completed, stop and do not overwrite historical records.
   - If only living-doc updates (Step 6) were skipped, finish Step 6 only.
   - Do **not** delete `specs/phases/phase-<NN>/` — the directory is permanent.

### Verification Check
```bash
PHASE=XX
grep -H "Status:" "specs/phases/phase-${PHASE}/plan.md" \
  "specs/phases/phase-${PHASE}/tasks.md" \
  "specs/phases/phase-${PHASE}/validation.md"
test -s "specs/phases/phase-${PHASE}/notes.md" && echo "OK: notes.md exists"
```

---

## 2 — Multiple Active Phases or Legacy Root Layout

### Symptoms
- Resolution Step 2 finds more than one `specs/phases/phase-*/` directory marked
  `Status: 🔵 Active` or `🔵 In Progress`.
- Or Step 3 finds no active phase directory and detects root `specs/tasks.md` /
  `specs/validation.md`.

### Likely Cause
- An overlapping phase was scaffolded as `🔵 Active` instead of `🔲 Planned`.
- Or the repository has not yet migrated from the pre-Phase-32 root layout.

### Safe Remediation
1. **Multiple active phases:** Call `ask_followup_question` to confirm which phase to close
   (or re-run with `--phase <NN>`). Set any future phase back to `Status: 🔲 Planned`.
2. **Legacy root layout:** Do **not** silently copy-and-wipe root files. Ask the user via
   `ask_followup_question` to approve migrating to permanent `specs/phases/phase-<NN>/` paths
   first.

### Verification Check
```bash
grep -rnE "^\*\*Status:\*\*.*(🔵 Active|🔵 In Progress)" specs/phases/phase-*/tasks.md
```

---

## 3 — Incomplete Tasks in `tasks.md`

### Symptoms
- Step 2 finds `[ ]` or `[-]` tasks in `specs/phases/phase-<NN>/tasks.md`.
- Task Index checkboxes and `### T<N>-XX` body checkboxes disagree.

### Likely Cause
- Work is still unfinished, a completed task checkbox was missed, or a task was descoped
  without recording the decision.

### Safe Remediation
1. List all incomplete task IDs:
   ```bash
   grep -nE "\[ \]|\[-\]" specs/phases/phase-<NN>/tasks.md
   ```
2. Complete unfinished work with `task-implement` and mark `[x]` only with verified evidence.
3. For explicitly descoped or carried-over tasks, record the decision in `specs/decisions.md`
   and document it in `notes.md` §5 and §7 — never fake `[x]`.

### Verification Check
```bash
grep -E "^\| T[0-9]+-" specs/phases/phase-<NN>/tasks.md | grep -vc "\[x\]"
# Expected: 0 (or confirmed descopes documented)
```

---

## 4 — Pending or Failing Gates in `validation.md`

### Symptoms
- The bracket-form gate count returns a non-zero number of pending/failing rows.
- A self-quoting gate check (e.g., referencing `"✅ PASS"`) reports misleading counts when
  plain `"✅ PASS"` grep is used.

### Likely Cause
- Pre-tag or release gates have not yet been verified and recorded with dated evidence.
- Or plain `"✅ PASS"` was used instead of bracket form `"✅ PAS[S]"`.

### Safe Remediation
1. Always count with the bracket form:
   ```bash
   grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -vc "✅ PAS[S]"
   ```
2. List pending gate IDs, run their verification commands, and record dated `re-run` / `cited`
   evidence via `sdd-validation` before retrying rotation.

### Verification Check
```bash
grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -vc "✅ PAS[S]"
# Expected: 0
```

---

## 5 — Active or New Phase Spec Exceeds 1,000 Lines

### Symptoms
- `wc -l specs/phases/phase-<NN>/plan.md` or `tasks.md` reports `> 1000` for an active or new phase (frozen legacy phases exempt).

### Likely Cause
- Verbose prose, duplicated verification scripts, or oversized phase scope violated `D-24`.

### Safe Remediation
1. Tighten redundant prose and move long reference material to concise links via `sdd-plan`
   or `sdd-tasks`, or split remaining work into a follow-on phase.
2. Phases `01`–`31` are grandfathered and exempt from this check.

### Verification Check
```bash
wc -l specs/phases/phase-<NN>/plan.md specs/phases/phase-<NN>/tasks.md
# Expected: both <= 1000 for NN >= 32
```

---

## 6 — Living Docs (`specs/plan.md`, `specs/phases/README.md`) Not Updated

### Symptoms
- `specs/plan.md` Roadmap Overview still shows Phase `<NN>` as `🔵 In Progress` / `🔵 Active`.
- `specs/phases/README.md` is missing the Phase `<NN>` table row or Frozen Snapshots entry.
- Completed phase details were accidentally deleted from root `specs/plan.md`.

### Likely Cause
- Step 6 was skipped, or an outdated copy-and-trim habit was followed.

### Safe Remediation
1. Update **only** the Phase `<NN>` row in `specs/plan.md` to `✅ Complete` (preserve its link
   to `phases/phase-<NN>/plan.md`, all architecture sections, and all other rows).
2. Add the Phase History row and Frozen Snapshots entry in `specs/phases/README.md`.
3. Never trim root `specs/plan.md` during active/new phase freeze-in-place rotation.

### Verification Check
```bash
PHASE_NUM=32  # unpadded for plan.md row, zero-padded for path
grep -E "\| Phase ${PHASE_NUM} \|.*✅ Complete" specs/plan.md && echo "OK: plan.md"
grep -q "specs/phases/phase-${PHASE_NUM}/" specs/phases/README.md && echo "OK: README.md"
```

---

## 7 — `VERSION` or Tag Mismatch on a Release Phase

### Symptoms
- `specs/plan.md` assigns a target release version (e.g., `v1.26.0`), but `VERSION` differs
  or the annotated git tag is missing.

### Likely Cause
- Release preparation or publication (`release-prepare` / `release-publish`) has not finished
  yet.

### Safe Remediation
1. Confirm whether this phase is supposed to ship a release tag.
2. If yes, complete `release-prepare` and `release-publish` (with required user gates) and
   close post-release gates before freezing the phase.
3. If no tag is intended for this phase, record `Complete — Internal (no release tag)` in
   `notes.md`.

### Verification Check
```bash
cat VERSION
git tag -l "v$(cat VERSION)"
```

---

## Quick Reference Table

| # | Failure Mode | Key Symptom | Primary Fix |
|---|--------------|-------------|-------------|
| 1 | Already frozen / `notes.md` exists | `Status: 🔒 Frozen` or existing `notes.md` | Inspect state; ask before touching anything |
| 2 | Multiple active phases / legacy root | >1 `🔵 Active` match or root `specs/tasks.md` | Use `--phase <NN>` or approve migration |
| 3 | Incomplete tasks | `[ ]` / `[-]` in `tasks.md` | Finish via `task-implement` or record descope |
| 4 | Pending/failing gates | Bracket grep count > 0 | Verify gates via `sdd-validation` first |
| 5 | Active/new phase `> 1,000` lines | `wc -l` > 1000 | Tighten or split via `sdd-plan` / `sdd-tasks` |
| 6 | Living docs stale | Roadmap still `🔵 In Progress` | Update `specs/plan.md` row & `specs/phases/README.md` |
| 7 | `VERSION` / tag mismatch | `VERSION` ≠ target or tag missing | Finish `release-publish` before freezing |

---

## General Debugging Tips

### Inspect Phase Directory & Status Headers
```bash
PHASE=XX
ls -la "specs/phases/phase-${PHASE}/"
grep -Hn "Status:" "specs/phases/phase-${PHASE}/"*.md
```

### Confirm Zero Root Stubs Were Created
```bash
test ! -f specs/tasks.md && test ! -f specs/validation.md \
  && echo "OK: no root stubs" || echo "FAIL: root stub exists"
```

### Run Full SDD Readiness Audit
Invoke `sdd-status` on the target phase (`--phase <NN>`) to inspect cross-doc traceability,
`VR-*` structural findings, line counts, and gate totals before retrying rotation.
