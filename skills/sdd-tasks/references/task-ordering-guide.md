# Task Ordering Guide — `sdd-tasks`

Authoritative guide to dependency modeling, leveled-BFS topological ordering, and cycle
detection when populating or validating `specs/phases/phase-<NN>/tasks.md`. Absorbs and
modernizes the ordering algorithm from legacy `sdd-populate-tasks`.

---

## Contents

- [Valid Dependency Sources](#valid-dependency-sources)
- [Leveled-BFS Topological Ordering](#leveled-bfs-topological-ordering)
- [Cycle Detection & Reporting](#cycle-detection--reporting)
- [Worked Example A — Linear Chain](#worked-example-a--linear-chain)
- [Worked Example B — Diamond Dependency](#worked-example-b--diamond-dependency)
- [Practical Ordering Notes](#practical-ordering-notes)
- [Summary Table](#summary-table)

---

## Valid Dependency Sources

When mapping `specs/phases/phase-<NN>/plan.md` deliverables to tasks, admit a dependency edge
`(prerequisite, dependent)` **only** from these three sources:

1. **Explicit plan dependency:** The plan's `### Dependencies` block states that deliverable Y
   requires deliverable X.
2. **Inferred file dependency:** Task B consumes a file produced by Task A (for example, a
   reference doc or schema that Task B reads or validates).
3. **Same-workstream ordering:** Sequential deliverables within the same workstream that build
   directly on each other (e.g. `B1 → B2 → B3`) unless the plan states they are independent.

> **Rule:** Shared topic or shared workstream membership alone is **not** a dependency. Over-
> linking tasks destroys parallelism and risks artificial cycles.

---

## Leveled-BFS Topological Ordering

Tasks in the `### Task Index` table must be ordered strictly from least dependencies to most
dependencies so that **no task depends on a task appearing below it**.

### Algorithm Steps

1. **Build the directed graph:** Collect every task ID `T` and every valid dependency edge
   `(D → T)` meaning "`D` must finish before `T` starts".
2. **Compute in-degrees:** `in_degree[T]` is the number of prerequisites of `T`.
3. **Seed Tier 0:** Place every task with `in_degree == 0` into `queue`, sorted ascending by
   task ID.
4. **Process tier-by-tier (BFS):**
   - Emit every task `T` in the current tier (sorted ascending by task ID).
   - For each successor `S` of `T`, decrement `in_degree[S]`. When it hits `0`, add `S` to
     `next_queue`.
   - Sort `next_queue` ascending by task ID, increment `tier`, and repeat until empty.
5. **Verify completeness (cycle check):** If the number of emitted tasks is less than the
   total number of tasks, the remaining tasks contain at least one directed cycle.
6. **Verify tier invariant:** For every task `T` with prerequisites:
   ```text
   tier(T) = 1 + max(tier(dep) for dep in deps(T))
   ```

### Reference Pseudocode

```text
function topological_order(tasks, deps):
    in_degree = {t: 0 for t in tasks}
    adjacency = {t: [] for t in tasks}

    for each task T in tasks:
        for each D in deps[T]:
            if D not in tasks:
                EMIT ERROR: "Unknown dependency {D} referenced by {T}"
            adjacency[D].append(T)
            in_degree[T] += 1

    queue = sorted([t for t in tasks if in_degree[t] == 0])
    result = []
    tier = 0

    while queue is not empty:
        next_queue = []
        for T in queue:
            result.append((tier, T))
            for S in adjacency[T]:
                in_degree[S] -= 1
                if in_degree[S] == 0:
                    next_queue.append(S)
        queue = sorted(next_queue)
        tier += 1

    if len(result) != len(tasks):
        remaining = sorted(set(tasks) - {t for _, t in result})
        EMIT ERROR: "Cycle detected among tasks: " + ", ".join(remaining)
        HALT

    return result
```

---

## Cycle Detection & Reporting

Never emit a partial, reordered, or "best-effort" `tasks.md` when a cycle is detected.

### Diagnostic Procedure

1. Collect all unemitted tasks (`in_degree > 0` when BFS stops).
2. Trace a directed path along `deps[T]` restricted to unemitted tasks until a task ID
   repeats — that closed loop is the exact cycle (e.g. `T33-02 → T33-04 → T33-02`).
3. Report the error in this format and **halt**:

```text
ERROR: Circular dependency detected in Phase <NN> task graph.
Cycle path: T<N>-XX -> T<N>-YY -> T<N>-XX
Affected unemitted tasks: T<N>-XX, T<N>-YY, ...
Action: Fix the conflicting dependency in specs/phases/phase-<NN>/plan.md (or remove an
unsupported inferred edge) before re-running sdd-tasks.
```

### Common Root Causes

- An inferred edge added between two tasks that actually only share a topic.
- Ambiguous wording in `plan.md` ("X and Y should be aligned together") modeled as two
  opposing edges (`X → Y` and `Y → X`).
- A genuine design cycle in `plan.md` requiring a maintainer decision to break the loop
  (often by extracting a shared interface/schema task into Tier 0).

---

## Worked Example A — Linear Chain

**Plan excerpt:**
- Workstream B: `B1` (`task-ordering-guide.md`), `B2` (`schema-and-validation.md`)
- Workstream A: `A1` (Write `SKILL.md` incorporating `B1` and `B2`)

**Edges:** `T33-01 → T33-03`, `T33-02 → T33-03`.

**Tier assignment:**

| Tier | Tasks | Reason |
|------|-------|--------|
| 0 | `T33-01`, `T33-02` | No prerequisites |
| 1 | `T33-03` | Depends on both Tier-0 tasks |

**Task Index output:**

| Task ID | Title | Workstream | Dependencies | Done |
|---------|-------|------------|--------------|------|
| T33-01 | Create `task-ordering-guide.md` | B | — | [ ] |
| T33-02 | Create `schema-and-validation.md` | B | — | [ ] |
| T33-03 | Write `SKILL.md` | A | T33-01, T33-02 | [ ] |

---

## Worked Example B — Diamond Dependency

**Plan excerpt:**
- `A`: Scaffold module structure
- `B`: Write unit tests (requires `A`)
- `C`: Write integration tests (requires `A`)
- `D`: Update CI pipeline (requires `B` and `C`)

**Edges:** `T34-01 → T34-02`, `T34-01 → T34-03`, `T34-02 → T34-04`, `T34-03 → T34-04`.

**Tier assignment:**

| Tier | Tasks | Reason |
|------|-------|--------|
| 0 | `T34-01` | No prerequisites |
| 1 | `T34-02`, `T34-03` | Both depend only on `T34-01` (Tier 0) |
| 2 | `T34-04` | Depends on `T34-02` and `T34-03` (both Tier 1) |

**Task Index output:**

| Task ID | Title | Workstream | Dependencies | Done |
|---------|-------|------------|--------------|------|
| T34-01 | Scaffold module structure | A | — | [ ] |
| T34-02 | Write unit tests | B | T34-01 | [ ] |
| T34-03 | Write integration tests | B | T34-01 | [ ] |
| T34-04 | Update CI pipeline | C | T34-02, T34-03 | [ ] |

---

## Practical Ordering Notes

- **One global namespace:** Task IDs increment sequentially across the entire phase
  (`T<N>-01`, `T<N>-02`, …) and do **not** reset per workstream. Tier 0 often mixes tasks from
  multiple workstreams.
- **Presentation vs. execution order:** The `### Task Index` table is strictly sorted by
  dependency tier (execution order). Task body blocks below are grouped by workstream
  (`## Workstream A — …`, `## Workstream B — …`) matching `phase-file-examples/tasks.md`
  for readability.
- **Compact range notation:** For final audit/closeout tasks that depend on every preceding
  task, display ranges like `T33-01–T33-12` are acceptable in prose, while the validation
  check expands every range to individual directed edges. Prefer explicit comma-separated IDs
  in the `Dependencies` column whenever concise so grep checks remain unambiguous.
- **Parallel opportunities line:** Directly beneath the Task Index, summarize tasks sharing
  the same tier with disjoint `Expected changes` files.

---

## Summary Table

| Situation | Rule |
|-----------|------|
| No prerequisites | Tier 0; sort ascending by task ID |
| Multiple prerequisites | `tier = 1 + max(tier of deps)` |
| Same tier, multiple workstreams | Sort ascending by task ID |
| Unknown dependency ID | Emit error and halt |
| Cycle detected | Print cycle path, emit error, and halt (no partial output) |
| Task body ordering | Grouped by workstream (`## Workstream <Letter> — <Name>`) |
| Task Index ordering | Strictly by dependency tier (zero forward references) |
