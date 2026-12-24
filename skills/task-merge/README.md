# task-merge

Review a task or phase PR for quality and security, validate phase completion gates on phase-branch
PRs, then merge it into the resolved `<base-branch>` via rebase, squash, or merge commit.

## What it does

Provides a gated, structured PR review and merge workflow for both single-task branches
(`feature/<task-id>`) and phase branches (`phase/<NN>-<slug>` / `feature/phase-<NN>`). Resolves
`<base-branch>` via `--base <branch>`, `gh pr view --json baseRefName`, or detected remote default
(`origin/main` / `origin/master`). For phase-branch PRs, infers `<NN>` via Step 1.5 branch-name
inference and verifies that all tasks in `specs/phases/phase-<NN>/tasks.md` are `[x]` and all
pre-tag gates in `specs/phases/phase-<NN>/validation.md` pass. Reviews the full diff across five
dimensions (Correctness, Tests, Naming & Style, Security, Architecture), presents a structured
report, and waits for explicit confirmation before merging with `gh pr merge --<strategy>`
(default `rebase` for single-task PRs; recommends `merge` or `squash` for multi-commit divergent
phase PRs). Never pushes directly to `<base-branch>`.

## Supported flags

| Flag | Purpose |
|------|---------|
| `--base <branch>` | Explicit target base branch (overrides `gh pr view --json baseRefName` and default detection) |
| `--strategy rebase\|squash\|merge` | Merge strategy override (default `rebase` for single-task PRs; recommend `merge` or `squash` for divergent phase PRs) |
| `--phase <NN>` | Explicit phase number for phase-PR verification and `tasks.md` resolution |

## How to invoke

```
Merge the PR for task T3A-01
Review and merge phase/33-consolidation into develop with --strategy squash
Approve and merge T-05 into release/2.0 using --base release/2.0
task-merge — the PR is ready
Merge the pull request after reviewing the diff
```

## Example output

Question: `task-merge — the PR is ready`

Normal response:
> ```
> ## PR Review: feature/t28-10 → main (strategy: rebase)
>
> ### ✅ Correctness & Code Quality
> All updated skill docs follow the repository's canonical structure and TOC standards.
>
> ### ✅ Tests
> Verification command passes — no MISSING output.
>
> ### ✅ Naming & Style
> Sentence case, consistent headings, no trailing whitespace.
>
> ### ✅ Security
> Documentation only — no sensitive data.
>
> ### ✅ Architecture & Alignment
> Files placed in correct skill directories.
>
> ---
> Overall: APPROVED
>
> Proceed to merge into main with --strategy rebase? (yes / no / fix first)
> ```

## Workflow structure

**Phase 1 — Identify the branch, base branch, and PR**
- Checks current branch; classifies `feature/<task-id>` or phase branch (`phase/<NN>-<slug>` / `feature/phase-<NN>`)
- Retrieves PR details (including `baseRefName`) via `gh pr view`
- Resolves `<base-branch>` (`--base` → `baseRefName` → detected `origin/main` / `origin/master`)
- Shows `git log origin/<base-branch>..<branch> --oneline` and `git diff --stat`
- Selects `<strategy>` (defaults to `rebase` for single-task PRs; recommends `merge` or `squash` for multi-commit divergent phase PRs)
- For phase-branch PRs, verifies all tasks `[x]` in `tasks.md` and pre-tag gates pass in `validation.md`

**Phase 2 — Thorough code review**
- Reads the full `git diff origin/<base-branch>..<branch>`
- Reviews across all five dimensions; produces structured findings per category

**Phase 3 — Review gate**
- Presents Phase Completion Gate (for phase PRs) and five-dimension findings; any ❌ means BLOCKED; ⚠️ means NEEDS CHANGES; all ✅ means APPROVED
- Waits for explicit user confirmation via `ask_followup_question` before proceeding

**Phase 4 — Sync locally, then merge via GitHub API**
- Verifies clean working tree
- `rebase`: `git fetch origin <base-branch> && git rebase origin/<base-branch>` then `git push origin <branch> --force-with-lease`
- `merge` / `squash`: `git fetch origin <base-branch> && git merge origin/<base-branch>` (if needed) then `git push origin <branch>`
- `gh pr merge <pr-number> --<strategy> --delete-branch`
- `git checkout <base-branch> && git merge --ff-only origin/<base-branch>`
- Deletes local branch if present; confirms `git diff <base-branch> origin/<base-branch>` is empty

**Phase 5 — Final report**
- Branch merged, target `<base-branch>`, strategy, phase-gate verdict, PR state, commits landed, branch deleted, next task or `sdd-rotate-phase --stage post-merge`

## Review dimensions

| Dimension | What is checked |
|-----------|-----------------|
| Correctness & Code Quality | Logic correct; no debug output, dead code, or unrelated changes |
| Tests | New behaviour covered; existing tests not weakened; suite green |
| Naming & Style | Clear, consistent names; formatting follows project conventions |
| Security | No hardcoded secrets; input validated; no new attack surface |
| Architecture & Alignment | Respects layer boundaries; no unjustified dependencies; in scope |

## Companion skills

| Skill | When to activate |
|-------|-----------------|
| git-workflows | Upstream task/phase commits and PRs, rebase, conflict resolution, `force-with-lease` patterns |
| github-cli | `gh pr merge`, PR surface, state confirmation |
| qa-go | Re-run `go test ./...` before approval on a Go project |
| qa-rust | Re-run `cargo test` before approval on a Rust project |
| qa-python | Re-run `pytest` before approval on a Python project |
| sdd-rotate-phase | Stage 2 post-merge closeout (`--stage post-merge`) after a phase-branch PR merges |
| release-prepare | Draft release notes when this merge closes a workstream |
| release-publish | Tag and publish after `release-prepare` is complete |

## Subagent usage

`task-merge` runs entirely in the main context. No subagent delegation is performed.
If the test suite must be re-run before approval, activate the appropriate QA companion
skill (`qa-go`, `qa-rust`, or `qa-python`) directly — they are inline companions, not subagents.

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
