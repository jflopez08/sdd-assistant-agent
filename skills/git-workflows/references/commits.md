# Commits Reference

A comprehensive guide to Conventional Commits, type taxonomy, scope guidelines, subject-line
rules, body and footer conventions, multi-commit squash strategies, `git commit --amend`
patterns, interactive rebase workflows, and `git log` query recipes.

---

## Contents

- [Conventional Commits Overview](#conventional-commits-overview)
- [Type Taxonomy](#type-taxonomy)
- [Scope Guidelines](#scope-guidelines)
- [Subject-Line Rules](#subject-line-rules)
- [Body and Footer Conventions](#body-and-footer-conventions)
- [Workflow-Specific Conventions (Tracked vs. Direct Commit)](#workflow-specific-conventions-tracked-vs-direct-commit)
- [Commit Message Validators](#commit-message-validators)
- [git commit --amend Patterns](#git-commit---amend-patterns)
- [Multi-Commit Squash Strategies](#multi-commit-squash-strategies)
- [Interactive Rebase Workflows](#interactive-rebase-workflows)
- [git log Query Recipes](#git-log-query-recipes)
- [Quick Reference](#quick-reference)

---

## Conventional Commits Overview

The [Conventional Commits](https://www.conventionalcommits.org/) specification provides a
lightweight convention for structuring commit messages that humans and tools can parse.

### Format

```
<type>(<scope>): <subject>

[optional body]

[optional footer(s)]
```

### Minimal example

```
feat(auth): add OAuth2 PKCE flow
```

### Full example

```
fix(api): prevent null pointer on empty cart checkout

The cart service returned a 500 when `items` was null rather than
an empty list. Added a null-check before iterating.

Closes #482
Refs T13-03
```

---

## Type Taxonomy

Every commit must begin with one of the following types. Use the narrowest type that accurately
describes the change.

| Type | When to use | Version bump (SemVer) |
|------|-------------|----------------------|
| `feat` | A new user-facing feature or behaviour | **MINOR** |
| `fix` | A bug fix that corrects existing behaviour | **PATCH** |
| `docs` | Documentation-only changes (no code change) | none |
| `style` | Whitespace, formatting, semicolons — no logic change | none |
| `refactor` | Code restructuring with no behaviour change and no bug fix | none |
| `test` | Adding or correcting tests; no production code change | none |
| `perf` | A change that improves performance | **PATCH** |
| `build` | Changes to the build system, bundler config, or external dependencies | none |
| `ci` | Changes to CI/CD configuration files and scripts | none |
| `chore` | Maintenance tasks that don't fit another type (dependency bumps, tooling updates) | none |
| `revert` | Reverts a previous commit (see [Revert](#revert-type)) | depends |

### Breaking changes

Append `!` after the type (and optional scope) to signal a breaking change regardless of type:

```
feat(api)!: remove deprecated /v1/users endpoint
```

A footer `BREAKING CHANGE: <description>` is also required when `!` is used:

```
feat(api)!: remove deprecated /v1/users endpoint

BREAKING CHANGE: The /v1/users endpoint has been removed. Migrate to /v2/users.
```

Breaking changes trigger a **MAJOR** version bump.

### Revert type

When reverting a previous commit, use `revert:` and reference the reverted SHA in the footer:

```
revert: feat(auth): add OAuth2 PKCE flow

Reverts commit a1b2c3d because the PKCE library is not compatible with
the current Node.js version. Re-enable after upgrading to Node 22.

Revert-of: a1b2c3d
```

---

## Scope Guidelines

Scope is optional but strongly recommended for multi-module projects. It appears in parentheses
immediately after the type and identifies *what part* of the codebase changed.

### Choosing a scope

- Use the **module, package, or layer name** — not the file name.
- Keep scopes **stable** across the team; define them in `CONTRIBUTING.md`.
- Use **lowercase, hyphen-separated** words (same rules as branch names).
- Omit scope when the change is truly cross-cutting and no single scope fits.

### Common scope examples

| Project type | Example scopes |
|-------------|----------------|
| Node.js monorepo | `api`, `web`, `shared`, `auth`, `db` |
| Go service | `handler`, `store`, `middleware`, `config` |
| Frontend SPA | `ui`, `router`, `store`, `i18n`, `a11y` |
| Python package | `core`, `cli`, `tests`, `docs` |

### Examples in context

```
feat(auth): support refresh token rotation
fix(db): handle connection timeout on idle pool
docs(api): document rate-limit headers
chore(deps): bump eslint from 8.57 to 9.1
```

---

## Subject-Line Rules

The subject line is the single most-read part of a commit message. Follow these rules:

1. **Imperative mood** — write the subject as a command: "add", "fix", "remove", not "added", "fixes", "removed".
2. **50 characters or fewer** — enforced by many code review tools. 72 is the hard cap.
3. **No terminal period** — the subject is a title, not a sentence.
4. **Lowercase after the colon** — the subject text starts lowercase: `fix(api): handle null input`, not `fix(api): Handle null input`.
5. **Be specific** — say *what* changed, not just *that* something changed. `fix(auth): prevent token reuse after logout` is better than `fix(auth): fix auth bug`.

### Subject line checklist

```
[type]([scope]): [imperative verb] [what changed]
  ↑               ↑                ↑
  required        optional         ≤ 50 chars, lowercase, no period
```

### ✅ Good examples

```
feat(cart): add coupon code validation
fix(checkout): prevent duplicate order submission on double-click
refactor(logger): replace console.log with structured logger
chore(ci): add branch protection rule check to PR workflow
```

### ❌ Poor examples

```
Fixed stuff                          # no type, vague
feat: Updated the authentication.    # past tense, trailing period
feat(auth): Refactored the auth module and fixed some bugs.  # too long, two concerns
wip                                  # not a valid commit message
```

---

## Body and Footer Conventions

### Body

Use the body to explain **why** the change was made, not **what** (the diff shows what).

- Separate from the subject with a **blank line**.
- Wrap at **72 characters** per line.
- Use plain prose. Bullet points are acceptable for multi-point explanations.

```
fix(payments): retry on transient Stripe timeout

Stripe's API occasionally returns 503 during high-load periods. Previously
the error propagated immediately as a 500 to the end user. This change adds
an exponential-backoff retry (max 3 attempts) before surfacing the error.

The retry logic uses the existing `withRetry` utility from the shared package.
```

### Footers

Footers appear after the body, separated by a blank line. Each footer token is `Token: value`
or `Token #value`.

| Token | Purpose | Example |
|-------|---------|---------|
| `Closes` | Closes a GitHub/GitLab issue | `Closes #482` |
| `Fixes` | Alias for Closes | `Fixes #101` |
| `Refs` | Reference without closing | `Refs T13-03` |
| `Reviewed-by` | Co-author attribution | `Reviewed-by: Alice <alice@example.com>` |
| `Co-authored-by` | Pair / mob programming attribution | `Co-authored-by: Bob <bob@example.com>` |
| `BREAKING CHANGE` | Required when `!` is used | `BREAKING CHANGE: removes legacy /v1 endpoint` |

### Full commit with body and footers

```
feat(notifications): add email digest for weekly summary

Users requested a way to receive a single weekly email instead of
individual notifications. This commit adds a digest job that aggregates
unread notifications and sends one email per user on Monday at 08:00 UTC.

- Adds `DigestJob` cron worker (runs via Bull queue)
- Extends `NotificationService` with `buildDigest(userId)` method
- Adds Handlebars template `email/digest.hbs`

Closes #317
Refs #288
Co-authored-by: Jane Smith <jane@example.com>
```

---

## Workflow-Specific Conventions (Tracked vs. Direct Commit)

Both commit workflows in `git-workflows` enforce the same 11 Conventional Commit types
and scope rules above, with a few workflow-specific requirements:

| Aspect | Tracked Task / Phase Commit (Workflow 1) | Direct Commit & Push (Workflow 2) |
|--------|------------------------------------------|-------------------------------------------|
| Prerequisite | `task-verify` passed; task marked `[x]` in resolved `specs/phases/phase-<NN>/tasks.md` | Ad-hoc / out-of-band change unrelated to any `tasks.md` task |
| Subject length | Aim for ≤ 50 chars (72 hard cap) | ≤ 72 chars |
| Scope | Optional lowercase kebab-case subsystem (e.g. `git-workflows`, `api`) | Optional; advisory only (teams define vocabulary) |
| Body | Explain *why*, wrap at 72 chars; omit if obvious | Omit for trivial typos/config tweaks |
| Footer | Always include `Refs <TASK-ID>` (e.g. `Refs T33-04`); `BREAKING CHANGE:` when `!` used | `BREAKING CHANGE:` required when `!` used; issue refs optional |
| Validation | Confirm proposed message + staged file list via `ask_followup_question` (`C-15`) | Validate subject via `validate_commit.sh` or `validate_commit.py`, confirm via `ask_followup_question` (`C-15`) |

---

## Commit Message Validators

This skill ships two aligned validators enforcing the exact same 11 commit types (`feat`, `fix`,
`docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`) and scope regex
(`^[a-z0-9][a-z0-9._/-]*$`):

| Validator | Runtime | Best For | Usage |
|-----------|---------|----------|-------|
| `scripts/validate_commit.sh` | Bash (no extra deps) | Canonical linter for git hooks (`setup_hooks.sh`), shell scripts, CI | `printf '%s\n' "<subject>" \| bash skills/git-workflows/scripts/validate_commit.sh` or `... validate_commit.sh <file>` (supports `--allow-pattern <regex>`) |
| `scripts/validate_commit.py` | Python 3 stdlib | Portable validation in pure-Python/Windows runners and direct ad-hoc commits | `python3 skills/git-workflows/scripts/validate_commit.py "<subject>"` or `... --file <path>` |

### Exit codes

- **`validate_commit.sh`:** `0` = valid, `1` = invalid/empty/bad option or unreadable file.
- **`validate_commit.py`:** `0` = valid (advisory `WARNING:` on stderr for non-standard scopes), `1` = invalid type/format or description > 72 chars, `2` = `--file` path not found or unreadable.

### Quick examples

```bash
# Bash validator (canonical)
printf '%s\n' "feat(auth): add login endpoint" | bash skills/git-workflows/scripts/validate_commit.sh
printf '%s\n' "WIP: checkpoint" | bash skills/git-workflows/scripts/validate_commit.sh --allow-pattern '^WIP: .+$'

# Python validator (portable)
python3 skills/git-workflows/scripts/validate_commit.py "docs(readme): fix typo in install section"
python3 skills/git-workflows/scripts/validate_commit.py --file .git/COMMIT_EDITMSG
```

**Both accept:** `feat(auth): add login endpoint`, `fix(api)!: remove legacy endpoint`
**Both reject:** `wip stuff`, empty messages

---

## git commit --amend Patterns

`--amend` rewrites the most recent commit. **Only amend commits that have not been pushed to a
shared branch.** Amending a pushed commit requires a force-push, which rewrites shared history.

### Fix the commit message only

```bash
# Opens your $EDITOR with the current message
git commit --amend
```

### Add a forgotten file to the last commit

```bash
git add path/to/forgotten-file.ts
git commit --amend --no-edit   # keeps the existing message
```

### Change the author of the last commit

```bash
git commit --amend --author="Alice <alice@example.com>" --no-edit
```

### Amend with a new message inline (skip the editor)

```bash
git commit --amend -m "fix(auth): correct token expiry calculation"
```

### Update the last commit's timestamp to now

```bash
git commit --amend --no-edit --reset-author
```

> **Warning (`C-02` / `C-19`):** `--amend` on a commit already pushed to a remote requires
> `git push --force-with-lease` — permitted **only** on a personal task or phase branch after
> explicit `GATE-PUSH` (`C-19`) approval naming the branch (never `--force` / `-f` and never on
> `<base-branch>`). See [`references/pull-requests.md`](./pull-requests.md) for details.

---

## Multi-Commit Squash Strategies

### When to squash

Squash a series of "work-in-progress" commits into one clean commit before merging to `main`.
The goal is a history that reads like a changelog, not a developer's scratch pad.

**Before squash:**
```
a1b2c3d  wip: start auth refactor
b2c3d4e  fix typo
c3d4e5f  more wip
d4e5f6g  actually fix the bug
e5f6g7h  remove debug logs
```

**After squash:**
```
f6g7h8i  refactor(auth): consolidate token validation logic
```

### Squash during a PR merge (GitHub / GitLab)

Use "Squash and merge" on the PR merge button. The platform combines all branch commits into one
and lets you edit the final message.

- ✅ Keeps `main` history linear and readable.
- ✅ No local rebase required.
- ⚠️ The individual commits from the branch are lost from `main`'s history (they remain on the branch).

### Squash locally with interactive rebase

See [Interactive Rebase Workflows](#interactive-rebase-workflows) for the full procedure.

### Squash the last N commits manually

```bash
# Squash the last 3 commits into the third-to-last
git reset --soft HEAD~3
git commit -m "refactor(auth): consolidate token validation logic"
```

This soft-resets to discard the three tip commits while keeping all their changes staged, then
records a single new commit.

---

## Interactive Rebase Workflows

Interactive rebase (`git rebase -i`) lets you rewrite a series of commits before they reach
a shared branch. Use it to reorder, edit, squash, or drop commits.

### Start an interactive rebase

```bash
# Rebase the last N commits
git rebase -i HEAD~<N>

# Rebase all commits since branching from main
git rebase -i main
```

Your `$EDITOR` opens a list like:

```
pick a1b2c3d feat(auth): add login endpoint
pick b2c3d4e fix typo in error message
pick c3d4e5f add unit tests for login
pick d4e5f6g wip: debugging
pick e5f6g7h remove debug logs
```

### The four primary verbs

| Verb | Alias | What it does |
|------|-------|--------------|
| `pick` | `p` | Keep the commit as-is |
| `reword` | `r` | Keep the commit, but open the editor to change its message |
| `squash` | `s` | Merge this commit into the one above it; opens editor to combine messages |
| `fixup` | `f` | Same as squash, but silently discards this commit's message |
| `drop` | `d` | Delete the commit entirely (its changes are lost) |

### reword — fix a commit message mid-history

Change `pick` to `reword` (or `r`) for the commit you want to rename:

```
pick  a1b2c3d feat(auth): add login endpoint
reword b2c3d4e fix typo in error message     ← will open editor
pick  c3d4e5f add unit tests for login
```

Save and close. Git will pause at that commit and open the editor for the new message.

### squash — combine two commits, merging messages

```
pick  a1b2c3d feat(auth): add login endpoint
squash b2c3d4e add unit tests for login      ← merge into above
```

Git opens the editor with both commit messages concatenated; you edit to produce one clean message.

### fixup — combine two commits, discard second message

```
pick  a1b2c3d feat(auth): add login endpoint
fixup b2c3d4e add unit tests for login       ← merged in, message dropped
```

Faster than `squash` when the second commit message adds no value (e.g., "wip", "fix typo").

### drop — delete a commit

```
pick  a1b2c3d feat(auth): add login endpoint
drop  d4e5f6g wip: debugging                 ← commit and its changes are removed
pick  e5f6g7h remove debug logs
```

> **Warning:** `drop` permanently removes the commit's changes from the branch. Use it only for
> commits whose changes are entirely superseded or unwanted.

### Abort or continue a rebase

```bash
# Abandon the rebase and return to the original state
git rebase --abort

# After resolving a conflict, mark it resolved and continue
git add <conflicted-file>
git rebase --continue

# Skip a commit that can't be applied (use with caution)
git rebase --skip
```

### Full worked example — clean up a feature branch

```bash
# View the last 5 commits on the feature branch
git log --oneline -5
# e5f6g7h  remove debug logs
# d4e5f6g  wip: debugging
# c3d4e5f  add unit tests for login
# b2c3d4e  fix typo in error message
# a1b2c3d  feat(auth): add login endpoint

# Start interactive rebase for all 5
git rebase -i HEAD~5
```

Edit the todo list:

```
pick  a1b2c3d feat(auth): add login endpoint
reword b2c3d4e fix typo in error message
fixup c3d4e5f add unit tests for login
drop  d4e5f6g wip: debugging
fixup e5f6g7h remove debug logs
```

Result: two clean commits — one with the implementation + tests, one with the typo fix — and
the wip/debug noise is gone.

---

## git log Query Recipes

`git log` is the primary tool for inspecting commit history. The following recipes cover the
most common use cases.

### Basic formatting

```bash
# One commit per line: short SHA + subject
git log --oneline

# Include branch/tag labels in the graph
git log --oneline --decorate

# ASCII graph of all branches
git log --oneline --decorate --graph --all
```

### Filter by author

```bash
# Commits by a specific author (name or email, partial match)
git log --author="Alice"

# Commits by multiple authors
git log --author="Alice\|Bob"
```

### Filter by date range

```bash
# Commits since a date (inclusive)
git log --since="2024-01-01"

# Commits before a date
git log --until="2024-06-30"

# Combined range
git log --since="2024-01-01" --until="2024-06-30"

# Relative dates
git log --since="2 weeks ago" --until="yesterday"
```

### Filter by commit message

```bash
# Commits whose message contains the string (case-sensitive)
git log --grep="feat(auth)"

# Case-insensitive search
git log --grep="closes #" -i

# Commits matching ALL of two patterns (AND)
git log --grep="feat" --grep="auth" --all-match
```

### Filter by file or directory

```bash
# Only commits that touched a specific file
git log -- path/to/file.ts

# Commits that touched any file in a directory
git log -- src/auth/

# Show the patch diff alongside log entries
git log -p -- src/auth/token.ts
```

### Filter by content change (pickaxe)

```bash
# Commits that added or removed the string "validateToken"
git log -S "validateToken"

# Commits where the string count changed (added or removed lines containing it)
git log -G "validateToken"

# -G accepts a regex; -S is literal string by default
git log -G "validate(Token|Session)"
```

### Range queries

```bash
# Commits on feature/auth that are NOT on main (what's new in the branch)
git log main..feature/auth

# Commits reachable from either branch but not both (symmetric difference)
git log main...feature/auth

# Commits between two tags
git log v1.2.0..v1.3.0

# Show commits reachable from HEAD but not from origin/main (local-only commits)
git log origin/main..HEAD
```

### Format recipes

```bash
# Compact: SHA, author, date, subject
git log --pretty=format:"%h  %an  %ad  %s" --date=short

# Full ISO date
git log --pretty=format:"%h %ai %s"

# JSON-friendly (pipe to jq if needed)
git log --pretty=format:'{"sha":"%H","author":"%an","date":"%ai","subject":"%s"}'
```

### Find a deleted file in history

```bash
# Find when a file was deleted and by whom
git log --diff-filter=D --summary -- path/to/deleted-file.ts
```

### Show commit stats (files changed, insertions, deletions)

```bash
# Summary stats per commit
git log --stat

# Numeric summary only (no file list)
git log --shortstat

# One-line stat: N files changed, N insertions(+), N deletions(-)
git log --oneline --shortstat
```

---

## Quick Reference

```bash
# Amend last commit message
git commit --amend

# Amend last commit, add staged file, keep message
git add forgotten.ts && git commit --amend --no-edit

# Interactive rebase of last 5 commits
git rebase -i HEAD~5

# Squash last 3 commits into one
git reset --soft HEAD~3 && git commit -m "type(scope): consolidated message"

# One-line log with graph
git log --oneline --decorate --graph --all

# Find commits touching a string
git log -S "functionName"

# Commits not yet on main (your branch's unique history)
git log main..HEAD --oneline

# Commits by author in the last 2 weeks
git log --author="Alice" --since="2 weeks ago" --oneline
```
