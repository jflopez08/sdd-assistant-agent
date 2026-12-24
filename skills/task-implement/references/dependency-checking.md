# Dependency Checking

Reference for the `task-implement` skill. Covers how to read and evaluate the `Depends on:`
field in a task block, how to locate and verify predecessor task status, and what to do when
a blocking dependency is found.

---

## Contents

- [1. Reading the `Depends on:` Field](#1-reading-the-depends-on-field)
- [2. Locating Predecessor Tasks in `tasks.md`](#2-locating-predecessor-tasks-in-tasksmd)
- [3. Detecting an Incomplete Predecessor](#3-detecting-an-incomplete-predecessor)
- [4. Escalation Paths — What to Do When a Blocking Dependency Is Found](#4-escalation-paths--what-to-do-when-a-blocking-dependency-is-found)
- [5. Quick-Reference Checklist](#5-quick-reference-checklist)

---

## 1. Reading the `Depends on:` Field

Every task block in `tasks.md` (or the equivalent spec file) contains a **Depends on:** line
immediately after the workstream declaration:

```
### T17-14 — Rewrite `task-implement/SKILL.md`

**Workstream:** A
**Depends on:** T17-01, T17-02, T17-03, T17-04
```

### Parsing rules

| Pattern | Meaning |
|---|---|
| `**Depends on:** —` | No predecessors — the task is free to start immediately |
| `**Depends on:** T17-01` | Single predecessor task ID |
| `**Depends on:** T17-01, T17-02, T17-03` | Multiple predecessor task IDs (comma-separated) |
| `**Depends on:** T17-01 – T17-17` | Range shorthand — every task from T17-01 through T17-17 |

Extract the raw dependency list from the resolved `<TASKS_FILE>` (e.g.
`specs/phases/phase-<NN>/tasks.md`, resolved via the 3-step phase resolution rule in `SKILL.md`):

```bash
grep -A3 "### <TASK-ID>" "<TASKS_FILE>" | grep -E "Depends on|Dependencies"
```

A value of `—` (em-dash) means no dependencies; skip the rest of this guide and proceed directly
to implementation.

---

## 2. Locating Predecessor Tasks in `tasks.md`

Once you have a dependency list, verify each predecessor exists and is complete.

### Step 1 — Find the status table row

The summary table at the top of `tasks.md` has a `Status` column:

```
| T17-01 | Create `task-implement/references/implementation-guide.md` | B | — | [x] |
| T17-02 | Create `task-implement/references/dependency-checking.md`  | B | — | [ ] |
```

Locate the relevant row with `grep` in `<TASKS_FILE>` (e.g. `specs/phases/phase-<NN>/tasks.md`):

```bash
grep "^| <TASK-ID>" "<TASKS_FILE>"
```

### Step 2 — Read the status marker

| Marker | Meaning |
|---|---|
| `[ ]` | **Incomplete** — the task has not been started |
| `[-]` | **In progress** — the task has been started but is not done |
| `[x]` | **Complete** — the task is finished and verified |

### Step 3 — Cross-check the task heading

For a definitive answer, locate the task's detail block and check for any completion note below
the heading:

```bash
grep -A2 "### <TASK-ID>" "<TASKS_FILE>"
```

If the status table shows `[x]` and the task heading block has no outstanding checklist items,
the predecessor is satisfied.

---

## 3. Detecting an Incomplete Predecessor

A predecessor is **blocking** when its status marker is `[ ]` (pending) or `[-]` (in progress).

Quick detection command (returns non-empty output when the task is NOT yet complete):

```bash
grep "^| <TASK-ID>" "<TASKS_FILE>" | grep -v "\[x\]"
```

If this command returns output, the predecessor is incomplete and the current task **must not
proceed**.

### Example

```bash
# Check whether T17-01 is complete before running T17-14
grep "^| T17-01" specs/phases/phase-17/tasks.md | grep -v "\[x\]"
# Empty output → T17-01 is complete; safe to proceed
# Non-empty output → T17-01 is still pending or in progress; must stop
```

---

## 4. Escalation Paths — What to Do When a Blocking Dependency Is Found

When one or more predecessor tasks are incomplete, **do not proceed with implementation**.
Instead:

### 4.1 Surface the blocker to the user

Report each incomplete predecessor clearly:

```
⛔ Blocked: T17-14 cannot start because the following predecessor tasks are incomplete:
  - T17-02 [ ] — Create task-implement/references/dependency-checking.md
  - T17-03 [ ] — Create task-implement/references/troubleshooting.md

Complete those tasks first, then re-run this task.
```

Include the full task title (not just the ID) so the user immediately knows what work is needed.

### 4.2 Do not partially implement

Even if only one predecessor out of several is incomplete, the entire task must wait. Partial
implementations against a broken dependency chain risk inconsistent state and wasted work.

### 4.3 Offer a path forward

After surfacing the blocker, suggest the immediate next action:

- If the blocking task has no dependencies of its own: offer to run it immediately.
- If the blocking task also has unmet dependencies: recurse and surface those as well.
- If the user explicitly instructs you to bypass the check (override): note the override in
  the run log but do not hide the warning.

### 4.4 Re-check after the predecessor completes

Once the user has completed the predecessor tasks, re-run the dependency check before resuming.
Never assume a predecessor is complete based on memory from an earlier turn — always re-read the
status marker from `tasks.md`.

---

## 5. Quick-Reference Checklist

Use this checklist at the start of every `task-implement` run:

```
[ ] Read the Depends on: field for the target task
[ ] If "—", skip dependency checking and proceed to implementation
[ ] For each listed predecessor, check its status marker in tasks.md
[ ] All predecessors show [x] → safe to proceed
[ ] Any predecessor shows [ ] or [-] → stop, surface blocker to user, do not implement
```
