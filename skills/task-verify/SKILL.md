---
name: task-verify
description: Use when the user wants to verify, test, or validate that a completed task from tasks.md is working correctly (e.g. "verify T3A-01", "run tests for this task", "validate the task", "check my implementation"). Runs the task's Verification block, then runs the broader test suite to ensure nothing regressed.
metadata:
  author: "Product Excellence Office"
  version: "1.25.0"
  display_name: Task Verify
  short_description: Validates a completed task by running its Verification block and the broader test suite to catch regressions.
  iconName: checkmark
  example_prompts:
    - "Verify task T3A-01"
    - "Run tests for this task"
    - "Validate my implementation of T-05"
    - "Check if task T-03 is working correctly"
    - "task-verify — make sure nothing is broken"
---

# Task Verify

Follow these steps to validate a completed task from a `tasks.md` file.

> **Reference docs:** For toolchain detection heuristics see
> [`references/toolchain-detection.md`](references/toolchain-detection.md). For parallel
> verification patterns see [`references/parallel-verification.md`](references/parallel-verification.md).
> For troubleshooting common failures see [`references/troubleshooting.md`](references/troubleshooting.md).

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Task Verification — runs task checks and broader regression suites |
| Runs after | task-implement |
| Runs before | task-commit |
| Inputs expected | Task ID, **Verification** block, and **Expected changes** from `specs/tasks.md` |

## Operating Assumptions

- The target task exists in `specs/tasks.md` and implementation changes are present locally.
- Project language toolchains are installed for detected manifests (`go.mod`, `Cargo.toml`, `pyproject.toml`).
- Step 4 QA suites run inline in the active context using the detected toolchain commands.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Never weaken, skip, or delete existing tests to force a passing verification. | Do not remove assertions, edit expected outputs without approval, or ignore failing checks. |
| Never treat `NOT_RUN` or `BLOCKED` results as passing, or recommend committing on failure. | Do not skip failed Step 3 commands or report verification complete with any non-PASS check. |

---

## Step 1 — Locate the Task's Verification Block

1. If the user provided a task ID, use `grep` to find it in `specs/tasks.md` (canonical SDD path)
   or the tasks file the user points at.
2. Read the full task block with `read_file` — extract the **Verification** commands verbatim.
3. Also note any **Expected changes** listed — use these to confirm the right files were touched.

## Step 2 — Confirm Expected Files Exist

For each file or path listed under **Expected changes** (or inferred from the task steps):
- Use `glob` or `read_file` to confirm the file exists and is non-empty.
- If a file is missing, report it immediately and stop — do not proceed to running tests.

## Step 3 — Run Task-Specific Verification

Run each command from the task's **Verification** block using `execute_command`, one at a time:

1. Print the command before running it.
2. On failure: show the error output, diagnose the likely cause, and stop. Do not continue to the
   next command.
3. On success: note the result and continue.

All task verification commands must pass before moving to Step 4.

## Step 4 — Run the Broader Test Suite

After task verification passes, run the project's standard test suite to check for regressions.
Detect the toolchain from project root files — see
[`references/toolchain-detection.md`](references/toolchain-detection.md) for the full heuristics.

**Inline execution:** Run each detected toolchain suite inline (unit tests, lint/vet, type
checks, and integration suites) and record the exact command, exit code, and output summary for
every suite. Follow [`references/parallel-verification.md`](references/parallel-verification.md)
for suite independence, collect-all vs. fail-fast policies, and partial-failure reporting.

**Language-specific QA guidance:** Consult `go-qa` (`go.mod`), `rust-qa` (`Cargo.toml`), or
`python-qa` (`pyproject.toml` / `setup.py`) for language-specific flags and rules.

## Step 5 — Report Results

Summarise verification outcome using the template in
[`templates/verification-report.md`](templates/verification-report.md):

- ✅ / ❌ for each task verification command (with output snippet on failure)
- ✅ / ❌ for the full test suite
- ✅ / ❌ for lint/vet (if run)
- List any test failures with file paths and line numbers
- Coverage delta if the test runner reported it

If everything passes, tell the user: **"Verification complete — ready for task-commit."**
If anything fails, do not suggest committing — fix the failures first.

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Verification report covering task commands, regression suites, and lint/vet status |
| Next skill | task-commit (on full pass) or task-implement (to fix failures) |
| Hand-off condition | Every required verification command and Step 4 suite reports `PASS` |
