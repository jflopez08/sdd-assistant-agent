# Troubleshooting Guide

Reference for the `task-implement` skill. Documents common failure patterns encountered during the
task implementation workflow, covering symptom, root cause, and actionable resolution steps for each scenario.

---

## Contents

- [1. Task ID Not Found in `tasks.md`](#1-task-id-not-found-in-tasksmd)
- [2. Spec File Missing](#2-spec-file-missing)
- [3. Dependency Task Incomplete](#3-dependency-task-incomplete)
- [4. Unexpected File State](#4-unexpected-file-state)
- [5. Step Verification Failure](#5-step-verification-failure)

---

## 1. Task ID Not Found in `tasks.md`

### Symptom
- Running `grep` or searching for the task ID (e.g. `T17-04`) in `tasks.md` (or the active tasks specification file) returns no matches.
- The task summary table does not list the requested identifier.

### Root Cause
- **Typo in task ID:** The task identifier was mistyped (e.g. `T17-4` instead of `T17-04`, incorrect zero-padding, or wrong prefix).
- **Wrong specification file:** Searching in a different file or repository than the one defining the active phase tasks.
- **Out-of-phase task:** The requested task belongs to a future or past phase that is not part of the active roadmap file.

### Resolution
1. Confirm the resolved `<TASKS_FILE>` path via the 3-step phase resolution rule
   (`specs/phases/phase-<NN>/tasks.md` from `--phase <NN>` / `T<N>-XX` prefix → active status
   header scan → legacy root `specs/tasks.md` fallback).
2. Verify the exact format of task identifiers in `<TASKS_FILE>`:
   ```bash
   grep -E "^\| T[0-9]+" "<TASKS_FILE>"
   ```
3. Check available task detail blocks across `<TASKS_FILE>`:
   ```bash
   grep -E "^### T[0-9]+" "<TASKS_FILE>"
   ```
4. Confirm with the user if the task ID was mistyped, or inspect `specs/plan.md` / `specs/phases/phase-*/tasks.md` to identify the correct phase and task identifier.

---

## 2. Spec File Missing

### Symptom
- The 3-step phase resolution rule cannot find `specs/phases/phase-<NN>/tasks.md` or legacy `specs/tasks.md`.
- File discovery tools (`read_file`, `glob`, `list_files`) return errors indicating the file does not exist.

### Root Cause
- **Path mismatch:** The project stores task specifications under a permanent `specs/phases/phase-<NN>/tasks.md` directory rather than root `specs/tasks.md` (or vice-versa in a legacy repo).
- **Multiple active phases:** More than one `specs/phases/phase-*/tasks.md` header shows `Status: 🔵 Active` / `Status: 🔵 In Progress` — stop and ask via `ask_followup_question`.
- **Uninitialized SDD project:** The project has not yet been initialized with SDD documentation templates or the phase planning step was skipped.
- **Incorrect working directory:** Commands are executing in a subfolder rather than the project root workspace directory.

### Resolution
1. Search the workspace for phase and legacy task documents:
   ```bash
   grep -lE "Status:.*(Active|In Progress)" specs/phases/phase-*/tasks.md 2>/dev/null || find . -maxdepth 4 -name "tasks.md"
   ```
2. If found only at legacy root `specs/tasks.md`, proceed with a migration hint pointing to `specs/phases/phase-<NN>/tasks.md`.
3. If no `tasks.md` exists, stop and inform the user that the task specification file is missing and must be created via the planning workflow (`sdd-plan` followed by `sdd-tasks`).

---

## 3. Dependency Task Incomplete

### Symptom
- When checking predecessor tasks listed under `**Depends on:**`, one or more dependency tasks are in pending `[ ]` or in-progress `[-]` state rather than completed `[x]`.
- Required artifacts, interfaces, or references from predecessor tasks are missing from the codebase.

### Root Cause
- **Out-of-order execution:** Attempting to implement a dependent task before its prerequisites have been finished and verified.
- **Unrecorded task completion:** A predecessor task was implemented, but its status marker in `tasks.md` was not updated to `[x]`.

### Resolution
1. Check the status of all listed predecessor tasks in `<TASKS_FILE>` (resolved `specs/phases/phase-<NN>/tasks.md` or legacy `specs/tasks.md`):
   ```bash
   grep "^| <PREDECESSOR-ID>" "<TASKS_FILE>"
   ```
2. If the predecessor is genuinely incomplete:
   - Stop implementation immediately.
   - Inform the user which predecessor task must be completed first (e.g. "Task `T17-14` is blocked by incomplete dependency `T17-01`").
3. If the predecessor work was already completed and verified, verify the artifacts exist, update the predecessor task status in `tasks.md` to `[x]`, and proceed.

---

## 4. Unexpected File State

### Symptom
- An `apply_diff` operation fails to apply because the `SEARCH` block does not match the actual file content.
- The target file contains unexpected modifications, syntax errors, or conflicts before implementation begins.

### Root Cause
- **Stale working tree / blind editing:** Attempting to modify a file without reading its current state first.
- **Concurrent or external modifications:** Changes made on another branch, uncommitted edits, or dirty state in the working tree.
- **Branch divergence:** The feature branch was branched off a stale `main` branch or has unmerged upstream changes.

### Resolution
1. Read the current contents of the target file before attempting any edit:
   ```bash
   # Read target section to inspect exact indentation, whitespace, and lines
   ```
2. Check `git status --short` and `git diff` to identify any uncommitted external changes.
3. If the feature branch is out of date, synchronize with the base branch:
   ```bash
   git fetch origin
   git rebase origin/main
   ```
4. Re-construct surgical `SEARCH`/`REPLACE` blocks matching the exact current content of the file.

---

## 5. Step Verification Failure

### Symptom
- A verification command (e.g. unit test, linter, typecheck, or acceptance check command) returns a non-zero exit code.
- Test suites fail or reporting scripts output error logs.

### Root Cause
- **Implementation error:** The newly introduced or modified code contains syntax errors, broken logic, or regression bugs.
- **Incomplete acceptance criteria:** One or more requirements specified in the task description or acceptance criteria were missed.
- **Environment or dependency mismatch:** Required toolchains, packages, or environment variables are missing or unconfigured.

### Resolution
1. Capture and analyze the exact standard output and error output from the failing verification command.
2. Formulate a targeted hypothesis explaining the root cause of the failure.
3. Apply surgical fixes to the code or documentation using `apply_diff` or `search_and_replace`.
4. Re-run the specific failing verification command to confirm it passes before continuing to full test suite verification:
   ```bash
   # Re-run verification command
   ```
5. Do not proceed to the confirmation pause or commit phase with a failing verification check.
