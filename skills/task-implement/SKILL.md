---
name: task-implement
description: >
  Use when the user wants to work on, start, or implement a task from a tasks.md file (e.g.
  "implement T3A-01", "work on this task", "start the next task", "do task X from tasks.md").
  Reads the task definition, understands scope and dependencies, then executes the implementation
  steps methodically with update_todo_list tracking.
metadata:
  author: "Product Excellence Office"
  version: "1.23.0"
  display_name: Task Implement
  short_description: Implements a task from tasks.md by reading its definition, checking dependencies, and executing steps methodically.
  iconName: tools
  example_prompts:
    - "Implement task T3A-01"
    - "Work on this task from tasks.md"
    - "Start the next task in the project"
    - "Do task T-05"
    - "Implement T-02 from tasks.md"
  uses_subagents: false
---

# Task Implement

Follow these steps every time a task from a `tasks.md` file must be implemented.

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Task Execution — implements a single task from `specs/tasks.md` |
| Runs after | sdd-populate-tasks (or prior dependent task completion) |
| Runs before | task-verify |
| Inputs expected | Task ID and task block in `specs/tasks.md` with satisfied dependencies |

## Operating Assumptions

- The target task exists in `specs/tasks.md` (or a user-specified tasks file).
- All listed predecessor tasks in **Dependencies** are already marked `[x]`.
- Edits stay minimal and strictly within the task's defined scope.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Verify all predecessor tasks in the **Dependencies** field are marked `[x]` before starting implementation. | Do not begin implementing a task while any dependency is incomplete. |
| Keep edits minimal and strictly within the task's defined scope. | Do not modify or refactor files outside task scope without explicit confirmation. |

---

## Step 1 — Locate and Read the Task

1. If the user provided a task ID (e.g. `T3A-01`), use `grep` to find it in `specs/tasks.md`
   (or any `tasks.md` the user points at — the canonical path in SDD projects is `specs/tasks.md`).
2. Read the full task block using `read_file` — capture: **Goal**, **Steps**, **Verification**, **Dependencies**, and any linked docs or specs.
3. If the task references external spec files or plan docs (e.g. `specs/phases/phase-03/plan.md`), read the relevant sections before proceeding.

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
2. Run the commands from the task's **Verification** block using `execute_command`.
3. If any command fails, fix the issue before continuing — do not skip failures.
4. Once all verification commands pass, mark verification `[x]`.

For troubleshooting failed verification commands, see
[`task-implement/references/troubleshooting.md`](references/troubleshooting.md).

## Step 6 — Report Completion

Summarise what was done:
- Files created or modified (with links)
- Verification output (pass/fail per command)
- Any deviations from the task spec and why
- Suggested next step (e.g. "run task-verify, then task-commit")

Use the template at [`task-implement/templates/completion-report.md`](templates/completion-report.md).

Do not run `task-verify` or `task-commit` automatically — leave that to the user.

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Implemented changes and completion summary with verification output |
| Next skill | task-verify |
| Hand-off condition | All task steps completed and task-level verification passed |

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `task-implement`. Activate them when the situation calls for them — do not activate them speculatively. For full invocation patterns and decision tree, see [`references/companion-skills.md`](references/companion-skills.md).

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| git-workflows | Branch management, stash/rebase, merge-conflict resolution (Phase 0 / Phase 3) |
| github-cli | PR creation and GitHub operations via `gh` CLI (Phase 3) |
| go-qa | Go project test suite, vet, and lint (Phase 2) |
| rust-qa | Rust project test suite, clippy, and fmt check (Phase 2) |
| python-qa | Python project test suite, type-check, and lint (Phase 2) |
| release-prepare | Changelog and version bump after the final task in a release milestone |
| release-publish | Tagging, publishing, and distributing a release |

### Delegatable Agent Personas

`task-implement` does not spawn dedicated subagents. It implements tasks inline in the main context. QA subagents (e.g., `go-qa-runner`, `rust-qa-runner`, `python-qa-runner`) are spawned by `task-verify` during Step 5 when independent test targets exist.

### Subagent Usage Patterns

N/A — this skill runs entirely in the main context. No subagent delegation is performed by `task-implement`.
