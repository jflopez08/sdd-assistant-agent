# sdd-docs

Create and maintain spec-driven development (SDD) documents with phase snapshots.

## What it does

Establishes a streamlined spec-driven development workflow with five core documents
(`requirements.md`, `plan.md`, `tasks.md`, `validation.md`, `constitution.md`) and a phase
snapshot system. All spec files live in `specs/` — never at the project root. Root files
represent current intent and work, while `specs/phases/` contains frozen snapshots of executed
phases for auditability. Also supports three optional governance documents (`decisions.md`,
`risk-register.md`, `spec-index.md`) and starter templates for each document.

## How to invoke

```
create SDD documents
set up spec-driven development
initialize SDD project
rotate phase documents
create phase snapshot
help with SDD workflow
```

## Example output

Question: "Initialize SDD for my project"

Normal response:
> Created SDD structure:
>
> ```text
> .
> ├── requirements.md    # Problem statement, goals, constraints
> ├── plan.md           # Multi-phase roadmap, architecture
> ├── tasks.md          # Current phase tasks
> ├── validation.md     # Acceptance criteria
> ├── constitution.md   # Ground rules, standards
> └── phases/
>     └── README.md     # Snapshot navigation guide
> ```
>
> Start by documenting requirements, then develop the multi-phase plan. When a phase completes,
> snapshot it to `phases/phase-01/` before starting the next phase.

## Workflow structure

**Core documents:**

- **`specs/requirements.md`** — why (problem, goals, users, constraints); never rotated
- **`specs/plan.md`** — how (multi-phase roadmap, architecture, tradeoffs); snapshotted each phase
- **`specs/tasks.md`** — what (current phase actionable tasks with IDs, steps, verification); rotated at phase end
- **`specs/validation.md`** — done (acceptance criteria, test plans, exit gates); rotated at phase end
- **`specs/constitution.md`** — rules (standards, conventions, agent rules, security); never rotated
- **`specs/phases/`** — history (frozen snapshots of completed phases)

**Phase snapshot and rotation:**

1. Create `specs/phases/phase-XX/`
2. Copy `tasks.md`, `validation.md`, and phase plan excerpt into `specs/phases/phase-XX/`
3. Write `specs/phases/phase-XX/notes.md` — deviations, lessons learned, follow-ups
4. Update `specs/phases/README.md` with a new row
5. Clear root `specs/tasks.md` and `specs/validation.md` for the next phase
6. Mark phase complete in `specs/plan.md`

**Task ordering rule:** Tasks in `specs/tasks.md` are always ordered from fewest to most
dependencies (topological BFS). Tier 0 (no prerequisites) first; higher tiers follow. Circular
dependencies halt with an error — no partial ordering is produced.

**Optional documents:** `specs/decisions.md` (ADR log), `specs/risk-register.md` (risk tracking),
`specs/spec-index.md` (capability map) — append-only; never rotated.

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| sdd-rotate-phase | Snapshot + rotate at phase close; archives completed phase artifacts |
| sdd-status | Commit in-progress state mid-phase without full task completion |
| sdd-validate | Validate `specs/` folder structure against `constitution.md` |
| sdd-plan-next-phase | Draft the Phase N+1 section in `plan.md` after rotation |
| sdd-populate-tasks | Translate a `plan.md` phase section into a fully populated `tasks.md` |
| task-implement | Implement a single task from `tasks.md` step-by-step |
| task-verify | Run verification commands for a completed task |
| task-commit | Stage and commit a completed task with a conventional commit message |
| task-merge | Review and merge a task PR into main |
| git-workflows | Branching strategy, conventional commit hygiene, and pre-merge checks |
| github-cli | Open PRs after task/phase commits, poll CI status, manage GitHub releases |
| release-prepare | Draft `RELEASE_NOTES.md` before cutting a version at phase close |
| release-publish | Tag and publish a version when the phase carries a release |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
