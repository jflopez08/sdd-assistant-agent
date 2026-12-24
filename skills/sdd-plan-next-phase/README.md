# sdd-plan-next-phase

Draft the next phase section in `specs/plan.md` based on current exit status and open requirements.

## What it does

Guides you through writing the `## Phase N+1` section in `specs/plan.md`. Reads the current
phase's task completion and validation gate status, identifies open requirements and carry-forwards,
and scaffolds all five required subsections: Objectives, Deliverables, Non-Goals, Dependencies, and
Exit Criteria. Presents the draft for review before writing — does not populate `specs/tasks.md`
(that is `sdd-populate-tasks`'s job).

## How to invoke

```
sdd-plan-next-phase
Plan the next phase for my SDD project
Draft the Phase 5 section in plan.md
What should the next phase contain?
Help me write the Phase N+1 section after rotation
```

## Example output

Question: `Plan the next phase for my SDD project`

Normal response:
> ```
> Current phase: 4
> Tasks: 12 / 12 complete
> Gates: 3 pass, 0 pending, 0 fail
>
> No carry-forwards identified.
> Open requirements: 2 unaddressed in specs/requirements.md.
>
> Draft — Phase 5 — Documentation and Distribution:
>
>   ## Phase 5 — Documentation and Distribution
>
>   **Target Release:** `v1.10.0`
>
>   ### Objectives
>   1. Create README.md for all skills missing one
>   ...
>
> Accept, edit, or abort?
> ```

## Workflow structure

1. **Determine the current phase** — reads `specs/plan.md` for the highest numbered `## Phase N` heading
2. **Read current phase exit status** — counts complete/incomplete tasks and gate results from `specs/validation.md`
3. **Read open requirements** — identifies requirements not yet addressed by completed phases
4. **Identify carry-forwards** — collects incomplete tasks, failing gates, unaddressed requirements, and promoted non-goals
5. **Draft Phase N+1 section** — scaffolds all five required subsections from carry-forwards and open requirements
6. **Present for review** — shows full draft in a code block; waits for `accept`, `edit`, or `abort`
7. **Write to `specs/plan.md`** — appends the accepted section immediately after the last Phase N content

## Required output sections

| Subsection | Required |
|-----------|----------|
| `### Objectives` | ✅ |
| `### Deliverables` | ✅ |
| `### Non-Goals for Phase N+1` | ✅ |
| `### Dependencies` | ✅ |
| `### Exit Criteria` | ✅ |

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| sdd-rotate-phase | Run before this skill when a phase has just been completed |
| sdd-populate-tasks | Run after this skill to generate `specs/tasks.md` from the approved phase section |
| git-workflows | Commit and branch conventions for `plan.md` changes |
| github-cli | Open a PR after adding the Phase N+1 section |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
