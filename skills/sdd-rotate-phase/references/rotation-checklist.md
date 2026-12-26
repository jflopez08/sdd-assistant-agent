# Rotation Checklist

Step-by-step checklist for executing a **freeze-in-place** phase closeout under
`specs/constitution.md` §2.6. Work through each section in order and do not proceed to the
next section until the current one passes.

---

## Contents

- [Two-Stage Closeout Scope Matrix](#two-stage-closeout-scope-matrix)
- [1 — Readiness Check (`sdd-status`)](#1--readiness-check-sdd-status)
- [2 — Approval Gate](#2--approval-gate)
- [3 — Freeze Artifacts in Place](#3--freeze-artifacts-in-place)
- [4 — 7-Section `notes.md` Verification](#4--7-section-notesmd-verification)
- [5 — Living Document Updates and Invariants](#5--living-document-updates-and-invariants)
- [6 — Optional Next-Phase Scaffold](#6--optional-next-phase-scaffold)
- [7 — Post-Rotation Verification](#7--post-rotation-verification)
- [Quick-Reference Summary](#quick-reference-summary)

---

## Two-Stage Closeout Scope Matrix

| Checklist Section | `--stage phase-branch` | `--stage post-merge` | `--stage full` *(default)* |
|-------------------|:----------------------:|:--------------------:|:--------------------------:|
| 1 — Readiness Check | Run (must not be frozen) | Precondition check only (must be frozen + non-empty `notes.md`) | Run (must not be frozen) |
| 2 — Approval Gate | Required | Required | Required |
| 3 — Freeze Artifacts in Place | Run | Skip (already frozen) | Run |
| 4 — 7-Section `notes.md` | Write | Verify only | Write |
| 5 — Living Document Updates | **Skip (zero root edits)** | Run | Run |
| 6 — Optional Next-Phase Scaffold | Skip | Optional (`--scaffold-next`) | Optional (`--scaffold-next`) |
| 7 — Post-Rotation Verification | Phase-local + zero root edits | Living docs + no root stubs | All checks |

---

## 1 — Readiness Check (`sdd-status`)

Run read-only checks against the resolved `specs/phases/phase-<NN>/` directory before editing
any file:

- [ ] Target phase resolved deterministically (Step 1 explicit `--phase <NN>` / ID prefix,
  Step 1.5 `git branch --show-current` matching `^(feature/)?phase[-/]?0*([0-9]+)`, or Step 2
  single `Status: 🔵 Active` / `🔵 In Progress` match)
- [ ] All three phase files exist: `plan.md`, `tasks.md`, `validation.md`
- [ ] (`full` / `phase-branch`) Phase is not already `Status: 🔒 Frozen` and `notes.md` does
  not already exist
- [ ] (`post-merge`) Phase artifacts **are** already `Status: 🔒 Frozen`, `notes.md` exists
  and is non-empty (`test -s`) with all 7 required headings, and current branch is
  `<base-branch>`
- [ ] Every Task Index row and task block in `tasks.md` is `[x]` (zero `[ ]` or `[-]`, or
  explicit descope/carryover decision confirmed)
- [ ] Zero pending gates in `validation.md`:
  ```bash
  grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -vc "✅ PAS[S]"
  # Expected: 0
  ```
- [ ] For active and new phases (frozen legacy phases exempt; `D-24`), both `plan.md` and `tasks.md` are `<= 1,000` lines:
  ```bash
  wc -l specs/phases/phase-<NN>/plan.md specs/phases/phase-<NN>/tasks.md
  ```
- [ ] All `EC-<NN>-*` exit criteria in `plan.md` are satisfied
- [ ] `specs/risk-register.md` (if present) checked for `🔴 Open` risks linked to Phase `<NN>`
- [ ] If the phase carries a release tag, `VERSION` and the published tag/release match

---

## 2 — Approval Gate

- [ ] Concise rotation summary presented (phase directory, counts, line counts, files to
  freeze, `notes.md` creation, living-doc updates, optional `phase-<NN+1>/` scaffold, git plan)
- [ ] Explicit approval received via `ask_followup_question` before mutating any file

---

## 3 — Freeze Artifacts in Place

Flip status metadata **in place** — never move, copy, rename, or wipe phase files, and never
trim root `specs/plan.md`:

- [ ] `specs/phases/phase-<NN>/plan.md` — `Status: 🔵 Active` / `🔵 In Progress` →
  `Status: 🔒 Frozen`
- [ ] `specs/phases/phase-<NN>/tasks.md` — `Status: 🔵 Active` / `🔵 In Progress` →
  `Status: 🔒 Frozen`
- [ ] `specs/phases/phase-<NN>/validation.md` — active status → `Status: 🔒 Frozen` (final
  gate summary and evidence rows preserved intact)

---

## 4 — 7-Section `notes.md` Verification

- [ ] Current date retrieved with `date +%Y-%m-%d` (never guessed)
- [ ] `specs/phases/phase-<NN>/notes.md` authored from
  [`../templates/phase-notes.md`](../templates/phase-notes.md) matching
  `phase-file-examples/notes.md`
- [ ] Header includes `Phase`, `Snapshot Date`, `Status at Snapshot`, `Governing Decisions`
- [ ] All 7 required headings present (write `None.` if empty; never omit a heading):
  1. `## 1. Executive Summary`
  2. `## 2. Workstream Deliverables Summary`
  3. `## 3. Key Technical Achievements`
  4. `## 4. Lessons Learned`
  5. `## 5. Deviations from Initial Plan`
  6. `## 6. Risks`
  7. `## 7. Carryover and Next Steps`
- [ ] Zero HTML comment placeholders (`<!-- ... -->`) left in the final file

---

## 5 — Living Document Updates and Invariants

**Updated (targeted edits only):**

- [ ] `specs/plan.md` — Phase `<NN>` row in Roadmap Overview table updated to `✅ Complete`
  (architecture, dependencies, and all other rows untouched)
- [ ] `specs/phases/README.md` — Phase `<NN>` added to Phase History table and Frozen
  Snapshots section
- [ ] `CHANGELOG.md` — phase-completion entry prepended (unless already covered by a release
  entry for this phase)
- [ ] (When applicable) `specs/spec-index.md` — delivered capabilities promoted to `Implemented`
- [ ] (When applicable) `specs/risk-register.md` — mitigated `RSK-P<NN>-*` entries marked
  `🟢 Mitigated`

**Invariant files (never rotated, cleared, or wiped):**

| File | Rule |
|------|------|
| `specs/constitution.md` | Project-wide normative policy — never rotated |
| `specs/requirements.md` | Living requirements — never rotated |
| `specs/decisions.md` | Append-only ADR log — never rewritten |
| `specs/phases/phase-01/`..`phase-<NN-1>/` | Previously frozen historical phases — immutable |
| Root `specs/tasks.md` / `specs/validation.md` | Must **not** be created by rotation |

---

## 6 — Optional Next-Phase Scaffold

Perform **only** if the user requested `--scaffold-next` or approved scaffolding in Step 3:

- [ ] `specs/phases/phase-<NN+1>/plan.md`, `tasks.md`, and `validation.md` created with
  lightweight `Status: 🔲 Planned` headers only (no fabricated tasks or gates)
- [ ] Root `specs/tasks.md` and `specs/validation.md` **not** created
- [ ] User reminded to run `sdd-plan`, `sdd-tasks`, and `sdd-validation` to populate the new
  phase within `<= 1,000` lines

---

## 7 — Post-Rotation Verification

```bash
PHASE=XX  # zero-padded phase number (e.g. 32)

# All four files exist and are non-empty in the permanent phase directory
for f in plan.md tasks.md validation.md notes.md; do
  test -s "specs/phases/phase-${PHASE}/${f}" && echo "OK: ${f}" || echo "FAIL: ${f}"
done

# All three mutable artifacts show Frozen status
for f in plan.md tasks.md validation.md; do
  grep -q "🔒 Frozen" "specs/phases/phase-${PHASE}/${f}" \
    && echo "OK: frozen ${f}" || echo "FAIL: ${f} not marked Frozen"
done

# All 7 required headings exist in notes.md
for h in \
  "## 1. Executive Summary" \
  "## 2. Workstream Deliverables Summary" \
  "## 3. Key Technical Achievements" \
  "## 4. Lessons Learned" \
  "## 5. Deviations from Initial Plan" \
  "## 6. Risks" \
  "## 7. Carryover and Next Steps"; do
  grep -qF "$h" "specs/phases/phase-${PHASE}/notes.md" \
    && echo "OK: $h" || echo "FAIL: missing $h"
done

# No root tasks.md or validation.md stubs created
test ! -f specs/tasks.md && test ! -f specs/validation.md \
  && echo "OK: no root stubs" || echo "FAIL: root stub present"

# For --stage phase-branch ONLY: confirm zero shared root files modified
git diff --name-only -- \
  specs/plan.md specs/phases/README.md CHANGELOG.md \
  specs/spec-index.md specs/risk-register.md specs/decisions.md VERSION \
  | awk 'END { print (NR == 0 ? "OK: zero shared root files touched" : "FAIL: shared root files modified") }'
```

---

## Quick-Reference Summary

| Section | What it covers |
|---------|---------------|
| 1 — Readiness Check | `sdd-status` checks, `[x]` tasks, `"✅ PAS[S]"` gates, `<= 1,000` lines, risks |
| 2 — Approval Gate | Explicit `ask_followup_question` gate before mutations |
| 3 — Freeze Artifacts in Place | Flip status headers to `Status: 🔒 Frozen` without moving files |
| 4 — 7-Section `notes.md` Verification | Exact `phase-file-examples/notes.md` format and verified date |
| 5 — Living Document Updates and Invariants | Targeted living-doc edits and immutable files |
| 6 — Optional Next-Phase Scaffold | Optional `phase-<NN+1>/` headers and handoff |
| 7 — Post-Rotation Verification | Automated presence, freeze-status, heading, and no-root-stub checks |
