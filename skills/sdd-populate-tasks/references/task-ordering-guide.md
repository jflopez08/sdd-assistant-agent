# Task Ordering Guide — `sdd-populate-tasks`

Authoritative guide to the dependency-order algorithm used when generating a `specs/tasks.md` task
list from a `specs/plan.md` phase section.

> **Canonical source:** The core algorithm is defined in
> [`sdd-docs/references/task-ordering-guide.md`](../../sdd-docs/references/task-ordering-guide.md).
> This file adds `sdd-populate-tasks`-specific context on top of that foundation.

---

## Contents

- [What Is a Dependency (in the populate-tasks context)?](#what-is-a-dependency-in-the-populate-tasks-context)
- [Dependency-Order Algorithm](#dependency-order-algorithm)
- [Worked Example A — Two Deliverables, Linear Chain](#worked-example-a--two-deliverables-linear-chain)
- [Worked Example B — Diamond Dependency](#worked-example-b--diamond-dependency)
- [Populate-Tasks-Specific Notes](#populate-tasks-specific-notes)
- [Summary](#summary)

---

## What Is a Dependency (in the populate-tasks context)?

When translating a `plan.md` phase section into tasks, a dependency exists when:

1. **Explicit plan dependency** — the plan's `### Dependencies` block states that deliverable Y
   requires deliverable X. Map that to a task dependency: the task(s) producing X are prerequisites
   for the task(s) consuming Y.

2. **Inferred file dependency** — a task produces a file that a later task reads as input (e.g.
   a reference document that a SKILL.md rewrite must incorporate). The later task lists the
   producing task in its `Dependencies` field.

3. **Same-workstream ordering** — within a workstream whose deliverables build on each other
   (B1 → B2 → B3), each task depends on the task immediately preceding it unless the plan
   explicitly indicates they are independent.

**Rule:** Only these three sources constitute formal dependencies when populating tasks. Workstream
membership or a shared topic is not a dependency on its own.

---

## Dependency-Order Algorithm

Identical to the leveled BFS described in the canonical guide, applied here to the
deliverable-to-task graph you construct while running `sdd-populate-tasks`.

### Step-by-step

1. **Build the graph.** After mapping all deliverables to tasks (Step 2 of the skill), collect
   every dependency edge you have inferred or read from the plan. Each edge is a directed pair
   `(prerequisite task, dependent task)`.

2. **Assign Tier 0.** Every task with no prerequisites is placed in **Tier 0**. These are
   safe to start immediately.

3. **Assign higher tiers.** For each remaining task:

   ```
   tier(T) = 1 + max( tier(dep) for dep in deps(T) )
   ```

   Repeat until all tasks are assigned. Process tier-by-tier (BFS): resolve all Tier-0 tasks,
   then Tier-1, then Tier-2, and so on.

4. **Sort within each tier.** Tasks at the same tier are ordered alphabetically by task ID
   (e.g. `T9-01` before `T9-02`), or by the workstream grouping the plan specifies.

5. **Emit the Task Index.** Write tasks tier-by-tier into the `### Task Index` table, Tier 0
   first. The `Deps` column lists each prerequisite task ID, separated by commas (or `—` when
   there are none).

### Pseudocode (same as canonical guide)

```text
function topological_order(tasks):
    in_degree = {t: 0 for t in tasks}
    adjacency = {t: [] for t in tasks}

    for each task T:
        for each dep D in deps(T):
            adjacency[D].append(T)
            in_degree[T] += 1

    queue = sorted([t for t in tasks if in_degree[t] == 0])
    result = []
    tier = 0

    while queue is not empty:
        next_queue = []
        for T in queue:           // T is at current tier
            result.append((tier, T))
            for successor S in adjacency[T]:
                in_degree[S] -= 1
                if in_degree[S] == 0:
                    next_queue.append(S)
        queue = sorted(next_queue)
        tier += 1

    if len(result) != len(tasks):
        EMIT ERROR: "Cycle detected"

    return result
```

---

## Worked Example A — Two Deliverables, Linear Chain

**Phase section excerpt:**

```
### Deliverables
#### Workstream B — Reference Files
- **B1** task-ordering-guide.md (new reference document)
- **B2** companion-skills.md (new reference document)

#### Workstream A — SKILL.md
- **A1** Rewrite SKILL.md to incorporate B1 and B2
```

**Deliverable → task mapping:**

| Deliverable | Task ID  | Title                     |
|-------------|----------|---------------------------|
| B1          | T9-01    | Create task-ordering-guide.md |
| B2          | T9-02    | Create companion-skills.md    |
| A1          | T9-03    | Rewrite SKILL.md              |

**Dependency edges:**
- A1 reads B1 and B2 → `T9-03` depends on `T9-01` and `T9-02`
- B1 and B2 have no stated prerequisites → no edges from them

**Dependency graph:**

```
T9-01 ──┐
         ├──► T9-03
T9-02 ──┘
```

**Tier assignment:**

| Tier | Tasks        | Reason                                      |
|------|--------------|---------------------------------------------|
| 0    | T9-01, T9-02 | No prerequisites                            |
| 1    | T9-03        | Depends on T9-01 and T9-02 (both Tier 0)   |

**Task Index output:**

| Task ID | Title                         | WS | Deps           | Status |
|---------|-------------------------------|----|----------------|--------|
| T9-01   | Create task-ordering-guide.md | B  | —              | [ ]    |
| T9-02   | Create companion-skills.md    | B  | —              | [ ]    |
| T9-03   | Rewrite SKILL.md              | A  | T9-01, T9-02   | [ ]    |

---

## Worked Example B — Diamond Dependency

**Phase section excerpt:**

```
### Deliverables
- **A** Scaffold project structure
- **B** Write unit tests (requires A)
- **C** Write integration tests (requires A)
- **D** Update CI pipeline (requires B and C)
```

**Deliverable → task mapping:**

| Deliverable | Task ID  | Title                       |
|-------------|----------|-----------------------------|
| A           | T10-01   | Scaffold project structure  |
| B           | T10-02   | Write unit tests            |
| C           | T10-03   | Write integration tests     |
| D           | T10-04   | Update CI pipeline          |

**Dependency edges:**
- T10-02 depends on T10-01 (B requires A)
- T10-03 depends on T10-01 (C requires A)
- T10-04 depends on T10-02 and T10-03 (D requires B and C)

**Dependency graph:**

```
T10-01 ──► T10-02 ──┐
       └──► T10-03 ──► T10-04
```

**Tier assignment:**

| Tier | Tasks              | Reason                                            |
|------|--------------------|---------------------------------------------------|
| 0    | T10-01             | No prerequisites                                  |
| 1    | T10-02, T10-03     | Both depend only on T10-01 (Tier 0)               |
| 2    | T10-04             | Depends on T10-02 and T10-03 (both Tier 1)        |

**Task Index output:**

| Task ID | Title                      | WS | Deps              | Status |
|---------|----------------------------|----|-------------------|--------|
| T10-01  | Scaffold project structure | —  | —                 | [ ]    |
| T10-02  | Write unit tests           | —  | T10-01            | [ ]    |
| T10-03  | Write integration tests    | —  | T10-01            | [ ]    |
| T10-04  | Update CI pipeline         | —  | T10-02, T10-03    | [ ]    |

---

## Populate-Tasks-Specific Notes

### Infer dependencies from the plan, not from common sense

Only add a dependency when one of the three sources listed above supports it. Do not add
dependencies because two tasks are in the same workstream or happen to touch related topics.

### One sequential namespace across all workstreams

Task IDs increment globally (T9-01, T9-02, T9-03 …) — they do not reset at workstream
boundaries. This means the Tier-0 pool may contain tasks from multiple workstreams.

### Large range dependencies

When a final task depends on all previous tasks (common for snapshot / release tasks), write
the range compactly in the `Deps` column: `T9-01 – T9-N`. The algorithm still treats this as
individual edges for tier calculation; the range notation is display-only.

### Cycle detection = stop and report

If the plan section's stated dependencies produce a cycle, do not produce a partial task list.
Stop and report the cycle to the user in the format defined in the canonical guide.

---

## Summary

| Situation                          | Rule                                                     |
|------------------------------------|----------------------------------------------------------|
| No prerequisites                   | Tier 0; sort alphabetically by task ID                  |
| Explicit plan dependency           | Add directed edge; calculate tier from deps             |
| Inferred file dependency           | Add directed edge; calculate tier from deps             |
| Same-workstream ordering           | Chain tasks; each depends on its predecessor            |
| Multiple deps                      | `tier = 1 + max(tier of deps)`                          |
| Same tier, multiple workstreams    | Sort alphabetically by task ID within the tier          |
| Cycle detected                     | Emit error, halt — never produce a partial ordering     |
| Large range deps (snapshot tasks)  | Write compact range notation (e.g. `T9-01 – T9-16`)    |
