# Troubleshooting — `sdd-tasks`

Common failure modes when creating, populating, updating, or validating
`specs/phases/phase-<NN>/tasks.md`, with diagnostic steps and remediation actions.

---

## Contents

- [Failure Mode 1 — `tasks.md` Exceeds 1,000 Lines](#failure-mode-1--tasksmd-exceeds-1000-lines)
- [Failure Mode 2 — Circular Dependency Detected](#failure-mode-2--circular-dependency-detected)
- [Failure Mode 3 — Multiple Active Phases Found](#failure-mode-3--multiple-active-phases-found)
- [Failure Mode 4 — Target Phase `plan.md` Missing or Frozen](#failure-mode-4--target-phase-planmd-missing-or-frozen)
- [Failure Mode 5 — Task ID Collision with Existing Entries](#failure-mode-5--task-id-collision-with-existing-entries)
- [Failure Mode 6 — Index / Body Checkbox or `Task record` Drift](#failure-mode-6--index--body-checkbox-or-task-record-drift)
- [Failure Mode 7 — Missing Validation Command or Unowned Deliverable](#failure-mode-7--missing-validation-command-or-unowned-deliverable)

---

## Failure Mode 1 — `tasks.md` Exceeds 1,000 Lines

**Symptom:** `wc -l specs/phases/phase-<NN>/tasks.md` returns `> 1000` (for `NN >= 32`), or
Validate reports `❌ FAIL [VR-TASKS-13]`.

**Remediation:**

| Root cause | Action |
|-----------|--------|
| Verbose steps, comments, or micro-tasks | Condense prose, tighten validation snippets, merge cohesive same-directory micro-tasks, keep `**Task record:**` to one line, and aim for `<= 850` lines to preserve headroom. |
| Phase scope is genuinely too large | **Do not waive the cap.** Pause and call `ask_followup_question` proposing a split into `phase-<NN>` and `phase-<NN+1>` via `sdd-plan` (see [Split-Phase Guidance](schema-and-validation.md#split-phase-guidance)). |
| Historical phase (`phase-01`..`phase-31`) flagged | Grandfathered and immutable — never trim historical frozen phase files. Skip `VR-TASKS-13` for `NN < 32`. |

---

## Failure Mode 2 — Circular Dependency Detected

**Symptom:** Leveled-BFS emits fewer tasks than exist in the phase and halts with
`Circular dependency detected`.

**Diagnostic steps:**

1. List all unemitted tasks (`in_degree > 0`) and draw their directed edges.
2. Follow `deps[T]` edges until a task ID repeats to expose the exact cycle loop.
3. Check whether each edge comes from one of the three valid sources (explicit plan
   dependency, inferred file dependency, or same-workstream sequential ordering).

**Remediation:** Remove unsupported inferred edges or ambiguous "do together" links. If the
cycle originates in `specs/phases/phase-<NN>/plan.md`, halt and ask the user via
`ask_followup_question` to fix the plan (e.g. extract a shared Tier-0 task) before re-running
`sdd-tasks`.

---

## Failure Mode 3 — Multiple Active Phases Found

**Symptom:** Step 2 status scan returns two or more `specs/phases/phase-*/tasks.md` (or
`plan.md`) files marked `Status: 🔵 Active` or `Status: 🔵 In Progress`.

**Diagnostic command:**

```bash
grep -rnE "^\*\*Status:\*\*.*(🔵 Active|🔵 In Progress)" specs/phases/phase-*/{plan,tasks}.md 2>/dev/null || true
```

**Remediation:** Halt immediately and ask the user via `ask_followup_question` which phase
to target. Recommend running `sdd-rotate-phase` to freeze any completed phase left marked
`🔵 Active`.

---

## Failure Mode 4 — Target Phase `plan.md` Missing or Frozen

**Symptom:** `Create / Populate` cannot find `specs/phases/phase-<NN>/plan.md`, or `Update`
targets a file marked `Status: 🔒 Frozen` (or historical `phase-01`..`phase-31`).

**Remediation:**

- **Missing `plan.md`:** Stop and recommend running `sdd-plan` (`Plan-Next-Phase` or `Create`)
  before generating `tasks.md`. Never hallucinate tasks without a plan.
- **Frozen phase:** Refuse to edit. Offer via `ask_followup_question` to add follow-up work
  to the active phase (or plan a new phase). Only proceed on explicit maintainer approval for
  a controlled historical correction.

---

## Failure Mode 5 — Task ID Collision with Existing Entries

**Symptom:** Populating new tasks produces a `T<N>-XX` ID that already exists in
`specs/phases/phase-<NN>/tasks.md`.

**Remediation:**

- **Same deliverable (re-run):** Present a diff via `ask_followup_question` to overwrite,
  merge, or skip.
- **Different deliverable:** Resume numbering from `max(existing ID) + 1` across the entire
  phase. Never renumber existing IDs already referenced by other tasks' `Dependencies`.

---

## Failure Mode 6 — Index / Body Checkbox or `Task record` Drift

**Symptom:** Validate fails `VR-TASKS-09` (Task Index `Done` cell differs from body checkbox)
or `VR-TASKS-10` (a task marked `[x]` lacks a `**Task record:**` line below `**Gate:**`).

**Diagnostic command:**

```bash
grep -nE "^### T[0-9]+-[0-9]+|^- \[[ x]\] \*\*Complete\*\*|^\*\*Task record:\*\*" specs/phases/phase-<NN>/tasks.md
```

**Remediation:** Never flip a checkbox without verified evidence. If verification actually
ran, present a targeted diff via `ask_followup_question` adding the missing `**Task record:**`
line and syncing both checkboxes. If verification was not run, revert `[x]` back to `[ ]`
until `**Validation:**` passes.

---

## Failure Mode 7 — Missing Validation Command or Unowned Deliverable

**Symptom:** A plan deliverable has no `#### Workstream` heading or lacks a shell-checkable
`EC-<NN>-*` criterion.

**Remediation:**

- **No workstream:** Use a single `## Tasks` section rather than inventing workstream labels,
  or confirm the assignment via `ask_followup_question`.
- **No exit criterion:** Add a minimal runnable check (e.g. `test -f <path>`) with a note
  flagging the plan gap. Reserve `# Manual: <reason>` strictly for subjective approvals such
  as human design sign-off.
