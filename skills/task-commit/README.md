# task-commit

Stage, commit, push, and open a PR for a completed and verified task from `tasks.md`.

## What it does

Handles the final Git step of a task pipeline. After `task-verify` passes, this skill reviews
the diff, stages relevant files, writes a Conventional Commits message derived from the task
Goal, commits, pushes to `feature/<task-id>`, and opens a pull request against `main` using
the `create_pull_request` tool (or falls back to `gh pr create`). Reports the commit SHA, PR URL,
and the next task ID to work on.

## How to invoke

```
Commit the task I just finished
Push and open a PR for T3A-01
Create a pull request for task T-05
git commit for this task
Stage and push task T-02 changes to GitHub
```

## Example output

Question: `Commit the task I just finished`

Normal response:
> ```
> Branch: feature/t32-03
> Files:  6 new files under skills/sdd-constitution/ (all within scope — staging all)
>
> Proposed commit message:
>   feat(skills): add sdd-constitution skill for phase 32
>
>   Add SKILL.md, README.md, references/, template, and evals for
>   sdd-constitution (part of the 8-skill SDD lifecycle alongside sdd-requirements,
>   sdd-plan, sdd-tasks, sdd-validation, sdd-governance, sdd-status, sdd-rotate-phase).
>   Refs T32-03
>
> Committed: a3f2c1d
> Pushed:    origin/feature/t32-03
> PR:        https://github.ibm.com/jfls/sdd-workflower-agent/pull/47
> Next task: T32-04
> ```

## Workflow structure

1. **Ensure a feature branch exists** — creates `feature/<task-id>` if not already on one
2. **Confirm verification passed** — stops if `task-verify` hasn't run
3. **Review the diff** — `git diff --stat` and `git status`; flags unexpected files
4. **Stage changed files** — targeted `git add` or `git add .` with justification
5. **Write the commit message** — `<type>(<scope>): <summary>` + `Refs <TASK-ID>`; waits for approval
6. **Commit** — `git commit -m`
7. **Push** — `git push origin <branch>`; handles no-upstream and non-fast-forward rejections
8. **Open a PR** — uses `create_pull_request` tool or `gh pr create` fallback
9. **Report** — commit SHA, PR URL, next task ID

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| git-workflows | Branching, commit history cleanup, rebase, push troubleshooting |
| github-cli | PR creation via `gh` CLI, reviewers, labels, milestones, draft PRs |
| qa-go | Go project — `go test`, `go vet`, `golangci-lint` |
| qa-rust | Rust project — `cargo test`, `cargo clippy`, `cargo fmt` |
| qa-python | Python project — `pytest`, `ruff`, `mypy` |
| release-prepare | Task completes a workstream and a version bump is needed |
| release-publish | Release notes exist and the version tag is ready to cut |

## Subagent usage

`task-commit` runs entirely in the main context. No subagent delegation is performed.

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
