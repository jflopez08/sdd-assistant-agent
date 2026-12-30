---
name: task-implement
description: Use when the user wants to work on, start, or implement a task from a tasks.md file (e.g. "implement T03-01", "work on this task", "start the next task", "do task X from tasks.md"). Reads the task definition, understands scope and dependencies, then executes the implementation steps methodically with update_todo_list tracking.
metadata:
  author: "Product Excellence Office"
  version: "1.37.0"
  display_name: Task Implement
  short_description: Implements a task from tasks.md by reading its definition, checking dependencies, and executing steps methodically.
  iconName: tools
  example_prompts:
    - "Implement task T03-01"
    - "Work on this task from tasks.md"
    - "Start the next task in the project"
    - "Do task T-05"
    - "Implement T-02 from tasks.md"
---

# Task Implement

Follow these steps every time a task from a `tasks.md` file must be implemented.

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Task Execution — implements a single task from `specs/phases/phase-<NN>/tasks.md` |
| Runs after | `sdd-tasks` (or prior dependent task completion) |
| Runs before | `task-verify` |
| Inputs expected | Task ID and task block in the resolved `tasks.md` with satisfied dependencies |

## Operating Assumptions

- The target task exists in the active phase file `specs/phases/phase-<NN>/tasks.md` (resolved via deterministic phase resolution, `D-25`, below), or in a user-specified tasks file.
- All listed predecessor tasks in **Dependencies** are already marked `[x]`.
- Edits stay minimal and strictly within the task's defined scope.
- When invoked headlessly (e.g., as `task-implementer`), skip `ask_followup_question` and report any phase ambiguity, missing task, or unmet dependencies directly in `blocking_issues`.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Verify all predecessor tasks in the **Dependencies** field are marked `[x]` before starting implementation. | Do not begin implementing a task while any dependency is incomplete. |
| Keep edits minimal and strictly within the task's defined scope. | Do not modify or refactor files outside task scope without explicit confirmation. |

---

## Step 1 — Locate and Read the Task

Resolve the target `tasks.md` path using **deterministic phase resolution (`D-25`)**
(unless the user passed an explicit file path):

1. **Step 1 — Explicit `--phase <NN>` or task-ID prefix:** If `--phase <NN>` is provided, or if the task
   ID matches `T<NN>-<XX>` (e.g. `T32-04` → `phase-32`, `T04-02` → `phase-04`), zero-pad `<N>` to
   two digits and target `specs/phases/phase-<NN>/tasks.md`.
2. **Step 1.5 — Branch-name inference:** Otherwise, inspect `git branch --show-current` and match
   against `^(feature/)?phase[-/]?0*([0-9]+)` (e.g. `phase/35-slug` → `phase-35`,
   `feature/phase-7` → `phase-07`); if matched, zero-pad the captured number to two digits and
   target `specs/phases/phase-<NN>/tasks.md`.
3. **Step 2 — Active status header scan:** Otherwise, scan `specs/phases/phase-*/tasks.md` for
   `Status: 🔵 Active` or `Status: 🔵 In Progress`.
   - Exactly **1** match → use that phase's `tasks.md`.
   - **> 1** match → halt and call `ask_followup_question` so the user selects the target phase.
4. **Step 3 — Legacy fallback:** If no active phase directory exists, fall back to root `specs/tasks.md`
   and print a migration hint recommending permanent `specs/phases/phase-<NN>/` directories.

Once `<TASKS_FILE>` is resolved:

1. Use `grep` (PowerShell: `Select-String`) to locate the task ID in `<TASKS_FILE>`.
2. Read the full task block using `read_file` — capture: **Objective** / **Goal**, **Implementation Steps** / **Steps**, **Validation:** (or legacy **Verification:**), **Dependencies**, and any linked docs or specs.
3. If the task references sibling spec files (e.g. `specs/phases/phase-<NN>/plan.md` or `validation.md`), read the relevant sections before proceeding.

For detailed tool-selection heuristics and file-reading strategies, see
[`task-implement/references/implementation-guide.md`](references/implementation-guide.md).

## Step 2 — Check Dependencies

1. Scan the **Dependencies** field. If any predecessor task is listed as incomplete, stop and tell the user which task must be done first.
2. Check whether any files the task modifies already exist. Read them before writing — never overwrite without understanding the current state.

For the full dependency-checking decision tree and examples, see
[`task-implement/references/dependency-checking.md`](references/dependency-checking.md).

## Step 3 — Build a Todo List

Use `update_todo_list` to create a checklist that mirrors the task's **Steps** exactly. Add one extra item at the end: `[ ] Run verification`. This list is updated as each step completes.

See the standard template at [`task-implement/templates/todo-list.md`](templates/todo-list.md).

## Step 4 — Implement Step by Step

For each step in the task:

1. Mark it `[-]` (in progress) in the todo list.
2. Read any target file before editing it (`read_file` or `GetSymbolsOverview`).
3. Apply changes using `apply_diff` or `search_and_replace` for existing files; `write_file` for new files.
4. Prefer the minimal change that satisfies the step — do not refactor unrelated code.
5. Mark the step `[x]` (done) before moving to the next.

## Step 5 — Run Verification

1. Mark `[-] Run verification` in the todo list.
2. Run the commands from the task's **Validation** block using `execute_command`.
3. If any command fails, fix the issue before continuing — do not skip failures.
4. Once all verification commands pass, mark verification `[x]`.

For troubleshooting failed verification commands, see
[`task-implement/references/troubleshooting.md`](references/troubleshooting.md).

## Step 6 — Report Completion

Summarise what was done:
- Files created or modified (with links)
- Verification output (pass/fail per command)
- Any deviations from the task spec and why
- Suggested next step (e.g. "run task-verify, then git-workflows (Workflow 1)")

Use the template at [`task-implement/templates/completion-report.md`](templates/completion-report.md).

In standalone use, do not run `task-verify` or `git-workflows` automatically — leave that to the user (under `sdd-assistant`, the parent advances to Stages 2–4).

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Implemented changes and completion summary with verification output |
| Next skill | task-verify |
| Hand-off condition | All task steps completed and task-level verification passed |
