# sdd-populate-tasks

Read a `specs/plan.md` phase section and generate a fully populated `specs/tasks.md` with task IDs, steps, verification blocks, and dependency chains.

## What it does

Translates a completed `## Phase N` section in `specs/plan.md` into a ready-to-execute
`specs/tasks.md`. Decomposes each deliverable into one or more verifiable tasks, assigns
`T<phase>-XX` IDs, infers dependency chains, maps exit criteria to validation blocks, and
applies topological ordering (Tier 0 first). Always presents the draft for review before
writing unless the user explicitly asks for direct write.

## How to invoke

```
Populate tasks.md from Phase 9 of plan.md
Generate a tasks.md for the current phase
Break down the Phase 5 deliverables into tasks
Create the task list for Phase 8
Translate plan.md Phase 3 into tasks.md
```

## Example output

Question: `Populate tasks.md from Phase 28 of plan.md`

Normal response:
> ```
> Phase 28 — Skill READMEs and Enhancements
> Deliverables: 12 skills × README, plus 5 enhancement tasks
> Generated: 17 tasks, 4 workstreams
>
> Task index (topological order):
>   T28-01  Create README for sdd-docs             Workstream 1  Deps: —
>   T28-02  Create README for git-workflows         Workstream 1  Deps: —
>   ...
>   T28-17  Snapshot Phase 28 and release v1.22.0   Workstream 9  Deps: T28-06, T28-09, ...
>
> Write to specs/tasks.md? (yes / adjust)
> ```

## Workflow structure

0. **Identify target phase** — from user input or current `specs/tasks.md` header; confirms if ambiguous
1. **Read the phase section** — captures Objectives, Deliverables, Non-Goals, Dependencies, Exit Criteria
2. **Map deliverables to tasks** — applies decomposition rules (1 file → 1 task; compound → 2 tasks when ordering matters)
3. **Draft each task block** — Objective, Expected changes, Dependencies, Implementation Steps, Validation, Gate
4. **Assemble `tasks.md`** — applies topological ordering; presents full draft for review
5. **Write on approval** — `write_file` or `apply_diff` on user confirmation; runs pre-commit checks inline before committing

## Task ordering rule

Tasks are ordered from fewest to most dependencies (leveled BFS). Tier 0 (no prerequisites) appears first; higher tiers follow. Cycle detection halts with an error — no partial or invalid ordering is produced.

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| sdd-docs | Initial SDD workspace setup and `tasks.md` format rules |
| sdd-rotate-phase | Snapshot and rotate at phase close |
| sdd-plan-next-phase | Draft the phase section that this skill then translates into tasks |
| git-workflows | Commit conventions for `tasks.md` changes |
| github-cli | Open a PR after populating `specs/tasks.md` |
| task-implement | Implement a single task from the generated list |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
