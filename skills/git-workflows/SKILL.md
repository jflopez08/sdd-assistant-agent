---
name: git-workflows
description: >-
  Manage Git workflows including branching, commits, pull requests, and repository maintenance.
  Use when the user asks for Git operations, workflow guidance, branch management, pull request
  help, commit conventions, or version control best practices. Also trigger for phrases like
  "create a branch", "write a commit message", "rebase", "resolve merge conflict", "cherry-pick",
  "stash changes", "clean up branches", or "squash commits".
metadata:
  author: "Product Excellence Office"
  version: "1.23.0"
  display_name: Git Workflows
  short_description: Guides Git operations — branching, commits, rebasing, conflict resolution, and repo maintenance — with safe defaults.
  iconName: wrench
  example_prompts:
    - "Create a feature branch for this task"
    - "Write a conventional commit message for my changes"
    - "How do I rebase my branch onto main?"
    - "Help me resolve this merge conflict"
    - "Clean up my local branches"
  uses_subagents: false
---

Guide Git operations with safe defaults and clear workflow recommendations. Prefer focused, reversible steps over broad Git changes.

## Use When

Use this skill when the user:
- asks for Git operations like branch, commit, merge, rebase, stash, or cherry-pick
- wants Git workflow or best-practice guidance
- needs help with pull requests or code reviews
- wants branch cleanup or repository maintenance guidance
- needs help with Git history management or troubleshooting

## Do Not Use When

- Committing a verified task with a PR — use `task-commit`.
- Ad-hoc commits without a PR — use `quick-commit`.
- Remote GitHub API, PR, or Actions operations — use `github-cli`.

## Routed From

| Upstream | Why it routes here |
|----------|--------------------|
| task-commit | Branching, commit conventions, and push troubleshooting |
| task-merge | Rebase, conflict resolution, and `--force-with-lease` guidance |
| quick-commit | Branch-naming and Conventional Commits rules |
| User request | Direct local Git workflow or history-recovery help |

## Operating Assumptions

- Commands run inside an initialized Git repository with `git` installed.
- Remote URLs and authentication are already configured when pushing or fetching.
- Destructive history or branch operations require explicit user confirmation.

---

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Confirm before running destructive Git actions (hard reset, `--force` push, branch deletion, or history rewrite). Prefer `--force-with-lease` over `--force`. | Do not execute `--force` push, `git reset --hard`, branch deletion, or history rewrites without explicit confirmation. |
| Review `git diff --staged` before committing to prevent committing secrets, tokens, or generated artifacts. | Do not commit secrets, credentials, sensitive data, or unreviewed staged changes. |

## Reference files

Detailed command references, examples, and deep-dive guidance live in companion files. Read the
relevant file when the user's request goes beyond the quick patterns below:

| Topic | File |
|-------|------|
| Branch naming, trunk-based vs GitFlow, stale-branch cleanup | [`reference/branching.md`](reference/branching.md) |
| Conventional Commits, type taxonomy, interactive rebase, `git log` recipes | [`reference/commits.md`](reference/commits.md) |
| PR lifecycle, title format, review etiquette, merge strategies, post-merge cleanup | [`reference/pull-requests.md`](reference/pull-requests.md) |
| Detached HEAD, undo commit, reflog recovery, conflict resolution, lost stash | [`reference/troubleshooting.md`](reference/troubleshooting.md) |

---

## Core guidance

### Branch naming

Format: `<type>/<short-description>`

Common types: `feature/`, `fix/`, `hotfix/`, `refactor/`, `docs/`, `test/`, `chore/`

Examples: `feature/add-csv-export`, `fix/handle-empty-input`, `docs/update-readme`

For naming conventions, trunk-based vs GitFlow trade-offs, lifetime policies, and cleanup
patterns — see [`reference/branching.md`](reference/branching.md).

### Commit messages

Use Conventional Commits:

```text
<type>(<scope>): <subject>

<body>

<footer>
```

Common types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`, `build`, `ci`, `revert`

Example:
```text
feat(api): add user authentication endpoint

Implement JWT-based authentication with refresh tokens.
Includes middleware for protected routes.

Closes #123
```

For the full type taxonomy, scope rules, body/footer conventions, amend patterns, interactive
rebase workflows, and `git log` recipes — see [`reference/commits.md`](reference/commits.md).

### Pull request titles

Format: `<type>: <clear description>`

Examples: `feat: Add user authentication system`, `fix: Handle null values in form validation`

For the full PR lifecycle — description templates, review etiquette, force-push safety,
merge strategy trade-offs, draft PRs, and post-merge cleanup — see
[`reference/pull-requests.md`](reference/pull-requests.md).

---

## Common workflows

### Feature development

```bash
git checkout -b feature/new-feature
git add .
git commit -m "feat: implement new feature"
git push -u origin feature/new-feature
gh pr create --title "feat: Add new feature" --body "Description"
```

### Update a feature branch

```bash
git fetch origin
git rebase origin/main
git push --force-with-lease
```

### Resolve merge conflicts

```bash
git rebase origin/main
# edit conflicted files, then:
git add <resolved-files>
git rebase --continue
# to abandon: git rebase --abort
```

### Stash work in progress

```bash
git stash save "WIP: feature description"
git stash list
git stash pop        # apply most-recent and drop it
git stash apply stash@{0}  # apply without dropping
```

### Cherry-pick a commit

```bash
git cherry-pick <commit-hash>          # apply and commit
git cherry-pick -n <commit-hash>       # apply without committing
```

### Compare branches

```bash
git log main..feature                  # commits in feature not in main
git diff main..feature -- path/to/file # file differences
```

---

## Safety checks

Before committing:
- run tests; check types and linting if applicable
- review staged diff with `git diff --staged`
- confirm no secrets or sensitive data are included

Before pushing:
- keep commits atomic and focused
- ensure commit messages follow convention
- verify tests pass on current branch

Before merging:
- ensure PR approval is complete and CI passes
- resolve conflicts
- update branch against target if needed

---

## Troubleshooting

Quick reference for the most common recovery patterns:

| Situation | Command |
|-----------|---------|
| Undo last commit, keep changes | `git reset --soft HEAD~1` |
| Undo last commit, discard changes | `git reset --hard HEAD~1` |
| Recover deleted branch | `git reflog` then `git checkout -b recovered <hash>` |
| Move uncommitted work to correct branch | `git stash` → `git checkout correct-branch` → `git stash pop` |

For full recovery procedures — detached HEAD, reflog-based branch recovery, conflict resolution
during rebase, lost stash, and submodule sync — see
[`reference/troubleshooting.md`](reference/troubleshooting.md).

---

## Best practices

- Commit often with small, focused diffs
- Write clear commit messages following Conventional Commits
- Keep branches short-lived; clean up merged branches regularly
- Review your own diff before opening a PR
- Rebase or sync regularly to reduce conflicts
- Test before pushing
- Never commit secrets or generated artifacts
- Use descriptive branch and tag names

---

## Boundaries

Provide guidance and commands, but do not assume destructive Git actions are safe without confirmation. Be explicit before recommending force-push, hard reset, branch deletion, or history rewrite.

---

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `git-workflows` for complete Git and release workflows.

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| github-cli | Remote GitHub operations — PR creation, CI status, GitHub Release management |
| task-commit | Commit a completed and verified task from tasks.md with a PR |
| quick-commit | Commit miscellaneous ad-hoc changes directly on any branch |
| release-prepare | Conventional commit and tag conventions for version bump commits |
| release-publish | Tag creation and push at release time |

### Delegatable Agent Personas

`git-workflows` does not spawn subagents. Instead, it is the knowledge source for the `git-workflows-runner` agent persona, which is spawned by other skills (such as `sdd-status`, `sdd-rotate-phase`, and `sdd-validate`) to execute local Git operations headlessly.

See [`references/subagent-guide.md`](references/subagent-guide.md) for the N/A rationale and a cross-reference to all skills that do spawn `git-workflows-runner`.

### Subagent Usage Patterns

N/A — this skill runs entirely in the main context.
