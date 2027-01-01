---
name: git-workflows
description: Unified Git workflow skill covering tracked task and phase commits with PRs, direct ad-hoc commits without a PR, branching, base-branch syncing, git worktree management, conflict resolution, and repository maintenance. Use when the user asks to commit a verified task or phase (including --no-pr and --base options), wants to commit and push miscellaneous changes directly without a PR, asks to create or clean up branches, rebase, sync, cherry-pick, stash, manage worktrees, write a Conventional Commit message, resolve merge conflicts, or recover Git history.
metadata:
  author: "Product Excellence Office"
  version: "1.39.0"
  display_name: Git Workflows
  short_description: Unified Git operations for tracked task/phase commits and PRs, direct ad-hoc pushes, branching, syncing, worktrees, and conflict resolution.
  iconName: wrench
  example_prompts:
    - "Commit and open a PR for verified task T33-04"
    - "Commit task T33-04 on phase/33-consolidation with --no-pr"
    - "Commit and push these typo and config fixes directly without a PR"
    - "Set up a git worktree for phase/34-metrics from origin/main"
    - "Rebase my branch onto main and help resolve merge conflicts"
---

# Git Workflows

Execute local Git operations, tracked task/phase commits and PRs, direct ad-hoc pushes,
branching, syncing, worktrees, and conflict recovery with safe, reversible defaults under
`.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux or `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows).

> **Remote GitHub API / CI / Release operations:** For PR review threads, labels, Actions status,
> or GitHub Releases beyond PR creation, use `gh-cli-workflows`. For merging PRs, hand off to `task-merge`.

## Workflow Selection

| Request type | Workflow |
|--------------|----------|
| Verified task from `tasks.md`, phase PR, or non-task `S-25` branch (`docs/`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`); supports `--no-pr`, `--base <branch>` | **Workflow 1 — Tracked SDD Commit & PR (`S-25` Branches)** |
| Ad-hoc or out-of-band change (no `tasks.md` task, no PR) | **Workflow 2 — Direct Commit & Push (Ad-hoc / Out-of-Band)** |
| Branch creation/cleanup, base-branch sync, `git worktree`, rebase/merge conflicts, recovery | **Workflow 3 — Branching, Syncing, Worktrees & Conflict Resolution** |

## Operating Assumptions

- Commands run inside an initialized Git repository with `git` installed and remote auth configured when pushing or fetching. On Windows PowerShell, run `.sh` scripts via Git Bash (or use the `python3` → `py -3`/`python`, `grep` → `Select-String`, and direct `git` equivalents below).
- All Git operations, commit validation, and PR creation run inline in the active context.
- For Workflow 1 on task or phase branches, `task-verify` (or all phase validation gates for a phase PR) has already passed, and task metadata is resolved from `specs/phases/phase-<NN>/tasks.md`; non-task `S-25` branches (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`) skip the `tasks.md` check.
- For Workflow 2, changes are miscellaneous/out-of-band and unrelated to any active `tasks.md` task.
- All confirmation gates follow `.bob/rules-sdd-assistant/sdd-rules.md` (`C-01`, `C-02`, `C-14`, `C-15`, `C-16`, `C-19`).
- **Pre-approval handoff:** When invoked by `sdd-assistant` after parent `GATE-COMMIT` / `GATE-PUSH` / `GATE-PR` approval with an exact matching payload (staged files, commit message, remote/branch, and PR title/base/body), do not re-prompt; re-prompt via `ask_followup_question` if the payload changes or in standalone use.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Never commit or push directly to `<resolved-base-branch> (D-22) ∪ {main, master, develop}` without explicit user approval via `ask_followup_question` (`C-01`). In Workflow 2 (Direct Commit & Push), always surface the protected-branch advisory warning first. | Do not commit or push directly to a protected/base branch without explicit confirmation. |
| Never force-push (`--force`, `-f`) or target `<base-branch>` (`C-02`). On non-fast-forward rejection, stop, inspect divergence, and report to the user. `--force-with-lease` is permitted only on a personal task/phase branch after explicit `GATE-PUSH` (`C-19`) approval naming the branch. | Do not retry a rejected push with `--force`/`-f`, force-push `<base-branch>`, or run `--force-with-lease` without `GATE-PUSH` (`C-19`) approval naming the branch. |
| Confirm proposed commit message and staged file list before committing (`C-15`), confirm target remote and branch before pushing (`C-19`), and present PR title, target `<base-branch>`, and full body before opening a PR (`C-16`). | Do not commit unreviewed staged files, push without branch confirmation, or open a PR silently. |
| Stop immediately on detached HEAD in Workflow 2 (`git branch --show-current` empty) and review `git status` / `git diff --staged` before staging so no secrets, credentials, or artifacts are committed (`C-10`). | Do not commit/push from detached HEAD or run `git add .` blindly when flagged files appear. |
| Confirm before any destructive action (`git reset --hard`, `git branch -D`, `git worktree remove --force`, history rewrite) (`C-03`). Always output or run `gh pr create` only after `GATE-PR` approval (`C-14`, `C-16`). | Do not execute destructive Git commands unconfirmed or skip PR creation without offering `gh pr create`. |

## Reference Files

| Topic | File |
|-------|------|
| Branch naming, branch-per-phase (`phase/<NN>-<slug>`), 6 conflict-avoidance guardrails, advisory branches, base sync, `git worktree`, cleanup | [`references/branching.md`](references/branching.md) |
| Conventional Commits, type/scope rules, tracked vs. direct commit rules, validators, amend/squash/rebase, `git log` | [`references/commits.md`](references/commits.md) |
| Configurable `--base` detection, `--no-pr` mode, task/phase PR creation, `gh` fallback, merge/squash strategy trade-offs | [`references/pull-requests.md`](references/pull-requests.md) |
| Detached HEAD, protected-branch block, commit-lint errors, non-fast-forward, worktree cleanup, conflicts, reflog, stash, submodules | [`references/troubleshooting.md`](references/troubleshooting.md) |

Templates live in [`templates/`](templates/) (`commit-message.md`, `commit-message.txt`, `.gitmessage`,
`pr-body.md`, `pr-description.md`). Scripts live in [`scripts/`](scripts/) (`validate_commit.sh`,
`validate_commit.py`, `clean_branches.sh`, `setup_hooks.sh`).

---

## Workflow 1 — Tracked SDD Commit & PR (`S-25` Branches)

Use after `task-verify` passes for a tracked task (per-task PR default, or `--no-pr` commit-only
mode on a phase branch), when opening a phase PR after all phase tasks pass, or when committing
and opening a PR for a non-task `S-25` branch (`docs/<slug>`, `chore/phase-<NN>-closeout`,
`release/v<X.Y.Z>`).

### Flags

- `--no-pr` — Commit and push the verified task to the current phase branch (`phase/<NN>-<slug>` or `feature/phase-<NN>`) without opening a per-task PR.
- `--base <branch>` — Explicit target base branch for the PR (overrides auto-detection).
- `--phase <NN>` — Explicit phase number for `tasks.md` resolution.

### Step 1 — Verify Branch State

```bash
git branch --show-current
```

| Branch type | Pattern | Step 2 & PR behavior |
|---|---|---|
| **Per-task PR branch** | `feature/<task-id-lowercase>` | Run Step 2 (`tasks.md` check) and Steps 3–6 (commit, push, PR) |
| **Phase branch** | `phase/<NN>-<slug>` or `feature/phase-<NN>` | Run Step 2 (`tasks.md` / phase gate check) and Steps 3–6 (use `--no-pr` for intermediate task commits; omit `--no-pr` for the final phase PR) |
| **Non-task `S-25` branch** | `docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>` | Skip Step 2 `tasks.md` check; run Steps 3–6 (commit, push, PR) |

- On `<resolved-base-branch> (D-22) ∪ {main, master, develop}` → halt and create an `S-25` branch (e.g., `git checkout -b feature/<task-id-lowercase>`, `git checkout -b phase/<NN>-<slug> <base-branch>`, or `docs/<slug>` / `chore/phase-<NN>-closeout` / `release/v<X.Y.Z>`). Ask via `ask_followup_question` if already on an unexpected branch.

### Step 2 — Confirm Verification & Mark Task `[x]`

> Non-task `S-25` branches (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`) skip this step and proceed directly to Step 3.

1. Confirm `task-verify` passed for the task (or all phase gates passed for a phase PR). If not, stop and run `task-verify` first (`C-13`).
2. Resolve `<TASKS_FILE>` using **deterministic phase resolution (`D-25`)**:
   - **Step 1 (Explicit `--phase <NN>` or task-ID prefix):** If `--phase <NN>` is passed, or the task ID matches `T<NN>-<XX>` (e.g. `T33-04` → `phase-33`, `T03-01` → `phase-03`), zero-pad `<N>` to two digits → `specs/phases/phase-<NN>/tasks.md`.
   - **Step 1.5 (Branch-name phase inference):** Otherwise, match the current branch against `^(feature/)?phase[-/]?0*([0-9]+)` (e.g. `phase/33-consolidation` → `phase-33`, `feature/phase-7` → `phase-07`) and target `specs/phases/phase-<NN>/tasks.md`.
   - **Step 2 (Active status header scan):** Otherwise, scan `specs/phases/phase-*/tasks.md` for `Status: 🔵 Active` or `Status: 🔵 In Progress` (if > 1 match, halt and ask via `ask_followup_question`).
   - **Step 3 (Legacy fallback):** If no active phase directory exists, fall back to root `specs/tasks.md` with a migration hint.
3. Confirm `<TASK-ID>` is already marked `[x]` with its dated `**Task record:**` line in `<TASKS_FILE>` (only marking it `[x]` with a dated `**Task record:**` when invoked standalone after verification passes, `C-12` / `D-14`). On concurrent phase branches, defer edits to shared root living files (`CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`, `VERSION`) until post-merge closeout.

### Step 3 — Review Diff & Stage Files

```bash
git status
git diff --stat
```

Flag unrelated edits, secrets, or generated artifacts (see [`references/troubleshooting.md`](references/troubleshooting.md#unexpected-files-in-diff)). Stage only task/phase files (`git add <file1> <file2> ...`).

### Step 4 — Draft, Validate & Confirm Commit Message (`C-15`)

> If invoked by `sdd-assistant` with matching parent `GATE-COMMIT` pre-approval (see Operating Assumptions), skip re-prompting.

Follow [`references/commits.md`](references/commits.md) and [`templates/commit-message.md`](templates/commit-message.md):
- Subject: `<type>(<scope>): <imperative summary>` — ≤ 50 chars ideal (72 hard cap), no trailing period.
- Body (optional): explain *why*, wrap at 72 chars.
- Footer: `Refs <TASK-ID>` (or `Refs Phase <NN>`); `BREAKING CHANGE:` when `!` is used.

Validate the subject line:

```bash
printf '%s\n' "<subject>" | bash skills/git-workflows/scripts/validate_commit.sh
# or portable Python validator (Windows: `py -3` or `python`):
python3 skills/git-workflows/scripts/validate_commit.py "<subject>"
```

Present the staged file list and proposed commit message via `ask_followup_question` (`C-15`). After
approval, commit using separate `-m` flags for subject, body, and footer.

### Step 5 — Push Branch (`C-19`)

> If invoked by `sdd-assistant` with matching parent `GATE-PUSH` pre-approval (see Operating Assumptions), skip re-prompting.

Confirm target remote and branch via `ask_followup_question` (`C-19`), then push:

```bash
git push origin <current-branch>
# If no upstream is configured yet:
git push --set-upstream origin <current-branch>
```

On non-fast-forward rejection, stop immediately and never force-push (`C-02`). See
[`references/troubleshooting.md`](references/troubleshooting.md#non-fast-forward-push-rejection).

### Step 6 — Open Pull Request (Skip When `--no-pr`)

> If invoked by `sdd-assistant` with matching parent `GATE-PR` pre-approval (see Operating Assumptions), skip re-prompting.

- **If `--no-pr` is set:** Stop here and report commit SHA, branch pushed, files committed, and next task ID from `<TASKS_FILE>`.
- **Otherwise:** Resolve `<base-branch>` using the canonical 5-step `D-22` precedence order in `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux or `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows) — details and paired Bash/PowerShell commands in [`references/pull-requests.md`](references/pull-requests.md#configurable-base-branch-detection---base).
- Populate [`templates/pr-body.md`](templates/pr-body.md) with Task/Phase ID, base branch, goal, summary of changes, and verification status.
- Follow [`references/pull-requests.md`](references/pull-requests.md#related-issues) for `## Related Issues` closing-keyword policy (`Fixes`/`Closes`/`Refs`, `C-04` lookup ladder, non-default `--base` caveat) and paired Bash/PowerShell `--body-file` PR creation commands.
- Present title, target `<base-branch>`, and full body via `ask_followup_question` (`C-16`).
- Open via `gh pr create` (or output the exact `gh pr create` command if `gh` is unavailable or unauthenticated) only after `GATE-PR` approval (`C-14`, `C-16`).

### Step 7 — Report & Hand-off

Report: commit SHA (`git log -1 --oneline`), branch pushed, PR URL (or `gh pr create` command /
`--no-pr` commit-only note), and next task ID (if applicable). For PR merge, hand off to `task-merge`.

---

## Workflow 2 — Direct Commit & Push (Ad-hoc / Out-of-Band)

Triggered when the user asks to commit and push miscellaneous, ad-hoc, or out-of-band changes
directly without a PR (unrelated to any `tasks.md` task). No PR is opened.

### Step 1 — Review Working Tree

```bash
git status
git diff --stat
```

Show staged, unstaged, and untracked files. Explicitly flag secrets, credentials, build artifacts,
or temp files before proceeding.

### Step 2 — Detect Current Branch (Detached-HEAD & Protected-Branch Guards)

```bash
git branch --show-current
```

- **Detached HEAD (empty output):** Stop immediately. Tell the user HEAD is detached and use `ask_followup_question` to choose a branch (create new branch or switch to existing) before continuing.
- **Protected branch (`<resolved-base-branch> (D-22) ∪ {main, master, develop}` — exact match):** Surface the advisory warning below and require explicit confirmation via `ask_followup_question` before continuing (`C-01`):

```text
⚠️  ADVISORY WARNING ─────────────────────────────────────────────────────────
You are about to push directly to '<branch-name>'.

This branch is treated as protected at most remotes. Direct pushes bypass
pull-request review and may trigger branch-protection rules.

Remote branch protection rules are the authoritative gate — if protections
are enabled on the remote, this push will be rejected regardless.

Do you want to proceed? (yes / no)
─────────────────────────────────────────────────────────────────────────────
```

- On **no**, cancel and note that local changes remain intact.
- **Any other branch:** Confirm the branch name and continue without warning.

See [`references/branching.md`](references/branching.md#advisory-warning-protected-branches) for
full advisory rules and bypass guidance.

### Step 3 — Stage Files

Ask via `ask_followup_question` whether to stage all changes (`git add .`) or specific files
(`git add <file1> <file2> ...`). Never run `git add .` blindly when flagged files appear.

### Step 4 — Draft, Validate & Confirm Commit Message (`C-15`)

Draft a Conventional Commit message (`<type>(<scope>): <imperative summary>`, ≤ 72 chars, no trailing
period; omit body for trivial changes; add `BREAKING CHANGE:` footer when `!` is used). Validate:

```bash
printf '%s\n' "<subject>" | bash skills/git-workflows/scripts/validate_commit.sh
# or (Windows: `py -3` or `python`):
python3 skills/git-workflows/scripts/validate_commit.py "<subject>"
```

If validation fails, revise and re-validate. Confirm the staged file list and proposed message via
`ask_followup_question` (`C-15`), then commit:

```bash
git commit -m "<subject>"
```

### Step 5 — Confirm & Push (`C-19`)

Confirm target remote and branch via `ask_followup_question` (`C-19`), then push:

```bash
git push origin <branch>
# If no upstream is configured:
git push --set-upstream origin <branch>
```

- **Non-fast-forward rejection:** Stop and never force-push (`C-02`). Report divergence so the user can pull/rebase manually.
- **Remote branch-protection rejection:** Keep the local commit intact, report the full error, and offer to create a feature branch and open a PR using Workflow 1.

### Step 6 — Confirm Result

Report commit SHA (`git log -1 --oneline`), branch pushed, files committed, and push status.

---

## Workflow 3 — Branching, Syncing, Worktrees & Conflict Resolution

Use for branch lifecycle management, periodic syncing, parallel local checkouts, conflict recovery,
hooks, and repository maintenance.

### Branch Creation & Safe Cleanup

```bash
# Task branch (per-task PR) or phase branch (branch-per-phase PR)
git checkout -b feature/<task-id-lowercase> <base-branch>
git checkout -b phase/<NN>-<slug> <base-branch>

# Inspect merged branches (safe cleanup — confirm before deleting; Git Bash on Windows)
bash skills/git-workflows/scripts/clean_branches.sh --base <base-branch> --dry-run
# Or directly:
git branch --merged <base-branch>
git branch -d <merged-branch>     # safe delete only; confirm before -D
git fetch --prune origin
```

Follow the **6 conflict-avoidance guardrails** in [`references/branching.md`](references/branching.md#six-branch-per-phase-conflict-avoidance-guardrails)
(disjoint ownership, pre-allocated phase-scoped IDs, shared-root-file deferral, two-stage
`sdd-rotate-phase`, periodic base sync, and `git worktree` isolation).

### Periodic Base-Branch Sync

```bash
git fetch origin
git log --oneline --left-right origin/<base-branch>...HEAD

# Personal / single-author branch:
git rebase origin/<base-branch>
# Shared multi-commit phase branch (avoids rewriting shared SHAs):
git merge origin/<base-branch>
```

### Parallel Local Work (`git worktree`)

```bash
# Create a linked worktree outside the main repo root
git fetch origin
git worktree add -b phase/<NN>-<slug> ../<repo>-phase-<NN> origin/<base-branch>

# List active worktrees
git worktree list

# Remove clean worktree & prune stale entries after PR merge
git worktree remove ../<repo>-phase-<NN>
git worktree prune
```

### Conflict Resolution & Phase PR Merge Strategy

```bash
# After editing conflict markers (<<<<<<<, =======, >>>>>>>):
git add <resolved-files>
git rebase --continue   # or: git merge --continue / git cherry-pick --continue
# Escape hatch:
git rebase --abort      # or: git merge --abort / git cherry-pick --abort
```

- **Merge strategy guidance:** Default to `--strategy rebase` for single-task PRs (linear history). For divergent multi-commit phase PRs, recommend `--strategy merge` (`--no-ff`) or `--strategy squash` to avoid repeated per-commit rebase conflicts (`D-06`, [`references/pull-requests.md`](references/pull-requests.md#merge-strategy-trade-offs)).
- **Other recipes:** For `commit-msg` hook installation, run `bash skills/git-workflows/scripts/setup_hooks.sh --dry-run` (Git Bash on Windows). For stash, cherry-pick, detached HEAD, `git reset`, `git reflog`, and submodule recovery, consult [`references/troubleshooting.md`](references/troubleshooting.md).

## Hand-off

| Workflow | Produces | Next step / skill |
|----------|----------|-------------------|
| Workflow 1 (PR opened) | Pushed branch + PR URL (or `gh pr create` command) | `task-merge` |
| Workflow 1 (`--no-pr`) | Verified `[x]` status (with dated `**Task record:**`) confirmed, committed & pushed on phase branch | Next task in `tasks.md`, or final phase PR |
| Workflow 2 (Direct Commit & Push) | Validated commit pushed directly (no PR) | Done |
| Workflow 3 (Branch/Sync/Worktree) | Updated/recovered branch or worktree state | Resume task/phase work |
