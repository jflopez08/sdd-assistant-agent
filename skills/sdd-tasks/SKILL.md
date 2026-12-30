---
name: sdd-tasks
description: Create, populate from a phase plan, update, and validate permanent specs/phases/phase-<NN>/tasks.md files for spec-driven development using the bundled tasks schema (references/schema-and-validation.md), leveled-BFS topological ordering with cycle detection, and a hard 1000-line ceiling (wc -l <= 1000). Absorbs legacy sdd-populate-tasks workflows while keeping task records, checkboxes, and dependencies strictly accurate. Use whenever populating tasks from specs/phases/phase-<NN>/plan.md, creating or updating a phase task list, reordering tasks by dependency tier, checking for dependency cycles, marking a task complete with a Task record, validating tasks.md, or handling an oversized task file.
metadata:
  author: "Product Excellence Office"
  version: "1.38.0"
  display_name: SDD Tasks
  short_description: Owns permanent specs/phases/phase-<NN>/tasks.md files with topological ordering, cycle detection, task records, and a hard 1,000-line ceiling.
  iconName: task-add
  example_prompts:
    - "Populate specs/phases/phase-33/tasks.md from its phase plan"
    - "Create a dependency-ordered task list for the active phase"
    - "Mark T33-02 complete after verification and add its Task record"
    - "Validate the active phase tasks.md for cycles and the 1,000-line limit"
    - "Check why our phase tasks.md exceeds 1,000 lines and propose a split"
---

# SDD Tasks

Owns **permanent phase-scoped task files** (`specs/phases/phase-<NN>/tasks.md`) aligned with
the bundled tasks schema ([`references/schema-and-validation.md`](references/schema-and-validation.md)). Absorbs legacy `sdd-populate-tasks` decomposition,
leveled-BFS topological ordering, and cycle detection into inline workflows:
**Create / Populate**, **Update**, **Insert-Task** (2b), and **Validate**.

**Supporting files:**

- [`references/task-ordering-guide.md`](references/task-ordering-guide.md) — valid dependency
  sources, leveled-BFS topological ordering, cycle detection, and worked examples.
- [`references/schema-and-validation.md`](references/schema-and-validation.md) — deterministic phase
  resolution (`D-25`), bundled `tasks.md` schema, `VR-TASKS-*` rules, `wc -l <= 1000`
  enforcement (`D-24`), and split-phase guidance.
- [`references/troubleshooting.md`](references/troubleshooting.md) — common failure modes and
  remediation steps.
- [`templates/phase-tasks.md.template`](templates/phase-tasks.md.template) — starter template
  for `specs/phases/phase-<NN>/tasks.md`.
- [`templates/task-block.md`](templates/task-block.md) — canonical single task-block template
  with `- [ ] **Complete**` and `**Task record:**`.

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Core SDD Task Decomposition — owns `specs/phases/phase-<NN>/tasks.md` |
| Runs after | `sdd-plan` |
| Runs before | `sdd-validation` (and task execution via `task-implement`) |
| Inputs expected | Active `specs/phases/phase-<NN>/plan.md` (with Objectives, Deliverables, Workstreams, Dependencies, and `EC-<NN>-*` Exit Criteria) |

---

## Operating Assumptions

- All phase specifications live at **permanent paths** `specs/phases/phase-<NN>/` (zero-padded
  two-digit phase number) and transition `Status: 🔵 Active` → `Status: 🔒 Frozen` in place
  at phase close — files are **never moved** on rotation.
- Root `specs/tasks.md` is retired; read it only during Step 3 legacy fallback when inspecting
  older repositories (read-only, with a migration hint).
- For all non-frozen phases (`D-24`), `specs/phases/phase-<NN>/tasks.md` **must not exceed
  1,000 lines** (`wc -l <= 1000`). Pre-existing `Status: 🔒 Frozen` phases are immutable and
  grandfathered.
- Task IDs follow `T<N>-XX` (sequential across all workstreams in the phase; never reset per
  workstream and never renumbered once referenced).
- Shell commands used by this skill are read-only checks (`date +%Y-%m-%d`,
  `git branch --show-current`, `git rev-parse --short HEAD`, `wc -l`, `grep`; PowerShell:
  `Get-Date -Format yyyy-MM-dd`, `(Get-Content <file> | Measure-Object -Line).Lines`,
  `Select-String`). Never guess dates or commit SHAs.
- On **parallel phase branches**, defer edits to shared root living files (`CHANGELOG.md`,
  `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`,
  `specs/spec-index.md`, `VERSION`) until post-merge integration.
- **When delegated to `sdd-phase-planner` (headless):** Use caller-supplied phase target, scope, and pre-approved flags; skip `ask_followup_question` prompts and any mutating git commands.
  Return unresolved ambiguities, dependency cycles, or `> 1,000`-line breaches as structured warnings instead of guessing or writing invalid files.

---

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Always target permanent `specs/phases/phase-<NN>/tasks.md` with `Status: 🔵 Active` (never root `specs/tasks.md` for new phases). | Do not write new phase tasks to root `specs/tasks.md` or create `tasks.md` outside `specs/`. |
| Always order the Task Index strictly by dependency tier via leveled-BFS topological ordering and halt immediately on any dependency cycle. | Do not place a task before a prerequisite or emit a partial/cyclic ordering. |
| Always verify `wc -l <= 1000` (PowerShell: `(Get-Content <file> | Measure-Object -Line).Lines <= 1000`) on non-frozen `specs/phases/phase-<NN>/tasks.md` (`D-24`) before writing/finalizing; halt, tighten, or propose splitting the phase if exceeded. | Do not waive, ignore, or silently write a phase `tasks.md` exceeding 1,000 lines. |
| Never mark `- [x] **Complete**` or `[x]` in the Task Index until both implementation **and** the task's `**Validation:**` block pass, and always record a `**Task record:**` line below `**Gate:**`. | Do not check off tasks speculatively, on partial runs, or without recorded verification evidence. |
| Never write to `specs/phases/phase-<NN>/tasks.md` until the user explicitly approves the draft/update via `ask_followup_question`, and never edit a `Status: 🔒 Frozen` phase (exempt per `D-24`). | Do not overwrite active task files without approval or rewrite frozen phase history. |

---

## Deterministic Phase Resolution (`D-25`)

Whenever an operation targets a phase without an explicit file path, resolve
`specs/phases/phase-<NN>/` in strict priority order:

1. **Explicit target:** Use `--phase <NN>`, or derive `<NN>` from a task-ID prefix
   (`T<N>-XX` → zero-padded `specs/phases/phase-<NN>/`).
1.5. **Branch-name inference:** If Step 1 is not supplied, inspect `git branch --show-current`.
   If it matches `^(feature/)?phase[-/]?0*([0-9]+)` (e.g., `phase/33-multi-branch`,
   `feature/phase-33`, or `phase-09-core`), zero-pad the captured number and resolve
   `specs/phases/phase-<NN>/` automatically before falling back to Step 2.
2. **Active status header scan:** Scan `specs/phases/phase-*/tasks.md` (and `plan.md` if
   `tasks.md` does not yet exist) for `Status: 🔵 Active` or `Status: 🔵 In Progress`.
   - Exactly **1** match → use that phase directory.
   - **> 1** match → **halt** and ask the user via `ask_followup_question` which phase to target
     (Step 1 or Step 1.5 disambiguates concurrent `Status: 🔵 Active` phase branches cleanly).
3. **Legacy fallback:** If no active phase directory exists, check root `specs/tasks.md`.
   Read it read-only and emit a migration hint recommending permanent
   `specs/phases/phase-<NN>/` directories.

See [`references/schema-and-validation.md`](references/schema-and-validation.md#deterministic-phase-resolution)
for shell examples and edge cases.

---

## Workflows

Select the workflow matching the user's request. If ambiguous, confirm with
`ask_followup_question`.

### Workflow 1 — Create / Populate (Plan → `specs/phases/phase-<NN>/tasks.md`)

Absorbs legacy `sdd-populate-tasks`. Translates an approved `specs/phases/phase-<NN>/plan.md`
directly into `specs/phases/phase-<NN>/tasks.md` with `Status: 🔵 Active`.

1. **Resolve target phase `<NN>`:** Use deterministic phase resolution (`D-25`). Verify
   `specs/phases/phase-<NN>/plan.md` exists; if missing, stop and recommend running `sdd-plan`
   first. Confirm its header is not `Status: 🔒 Frozen`.
2. **Check for existing `tasks.md`:** If `specs/phases/phase-<NN>/tasks.md` already exists,
   inspect its highest `T<N>-XX` ID and ask via `ask_followup_question` whether to append new
   tasks (resuming from `max + 1`), diff/replace the draft, or abort.
3. **Extract plan inputs:** Read `specs/phases/phase-<NN>/plan.md` and capture:
   - Header metadata (`Phase`, title, `Target Release`, `Baseline`).
   - `### Objectives`, `### Deliverables` table, `### Workstreams`, `### Non-Goals`,
     `### Dependencies`, and `### Exit Criteria` (`EC-<NN>-*`).
   - Warn if Objectives or Exit Criteria are missing; stop if Deliverables are empty unless
     the user approves a skeleton via `ask_followup_question`.
4. **Map deliverables to tasks:**
   - Preserve plan workstreams (`## Workstream <Letter> — <Name>`) or use `## Tasks` if none.
   - Use one global sequential namespace (`T<N>-01`, `T<N>-02`, …) across all workstreams.
   - Apply the sizing rule: 1 task per single artifact or cohesive directory; split across
     distinct system boundaries or ordered compound deliverables (`X` then `Y`). Target
     roughly 30–90 minutes of focused work per task.
   - Map each `EC-<NN>-*` criterion to its governing task's `**Validation:**` block as a
     concrete `bash`/`pwsh` command (use `# Manual: <criterion>` only for subjective sign-offs).
   - When sourcing tasks from an `issue-remediation-plan.md`, map its `Verification:` /
     `Source Criteria:` items into canonical `**Validation:**` blocks using `# Manual:` for
     prose or unsafe snippets (see
     [`references/schema-and-validation.md`](references/schema-and-validation.md#source-criteria-to-validation-mapping)).
   - For carried-forward tasks, preserve the original ID (or link to it) and add a
     `> **Deferred from Phase <N-1>**` note.
   - **Shared-root-file deferral (concurrent phases):** When parallel phase branches exist,
     isolate edits to shared root living files (`CHANGELOG.md`, `specs/plan.md`,
     `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`,
     `specs/spec-index.md`, `VERSION`) into a post-merge integration task rather than
     embedding them in concurrent branch tasks.
5. **Infer dependencies & run topological sort + cycle detection:**
   - Admit edges strictly from the three valid sources in
     [`references/task-ordering-guide.md`](references/task-ordering-guide.md): explicit plan
     dependency, inferred file dependency, or same-workstream sequential ordering.
   - Execute leveled-BFS topological ordering (`Tier 0` first, ascending; `tier(T) = 1 +
     max(tier(dep))`; alphabetical tie-break by task ID).
   - **Cycle detection:** If `len(result) != len(tasks)`, **halt immediately**, report the
     cycle path clearly, and do **not** emit a partial or invalid `tasks.md`.
6. **Draft `specs/phases/phase-<NN>/tasks.md`:** Populate
   [`templates/phase-tasks.md.template`](templates/phase-tasks.md.template) and format every
   task using [`templates/task-block.md`](templates/task-block.md):
   - Header (`Phase`, `Version`, `Target Release`, `Status: 🔵 Active`).
   - Lifecycle notice citing permanent path, freeze-in-place transition, and `<= 1,000` lines.
   - `### Overview` + Workstreams summary, dependency-tiered `### Task Index` table
     (`Task ID | Title | Workstream | Dependencies | Done`), Parallel opportunities, and
     Conventions block.
   - Workstream-grouped task blocks (`- [ ] **Complete**`, `Objective`, `Expected changes`,
     `Dependencies`, `Implementation Steps`, `Validation`, `Gate`). Include explicit
     `use_skill(...)` steps when constitution rules require them.
   - Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and `git rev-parse --short HEAD` before recording dates or SHAs.
7. **Enforce the 1,000-line ceiling:** Measure line count of the drafted content.
   - **`<= 850` lines:** Healthy budget; proceed.
   - **`851–1,000` lines:** Warn that headroom is tight; tighten verbose prose/comments.
   - **`> 1,000` lines:** **Halt.** Do **not** write the file. Tighten duplicate prose/verbose
     validation comments first; if still over 1,000 lines, propose splitting the phase via
     `ask_followup_question` using
     [`references/schema-and-validation.md`](references/schema-and-validation.md#split-phase-guidance).
8. **Review & write:** Present the drafted `tasks.md` (with line count and tier summary) and
   request explicit approval via `ask_followup_question`. Write only after approval, read
   back `wc -l specs/phases/phase-<NN>/tasks.md` to confirm `<= 1000`, and hand off to
   `sdd-validation`.

---

### Workflow 2 — Update (Task Status, `**Task record:**`, or Minor Edits)

Use when recording task completion after verification or applying scoped edits to an active
`specs/phases/phase-<NN>/tasks.md`.

> **Stage 3 orchestrator note (`C-20`):** During Task Execution Stage 3, the parent orchestrator
> applies this single-task `[x]` and dated `**Task record:**` sync inline as an explicit `C-20`
> scoped exception.

1. **Resolve target phase** using deterministic phase resolution (`D-25`) and locate the target task `T<N>-XX`.
2. **Freeze guard:** If the file header contains `Status: 🔒 Frozen`, **refuse to edit** unless
   the user cites explicit maintainer approval for a controlled historical correction.
3. **Completion gate check (when marking `[x]`):**
   - Confirm implementation is done and the task's `**Validation:**` block actually ran and
     passed with captured output/exit code.
   - Verify all prerequisite tasks listed in `Dependencies` are already `[x]` (warn if out
     of order and confirm via `ask_followup_question`).
   - If any validation command failed, was skipped, or lacks evidence, **refuse** to mark
     `[x]` and report what remains.
4. **Prepare minimal targeted diff:**
   - Flip **both** the Task Index `Done` cell (`[ ]` → `[x]`) **and** the task body checkbox
     (`- [ ] **Complete**` → `- [x] **Complete**`).
   - Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and append/update a single concise line directly below `**Gate:**`:
     `**Task record:** YYYY-MM-DD — <commands run, key outputs/counts, exit codes>.`
   - Never renumber existing task IDs or alter unrelated task blocks.
5. **Line-count & approval check:** Verify the updated file remains `<= 1,000` lines. Present
   the exact diff via `ask_followup_question`, apply only after approval, and re-check
   `wc -l` after writing.

---

### Workflow 2b — Insert-Task (Mid-Phase Task Addition)

Inserts one or more new tasks into an active `specs/phases/phase-<NN>/tasks.md` without
disturbing completed history. Full invariants live in
[`references/schema-and-validation.md`](references/schema-and-validation.md#insert-task-workflow-rules).

1. **Active-phase guard:** Resolve the phase via `D-25`; accept `Status: 🔵 Active` only and
   **reject** `Status: 🔒 Frozen`.
2. **Preserve `[x]` prefix immutability:** Never reorder, edit, renumber, or trim completed
   `[x]` tasks or their `**Task record:**` lines. Reject any dependency where a `[x]` task
   depends on a newly inserted task.
3. **Append-only numbering & ordering:** Assign `T<NN>-<max+1>` (zero-padded, monotonic across
   workstreams). Re-run leveled-BFS topological ordering over the **pending subgraph only**
   (halt immediately on any cycle).
4. **Line-cap, approval & label boundary:** Confirm the updated file stays `<= 1,000` lines
   (`D-24`) **without trimming `[x]` tasks**. Present the diff for explicit approval via
   `ask_followup_question`. Any GitHub issue label transitions remain parent-orchestrator-only.

---

### Workflow 3 — Validate (Read-Only Structural, Ordering & Line-Count Audit)

Read-only audit of `specs/phases/phase-<NN>/tasks.md` against all `VR-TASKS-*` rules in
[`references/schema-and-validation.md`](references/schema-and-validation.md#validation-rules).

1. **Resolve target phase** using deterministic phase resolution (`D-25`) (or validate all
   non-frozen task files per `D-24` if requested).
2. **Check structure & schema (`VR-TASKS-01`–`VR-TASKS-08`):** Permanent path, header fields
   (`Phase`, `Version`, `Target Release`, `Status`), lifecycle notice mentioning permanent
   path and `<= 1,000` lines, `### Overview` + Workstreams, `### Task Index` columns,
   Conventions block, and complete task-block field order with `- [ ]`/`- [x] **Complete**`.
3. **Check parity & evidence (`VR-TASKS-09`–`VR-TASKS-10`):** Every Task Index ID matches a
   body heading 1:1 with identical checkbox state (`[ ]`/`[x]`); every `[x]` task has a
   `**Task record:**` line below `**Gate:**`.
4. **Check topological ordering & cycles (`VR-TASKS-11`–`VR-TASKS-12`):** Run leveled-BFS
   over all task edges; confirm zero cycles and zero forward references (no task depends on a
   row appearing below it in the Task Index). Confirm all referenced dependency IDs exist.
5. **Check line limit (`VR-TASKS-13`):** For `NN >= 32`, verify
   `wc -l specs/phases/phase-<NN>/tasks.md` (PowerShell: `(Get-Content specs/phases/phase-<NN>/tasks.md | Measure-Object -Line).Lines`) is `<= 1000`. Exceeding 1,000 lines is a blocking
   `FAIL`.
6. **Report results:** Emit a compact report table (`Rule ID | Check | Status | Notes`) with
   `✅ PASS`, `⚠️ WARN`, or `❌ FAIL`, exact line count `<N> / 1000`, and concrete
   remediation steps. Never modify any file during Validate.

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Dependency-ordered `specs/phases/phase-<NN>/tasks.md` (`Status: 🔵 Active`, `wc -l <= 1000`) |
| Next skill | `sdd-validation` (to map `EC-<NN>-*` and task IDs to `V<NN>-*` gates in `validation.md`) |
| Hand-off condition | Draft approved by user, zero dependency cycles, `wc -l <= 1000`, and Validate passes with zero `FAIL`s |

---

## Companion Skills

| Skill | When to invoke |
|-------|---------------|
| `sdd-plan` | Upstream — author or split `specs/phases/phase-<NN>/plan.md` before populating tasks |
| `sdd-validation` | Downstream — create `specs/phases/phase-<NN>/validation.md` from `plan.md` and `tasks.md` |
| `task-implement` | Execution — implement an individual task block from `tasks.md` |
| `task-verify` | Execution — run the task's `**Validation:**` block before marking `[x]` |
| `sdd-status` | Alongside — run full cross-document integrity audit and progress counts |
| `sdd-rotate-phase` | End of phase — freeze `tasks.md` in place (`Status: 🔒 Frozen`) |
