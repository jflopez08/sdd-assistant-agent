---
name: sdd-populate-tasks
description: Translate a completed plan.md phase section into a fully populated tasks.md task list for spec-driven development projects. Use this skill whenever you need to generate, draft, or populate a tasks.md from a plan.md phase — including extracting deliverables, mapping them to task IDs, generating step-by-step implementation steps, writing verification blocks, and inferring dependency chains. Also trigger for phrases like "populate tasks from plan", "generate tasks.md from plan", "create task list from phase", "break down phase into tasks", "translate plan deliverables to tasks", "fill in tasks.md", or "create tasks for phase N".
metadata:
  author: "Product Excellence Office"
  version: "1.25.0"
  display_name: SDD Populate Tasks
  short_description: Reads a plan.md phase section and generates a fully populated specs/tasks.md with task IDs, steps, verification blocks, and dependency chains.
  iconName: task-add
  example_prompts:
    - "Populate tasks.md from Phase 9 of plan.md"
    - "Generate a tasks.md for the current phase"
    - "Break down the Phase 5 deliverables into tasks"
    - "Create the task list for Phase 8"
    - "Translate plan.md Phase 3 into tasks.md"
---

# SDD Populate Tasks

Read a `## Phase N` section from `specs/plan.md` and produce a fully populated `specs/tasks.md`
that maps each deliverable to one or more verifiable tasks.

For output format rules and templates, see [`references/quick-reference.md`](references/quick-reference.md),
[`templates/task-block.md`](templates/task-block.md), and [`templates/tasks-populated.md`](templates/tasks-populated.md).
For detailed ordering rules, see [`references/task-ordering-guide.md`](references/task-ordering-guide.md).
For file-output, overwrite, and redaction rules, see [`references/file-output.md`](references/file-output.md).
For troubleshooting common issues, see [`references/troubleshooting.md`](references/troubleshooting.md).

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Task Decomposition — translates a `specs/plan.md` phase into `specs/tasks.md` |
| Runs after | sdd-plan-next-phase or sdd-validate |
| Runs before | task-implement |
| Inputs expected | Completed `## Phase N` section in `specs/plan.md` |

## Operating Assumptions

- Source plan lives at `specs/plan.md` (standard SDD layout).
- Output is written to `specs/tasks.md` (or a path the user specifies).
- Task IDs use the convention `T<phase>-XX` (e.g. `T9-01`).
- The output format follows the `tasks.md` conventions in `sdd-docs/SKILL.md` and the
  `sdd-docs/templates/tasks.md.template` file.
- This skill generates a **draft** — always present it to the user for review before writing
  the file, unless the user has explicitly asked you to write it directly.

---

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Do not archive or rotate previous `specs/tasks.md` files; hand off to `sdd-rotate-phase`. | Never overwrite history or skip dependency-tier ordering. |

---

## Task Ordering Rule

When generating or updating `specs/tasks.md`, tasks **must always be ordered from least dependencies to most dependencies** (topological ordering via leveled BFS):

1. **Tier 0 (No dependencies):** Tasks with no prerequisites (`Deps: —` or `Dependencies: None`) appear first in the task index and body. Sort alphabetically by task ID within this tier.
2. **Tier N (Derived dependencies):** Each subsequent task is assigned a tier equal to `1 + max(tier of its dependencies)`. Tasks with higher tiers appear after tasks with lower tiers.
3. **No prerequisite before definition:** No task may appear before any of its prerequisites in the task table or task definitions.
4. **Cycle detection:** If circular dependencies exist (e.g. `T-01` → `T-02` → `T-01`), report an error and halt immediately — never produce an invalid or partial ordering.

For detailed algorithms, before/after examples, and edge cases, see [`references/task-ordering-guide.md`](references/task-ordering-guide.md).

---

## Step 0 — Identify the Target Phase

1. Read the user's request to determine the target phase number (e.g. "Phase 9", "phase 9",
   "the current phase").
2. If the user did not specify a phase, read `specs/tasks.md` to find the current phase
   number (look at the `**Phase:**` header line) and confirm with the user:
   > "The current phase appears to be Phase N. Should I populate tasks for Phase N?"
3. If `specs/plan.md` does not contain the target phase section, stop and tell the user:
   > "I cannot find a `## Phase N` section in specs/plan.md. Please add the phase definition
   > before running this skill."

---

## Step 1 — Read the Phase Section

1. Locate the target phase heading: `## Phase N —` in `specs/plan.md`.
2. Read the entire section — from the heading down to (but not including) the next `## Phase`
   heading. Capture:
   - **Objectives** (bullet list under `### Objectives`)
   - **Deliverables** (all items under `### Deliverables`, grouped by workstream if present)
   - **Non-Goals** (the `### Non-Goals for Phase N` list)
   - **Dependencies** (the `### Dependencies` block)
   - **Exit Criteria** (the `### Exit Criteria` checklist)
3. If any of these sections are missing, note the gap and proceed with what is available —
   but warn the user at the end which sections were absent.

---

## Step 2 — Map Deliverables to Tasks

Apply the **decomposition algorithm** to convert deliverables into tasks:

### 2.1 Grouping Rule

- If the plan uses workstreams (e.g. `#### Workstream A — …`), preserve those groupings
  in the output. Each workstream becomes a `## Workstream X — Name` section in `tasks.md`.
- If there are no workstreams, use a single `## Tasks` section.

### 2.2 Deliverable → Task Mapping

For each deliverable bullet (`- **XX** — description`):

| Deliverable size | Tasks to generate |
|-----------------|-------------------|
| Single file or artifact | 1 task |
| Multiple files in same directory | 1 task covering all files |
| Multiple files in different directories / systems | 1 task per distinct system boundary |
| Compound deliverable (`X and Y`) | 2 tasks if Y requires X to be complete first |

Use judgment — prefer fewer, larger tasks over many micro-tasks. A task should be
completable in one focused coding session (roughly 30–90 minutes of work).

### 2.3 Task ID Assignment

- Start at `T<phase>-01` and increment sequentially across all workstreams.
- Check existing `specs/tasks.md` for existing task IDs to prevent collisions.
- Cross-workstream IDs are not reset per workstream — the entire phase shares one
  sequential namespace (e.g. T9-01, T9-02, T9-03 across workstreams A and B).

### 2.4 Exit Criteria → Validation Blocks

For each exit-criterion bullet that maps to a specific deliverable:

- Identify which task it governs.
- Add its check as a command in that task's `**Validation:**` block.
- If the exit criterion is a shell-checkable assertion (e.g. file exists, line count,
  script passes), write a concrete `bash` command.
- If the exit criterion is subjective (e.g. "review approved"), write a placeholder
  comment: `# Manual: <criterion description>`.

### 2.5 Dependency Chain Inference

Dependencies originate strictly from three valid sources:
- **Explicit plan dependency:** Stated in the plan's `### Dependencies` block.
- **Inferred file dependency:** A task consumes a file produced by a prior task.
- **Same-workstream ordering:** Deliverables in the same workstream building sequentially (e.g. B1 → B2 → B3).

If a deliverable has no prerequisites from these sources, set `Dependencies: None`.

---

## Step 3 — Draft Each Task Block

For every task, produce a complete block following the template in [`templates/task-block.md`](templates/task-block.md):

````markdown
### T<N>-XX — <Task Title>

**Objective:** <One sentence describing what this task produces and why.>

**Expected changes:**
- `<path/to/file>` (new file)
- `<path/to/other/file>` (modified)

**Dependencies:** <None | T<N>-YY (reason)>

**Implementation Steps:**
1. <Concrete imperative step.>
2. <Step 2.>
3. <Step N.>

**Validation:**
```bash
<command that verifies success>
# Expected: <what success looks like>
```

**Gate:** <One-sentence binary pass/fail criterion.>
````

Rules for filling each field:
- **Objective**: one sentence, starts with a verb, describes the artifact and its purpose.
- **Expected changes**: list every file the task creates or modifies; use `(new file)` or `(modified)` annotations.
- **Dependencies**: task IDs only; include a short parenthetical reason if not obvious.
- **Implementation Steps**: concrete, imperative, ordered. Reference skill activations where the constitution requires them (e.g. `use_skill("skill-creator")` for SKILL.md authoring). Minimum 2 steps; maximum ~8 steps per task.
- **Validation**: at least one runnable `bash` command. Use `test -f <file>` or `[ -s <file> ] && echo OK` for file existence, `wc -l` for line limits, and project CI scripts where they exist.
- **Gate**: mirrors the corresponding Exit Criterion from the plan; one sentence.

---

## Step 4 — Assemble the Full tasks.md

Apply the **Task Ordering Rule** to order tasks by dependency tier (Tier 0 first, then Tier 1, etc.).
Compose the complete file following [`templates/tasks-populated.md`](templates/tasks-populated.md):

```markdown
# Current Tasks — <Project Name>

**Phase:** <N> — <Phase Title>

**Version:** <prior version> → <target version>

**Target Release:** `<target version>`

**Status:** 🔵 Active

---

> **Lifecycle notice**
>
> **At Phase <N> close:** This file will be snapshotted verbatim to
> `specs/phases/phase-<NN>/tasks.md` before any changes are made to the root file.
>
> **Phase <N-1> tasks** are archived in `specs/phases/phase-<prev>/tasks.md`.

---

## Phase <N> — <Phase Title>

### Overview

<2–4 sentence summary of what this phase delivers and why, derived from the plan's
Objectives section.>

**Workstreams:**
- **A**: <Name> — <count> tasks
- **B**: <Name> — <count> tasks

### Task Index

| Task ID | Title | Workstream | Dependencies | Status |
|---------|-------|------------|--------------|--------|
| T<N>-01 | <title> | B | — | [ ] |
| T<N>-02 | <title> | B | — | [ ] |
| T<N>-03 | <title> | A | T<N>-01, T<N>-02 | [ ] |
...
```

---

## Step 5 — Review, Output, and Pre-Commit Checks

1. Present the full draft to the user in a code block (or offer to write it directly if requested).
2. Ask the user via `ask_followup_question`:
   > "Does this task list look right? Should I write it to `specs/tasks.md`, or do you want to adjust anything first?"
3. If approved, write the file using `write_file` or `apply_diff`.
4. **Pre-commit and PR checks (inline):**
   - Inspect changed files (`git diff --stat`), verify the branch name follows `feature/<task-id>` conventions, and check the proposed Conventional Commits message (subject ≤ 72 chars, valid type/scope) before committing `specs/tasks.md`.
   - After pushing (when requested), check PR status and CI health inline with `gh` CLI (or invoke `git-workflows` / `github-cli` as needed).
5. Do **not** archive or rotate the previous `specs/tasks.md` — that is the responsibility of `sdd-rotate-phase`.

---

## Edge Cases

| Situation | Handling |
|-----------|---------|
| Phase section missing from plan.md | Stop with a clear error; do not hallucinate tasks |
| Deliverable list is empty | Warn the user; offer to generate a skeleton from Objectives alone |
| Exit Criteria absent | Generate validation blocks from deliverable descriptions; note the gap |
| Phase already has a tasks.md | Warn before overwriting; default to showing a diff |
| Task ID collision detected | Resume numbering from `max(existing ID) + 1` (see [`troubleshooting.md`](references/troubleshooting.md)) |
| Deliverable text is ambiguous | Ask a single clarifying question before generating that task |
| Skill activation required (constitution §7.5) | Include `use_skill("<skill-name>")` as an explicit step |

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Dependency-ordered `specs/tasks.md` with task blocks and verification commands |
| Next skill | task-implement |
| Hand-off condition | User approved the generated task list and tasks are ordered by dependency tier |
