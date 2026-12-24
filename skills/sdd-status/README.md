# sdd-status

Update project status, commit in-progress SDD work, and sync documentation without completing a full phase.

## What it does

Provides a lightweight mid-phase checkpoint for spec-driven development projects. Reads `git status`
and `specs/tasks.md`, updates in-progress task markers, appends an in-progress note to
`CHANGELOG.md`, runs a consistency check (expected-change files exist), generates a Conventional
Commits message, and commits + pushes. Use this between tasks or at the end of a working session —
not for phase completion (use `sdd-rotate-phase` for that).

## How to invoke

```
/sdd-status
/sdd-status "feat(utils): implement network utilities"
Update the project status and commit progress
Sync the SDD docs and push a status commit
Commit my SDD progress
Checkpoint the current work
```

## Example output

Question: `/sdd-status`

Normal response:
> ```
> ✅ Status committed
>
> Branch:   feature/t28-09
> Commit:   b7e1a2f — docs(skills): update commit-patterns reference for sdd-status
> Modified: specs/tasks.md, skills/sdd-status/references/commit-patterns.md
> Phase:    Phase 28 — 9 tasks complete, 0 in progress, 8 remaining
> ```

## Workflow structure

1. **Analyze current state** — `git status --short`, reads `specs/tasks.md` and counts task states inline
2. **Update documentation** — marks tasks `[-]` or `[x]` as appropriate; appends to `CHANGELOG.md`
3. **Git operations** — `git add .`, generates or accepts a commit message, commits and pushes

## Conventional commit types

| Type | When to use |
|------|------------|
| `feat(<scope>)` | New capability or task delivered |
| `fix(<scope>)` | Bug fix |
| `docs(<scope>)` | Documentation only |
| `chore(<scope>)` | Build scripts, tooling, non-feature changes |
| `refactor(<scope>)` | Code change without feature or fix |
| `test(<scope>)` | Test-only changes |

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| sdd-docs | Understand or set up the full SDD document layout |
| sdd-rotate-phase | Snapshot + rotate at phase close (not just a status commit) |
| task-implement | Implement a single task step-by-step |
| task-commit | Preferred when a task is **fully complete** and ready for review |
| quick-commit | Commit miscellaneous changes directly to `main` without a PR |
| git-workflows | Branch strategy decisions during active development |
| github-cli | Open a PR after a status commit on a feature branch |

> **sdd-status vs task-commit:** Use `sdd-status` for in-progress checkpoints. Switch to
> `task-commit` once the task passes all verification gates and is ready for review.

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
