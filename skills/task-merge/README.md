# task-merge

Run lightweight pre-merge guardrails and merge an open task or phase PR into the resolved
`<base-branch>` via rebase, squash, or merge commit.

> **Read-only diff review lives in `task-review`.** `task-merge` focuses strictly on merge
> execution and lightweight pre-merge guardrails — it does **not** duplicate the 5-dimension code
> review. Run **`task-review`** first before merging.

## What it does

Provides a gated, merge-only workflow for single-task branches (`feature/<task-id>`) and phase
branches (`phase/<NN>-<slug>` / `feature/phase-<NN>`). Resolves `<base-branch>` via
`--base <branch>`, `gh pr view --json baseRefName`, or detected remote default (`origin/main` /
`origin/master`). Runs **lightweight pre-merge guardrails**:

- Checks PR review status: recommends **`task-review`** via `ask_followup_question` if unreviewed,
  halts on any `BLOCKED` verdict, and requires explicit decision on `NEEDS CHANGES`.
- For phase-branch PRs (`^(feature/)?phase[-/]?0*([0-9]+)`), infers `<NN>` via Step 1.5 and
  verifies that all tasks in `specs/phases/phase-<NN>/tasks.md` are `[x]` and all pre-tag gates in
  `specs/phases/phase-<NN>/validation.md` are `✅ PASS`.

Enforces Confirmation Gates (`C-17` / `C-19`) via `ask_followup_question` before mutating git or
GitHub state, syncs locally (`rebase` or `merge`), pushes (`--force-with-lease` on personal
task/phase branches only after explicit `GATE-PUSH` (`C-19`) approval naming the branch; never
`--force`/`-f` or `<base-branch>`; or normal push), merges
with `gh pr merge --<strategy> --delete-branch` (default `rebase` for single-task PRs; recommends
`merge` or `squash` for multi-commit divergent phase PRs), fast-forwards `<base-branch>`, cleans up
the local branch, verifies parity, and emits [`templates/final-report.md`](templates/final-report.md).
Never pushes directly to `<base-branch>`.

## Supported flags

| Flag | Purpose |
|------|---------|
| `--base <branch>` | Explicit target base branch (overrides `gh pr view --json baseRefName` and default detection) |
| `--strategy rebase\|squash\|merge` | Merge strategy override (default `rebase` for single-task PRs; recommend `merge` or `squash` for divergent phase PRs) |
| `--phase <NN>` | Explicit phase number for phase-PR completion gate checks and `tasks.md` resolution |

## How to invoke

```
Merge the PR for task T03-01
Merge phase/35-task-review-qa-shell-ci into develop with --strategy squash
Merge T-05 into release/2.0 using --base release/2.0
task-merge — the PR is reviewed and ready
Sync and merge the open pull request into main
```

For read-only PR or diff reviews without merging, invoke **`task-review`** instead.

## Example output

Question: `task-merge — the PR is reviewed and ready`

Normal response:
> ```markdown
> ## Pre-Merge Check: feature/t35-04 → main (strategy: rebase)
>
> - **PR:** #84 — refactor(task-merge): merge-only execution with guardrails
> - **Review status:** ✅ APPROVED (via task-review)
> - **Phase gate (`phase-35`):** N/A
> - **Commits:** 1 commit(s)
> - **Merge command:** `gh pr merge 84 --rebase --delete-branch`
>
> Proceed to sync and merge feature/t35-04 into main with --strategy rebase?
> ```

## Workflow structure

**Phase 1 — Identify branch, base branch, PR, and merge strategy**
- Checks current branch; classifies `feature/<task-id>` or phase branch (`phase/<NN>-<slug>` / `feature/phase-<NN>`)
- Retrieves PR details (`baseRefName`, `reviewDecision`) via `gh pr view`
- Resolves `<base-branch>` (`--base` → `baseRefName` → detected `origin/main` / `origin/master`)
- Shows `git log origin/<base-branch>..<branch> --oneline` and `git diff --stat`
- Selects `<strategy>` (defaults to `rebase` for single-task PRs; recommends `merge` or `squash` for multi-commit divergent phase PRs)

**Phase 2 — Lightweight pre-merge guardrails**
- Checks review status: prompts recommending `task-review` if unreviewed; halts on `BLOCKED` or asks on `NEEDS CHANGES`
- For phase-branch PRs, verifies all tasks `[x]` in `tasks.md` and pre-tag gates `✅ PASS` in `validation.md`

**Phase 3 — Confirmation gate (`C-17` / `C-19`)**
- Presents concise pre-merge summary and waits for explicit user confirmation via `ask_followup_question` before mutating git or GitHub state

**Phase 4 — Sync locally, then merge via GitHub API**
- Verifies clean working tree
- `rebase`: `git fetch origin <base-branch> && git rebase origin/<base-branch>` then `git push origin <branch> --force-with-lease` (personal task/phase branch only, after explicit `GATE-PUSH` (`C-19`) approval naming `<branch>`; never `--force`/`-f` or `<base-branch>`)
- `merge` / `squash`: `git fetch origin <base-branch> && git merge origin/<base-branch>` (if needed) then `git push origin <branch>`
- `gh pr merge <pr-number> --<strategy> --delete-branch`
- `git checkout <base-branch> && git merge --ff-only origin/<base-branch>`
- Deletes local branch if present; confirms `git diff <base-branch> origin/<base-branch>` is empty

**Phase 5 — Final report**
- Uses [`templates/final-report.md`](templates/final-report.md): branch merged, target `<base-branch>`, strategy, review status, phase-gate verdict, PR state, commits landed, branch cleanup, and next task or `sdd-rotate-phase --stage post-merge`

## Companion skills

| Skill | When to activate |
|-------|-----------------|
| `task-review` | Read-only 5-dimension PR/diff review and phase-PR audit — run before `task-merge` |
| `git-workflows` | Upstream task/phase commits and PRs, rebase, conflict resolution, `force-with-lease` patterns |
| `gh-cli-workflows` | `gh pr merge`, PR surface, state confirmation |
| `sdd-rotate-phase` | Stage 2 post-merge closeout (`--stage post-merge`) after a phase-branch PR merges |
| `release-prepare` | Draft release notes when this merge closes a workstream |
| `release-publish` | Tag and publish after `release-prepare` is complete |

## Subagent usage

`task-merge` runs entirely in the parent orchestrator context behind Confirmation Gates (`C-17` /
`C-19`). No subagent delegation is performed. Run `task-review` (paired with `task-reviewer`) for
read-only PR review prior to merging.

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
- [`references/merge-strategies.md`](./references/merge-strategies.md) — rebase vs. merge vs. squash and manual fallback
- [`references/troubleshooting.md`](./references/troubleshooting.md) — common failures and recovery steps
- [`templates/final-report.md`](./templates/final-report.md) — final merge report template
