---
name: task-verify
description: Use when the user wants to verify, test, or validate that a completed task from tasks.md is working correctly (e.g. "verify T03-01", "run tests for this task", "validate the task", "check my implementation"). Runs the task's Validation block, then runs the broader test suite to ensure nothing regressed.
metadata:
  author: "Product Excellence Office"
  version: "1.39.0"
  display_name: Task Verify
  short_description: Validates a completed task by running its Validation block and the broader test suite to catch regressions.
  iconName: checkmark
  example_prompts:
    - "Verify task T03-01"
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
| Runs before | git-workflows (Workflow 1) |
| Inputs expected | Task ID, **Validation** block, and **Expected changes** from the resolved `tasks.md` |

## Operating Assumptions

- The target task exists in the active phase file `specs/phases/phase-<NN>/tasks.md` (resolved via deterministic phase resolution, `D-25`, below), or in a user-specified tasks file, and implementation changes are present locally.
- Project language toolchains are installed for detected manifests (`go.mod`, `Cargo.toml`, `pyproject.toml`).
- Step 4 QA suites run inline in the active context using the detected toolchain commands.
- When invoked headlessly (e.g., as `task-verifier`), skip `ask_followup_question` and report any phase ambiguity, missing expected file, or blocking precondition directly in `blocking_issues`.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Never weaken, skip, or delete existing tests to force a passing verification. | Do not remove assertions, edit expected outputs without approval, or ignore failing checks. |
| Never treat `NOT_RUN` or `BLOCKED` results as passing, or recommend committing on failure. | Do not skip failed Step 3 commands or report verification complete with any non-PASS check. |

---

## Step 1 — Locate the Task's Validation Block

Resolve the target `tasks.md` path using **deterministic phase resolution (`D-25`)**
(unless the user passed an explicit file path):

1. **Step 1 — Explicit `--phase <NN>` or task-ID prefix:** If `--phase <NN>` is provided, or if the task
   ID matches `T<NN>-<XX>` (e.g. `T32-04` → `phase-32`, `T03-01` → `phase-03`), zero-pad `<N>` to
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
2. Read the full task block with `read_file` — extract the **Validation:** (or legacy **Verification:**) commands verbatim.
3. Also note any **Expected changes** listed — use these to confirm the right files were touched.

## Step 2 — Confirm Expected Files Exist

For each file or path listed under **Expected changes** (or inferred from the task steps):
- Use `glob` or `read_file` to confirm the file exists and is non-empty.
- If a file is missing, report it immediately and stop — do not proceed to running tests.

## Step 3 — Run Task-Specific Verification

Run each command from the task's **Validation** block using `execute_command`, one at a time:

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

**Language-specific QA guidance:** Consult `qa-go` (`go.mod`), `qa-rust` (`Cargo.toml`), or
`qa-python` (`pyproject.toml` / `setup.py`) for language-specific flags and rules.

## Step 5 — Report Results

Summarise verification outcome using the template in
[`templates/verification-report.md`](templates/verification-report.md):

- ✅ / ❌ for each task verification command (with output snippet on failure)
- ✅ / ❌ for the full test suite
- ✅ / ❌ for lint/vet (if run)
- List any test failures with file paths and line numbers
- Coverage delta if the test runner reported it

If everything passes, tell the user: **"Verification complete — ready for git-workflows."**
If anything fails, do not suggest committing — fix the failures first.

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Verification report covering task commands, regression suites, and lint/vet status |
| Next skill | git-workflows (Workflow 1, on full pass) or task-implement (to fix failures) |
| Hand-off condition | Every required verification command and Step 4 suite reports `PASS` |
