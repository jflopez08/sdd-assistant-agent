# git-workflows

Unified Git workflow skill for `sdd-workflower-agent` covering tracked task and phase commits/PRs,
ad-hoc `/quick-commit` pushes, branching, base-branch syncing, `git worktree` isolation, conflict
resolution, and repository maintenance.

> **Phase 33 Consolidation (`DEC-P33-05`):** This skill consolidates the former `task-commit` and
> `quick-commit` skills into a single skill directory. Both workflows remain available directly
> through `git-workflows`.

## Workflows

1. **Workflow 1 — Tracked Task / Phase Commit & PR** (replaces `task-commit`)
   - Supports per-task PR branches (`feature/<task-id-lowercase>`) and branch-per-phase branches
     (`phase/<NN>-<slug>`, `feature/phase-<NN>`).
   - Flags: `--no-pr` (commit-only mode on phase branches), `--base <branch>` (configurable target
     base detection), `--phase <NN>`.
   - Uses 3-step + Step 1.5 branch-name phase inference (`^(feature/)?phase[-/]?0*([0-9]+)`), marks
     verified tasks `[x]` in `specs/phases/phase-<NN>/tasks.md`, validates commit messages, confirms
     commit/push/PR gates (`C-15`, `C-16`, `C-19`), and falls back to `gh pr create` (`C-14`).
2. **Workflow 2 — Quick Commit (Ad-hoc / Out-of-Band)** (replaces `quick-commit`)
   - Triggered by `/quick-commit` or requests to commit and push miscellaneous changes without a PR.
   - Enforces detached-HEAD stop guard, protected-branch advisory confirmation (`main`, `master`,
     `develop`), staged-diff review, commit message validation, and non-force push safety (`C-02`).
3. **Workflow 3 — Branching, Syncing, Worktrees & Conflict Resolution**
   - Branch creation and safe cleanup (`clean_branches.sh`), 6 branch-per-phase conflict-avoidance
     guardrails, periodic base-branch sync, `git worktree` recipes, conflict resolution, and
     merge/squash strategy guidance for divergent multi-commit phase PRs.

## Directory Structure

### References (`references/`)

| File | Contents |
|------|----------|
| [`references/branching.md`](references/branching.md) | Naming conventions, branch-per-phase lifecycle, 6 conflict-avoidance guardrails, advisory-warning branches, TBD vs GitFlow, base sync, `git worktree` recipes, cleanup |
| [`references/commits.md`](references/commits.md) | Conventional Commits taxonomy, scope/subject/body/footer rules, task vs `/quick-commit` conventions, validator alignment, amend/squash/rebase, `git log` recipes |
| [`references/pull-requests.md`](references/pull-requests.md) | PR title format, configurable `--base` detection, `--no-pr` mode, task/phase PR creation & `gh` fallback, templates, review etiquette, `--force-with-lease`, merge strategies |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Detached HEAD, protected-branch blocks, commit-lint failures, missing upstream, non-fast-forward, `gh` fallback, unexpected files, worktree cleanup, undo/reflog/conflicts/stash/submodules |

### Templates (`templates/`)

| File | Purpose |
|------|---------|
| [`templates/commit-message.md`](templates/commit-message.md) | Annotated Markdown commit guide and examples for both task/phase and `/quick-commit` commits |
| [`templates/commit-message.txt`](templates/commit-message.txt) | Plain-text Git editor template (`git config commit.template`) |
| [`templates/.gitmessage`](templates/.gitmessage) | Compact inline `.gitmessage` template |
| [`templates/pr-body.md`](templates/pr-body.md) | Structured PR body template for Workflow 1 (Task and Phase PRs) |
| [`templates/pr-description.md`](templates/pr-description.md) | General-purpose standalone PR description template |

### Scripts (`scripts/`)

| File | Purpose |
|------|---------|
| [`scripts/validate_commit.sh`](scripts/validate_commit.sh) | Canonical Bash Conventional Commits validator (supports `--allow-pattern`, stdin or file) |
| [`scripts/validate_commit.py`](scripts/validate_commit.py) | Portable Python 3 Conventional Commits validator (migrated from `quick-commit`; supports `--file`) |
| [`scripts/clean_branches.sh`](scripts/clean_branches.sh) | Safe merged/stale branch inspection and cleanup utility (`--base`, `--dry-run`, `--delete`, `--stale-days`) |
| [`scripts/setup_hooks.sh`](scripts/setup_hooks.sh) | Idempotent `commit-msg` hook installer backed by `validate_commit.sh` |
| [`scripts/test_validate_commit.sh`](scripts/test_validate_commit.sh) | Unit tests for `validate_commit.sh` |
| [`scripts/test_clean_branches.sh`](scripts/test_clean_branches.sh) | Unit tests for `clean_branches.sh` |

## Companion Skills

| Skill | When to invoke |
|-------|----------------|
| `task-merge` | Verify, merge (with `--base` / `--strategy`), and clean up after a PR is opened |
| `github-cli` | Extended GitHub CLI operations (labels, reviewers, Actions CI, GitHub Releases) |
| `release-prepare` | Version bump commit and release-notes preparation |
| `release-publish` | Tag creation and release publishing |

## Subagent Usage

`git-workflows` runs entirely inline in the active context and does not spawn subagents
(`DEC-P31-01`). It also serves as the knowledge source for the `git-workflows-runner` persona in
`agent_personas/git-workflows-runner.md`.

## See Also

- [`SKILL.md`](SKILL.md) — full LLM-facing instructions
- [`evals/evals.json`](evals/evals.json) — evaluation test cases covering all 3 workflows
