# Branching Strategy Reference

A comprehensive guide to branch naming, workflow models, lifetime policies, stale-branch detection,
and cleanup patterns.

---

## Contents

- [Naming Conventions](#naming-conventions)
- [Trunk-Based Development vs. GitFlow](#trunk-based-development-vs-gitflow)
- [Branch Lifetime Policies](#branch-lifetime-policies)
- [Stale-Branch Detection](#stale-branch-detection)
- [Local and Remote Cleanup Patterns](#local-and-remote-cleanup-patterns)
- [Quick Reference](#quick-reference)

---

## Naming Conventions

Branch names are lowercase, hyphen-separated, and prefixed with a type that signals intent.

| Prefix | Purpose | Example |
|--------|---------|---------|
| `feature/` | New capability or user-facing change | `feature/user-authentication` |
| `fix/` | Bug fix targeting the current release cycle | `fix/login-redirect-loop` |
| `hotfix/` | Emergency patch applied directly to a production branch | `hotfix/null-pointer-checkout` |
| `refactor/` | Internal restructuring with no behaviour change | `refactor/extract-payment-service` |
| `docs/` | Documentation-only change | `docs/update-api-reference` |
| `test/` | Adding or updating automated tests | `test/add-cart-integration-tests` |
| `chore/` | Tooling, config, dependency updates | `chore/upgrade-node-20` |

### Rules

- **No uppercase letters.** Git branch names are case-sensitive on Linux; lowercase avoids surprises.
- **No spaces.** Use hyphens (`-`). Underscores (`_`) are permitted but hyphens are conventional.
- **Include a task or ticket ID** when one exists: `feature/t13-02-branching-reference`.
- **Keep names short but meaningful.** A branch name is read in `git log --oneline`; aim for ≤ 50 characters after the prefix.
- **Avoid generic names** like `feature/stuff` or `fix/bug` — names must communicate the change.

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

## Branch Lifetime Policies

Limiting how long a branch lives keeps the repository clean and reduces integration risk.

### Recommended Limits

| Branch Type | Recommended Lifetime |
|-------------|---------------------|
| `feature/` | ≤ 5 business days |
| `fix/` | ≤ 2 business days |
| `hotfix/` | ≤ 4 hours (emergency use only) |
| `refactor/` | ≤ 7 business days |
| `docs/` | ≤ 3 business days |
| `test/` | ≤ 3 business days |
| `chore/` | ≤ 2 business days |
| `release/*` (GitFlow) | Duration of release process only |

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
```
