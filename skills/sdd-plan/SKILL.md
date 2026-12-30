---
name: sdd-plan
description: Create, update, validate, and draft next-phase plans for spec-driven development using the permanent specs/phases/phase-<NN>/ layout and living specs/plan.md roadmap. Absorbs legacy sdd-plan-next-phase workflows while enforcing the bundled plan schema (references/phase-plan-format.md) and a hard 1000-line ceiling (wc -l <= 1000) on non-frozen phase plan files. Use whenever setting up specs/plan.md, creating or updating specs/phases/phase-<NN>/plan.md, planning the next phase, drafting Phase N+1 objectives and exit criteria, validating a plan, checking phase line limits, or splitting an oversized phase.
metadata:
  author: "Product Excellence Office"
  version: "1.38.0"
  display_name: SDD Plan
  short_description: Owns the living specs/plan.md roadmap and permanent specs/phases/phase-<NN>/plan.md files with a hard 1,000-line ceiling.
  iconName: plan
  example_prompts:
    - "Create the root specs/plan.md roadmap and Phase 1 plan"
    - "Plan the next phase and draft specs/phases/phase-33/plan.md"
    - "Update the active phase plan with a new deliverable and EC gate"
    - "Validate specs/plan.md and the active phase plan against the 1,000-line limit"
    - "Split this oversized phase plan into two sequential phases"
---

# SDD Plan

Owns both the **living repo-wide roadmap** (`specs/plan.md`) and **permanent phase-scoped plans**
(`specs/phases/phase-<NN>/plan.md`). Replaces the roadmap-authoring slice of legacy `sdd-docs`
and absorbs `sdd-plan-next-phase` into four inline workflows: **Create**, **Plan-Next-Phase**,
**Update**, and **Validate**.

**Supporting files:**

- [`references/phase-plan-format.md`](references/phase-plan-format.md) — canonical `specs/phases/phase-<NN>/plan.md` schema, `EC-<NN>-*` naming, and carry-forward conventions.
- [`references/schema-and-validation.md`](references/schema-and-validation.md) — deterministic phase resolution (`D-25`), `VR-PLAN-*` / `VR-PPLAN-*` validation rules, `wc -l <= 1000` checks (`D-24`), and split-phase guidance.
- [`references/troubleshooting.md`](references/troubleshooting.md) — common failure modes and remediation steps.
- [`templates/roadmap-plan.md.template`](templates/roadmap-plan.md.template) — starter template for root living `specs/plan.md`.
- [`templates/phase-plan.md.template`](templates/phase-plan.md.template) — starter template for `specs/phases/phase-<NN>/plan.md`.

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Core SDD Planning — owns `specs/plan.md` and `specs/phases/phase-<NN>/plan.md` |
| Runs after | `sdd-requirements` (or `sdd-rotate-phase` when starting Phase N+1) |
| Runs before | `sdd-tasks` |
| Inputs expected | `specs/requirements.md`, `specs/constitution.md`, prior phase status/notes (for Plan-Next-Phase) |

---

## Operating Assumptions

- All SDD specifications live inside **`specs/`** (never at the repository root or in `docs/`).
- Root **`specs/plan.md`** holds only living repo-wide content: Roadmap Overview table, Phase
  Dependencies, Architecture Overview, Cross-Phase Decisions, and cross-phase Known Risks.
- Phase detail files are created **directly at permanent paths**
  `specs/phases/phase-<NN>/plan.md` (zero-padded two-digit phase number) with
  `Status: 🔵 Active` and are **never moved** on rotation — they transition to
  `Status: 🔒 Frozen` in place.
- For all non-frozen phases (`D-24`), `specs/phases/phase-<NN>/plan.md` **must not exceed
  1,000 lines** (`wc -l <= 1000`). Pre-existing `Status: 🔒 Frozen` phases are immutable and
  grandfathered.
- Shell commands used by this skill are read-only checks (`date +%Y-%m-%d`,
  `git branch --show-current`, `git rev-parse --short HEAD`, `wc -l`, `grep`; PowerShell:
  `Get-Date -Format yyyy-MM-dd`, `(Get-Content <file> | Measure-Object -Line).Lines`,
  `Select-String`). Never guess dates or commit SHAs.
- Legacy root `specs/tasks.md` and `specs/validation.md` are retired; read them only during
  Step 3 legacy fallback when inspecting older repositories.
- **When delegated to `sdd-phase-planner` (headless):** Use caller-supplied phase target, scope, and pre-approved flags; skip `ask_followup_question` prompts and any mutating git commands.
  Return unresolved ambiguities, dependency cycles, or `> 1,000`-line breaches as structured warnings instead of guessing or writing invalid files.

---

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Always create phase detail plans directly at `specs/phases/phase-<NN>/plan.md` with `Status: 🔵 Active` and keep root `specs/plan.md` roadmap-only. | Do not put full phase deliverables/tasks inside root `specs/plan.md` or create plan files outside `specs/`. |
| Always verify `wc -l <= 1000` (PowerShell: `(Get-Content <file> | Measure-Object -Line).Lines <= 1000`) on non-frozen `specs/phases/phase-<NN>/plan.md` (`D-24`) before writing/finalizing; halt or split the phase if exceeded. | Do not waive, ignore, or silently write a phase plan exceeding 1,000 lines. |
| Never write to `specs/plan.md` or `specs/phases/phase-<NN>/plan.md` until the user explicitly approves the draft via `ask_followup_question`. | Do not overwrite, append, or scaffold plan files without explicit user approval. |
| Never edit a phase directory whose `plan.md` is marked `Status: 🔒 Frozen` (pre-existing frozen phases are exempt from edits and line-count caps per `D-24`). | Do not rewrite frozen phase history or remove rows from the root Roadmap Overview table. |
| Always run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and `git rev-parse --short HEAD` for baselines before recording dates or SHAs. | Do not invent dates, commit SHAs, exit criteria, or task IDs. |

---

## Deterministic Phase Resolution (`D-25`)

Whenever an operation (`Plan-Next-Phase`, `Update`, or `Validate`) targets a phase without an
explicit file path, resolve `specs/phases/phase-<NN>/` in this strict priority order:

1. **Explicit target:** Use the `--phase <NN>` argument, or derive `<NN>` from a task-ID prefix
   (`T<N>-XX` → zero-padded `specs/phases/phase-<NN>/`).
1.5. **Branch-name inference:** If Step 1 is not supplied, inspect `git branch --show-current`.
   If it matches `^(feature/)?phase[-/]?0*([0-9]+)` (e.g., `phase/33-multi-branch`,
   `feature/phase-33`, or `phase-09-core`), zero-pad the captured number and resolve
   `specs/phases/phase-<NN>/` automatically before falling back to Step 2.
   Per `D-25` Step 1, non-phase `S-25` branches (`docs/phase-<NN>-plan`) do not match Step 1.5 and therefore require explicit `--phase <NN>`.
2. **Active status header scan:** Scan `specs/phases/phase-*/plan.md` (and `tasks.md` if
   present) for `Status: 🔵 Active` or `Status: 🔵 In Progress`.
   - Exactly **1** match → use that phase directory.
   - **> 1** match → **halt** and ask the user via `ask_followup_question` which phase to target
     (Step 1 or Step 1.5 disambiguates concurrent `Status: 🔵 Active` phase branches cleanly).
3. **Legacy fallback:** If no active phase directory exists, check for a legacy `## Phase N`
   section in root `specs/plan.md` (or root `specs/tasks.md`). Read it read-only and emit a
   migration hint recommending permanent `specs/phases/phase-<NN>/` directories.

See [`references/schema-and-validation.md`](references/schema-and-validation.md#deterministic-phase-resolution)
for edge cases and shell examples.

---

## Workflows

Select the workflow matching the user's request. If ambiguous, confirm with
`ask_followup_question`.

### Workflow 1 — Create (Initial Roadmap + Optional Phase 01 Plan)

Use when initializing `specs/plan.md` for a new project (or migrating a project lacking a
living roadmap).

1. **Check preconditions:** Confirm `specs/` exists and check whether `specs/plan.md` already
   exists. Read `specs/requirements.md` and `specs/constitution.md` if present. If
   `specs/plan.md` already exists, switch to **Update** or ask via `ask_followup_question`
   before overwriting.
2. **Gather scope inputs:** Confirm project name, target initial release (e.g. `v0.1.0` or
   `v1.0.0`), high-level system components, and initial phase sequence via
   `ask_followup_question`.
3. **Draft root `specs/plan.md`:** Populate
   [`templates/roadmap-plan.md.template`](templates/roadmap-plan.md.template) with:
   - Roadmap Overview table (`Phase | Title | Status | Version Range`),
   - Phase Dependencies,
   - Architecture Overview (System Components, Component Responsibilities, Data Flow),
   - Cross-Phase Decisions and Known Risks (pointing to `specs/decisions.md` and
     `specs/risk-register.md` if used).
   Keep full phase workstreams, deliverables, and `EC-<NN>-*` criteria **out** of root
   `specs/plan.md`.
4. **Optionally draft `specs/phases/phase-01/plan.md`:** If the user wants Phase 01 planned
   immediately, run `date +%Y-%m-%d` and `git rev-parse --short HEAD`, then populate
   [`templates/phase-plan.md.template`](templates/phase-plan.md.template) with
   `Status: 🔵 Active` following [`references/phase-plan-format.md`](references/phase-plan-format.md).
5. **Enforce line cap:** Check line count of the drafted `phase-01/plan.md` (`wc -l <= 1000`).
   If over 1,000 lines, tighten prose or propose splitting into `phase-01` and `phase-02`.
6. **Review & write:** Present the full draft(s) and request explicit approval via
   `ask_followup_question`. Write only after approval, then run **Validate** on the written
   file(s).

---

### Workflow 2 — Plan-Next-Phase (Draft `specs/phases/phase-<NN>/plan.md`)

Replaces `sdd-plan-next-phase`. Creates the next phase plan directly at its permanent path
`specs/phases/phase-<NN>/plan.md` and registers it in root `specs/plan.md`.

1. **Resolve current phase `<N>`:** Use deterministic phase resolution (`D-25`) (or inspect the
   highest numbered row in `specs/plan.md` Roadmap Overview and `specs/phases/phase-*/`).
   Set target phase to `<NN> = <N + 1>` (zero-padded two digits). Confirm
   `specs/phases/phase-<NN>/plan.md` does not already exist; if it does, ask via
   `ask_followup_question` whether to update it in place, choose another number, or abort.
2. **Audit current phase exit status:** Read `specs/phases/phase-<N>/tasks.md` and
   `specs/phases/phase-<N>/validation.md` (with Step 3 legacy root fallback if needed). Count:
   - Total / complete (`[x]`) / incomplete (`[ ]`) tasks.
   - `✅ PASS`, pending, and failing gates.
   If incomplete tasks or non-passing gates remain, **pause** and call `ask_followup_question`
   to ask whether to carry them forward, formally defer them, or finish Phase `<N>` first.
3. **Read open requirements & retrospective notes:** Read `specs/requirements.md` for
   unaddressed goals and `specs/phases/phase-<N>/notes.md` (if present) for lessons learned,
   risks, and carryover items. Also read Phase `<N>`'s `Non-Goals` for deferred work.
4. **Confirm carry-forwards & metadata:** Run `date +%Y-%m-%d`,
   `git rev-parse --short HEAD`, and read `VERSION` (if present). Present any carry-forward
   items, proposed phase title, target release bump (`vX.Y.Z`), and key scope decisions to the
   user via `ask_followup_question`.
5. **Draft `specs/phases/phase-<NN>/plan.md`:** Populate
   [`templates/phase-plan.md.template`](templates/phase-plan.md.template) with:
   - Header metadata (`Project`, `Phase`, `Status: 🔵 Active`, `Target Release`, `Planned On`, `Baseline`),
   - Permanent-path lifecycle notice citing `wc -l <= 1000`,
   - `### Objectives`, `### Deliverables` table (`Deliverable | Workstream | Task | Work Type`),
   - `### Workstreams`, `### Non-Goals for Phase <NN>`,
   - `### Specs and Phase-Notes Update Tracker`, `### Dependencies`,
   - `### Exit Criteria` using checkable `**EC-<NN>-<X><n>:**` IDs,
   - `### Maintainer Decisions Resolved (Planning)`.
   Apply carry-forward conventions from
   [`references/phase-plan-format.md`](references/phase-plan-format.md#carry-forward-conventions).
   When planning **concurrent phase branches**, assign **disjoint file/module ownership** across
   phases, extract shared prerequisites (schemas, central rules, base interfaces) onto the base
   branch before parallel branches diverge, and defer shared root living-file edits to
   post-merge integration (see
   [`references/schema-and-validation.md`](references/schema-and-validation.md#concurrent-phase-ownership-guidance)).
6. **Check the 1,000-line ceiling:** Before authoring, apply the pre-creation `D-24` line-budget formula in [`references/schema-and-validation.md`](references/schema-and-validation.md#pre-creation-line-budget-formula). Then verify the drafted file is `<= 1,000` lines.
   - **> 850 lines:** Warn that the plan is approaching the ceiling; recommend tightening tables.
   - **> 1,000 lines:** **Halt.** Do **not** write the file. Follow the split-phase procedure in
     [`references/schema-and-validation.md`](references/schema-and-validation.md#split-phase-guidance)
     and propose two sequential phases (`phase-<NN>` and `phase-<NN+1>`) via
     `ask_followup_question`.
7. **Review & write:** Present the drafted `specs/phases/phase-<NN>/plan.md` plus the new
   Roadmap Overview row and Phase Dependencies bullet for root `specs/plan.md`. Obtain explicit
   approval via `ask_followup_question`. On approval:
   - Create `specs/phases/phase-<NN>/plan.md` (`Status: 🔵 Active`).
   - Add the new row (linking to `phases/phase-<NN>/plan.md`) and dependency bullet to root
     `specs/plan.md`.
   - Read back the line count (`wc -l specs/phases/phase-<NN>/plan.md`) and verify `<= 1000`.
   - Report the written paths and hand off to `sdd-tasks`.

---

### Workflow 3 — Update (Living Roadmap or Active Phase Plan)

Use to revise architecture notes, roadmap status, or scope inside an active phase plan.

1. **Identify target file(s):** Root `specs/plan.md`, an active `specs/phases/phase-<NN>/plan.md`
   (resolved via deterministic phase resolution, `D-25`), or both.
2. **Freeze guard:** Check the target phase header. If it contains `Status: 🔒 Frozen`,
   **refuse to edit** unless the user explicitly cites maintainer approval for a controlled
   correction.
3. **Apply minimal targeted diff:** Keep changes scoped to the requested section; never delete
   prior Roadmap Overview rows or renumber existing `EC-<NN>-*` IDs (mark superseded criteria
   clearly instead).
4. **Line-count & approval check:** Re-check `wc -l <= 1000` on any modified
   `specs/phases/phase-<NN>/plan.md`. Present the proposed diff for confirmation via
   `ask_followup_question`, write on approval, and verify with `wc -l`.

---

### Workflow 4 — Validate (Read-Only Structural & Line-Count Audit)

Read-only check of root `specs/plan.md` and the resolved `specs/phases/phase-<NN>/plan.md`.
Applies the full rule table in
[`references/schema-and-validation.md`](references/schema-and-validation.md#validation-rules).

1. **Resolve target phase** using deterministic phase resolution (`D-25`) (or validate all
   non-frozen phase plans per `D-24` if requested).
2. **Validate root `specs/plan.md` (`VR-PLAN-*`):** Exists inside `specs/`, Roadmap Overview
   table present with `Phase` / `Title` / `Status` / `Version Range`, `Phase Dependencies` and
   `Architecture Overview` present, active phase row links to `phases/phase-<NN>/plan.md`, no
   `plan.md` outside `specs/` and `specs/phases/phase-<NN>/`.
3. **Validate phase `specs/phases/phase-<NN>/plan.md` (`VR-PPLAN-*`):**
   - Header fields present (`Project`, `Phase`, `Status`, `Target Release`, `Planned On`, `Baseline`).
   - Lifecycle notice mentions permanent path and `<= 1,000` lines.
   - All required subsections present: `Objectives`, `Deliverables` table, `Workstreams`,
     `Non-Goals`, `Specs and Phase-Notes Update Tracker`, `Dependencies`, `Exit Criteria`
     (`EC-<NN>-*` checkboxes), `Maintainer Decisions Resolved (Planning)`.
   - `Status` is consistent with root `specs/plan.md` roadmap row.
   - **Hard line-count check (`D-24`):** `wc -l specs/phases/phase-<NN>/plan.md` (PowerShell:
     `(Get-Content specs/phases/phase-<NN>/plan.md | Measure-Object -Line).Lines`) must be
     `<= 1000` for non-frozen phases (pre-existing `Status: 🔒 Frozen` phases exempt).
4. **Report results:** Emit a compact table (`Rule ID | Check | Status | Notes`) with `✅ PASS`,
   `⚠️ WARN`, or `❌ FAIL` and concrete remediation steps (including split-phase guidance on
   line-limit failures). Do **not** modify any files during Validate.

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Living `specs/plan.md` roadmap and/or active `specs/phases/phase-<NN>/plan.md` (`wc -l <= 1000`) |
| Next skill | `sdd-tasks` (to derive `specs/phases/phase-<NN>/tasks.md` from `plan.md`) |
| Hand-off condition | Draft explicitly approved by user, permanent path used, `wc -l <= 1000`, and Validate passes with zero `FAIL`s |

---

## Companion Skills

| Skill | When to invoke |
|-------|---------------|
| `sdd-requirements` | Upstream — confirm requirements backlog before planning a phase |
| `sdd-tasks` | Downstream — derive topologically ordered `specs/phases/phase-<NN>/tasks.md` |
| `sdd-validation` | Downstream — map `EC-<NN>-*` criteria to `V<NN>-*` gates in `validation.md` |
| `sdd-governance` | Alongside — record `DEC-P<NN>-*`, `RSK-P<NN>-*`, and `SPEC-*` entries |
| `sdd-status` | Alongside — run full cross-document integrity audit across all 5 core specs |
| `sdd-rotate-phase` | End of phase — freeze `plan.md` in place (`Status: 🔒 Frozen`) and write `notes.md` |
