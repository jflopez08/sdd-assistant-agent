# task-merge

Review a feature branch PR for quality and security, then merge it into `main` via rebase.

## What it does

Provides a gated, structured PR review and merge workflow. Reads the full diff between the feature
branch and `main`, evaluates it across five dimensions (Correctness, Tests, Naming & Style,
Security, Architecture), and presents a structured report before asking for explicit merge
confirmation. Merges using `gh pr merge --rebase` so GitHub Enterprise records the PR as
**Merged** — never directly pushing to `main`. Cleans up the feature branch after merge.

## How to invoke

```
Merge the PR for task T3A-01
Review and merge the feature branch into main
Approve and merge T-05
task-merge — the PR is ready
Merge the pull request after reviewing the diff
```

## Example output

Question: `task-merge — the PR is ready`

Normal response:
> ```
> ## PR Review: feature/t28-10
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
> Proceed to merge? (yes / no / fix first)
> ```

## Workflow structure

**Phase 1 — Identify the branch and PR**
- Checks current branch; confirms `feature/<task-id>` pattern
- Shows `git log main..<branch> --oneline` and `git diff --stat`
- Retrieves PR number, title, and URL via `gh pr view`

**Phase 2 — Thorough code review**
- Reads the full `git diff main..<branch>`
- Reviews across all five dimensions; produces structured findings per category

**Phase 3 — Review gate**
- Presents findings; any ❌ means BLOCKED; ⚠️ means NEEDS CHANGES; all ✅ means APPROVED
- Waits for explicit user confirmation before proceeding

**Phase 4 — Rebase locally, then merge via GitHub API**
- Verifies clean working tree
- `git fetch origin && git rebase origin/main`
- `git push origin <branch> --force-with-lease`
- `gh pr merge <pr-number> --rebase --delete-branch`
- `git checkout main && git merge --ff-only origin/main`
- Deletes local feature branch

**Phase 5 — Final report**
- Branch merged, merge strategy, PR state, commits landed, branch deleted, next task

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
| git-workflows | Rebase, conflict resolution, `force-with-lease` patterns |
| github-cli | `gh pr merge`, PR surface, state confirmation |
| qa-go | Re-run `go test ./...` before approval on a Go project |
| qa-rust | Re-run `cargo test` before approval on a Rust project |
| qa-python | Re-run `pytest` before approval on a Python project |
| release-prepare | Draft release notes when this merge closes a workstream |
| release-publish | Tag and publish after `release-prepare` is complete |

## Subagent usage

`task-merge` runs entirely in the main context. No subagent delegation is performed.
If the test suite must be re-run before approval, activate the appropriate QA companion
skill (`qa-go`, `qa-rust`, or `qa-python`) directly — they are inline companions, not subagents.

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
