# quick-commit

Commit and push miscellaneous changes directly from the current branch — no PR, no task context.

## What it does

Handles ad-hoc, out-of-band commits that don't belong to a tracked task workflow. Reviews the
working tree, detects the current branch, warns when pushing to a protected branch (`main`,
`master`, `develop`), writes a Conventional Commits message, and pushes. Designed for quick
typo fixes, config tweaks, version bumps, and hotfixes where a full PR pipeline is overkill.

## How to invoke

```
/quick-commit
quick commit these changes
push this hotfix directly — no PR needed
commit and push without a PR
stage everything and push
```

## Example output

Question: `/quick-commit`

Normal response:
> ```
> Branch: main ⚠️  ADVISORY WARNING — pushing directly to a protected branch.
> Proceed? (yes / no)
> ```
> After confirmation:
> ```
> ✅ Committed and pushed
> SHA:     a3f2c1d
> Branch:  main
> Files:   scripts/cleanup.sh, README.md
> Message: chore(scripts): fix cleanup.sh shebang line
> ```

## Workflow structure

1. **Review the working tree** — `git status` and `git diff --stat`; flags unexpected files
2. **Detect the current branch** — advisory warning on `main`, `master`, `develop`; stops on detached HEAD
3. **Stage files** — all or specific, per user instruction
4. **Write the commit message** — Conventional Commits format; waits for approval
5. **Commit** — `git commit -m`
6. **Push** — `git push origin <branch>`; handles no-upstream and non-fast-forward cases
7. **Confirm** — reports SHA, branch, files, and push result

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| git-workflows | Conventional commit message conventions and branch-naming guidance |
| task-commit | When the change belongs to a tracked task and a PR is required |
| github-cli | When the push must also open a PR despite the quick-commit context |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
