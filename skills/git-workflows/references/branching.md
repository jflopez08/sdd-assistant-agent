# Branching Strategy Reference

A comprehensive guide to branch naming, workflow models, lifetime policies, stale-branch detection,
and cleanup patterns.

---

## Contents

- [Naming Conventions](#naming-conventions)
- [Branch-per-Phase Naming and Lifecycle](#branch-per-phase-naming-and-lifecycle)
- [Six Branch-per-Phase Conflict-Avoidance Guardrails](#six-branch-per-phase-conflict-avoidance-guardrails)
- [Advisory-Warning (Protected) Branches](#advisory-warning-protected-branches)
- [Trunk-Based Development vs. GitFlow](#trunk-based-development-vs-gitflow)
- [Periodic Base-Branch Sync](#periodic-base-branch-sync)
- [Parallel Local Work with `git worktree`](#parallel-local-work-with-git-worktree)
- [Branch Lifetime Policies](#branch-lifetime-policies)
- [Stale-Branch Detection](#stale-branch-detection)
- [Local and Remote Cleanup Patterns](#local-and-remote-cleanup-patterns)
- [Quick Reference](#quick-reference)

---

## Naming Conventions

Branch names are lowercase, hyphen-separated, and prefixed with a type that signals intent.

| Prefix | Scope | Purpose | Example |
|--------|-------|---------|---------|
| `feature/` | `SDD Pipeline (S-25)` | Per-task PRs (`feature/<task-id-lowercase>`) or general new capability | `feature/t13-02` |
| `phase/` | `SDD Pipeline (S-25)` | Branch-per-phase SDD delivery (`phase/<NN>-<slug>`) | `phase/33-consolidation` |
| `feature/phase-<NN>` | `SDD Pipeline (S-25)` | Alternate branch-per-phase SDD delivery pattern | `feature/phase-33` |
| `docs/` | `SDD Pipeline (S-25)` | Spec, docs, bootstrap, or knowledge-capture change | `docs/update-api-reference` |
| `chore/phase-<NN>-closeout` | `SDD Pipeline (S-25)` | Post-merge phase closeout updating shared root living files | `chore/phase-33-closeout` |
| `release/v<X.Y.Z>` | `SDD Pipeline (S-25)` | Release preparation branch | `release/v1.33.0` |
| `fix/` | `Ad-hoc / Non-Pipeline` | Bug fix targeting the current release cycle | `fix/login-redirect-loop` |
| `hotfix/` | `Ad-hoc / Non-Pipeline` | Emergency patch applied directly to a production branch | `hotfix/null-pointer-checkout` |
| `refactor/` | `Ad-hoc / Non-Pipeline` | Internal restructuring with no behaviour change | `refactor/extract-payment-service` |
| `test/` | `Ad-hoc / Non-Pipeline` | Adding or updating automated tests | `test/add-cart-integration-tests` |
| `chore/` | `Ad-hoc / Non-Pipeline` | Generic tooling, config, or dependency updates (use `chore/phase-<NN>-closeout` for SDD closeout) | `chore/upgrade-node-20` |

### Rules

- **No uppercase letters.** Git branch names are case-sensitive on Linux; lowercase avoids surprises.
- **No spaces.** Use hyphens (`-`). Underscores (`_`) are permitted but hyphens are conventional.
- **Include a task or ticket ID** when one exists: `feature/t13-02-branching-reference`.
- **Keep names short but meaningful.** A branch name is read in `git log --oneline`; aim for ≤ 50 characters after the prefix.
- **Avoid generic names** like `feature/stuff` or `fix/bug` — names must communicate the change.

---

## Branch-per-Phase Naming and Lifecycle

In SDD workflows (per `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux or `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows) `S-25` / `D-23`), teams may choose between two branch models:

| Model | Branch pattern | Commit / PR cadence | Recommended merge strategy |
|-------|----------------|---------------------|----------------------------|
| **Per-task PR (default)** | `feature/<task-id-lowercase>` (e.g. `feature/t33-04`) | One branch and PR per task | `rebase` (linear history) |
| **Branch-per-phase PR** | `phase/<NN>-<slug>` or `feature/phase-<NN>` (e.g. `phase/33-consolidation`, `feature/phase-33`) | Multiple task commits using `--no-pr`; one phase PR after all tasks pass | `merge` or `squash` for divergent multi-commit branches |

### Branch-Name Phase Inference

When resolving the active `specs/phases/phase-<NN>/tasks.md`, the branch name provides Step 1.5
inference (after explicit `--phase <NN>` or `T<N>-XX` task-ID prefix, before active-status scan):

- Regex: `^(feature/)?phase[-/]?0*([0-9]+)`
- Examples:
  - `phase/33-consolidation` → `phase-33` → `specs/phases/phase-33/`
  - `phase/7-auth` → `phase-07` → `specs/phases/phase-07/`
  - `feature/phase-12` → `phase-12` → `specs/phases/phase-12/`

Capture group 2 is zero-padded to two digits (`NN`).

### Branch-per-Phase Workflow Overview

1. Cut the phase branch from the configured `<base-branch>` (resolved per D-22):
   ```bash
   git checkout -b phase/<NN>-<slug> <base-branch>
   ```
2. Commit each verified task incrementally with `--no-pr` (marks task `[x]` in `specs/phases/phase-<NN>/tasks.md`, commits, and pushes without opening a per-task PR).
3. Periodically sync `<base-branch>` into the phase branch (see [Periodic Base-Branch Sync](#periodic-base-branch-sync)).
4. When all phase tasks pass and validation gates are green, run pre-PR phase freeze (`sdd-rotate-phase --stage phase-branch`), then open a single phase PR targeting `<base-branch>`.
5. After the phase PR merges, run post-merge closeout (`sdd-rotate-phase --stage post-merge`) on `<base-branch>` to update shared root living documents.

---

## Six Branch-per-Phase Conflict-Avoidance Guardrails

Parallel phase branches accumulate merge conflicts unless teams prevent overlap up front. Apply all
six guardrails when running concurrent phases (`DEC-P33-03`):

1. **Disjoint file/module ownership planning:** During `sdd-plan`, declare the files and modules each phase owns. Avoid overlapping edits across concurrent phases; extract shared prerequisites into a small precursor PR merged to `<base-branch>` first.
2. **Pre-allocated phase numbers and phase-scoped IDs:** Assign distinct phase numbers (`phase-<NN>`) before branching and use phase-scoped identifiers everywhere (`T<NN>-XX`, `V<NN>-XX`, `DEC-P<NN>-<XX>`, `RSK-P<NN>-<XX>`). Never reuse counters across parallel branches.
3. **Defer edits to shared root living files:** While a phase branch is open concurrently with other phases, defer edits to shared root files — `CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`, and `VERSION` — until post-merge closeout or a dedicated integration PR.
4. **Two-stage `sdd-rotate-phase` closeout:**
   - `--stage phase-branch` (pre-PR): freeze `specs/phases/phase-<NN>/{plan,tasks,validation}.md` in place and write `specs/phases/phase-<NN>/notes.md` strictly inside the phase directory.
   - `--stage post-merge` (post-PR on `<base-branch>`): update shared root living documents after the PR lands.
   (Single-stage closeout remains the default when no parallel branches are active.)
5. **Periodic base-branch sync and appropriate merge strategy:** Sync `<base-branch>` into long-lived phase branches regularly (after each upstream merge or daily on active teams) to resolve drift incrementally. For divergent multi-commit phase PRs, prefer `merge` or `squash` over rebasing a long shared history.
6. **`git worktree` isolation for concurrent local phase work:** Use separate working directories via `git worktree add` when working on two or more phase branches locally at the same time — avoiding repeated branch switches, stash churn, and build-cache invalidation.

---

## Advisory-Warning (Protected) Branches

Direct ad-hoc commits/pushes (Workflow 2) apply an **advisory warning** (not a hard block) when
`git branch --show-current` matches `<resolved-base-branch> (D-22) ∪ {main, master, develop}`
(exact match, `DEC-021`):

| Pattern | Rationale |
|---------|-----------|
| `<resolved-base-branch>` (`D-22`) | Resolved repository integration branch for the current project/PR |
| `main` | Default integration branch; direct pushes bypass PR review at most remotes |
| `master` | Legacy default integration branch; same risk profile as `main` |
| `develop` | Common integration branch in GitFlow; typically protected in larger teams |

The match is exact: `maintenance` or `developer-notes` do **not** trigger the warning.

### Remote Branch Protection Is the Authoritative Gate

The advisory warning is informational — it prompts conscious intent before direct push, but the
remote host's branch-protection rules (required reviews, status checks, linear history) remain the
authoritative gate. If protections are enabled on the remote, the push will be rejected regardless.

### Branches Safe for Direct Push

Any branch whose full name is not in `<resolved-base-branch> (D-22) ∪ {main, master, develop}` (e.g. `feature/*`, `fix/*`,
`hotfix/*`, `release/*`, `chore/*`, `docs/*`, `refactor/*`, `phase/*`) proceeds without the
advisory warning.

### Bypass Guidance & Team Conventions

- **Small teams / solo repos:** Respond **yes** to the advisory for trivial fixes, typos, or version bumps when remote protection permits.
- **Medium teams (3–10 contributors):** Reserve direct pushes for emergency hotfixes with team acknowledgement; use PRs otherwise.
- **Large teams (10+ contributors):** Enforce strict remote branch protection; treat any advisory prompt as a signal to stop, create a feature branch, and open a PR.
- **If the remote rejects the push:** Never retry with `--force` / `-f`. Keep the local commit intact, create a branch using an `S-25` prefix (`feature/<task-id-lowercase>`, `phase/<NN>-<slug>`, `docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`) — or `fix/<slug>` for ad-hoc recovery — push it, and open a PR.

---

## Trunk-Based Development vs. GitFlow

### Trunk-Based Development (TBD)

All developers commit directly to a single long-lived branch (`main` or `trunk`), using
short-lived feature branches (typically ≤ 2 days) gated by feature flags rather than
long-running parallel branches.

```
main ──●──●──●──●──●──●──●──▶
        ↑     ↑     ↑
  feature/a  fix/b  feature/c
  (merged same day or next day)
```

**When to choose TBD:**

- Teams practising continuous delivery (CD) — every commit to `main` is potentially releasable.
- Small-to-medium teams with high deployment frequency (multiple times per day or per week).
- Projects where long-running branches cause painful merge conflicts.
- When feature flags are already part of the stack.

**Trade-offs:**

| ✅ Pros | ⚠️ Cons |
|--------|--------|
| Minimal merge conflict surface | Requires disciplined, incremental commits |
| Forces continuous integration hygiene | Feature flags add complexity |
| Fast feedback loop | Hard to parallelize large experimental changes |
| Deployable at any point | Needs robust CI to protect `main` |

---

### GitFlow

Two permanent branches (`main` / `master` and `develop`) with supporting branches for features,
releases, and hotfixes. Releases are cut from `develop` → `release/*` → `main`.

```
main    ──●────────────────────────────●──▶
           \                          / hotfix/
develop  ──●──●──●──●────────────●──●──▶
               \   \            /
          feature/a  release/1.2
```

**When to choose GitFlow:**

- Products with scheduled, versioned releases (libraries, firmware, mobile apps with app-store review cycles).
- Teams that maintain multiple active release versions simultaneously.
- Environments where `main` must always reflect the last released tag (never a work-in-progress).

**Trade-offs:**

| ✅ Pros | ⚠️ Cons |
|--------|--------|
| Clear separation of stable vs. in-progress code | More branches to manage |
| Supports concurrent release streams | Merge complexity grows with team size |
| Explicit hotfix workflow | Slower feedback cycle |
| Familiar to teams shipping versioned artifacts | Encourages long-lived feature branches (merge debt) |

### Decision Summary

| Factor | TBD | GitFlow |
|--------|-----|---------|
| Deployment frequency | Multiple/day | Weekly or less |
| Release cadence | Continuous | Scheduled |
| Team size | Any (works best ≤ 20) | Larger teams or multiple release lines |
| Feature flag capability | Required | Optional |
| Merge conflict tolerance | Low | Higher |

---

## Periodic Base-Branch Sync

Long-lived phase branches drift quickly from `<base-branch>`. Sync regularly to catch conflicts
while changes are still small.

### Inspect divergence first

```bash
git fetch origin
git log --oneline --left-right origin/<base-branch>...HEAD
```

### Option A — Rebase (best for single-author or unshared feature branches)

```bash
git fetch origin
git rebase origin/<base-branch>
# Resolve any conflicts, then:
git add <resolved-files>
git rebase --continue
# Personal task/phase branch ONLY, after explicit GATE-PUSH (C-19) approval naming <branch>
# (never --force/-f and never on <base-branch>):
git push --force-with-lease origin <branch>
```

> **Rule (`C-02` / `C-19`):** Never use `--force` or `-f`. `--force-with-lease` is permitted only
> on a personal task or phase branch after explicit `GATE-PUSH` (`C-19`) approval naming `<branch>`
> (never on `<base-branch>`). If a branch is shared across engineers or a non-fast-forward
> rejection occurs, stop and confirm with the user via `ask_followup_question`.

### Option B — Merge (best for shared or multi-commit phase branches)

```bash
git fetch origin
git merge origin/<base-branch>
# Resolve any conflicts, then:
git add <resolved-files>
git merge --continue
git push origin <branch>
```

Merging `<base-branch>` into a phase branch avoids rewriting shared commit SHAs and never requires
force-pushing.

---

## Parallel Local Work with `git worktree`

`git worktree` attaches additional working directories to the same Git object store so you can keep
multiple phase branches checked out simultaneously without stashing or switching.

### Create a worktree for a phase branch

```bash
# New phase branch from origin/main in a sibling directory
git fetch origin
git worktree add -b phase/34-metrics ../repo-phase-34 origin/main

# Existing local or remote phase branch
git worktree add ../repo-phase-33 phase/33-consolidation
```

### List active worktrees

```bash
git worktree list
```

Example output:
```text
/path/to/repo           a1b2c3d [main]
/path/to/repo-phase-33  e4f5g6h [phase/33-consolidation]
/path/to/repo-phase-34  i7j8k9l [phase/34-metrics]
```

### Remove and prune worktrees after PR merge

```bash
# Remove a clean linked worktree (never deletes the branch itself)
git worktree remove ../repo-phase-33

# Prune stale administrative entries if a directory was deleted manually
git worktree prune

# Then delete the merged branch safely
git branch -d phase/33-consolidation
```

### Worktree rules & caveats

- **One branch per worktree:** Git forbids checking out the same branch in two worktrees simultaneously. If a branch is already checked out elsewhere, switch to that directory or create a distinct branch.
- **Keep worktrees outside the main repo root** (e.g. `../<repo>-phase-<NN>`) to avoid polluting `git status`, globs, or test discovery.
- **Shared `.git` config & reflog:** Commits, stashes, and remotes are shared across worktrees; local untracked files (`.env`, build caches, `node_modules`) are per-worktree.

---

## Branch Lifetime Policies

Limiting how long a branch lives keeps the repository clean and reduces integration risk.

### Recommended Limits

| Branch Type | Scope | Recommended Lifetime |
|-------------|-------|---------------------|
| `feature/` | `SDD Pipeline (S-25)` | ≤ 5 business days |
| `phase/` | `SDD Pipeline (S-25)` | Duration of the phase; sync `<base-branch>` regularly |
| `feature/phase-<NN>` | `SDD Pipeline (S-25)` | Duration of the phase; sync `<base-branch>` regularly |
| `docs/` | `SDD Pipeline (S-25)` | ≤ 3 business days |
| `chore/phase-<NN>-closeout` | `SDD Pipeline (S-25)` | ≤ 2 business days (post-merge closeout only) |
| `release/v<X.Y.Z>` | `SDD Pipeline (S-25)` | Duration of release process only |
| `fix/` | `Ad-hoc / Non-Pipeline` | ≤ 2 business days |
| `hotfix/` | `Ad-hoc / Non-Pipeline` | ≤ 4 hours (emergency use only) |
| `refactor/` | `Ad-hoc / Non-Pipeline` | ≤ 7 business days |
| `test/` | `Ad-hoc / Non-Pipeline` | ≤ 3 business days |
| `chore/` | `Ad-hoc / Non-Pipeline` | ≤ 2 business days |

### Enforcement Strategies

1. **PR age alerts** — Configure CI (e.g., GitHub Actions) to comment on PRs open longer than the policy limit.
2. **Branch protection rules** — Require PRs to be up-to-date with `main` before merging, preventing silent divergence accumulation.
3. **Team agreement** — Include branch lifetime in the team's Definition of Done.
4. **Automated stale-branch reporting** — Run a weekly job (see [Stale-Branch Detection](#stale-branch-detection)) and post results to a team Slack channel.

---

## Stale-Branch Detection

A stale branch is one with no commits newer than the policy threshold that has not been merged or deleted.

### List branches by last commit date

```bash
# Local branches — sorted oldest-first, with relative date
git branch --sort=committerdate --format='%(committerdate:relative)%09%(refname:short)'
```

Example output:
```
3 months ago    chore/old-deps-update
6 weeks ago     feature/abandoned-experiment
2 weeks ago     fix/csrf-header
3 days ago      feature/t13-02-branching-reference
```

### List remote branches older than N days

```bash
# Remote branches with last commit older than 14 days
git for-each-ref --sort=committerdate refs/remotes/origin \
  --format='%(committerdate:iso8601) %(refname:short)' \
  | awk -v cutoff="$(date -d '14 days ago' '+%Y-%m-%d' 2>/dev/null || date -v-14d '+%Y-%m-%d')" \
  '$1 < cutoff {print $2}'
```

### Check whether a branch has been merged

```bash
# Branches already merged into main
git branch --merged main

# Branches NOT yet merged into main (active candidates)
git branch --no-merged main

# Remote branches already merged into main
git branch -r --merged main
```

### Annotated example — `git branch` flags

```bash
git branch          # list local branches
git branch -r       # list remote-tracking branches
git branch -a       # list all (local + remote-tracking)
git branch -v       # include last commit SHA and message
git branch -vv      # also show upstream tracking info
git branch --merged        # local branches merged into HEAD
git branch --no-merged     # local branches not merged into HEAD
git branch --sort=-committerdate   # sort by most recently committed
```

---

## Local and Remote Cleanup Patterns

### Delete a local branch

```bash
# Safe delete — fails if branch has unmerged commits
git branch -d feature/my-feature

# Force delete — use only when you are sure the work is merged or abandoned
git branch -D feature/abandoned-experiment
```

### Delete a remote branch

```bash
# Annotated: origin = remote name, feature/my-feature = branch to delete
git push origin --delete feature/my-feature

# Equivalent shorthand (older syntax, still valid)
git push origin :feature/my-feature
```

### Prune stale remote-tracking references

After a remote branch is deleted, your local remote-tracking ref (`origin/branch-name`) lingers
until you prune it.

```bash
# Prune stale remote-tracking refs for 'origin'
git fetch --prune origin

# Prune all remotes in one pass
git fetch --prune --all

# Or configure automatic pruning on every fetch (recommended)
git config --global fetch.prune true
```

### Batch-delete merged local branches

```bash
# Delete all local branches already merged into main
# The grep -v prevents deleting 'main' itself
git branch --merged main | grep -v '^\* \|^  main$' | xargs -r git branch -d
```

### Batch-delete stale remote branches (interactive)

```bash
# Preview remote branches merged into main
git branch -r --merged main | grep -v 'origin/main' | sed 's|origin/||'

# Delete them (review the list before running!)
git branch -r --merged main \
  | grep -v 'origin/main' \
  | sed 's|origin/||' \
  | xargs -I{} git push origin --delete {}
```

### Post-merge cleanup workflow

After your PR is merged, clean up both the local and remote branch:

```bash
# 1. Switch back to main and pull the merged commit
git checkout main
git pull origin main

# 2. Delete the local feature branch
git branch -d feature/my-feature

# 3. Prune the stale remote-tracking ref (if remote was deleted by the PR merge)
git fetch --prune origin

# 4. Confirm the branch is gone
git branch -a | grep feature/my-feature   # should return nothing
```

---

## Quick Reference

```bash
# Create and switch to a new branch from main
git checkout -b feature/my-feature main

# Push and set upstream in one command
git push --set-upstream origin feature/my-feature

# See all branches sorted by last commit
git branch -a --sort=-committerdate

# Check which local branches are already merged
git branch --merged main

# Delete remote branch
git push origin --delete feature/my-feature

# Prune stale remote-tracking refs
git fetch --prune origin

# Create a phase branch from a configurable base branch
git checkout -b phase/33-consolidation origin/<base-branch>

# Add / list / remove a linked worktree for parallel phase work
git worktree add ../repo-phase-34 -b phase/34-metrics origin/main
git worktree list
git worktree remove ../repo-phase-34 && git worktree prune
```
