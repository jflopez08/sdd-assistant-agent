# Troubleshooting — `sdd-populate-tasks`

Common failure modes when running `sdd-populate-tasks`, with diagnostic steps and remediation
actions for each.

---

## Contents

- [Failure Mode 1 — `plan.md` Phase Section Not Found](#failure-mode-1--planmd-phase-section-not-found)
- [Failure Mode 2 — Deliverable Without a Clear Owner](#failure-mode-2--deliverable-without-a-clear-owner)
- [Failure Mode 3 — Ambiguous Dependency Chain](#failure-mode-3--ambiguous-dependency-chain)
- [Failure Mode 4 — Task ID Collision with Existing `tasks.md` Entries](#failure-mode-4--task-id-collision-with-existing-tasksmd-entries)
- [Failure Mode 5 — Verification Step Missing from a Generated Task](#failure-mode-5--verification-step-missing-from-a-generated-task)
- [Quick Lookup Table](#quick-lookup-table)

---

## Failure Mode 1 — `plan.md` Phase Section Not Found

### Symptom

The skill cannot locate the requested phase heading in `plan.md`. The agent reports an error such
as "Phase N section not found" or produces an empty task list.

### Diagnostic steps

1. Open `specs/plan.md` and search for the heading `## Phase N —` (where N is the requested
   phase number).
2. Check for heading-level mismatches — the phase must be a level-2 heading (`##`), not `#`,
   `###`, or a plain bold line.
3. Check for encoding issues: en-dashes (`–`) and em-dashes (`—`) look similar but are not
   interchangeable. The skill expects `## Phase N —` (em-dash, U+2014).
4. Check that the file path passed to the skill is correct (`specs/plan.md`, not
   `docs/plan.md` or a snapshot copy).

### Remediation

- If the heading is missing: add `## Phase N — <Phase Title>` to `plan.md` at the correct
  position and re-run the skill.
- If the heading uses the wrong level or punctuation: correct the heading in `plan.md`.
- If the file path is wrong: pass the correct path when invoking the skill.

---

## Failure Mode 2 — Deliverable Without a Clear Owner

### Symptom

A deliverable listed under `### Deliverables` has no workstream tag and no owner field, so the
skill cannot assign a responsible party or workstream grouping. The generated task block has an
empty or placeholder `Workstream` field.

### Diagnostic steps

1. Locate the deliverable text in `plan.md`. Check whether it is nested under an
   `#### Workstream X — <Name>` sub-heading.
2. Check whether the deliverable line contains an explicit owner annotation
   (e.g. `(owner: team-name)` or `**Owner:** …`).
3. If neither is present, the deliverable is unowned.

### Remediation

- **Preferred:** Add the deliverable under the appropriate `#### Workstream X — <Name>` heading
  in `plan.md`, then re-run the skill.
- **Fallback:** If workstream grouping is not applicable, add a single `## Tasks` section header
  (no workstream) to `plan.md` so the skill emits a flat task list without an empty workstream
  column.
- Do not invent a workstream assignment — only use what the plan states or a human approves.

---

## Failure Mode 3 — Ambiguous Dependency Chain

### Symptom

Two or more tasks appear to depend on each other (a cycle), or the stated dependencies in
`plan.md` produce a dependency graph with no valid topological ordering. The skill reports
"Cycle detected" and halts without emitting a task list.

### Diagnostic steps

1. Read the `### Dependencies` block in the relevant phase section of `plan.md`.
2. List every `(X requires Y)` or `(Y blocks X)` statement and draw the directed edges.
3. Check for a cycle: follow each chain of edges and verify it terminates. A cycle exists if
   you can return to a starting node by following directed edges.
4. Check for ambiguous language such as "X and Y should be done together" — this does not
   state a direction and should not be modelled as a dependency at all.

### Remediation

- If a genuine cycle exists in the plan: return to the plan author to resolve the ordering
  conflict. The plan must be fixed before the skill can run.
- If the cycle was introduced by an over-zealous dependency inference: remove the inferred edge
  that is not supported by one of the three valid dependency sources (explicit plan dependency,
  inferred file dependency, or same-workstream ordering). See
  [`task-ordering-guide.md`](task-ordering-guide.md) for the authoritative rules.
- If the language is ambiguous: treat the deliverables as independent (no edge) and note the
  ambiguity in a comment on the relevant task block.

---

## Failure Mode 4 — Task ID Collision with Existing `tasks.md` Entries

### Symptom

The skill generates a task ID (e.g. `T21-03`) that already exists in `specs/tasks.md` from a
prior run or a manually authored block. The collision is either silently overwritten or causes
the skill to emit a duplicate entry.

### Diagnostic steps

1. Open `specs/tasks.md` and search for the candidate task ID (e.g. `T21-03`).
2. Determine whether the existing entry is for the same deliverable (a safe duplicate) or a
   different deliverable (a true collision).
3. Check the task index table for the highest existing `T<phase>-XX` number in the phase to
   identify the correct starting ID for the new batch.

### Remediation

- **Safe duplicate (same deliverable):** The skill is being re-run over already-populated tasks.
  Decide whether to overwrite (diff first), merge, or skip. Default: show a diff and ask the
  user before overwriting.
- **True collision (different deliverable):** Resume ID numbering from `max(existing ID) + 1`
  for the current phase. Update the task index table accordingly.
- Never renumber IDs that are already referenced by other tasks' `Dependencies` fields — doing
  so silently breaks the dependency graph.

---

## Failure Mode 5 — Verification Step Missing from a Generated Task

### Symptom

A generated task block has an empty `Validation` section, a placeholder such as
`# Manual: verify manually`, or is missing the `Validation` field entirely. The task cannot be
automatically verified when it is run.

### Diagnostic steps

1. Check whether the corresponding exit criterion in `plan.md`'s `### Exit Criteria` section
   provides a shell-checkable condition (file exists, line count, script output).
2. If no exit criterion exists for this deliverable, the validation gap originates in the plan,
   not the skill.
3. Check whether the deliverable is a subjective artefact (e.g. "design sign-off",
   "review approved") — these legitimately cannot be expressed as a runnable command.

### Remediation

- **Shell-checkable criterion exists in the plan:** Add the concrete `bash` command to the
  `Validation` block. Use the patterns from [`quick-reference.md`](quick-reference.md) §
  "Exit Criteria → Validation Block Mapping".
- **No exit criterion in the plan:** Generate a minimal shell check from the deliverable
  description (e.g. `test -f path/to/file.md`) and add a comment noting the gap:
  ```bash
  test -f path/to/file.md
  # Note: no exit criterion in plan.md — minimal file-existence check only.
  ```
- **Subjective artefact:** Use the `# Manual:` prefix convention:
  ```
  # Manual: confirm design sign-off has been obtained before marking complete
  ```
  This is the only valid reason to leave a task without a runnable command.

---

## Quick Lookup Table

| Failure Mode | Key Signal | First Diagnostic Action |
|---|---|---|
| Phase section not found | Empty task list or "not found" error | Check `## Phase N —` heading in `plan.md` |
| Deliverable without owner | Empty workstream column | Check for `#### Workstream` sub-heading |
| Ambiguous dependency chain | "Cycle detected" halt | Draw the dependency graph; find the loop |
| Task ID collision | Duplicate `T<N>-XX` in `tasks.md` | Search existing file for the colliding ID |
| Missing verification step | Empty or `# Manual:` validation | Check `### Exit Criteria` in `plan.md` |
