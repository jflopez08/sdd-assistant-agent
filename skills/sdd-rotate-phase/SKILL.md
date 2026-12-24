---
name: sdd-rotate-phase
description: Complete current phase, snapshot documentation, and prepare for next phase in a spec-driven development project. Use this skill whenever a SDD phase is finishing and you need to snapshot the executed tasks and validation, clear the root specs/ files for the next phase, and update the plan, changelog, and phase history. Also trigger for "/sdd-rotate-phase", "complete the current phase", "snapshot phase and start next phase", "rotate phase", or "finish phase and prepare phase N+1".
metadata:
  author: "Product Excellence Office"
  version: "1.25.0"
  display_name: Rotate Phase (SDD)
  short_description: Completes the current SDD phase, snapshots specs/ artifacts into phases/phase-XX/, and prepares for the next phase.
  iconName: renew
  example_prompts:
    - "/sdd-rotate-phase"
    - "Complete the current phase and start the next one"
    - "Rotate phase 01 of the SDD project"
    - "/sdd-rotate-phase 02"
    - "Snapshot phase 01 and prepare phase 02"
  user-invocable: true
  disable-model-invocation: false
---

# Rotate Phase (SDD)

Complete the current SDD phase, freeze its artifacts into `specs/phases/phase-XX/`, and
prepare `specs/tasks.md` and `specs/validation.md` for the next phase.

For common rotation scenarios (incomplete tasks, version tags, multi-workstream phases),
see [`references/phase-rotation-patterns.md`](references/phase-rotation-patterns.md).

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Phase Closeout — snapshots completed phase artifacts and rotates root `specs/` |
| Runs after | task-merge, sdd-validate, and (when releasing) release-publish |
| Runs before | sdd-plan-next-phase or sdd-populate-tasks |
| Inputs expected | Completed `specs/tasks.md`, verified `specs/validation.md`, and `specs/plan.md` |

## Operating Assumptions

- All SDD artifacts and snapshots live under `specs/` (never at project root).
- All rotation steps (snapshot writes, root-file updates, and Git operations) execute inline in the active context.
- Living documents (`requirements.md`, `constitution.md`, `decisions.md`, `risk-register.md`, `spec-index.md`) are never cleared.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| **All snapshot files and rotated spec files MUST be written inside `specs/` — never at the project root.** | Do not create `phases/phase-XX/`, `tasks.md`, or `validation.md` at the project root. |

### Mandatory File Placement

| Action | Required path | ❌ Never |
|--------|--------------|---------|
| Phase snapshot folder | `specs/phases/phase-XX/` | `phases/phase-XX/` at root |
| Frozen plan | `specs/phases/phase-XX/plan.md` | `phases/phase-XX/plan.md` at root |
| Frozen tasks | `specs/phases/phase-XX/tasks.md` | `phases/phase-XX/tasks.md` at root |
| Frozen validation | `specs/phases/phase-XX/validation.md` | `phases/phase-XX/validation.md` at root |
| Phase notes | `specs/phases/phase-XX/notes.md` | `phases/phase-XX/notes.md` at root |
| Phase history index | `specs/phases/README.md` | `phases/README.md` at root |
| Rotated tasks (next phase) | `specs/tasks.md` | `tasks.md` at project root |
| Rotated validation (next phase) | `specs/validation.md` | `validation.md` at project root |

Files legitimately outside `specs/` during rotation: `CHANGELOG.md` (root) and git commands.

---

## Step 0 — Determine Phase Numbers

1. Read `specs/tasks.md` (or `specs/plan.md`) to identify the current phase.
2. If the user passed a phase number (e.g. `/sdd-rotate-phase 02`), use that; otherwise infer
   from the phase heading.
3. Compute next phase: `current + 1`, zero-padded (e.g. `01` → `02`).

---

## Step 1 — Validate Phase Completion

1. Read `specs/tasks.md` — confirm every task is `[x]`. If any are `[ ]` or `[-]`, list them
   and ask the user to confirm intent before continuing.
   See [`references/phase-rotation-patterns.md`](references/phase-rotation-patterns.md) §2 for
   the incomplete-task decision tree.
2. Read `specs/validation.md` — confirm exit criteria and merge checklist are checked.
3. Read `specs/plan.md` — verify phase exit criteria are satisfied.
4. Check `specs/risk-register.md` (if present) — note any 🔴 Open risks.

---

## Step 2 — Update Progress Documents

1. **`CHANGELOG.md`** — prepend a new phase-completion entry:
   ```markdown
   ## [Phase XX Complete] - YYYY-MM-DD

   ### Phase XX Deliverables
   - <key deliverable>
   ```
   Insert after the file header, before the first existing `## [` entry.
   For drafting richer release notes, use `release-prepare`.

2. **`specs/plan.md`** — two sub-steps:
   - **2a. Mark complete:** Update the Roadmap Overview table row for Phase XX from
     `🔵 In Progress` to `✅ Complete` and add a completion note to the phase section.
   - **2b. Trim completed phase detail:** remove the completed phase detail section —
     the entire `## Phase XX — <Title>` through its Exit Criteria — for the phase that
     just completed, as well as any prior completed phases still present in root `specs/plan.md`.
     Keep the Roadmap Overview table (all phases), Phase Dependencies list, all Architecture
     and shared sections, and all detail sections for phases that are still `🔵 In Progress`
     or `🔲 Planned`. See the **Root plan.md Trimming Rule** section and
     [`references/plan-md-trimming-guide.md`](references/plan-md-trimming-guide.md) for the
     full ruleset and verification commands.

3. **`specs/phases/README.md`** (create if absent) — append a row:
   ```markdown
   | Phase XX | YYYY-MM-DD | <one-line summary> |
   ```

4. **`specs/spec-index.md`** (if present) — update capabilities introduced this phase from
   `Planned` to `Implemented`.

5. **`specs/risk-register.md`** (if present) — update risk statuses based on mitigations
   delivered.

---

## Step 3 — Create Phase Snapshot

1. Create `specs/phases/phase-XX/`.
2. **Freeze executed artifacts** (copy — preserve root files until rotation is confirmed):
   - `specs/tasks.md` → `specs/phases/phase-XX/tasks.md`
   - `specs/validation.md` → `specs/phases/phase-XX/validation.md`
3. **Compose `specs/phases/phase-XX/plan.md`** in the canonical snapshot format using
   [`templates/plan-snapshot.md`](templates/plan-snapshot.md) as the template and
   `specs/phases/phase-17/plan.md` as the reference
   example. The snapshot must contain:
   - **Roadmap Overview table**: completed phases only (Phase 1 through Phase XX, all `✅ Complete`).
   - **Phase Dependencies**: entries for completed phases only.
   - **Architecture & shared sections**: copied verbatim from root `specs/plan.md`.
   - **Executed phase detail**: only the `## Phase XX — <Title>` section with all Exit
     Criteria marked `[x]`. No other phase detail sections.
   See the **Phase plan.md Snapshot Format Rule** section and
   [`references/plan-md-trimming-guide.md`](references/plan-md-trimming-guide.md) for the
   full ruleset, verification commands, and edge cases.
4. **Write `specs/phases/phase-XX/notes.md`** — include:
   - Summary of what was delivered
   - Deviations from the original plan and why
   - Lessons learned
   - Risks discovered or escalated
   - Follow-ups and carryover for the next phase

---

## Step 4 — Rotate Root Files for the Next Phase

1. **Clear `specs/tasks.md`** — replace with a fresh header:
   ```markdown
   # Tasks — Phase NN+1

   > Phase: Phase NN+1 | Status: 🔵 In Progress

   ## Task List
   <!-- Tasks will be added here as planning for Phase NN+1 proceeds -->
   ```

2. **Clear `specs/validation.md`** — replace with a fresh header:
   ```markdown
   # Validation — Phase NN+1

   > Phase: Phase NN+1 | Status: 🔵 Pending

   ## Acceptance Criteria
   <!-- Validation criteria will be added here as planning proceeds -->
   ```

3. **Do NOT rotate** `specs/requirements.md`, `specs/constitution.md`,
   `specs/decisions.md`, `specs/risk-register.md`, or `specs/spec-index.md` — these are
   living documents.

---

## Step 5 — Git Operations

1. Stage all changes:
   ```bash
   git add specs/ CHANGELOG.md
   ```
2. Commit:
   ```bash
   git commit -m "chore(phase-XX): complete phase XX — rotate to phase NN+1"
   ```
3. If this phase carries a version tag (per `specs/plan.md`):
   ```bash
   git tag -a v<version> -m "Phase XX complete — v<version>"
   git push origin v<version>
   ```
   For the full tag + publish pipeline, use `release-publish`.
   For creating the GitHub Release, use `github-cli`.
4. Push the commit:
   ```bash
   git push origin <branch>
   ```
   For branch strategy decisions at phase boundaries, see `git-workflows`.
   To open a phase-completion PR, use `github-cli`.

---

## Step 6 — Report Summary

```text
✅ Phase XX complete

Snapshot created:  specs/phases/phase-XX/
Frozen:            tasks.md, validation.md, plan.md (phase excerpt), notes.md
Rotated:           specs/tasks.md, specs/validation.md (cleared for Phase NN+1)
Plan updated:      Phase XX marked ✅ Complete
Changelog updated: CHANGELOG.md

Next steps:
  - Populate specs/tasks.md with Phase NN+1 tasks from specs/plan.md
  - Update specs/validation.md with Phase NN+1 acceptance criteria
  - Run /sdd-status when tasks are added
```

---

## Phase Completion Checklist

- ✅ All tasks in `specs/tasks.md` marked `[x]`
- ✅ All validation criteria in `specs/validation.md` checked
- ✅ Exit criteria in `specs/plan.md` phase section satisfied
- ✅ `specs/phases/phase-XX/` snapshot created with all four files
- ✅ Root `specs/tasks.md` and `specs/validation.md` cleared for next phase
- ✅ `CHANGELOG.md` updated with phase summary
- ✅ `specs/plan.md` phase status updated to ✅ Complete
- ✅ Phase completion commit pushed

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Frozen `specs/phases/phase-XX/` snapshot, trimmed `specs/plan.md`, and rotated root files |
| Next skill | sdd-plan-next-phase or sdd-populate-tasks |
| Hand-off condition | Snapshot contains all four files, root files are reset, and rotation commit is pushed |

---

## Phase plan.md Snapshot Format Rule

When composing `specs/phases/phase-XX/plan.md`, follow this canonical structure (reference:
`specs/phases/phase-17/plan.md`):

| Section | Rule |
|---------|------|
| **Roadmap Overview table** | Include **only completed phases** (Phase 1 through Phase XX, all `✅ Complete`). Exclude `🔲 Planned` and `🔵 In Progress` rows. |
| **Phase Dependencies** | Include only dependency entries for the phases in the Roadmap Overview table. No forward-looking entries. |
| **Architecture & shared sections** | Copy verbatim from root `specs/plan.md` (`## Architecture Overview`, `## Data Model`, `## Interfaces & API Contracts`, `## Failure Modes & Resilience`, `## Security & Privacy`, `## Observability`, `## Risks & Tradeoffs`). Do not paraphrase. |
| **Phase detail section** | Include **only** the `## Phase XX — <Title>` section for the phase being snapshotted. All Exit Criteria must be `[x]`. No other phase detail sections. |

Use [`templates/plan-snapshot.md`](templates/plan-snapshot.md) as the fill-in template.
See [`references/plan-md-trimming-guide.md`](references/plan-md-trimming-guide.md) §1 for the
full rules, verification commands, and edge cases.

---

## Root plan.md Trimming Rule

After validating the phase snapshot, trim root `specs/plan.md`:

**Remove:**
- The entire `## Phase XX — <Title>` detailed breakdown section (from the heading through its
  Exit Criteria) for the phase that just completed.
- Any prior completed-phase detail sections (`## Phase N — …`) that were not trimmed in
  earlier rotations.

**Keep:**
- The Roadmap Overview table (all phases — past, current, future).
- The Phase Dependencies list (all entries).
- All Architecture and shared sections verbatim.
- Full detail sections for all phases still `🔵 In Progress` or `🔲 Planned`.

**Verify after trimming:**

```bash
# No completed-phase detail headers should remain in root plan.md
# (adjust upper bound to the phase that just completed, e.g. 24)
for p in $(seq 1 24); do
  if grep -q "^## Phase $p " specs/plan.md; then
    echo "FAIL: root plan.md still contains detail section for completed Phase $p"
  fi
done
```

See [`references/plan-md-trimming-guide.md`](references/plan-md-trimming-guide.md) §2 for the
complete ruleset and idempotency checks.

---

## References

| Document | Contents |
|----------|----------|
| [`references/phase-rotation-patterns.md`](references/phase-rotation-patterns.md) | Common rotation scenarios: clean phase, incomplete tasks, version bump, multi-workstream, no-tag phases |
| [`references/plan-md-trimming-guide.md`](references/plan-md-trimming-guide.md) | Snapshot composition rules, root trimming rules, verification commands, and edge cases |
| [`references/rotation-checklist.md`](references/rotation-checklist.md) | Step-by-step rotation checklist for manual verification |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Troubleshooting guide for common rotation failures |
| [`templates/plan-snapshot.md`](templates/plan-snapshot.md) | Fill-in template for `specs/phases/phase-XX/plan.md` snapshots |
| [`templates/phase-snapshot-manifest.md`](templates/phase-snapshot-manifest.md) | Manifest template listing all snapshot files for a phase |
| [`templates/rotation-commit-message.md`](templates/rotation-commit-message.md) | Template for the phase-rotation git commit message |
