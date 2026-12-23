# Task Ordering Guide — `tasks.md`

Authoritative reference for the dependency-order rule applied when generating or auditing a
`specs/tasks.md` file in a spec-driven development (SDD) project.

---

## Contents

- [What Is a Dependency?](#what-is-a-dependency)
- [Ordering Algorithm — Leveled BFS](#ordering-algorithm--leveled-bfs)
- [Before / After Reordering Example](#before--after-reordering-example)
- [Edge Cases](#edge-cases)
- [Summary](#summary)

---

## What Is a Dependency?

A **dependency** is an explicit reference in the `Deps` column of the `specs/tasks.md` task table.
It means the referenced task(s) **must be complete** before the depending task can begin.

```
| ID     | Title                        | WS | Deps       | Status |
|--------|------------------------------|----|------------|--------|
| T19-01 | Create task-ordering-guide   | B  | —          | [ ]    |
| T19-02 | Create companion-skills.md   | B  | —          | [ ]    |
| T19-13 | Rewrite SKILL.md             | A  | T19-01,    | [ ]    |
|        |                              |    | T19-02     |        |
```

In the example above, `T19-13` depends on both `T19-01` and `T19-02`. A task with `—` in `Deps`
has no prerequisites and may start immediately.

**Rule:** Only entries listed in the `Deps` column constitute formal dependencies. Comments,
ordering conventions, or workstream groupings are not dependencies unless they appear there.

---

## Ordering Algorithm — Leveled BFS

Task lists must be ordered by **dependency tier**, computed using a leveled
breadth-first search (BFS) of the dependency graph.

### Algorithm

1. **Build the graph.** Each task is a node. For each task with a non-empty `Deps` column, add
   a directed edge from each listed prerequisite to that task.

2. **Assign Tier 0.** Every task with no prerequisites (empty `Deps`) is placed in **Tier 0**.

3. **Assign higher tiers.** For each remaining task, its tier is:

   ```
   tier(T) = 1 + max( tier(dep) for dep in deps(T) )
   ```

   Repeat until all tasks have been assigned. This is the leveled-BFS expansion: process all
   Tier-0 tasks first, then derive Tier-1 from them, and so on.

4. **Sort within each tier.** Tasks at the same tier level are ordered alphabetically by task ID
   (e.g., `T19-01` before `T19-02`), or by workstream convention if the project specifies one.

5. **Emit the ordered list.** Write tasks tier-by-tier, Tier 0 first.

### Pseudocode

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
        EMIT ERROR: "Cycle detected — see cycle-detection section"

    return result
```

---

## Before / After Reordering Example

The following task list is **out of order** — `T-03` is listed before its prerequisite `T-04`
is defined, and `T-01` (which nothing depends on yet) appears in the middle.

### Before (incorrect order)

| ID    | Title              | Deps  |
|-------|--------------------|-------|
| T-03  | Deploy service     | T-04  |
| T-02  | Write tests        | T-01  |
| T-04  | Build image        | T-01  |
| T-01  | Scaffold project   | —     |

### Dependency graph

```
T-01 ──► T-02
     └──► T-04 ──► T-03
```

### Tier assignment

| Tier | Tasks       | Reason                                   |
|------|-------------|------------------------------------------|
| 0    | T-01        | No prerequisites                         |
| 1    | T-02, T-04  | Both depend only on T-01 (Tier 0)        |
| 2    | T-03        | Depends on T-04 (Tier 1)                 |

### After (correct order)

| ID    | Title              | Deps  |
|-------|--------------------|-------|
| T-01  | Scaffold project   | —     |
| T-02  | Write tests        | T-01  |
| T-04  | Build image        | T-01  |
| T-03  | Deploy service     | T-04  |

`T-02` and `T-04` appear before `T-03` because they are at a lower tier. Within Tier 1, `T-02`
precedes `T-04` alphabetically.

---

## Edge Cases

### No dependencies

When no task has any prerequisites, all tasks are in Tier 0.
Order them alphabetically by task ID within the tier:

```
T-01, T-02, T-03, T-04   // all Tier 0 → alphabetical
```

### Cycle detected → emit error and halt

A cycle exists when the BFS completes but the result set contains fewer tasks than the full
task list (i.e., `len(result) != len(tasks)`). This means at least one group of tasks was
never reached because every member had an unsatisfied in-degree.

**Emit an error and stop.** Do not produce a partial ordering.

Example error message:

```
ERROR: Circular dependency detected in tasks.md.
Tasks involved: T-07, T-08, T-09
  T-07 → T-08 → T-09 → T-07

Resolution: break the cycle by removing at least one dependency edge
or restructuring the tasks so the work flows in one direction.
```

To identify the cycle, collect all tasks not in `result` and trace their `Deps` entries to
find the loop.

### Diamond dependency

A task that depends on two tasks which both share a common ancestor is valid and handled
naturally by the algorithm. The tier of the leaf task is set by its deepest dependency.

```
T-01 ──► T-02 ──┐
     └──► T-03 ──► T-04
```

- T-01: Tier 0
- T-02, T-03: Tier 1
- T-04: Tier 2 (max of T-02 tier=1, T-03 tier=1, plus 1)

### Self-reference

A task that lists itself in `Deps` is a degenerate cycle. Treat it identically to a circular
dependency: emit an error and halt.

---

## Summary

| Situation               | Rule                                                    |
|-------------------------|---------------------------------------------------------|
| No prerequisites        | Tier 0; sort alphabetically by task ID                 |
| Has prerequisites       | `tier = 1 + max(tier of deps)`                         |
| Multiple deps           | Use the highest-tier dep to determine the task's tier  |
| Same tier               | Sort alphabetically by task ID within the tier         |
| Cycle detected          | Emit error, halt — never produce a partial ordering    |
| Self-referencing task   | Treat as a cycle; emit error and halt                  |
