# sdd-rotate-phase

Complete the current SDD phase, snapshot its artifacts into `specs/phases/phase-XX/`, and prepare `specs/tasks.md` and `specs/validation.md` for the next phase.

## What it does

Executes the full phase-rotation ceremony for spec-driven development projects. Validates that
all tasks are `[x]` and all gates are passing, then: updates `CHANGELOG.md` and `specs/plan.md`
(marks phase complete, trims completed phase detail), creates the `specs/phases/phase-XX/`
snapshot (frozen `plan.md`, `tasks.md`, `validation.md`, `notes.md`), clears root `specs/tasks.md`
and `specs/validation.md` for the next phase, and commits + optionally tags the result.

## How to invoke

```
/sdd-rotate-phase
/sdd-rotate-phase 02
Complete the current phase and start the next one
Rotate phase 01 of the SDD project
Snapshot phase and start next phase
Finish phase and prepare phase N+1
```

## Example output

Question: `/sdd-rotate-phase`

Normal response:
> ```
> ✅ Phase 27 complete
>
> Snapshot created:  specs/phases/phase-27/
> Frozen:            tasks.md, validation.md, plan.md (phase excerpt), notes.md
> Rotated:           specs/tasks.md, specs/validation.md (cleared for Phase 28)
> Plan updated:      Phase 27 marked ✅ Complete
> Changelog updated: CHANGELOG.md
>
> Next steps:
>   - Populate specs/tasks.md with Phase 28 tasks from specs/plan.md
>   - Update specs/validation.md with Phase 28 acceptance criteria
>   - Run /sdd-status when tasks are added
> ```

## Workflow structure

0. **Determine phase numbers** — reads current phase from `specs/tasks.md` or `specs/plan.md`; computes next phase
1. **Validate phase completion** — confirms all tasks `[x]`, gates passing, exit criteria satisfied
2. **Update progress documents** — `CHANGELOG.md` entry, `specs/plan.md` status + detail trim, `specs/phases/README.md` row
3. **Create phase snapshot** — writes `specs/phases/phase-XX/` with all four files (tasks, validation, plan excerpt, notes)
4. **Rotate root files** — clears `specs/tasks.md` and `specs/validation.md` with fresh Phase N+1 headers
5. **Git operations** — stages, commits, optional version tag and push
6. **Report summary** — lists every artifact touched

## File placement rule

All snapshot and rotated files **must** be written inside `specs/` — never at the project root.

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| sdd-docs | Understand or set up the full SDD document layout |
| sdd-status | Commit in-progress state mid-phase without rotating |
| sdd-plan-next-phase | Draft the Phase N+1 section after rotation |
| sdd-populate-tasks | Populate `specs/tasks.md` after rotation |
| task-implement | Implement remaining tasks before rotation if needed |
| release-prepare | Draft `RELEASE_NOTES.md` when the phase carries a version tag |
| release-publish | Tag + publish when the phase boundary is also a release |
| git-workflows | Commit format and tag conventions at phase boundaries |
| github-cli | Create a phase-completion PR or GitHub Release |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
