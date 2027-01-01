# Pull Requests Reference

A comprehensive guide to the pull request lifecycle: PR title format, description templates,
review etiquette, force-push safety, merge strategy trade-offs, draft PRs, and post-merge cleanup.

---

## Contents

- [PR Title Format](#pr-title-format)
- [Configurable Base Branch Detection (`--base`)](#configurable-base-branch-detection---base)
- [Commit-Only Mode (`--no-pr`) on Phase Branches](#commit-only-mode---no-pr-on-phase-branches)
- [Task and Phase PR Creation (`create_pull_request` & `gh` Fallback)](#task-and-phase-pr-creation-create_pull_request--gh-fallback)
- [Related Issues](#related-issues)
- [Description Templates](#description-templates)
- [Draft Pull Requests](#draft-pull-requests)
- [Review Etiquette](#review-etiquette)
- [`--force-with-lease` vs `--force`](#--force-with-lease-vs---force)
- [Merge Strategy Trade-offs](#merge-strategy-trade-offs)
- [Post-Merge Cleanup](#post-merge-cleanup)
- [Quick Reference](#quick-reference)

---

## PR Title Format

PR titles follow the same Conventional Commits structure as commit subjects because many hosts
(GitHub, GitLab) use the PR title as the default squash-merge commit message.

```
<type>(<scope>): <imperative summary>
```

### Rules

- **Use imperative mood.** "Add pagination" not "Added pagination" or "Adding pagination."
- **No trailing period.**
- **≤ 72 characters** including the type and scope prefix.
- **Lowercase** after the colon.
- **Include a ticket/task ID** in the scope when one exists.

```
feat(auth): add OAuth2 login with PKCE flow
fix(t13-04): resolve null dereference in pull-request parser
docs(api): update rate-limiting guidance in README
chore(deps): upgrade axios from 1.3 to 1.7
```

### Type reference

| Type | When to use |
|------|------------|
| `feat` | New user-visible feature |
| `fix` | Bug fix |
| `docs` | Documentation changes only |
| `refactor` | Internal restructuring with no behaviour change |
| `test` | Adding or updating tests |
| `chore` | Tooling, CI, dependency updates |
| `perf` | Performance improvement |
| `style` | Formatting, whitespace — no logic change |
| `revert` | Reverts a previous commit |
| `build` | Build system or compilation changes |
| `ci` | CI configuration changes |

---

## Configurable Base Branch Detection (`--base`)

Never hard-code `main` when opening or inspecting PRs. Resolve `<base-branch>` using the canonical
5-step `D-22` precedence order (`.bob/rules-sdd-assistant/sdd-rules.md`; global fallback
`~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux or `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows):

1. **Explicit flag / caller / user instruction:** `--base <branch>`, caller-supplied `base_branch`, or explicit user instruction.
2. **Existing PR target (when PR-scoped):**
   ```bash
   # Bash (macOS/Linux):
   gh pr view [<pr>] --json baseRefName --jq '.baseRefName' 2>/dev/null
   ```
   ```powershell
   # Windows PowerShell:
   gh pr view [<pr>] --json baseRefName --jq '.baseRefName' 2>$null
   ```
3. **Constitution declaration:** `specs/constitution.md` (when declared).
4. **Remote/local default branch:** Check `origin/HEAD` (strip `origin/`), falling back to `origin/main` → `origin/master` → local `main` / `master`:
   ```bash
   # Bash (macOS/Linux):
   git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||'
   git branch -r | grep -E 'origin/(main|master)$'
   git branch --list main master
   ```
   ```powershell
   # Windows PowerShell:
   (git symbolic-ref --short refs/remotes/origin/HEAD 2>$null) -replace '^origin/', ''
   git branch -r | Select-String 'origin/(main|master)$'
   git branch --list main master
   ```
5. **Unresolved:** Halt and ask via `ask_followup_question` (or return `verdict: "comment"` / `status: "blocked"` in read-only subagents).

---

## Commit-Only Mode (`--no-pr`) on Phase Branches

When executing multiple tasks on a single branch-per-phase branch (`phase/<NN>-<slug>` or
`feature/phase-<NN>`), pass `--no-pr` to commit and push each verified task **without** opening a
PR per task:

- Confirms `<TASK-ID>` is already marked `[x]` with its dated `**Task record:**` line in the resolved `specs/phases/phase-<NN>/tasks.md` (marking only when invoked standalone after verification passes, `C-12`).
- Stages, validates, confirms (`C-15`), commits, and pushes (`C-19`) the task changes to the phase branch.
- Skips PR creation and reports commit SHA, pushed branch, and next task ID.
- After all tasks and validation gates in the phase pass, run pre-PR closeout (`sdd-rotate-phase --stage phase-branch`) and open a single **phase PR** against `<base-branch>` (without `--no-pr`).

---

## Task and Phase PR Creation (`create_pull_request` & `gh` Fallback)

### Required PR Body Fields

Every task or phase PR opened by `git-workflows` must include (see [`templates/pr-body.md`](../templates/pr-body.md)):

| Field | Task PR | Phase PR |
|-------|---------|----------|
| **Title** | Conventional commit subject line | `feat(phase-<NN>): <phase title>` (or matching Conventional type) |
| **Task / Phase ID** | e.g. `T33-04` (from resolved `specs/phases/phase-<NN>/tasks.md`) | e.g. `Phase 33` (`T33-01`–`T33-14`) |
| **Goal** | One-sentence task objective/goal | Phase objectives summary |
| **Related Issues** | `Fixes #<N>` / `Closes #<N>` / `Refs #<N>` (one per line) or `None` — see [Related Issues](#related-issues) | Same; use `Refs #<N>` for partial multi-task coverage |
| **Summary of changes** | Bullet list of files created/modified | Grouped summary across workstreams/commits |
| **Verification status** | Pass/fail for task Verification commands | All phase tasks `[x]` and pre-tag gates passed |

### Primary Path — `create_pull_request` Tool

Before opening any PR, present the title, target `<base-branch>`, and full body via
`ask_followup_question` (`C-16`). When `create_pull_request` is available:

```text
create_pull_request(
  head  = "<current-branch>",       // e.g. "feature/t33-04" or "phase/33-consolidation"
  base  = "<base-branch>",          // from --base detection order above
  title = "<conventional title>",
  body  = "<PR body from templates/pr-body.md>"
)
```

### Fallback Path — `gh pr create`

If `create_pull_request` is unavailable (`C-14`), create the PR using a portable temporary body
file with `--body-file` (never skip PR creation; avoid Bash-only inline heredocs passed to
`--body` for cross-platform compatibility):

**Bash (Linux/macOS / Git Bash):**
```bash
PR_BODY_FILE="$(mktemp)"
trap 'rm -f "$PR_BODY_FILE"' EXIT
cat <<'EOF' > "$PR_BODY_FILE"
**Task / Phase ID:** <TASK-ID or Phase NN>
**Base Branch:** <base-branch>
**Goal:** <one-sentence goal>

## Related Issues
Refs #<N>

## Summary of Changes
- <file> — <brief description>

## Verification Status
- [x] <command 1> — PASSED
- [x] <command 2> — PASSED
EOF

gh pr create \
  --head <current-branch> \
  --base <base-branch> \
  --title "<conventional title>" \
  --body-file "$PR_BODY_FILE"
```

**PowerShell (Windows):**
```powershell
$PrBodyFile = New-TemporaryFile
try {
  @'
**Task / Phase ID:** <TASK-ID or Phase NN>
**Base Branch:** <base-branch>
**Goal:** <one-sentence goal>

## Related Issues
Refs #<N>

## Summary of Changes
- <file> — <brief description>

## Verification Status
- [x] <command 1> — PASSED
- [x] <command 2> — PASSED
'@ | Set-Content -Path $PrBodyFile -Encoding utf8

  gh pr create `
    --head <current-branch> `
    --base <base-branch> `
    --title "<conventional title>" `
    --body-file $PrBodyFile
} finally {
  Remove-Item -Path $PrBodyFile -ErrorAction SilentlyContinue
}
```

> **Extended PR operations** (reviewers, labels, milestones, CI checks): see the
> [`gh-cli-workflows`](../../gh-cli-workflows/SKILL.md) skill.

---

## Related Issues

This is the single canonical closing-keyword policy for PR bodies across `git-workflows` and
`gh-cli-workflows`. Always include a `## Related Issues` section in task and phase PRs (see
[`templates/pr-body.md`](../templates/pr-body.md) and
[`templates/pr-description.md`](../templates/pr-description.md)).

### Closing-Keyword Rules (One Keyword per Line)

| Keyword | When to use | Closes on merge? |
|---------|-------------|------------------|
| `Fixes #<N>` | Bug or defect fully resolved by this PR | Yes (default branch only) |
| `Closes #<N>` | Feature, enhancement, spec, or chore fully resolved by this PR | Yes (default branch only) |
| `Refs #<N>` | **Mandatory** for partial or multi-task PRs — never close a multi-task issue prematurely | **No** (links only) |

- Write **one keyword per line** (for example, `Closes #101` and `Closes #102` on separate lines —
  never chain multiple issues onto one keyword like `Closes #101, #102`).
- Remove unused placeholder lines; if no issue applies, write `None` or `N/A`.

### Default-Branch Auto-Close Caveat (`--base` & `--no-pr`)

GitHub auto-closes `Fixes #<N>` and `Closes #<N>` issues **only** when a PR merges into the
repository's **default branch**. When `--base <non-default>` or `--no-pr` is used, GitHub does
**not** auto-close on merge or push.

After the resolving commit lands on the target branch, manually close resolved issues (never
`Refs #<N>`) and clean up active `status:*` (or legacy `in-progress`) labels:

**Bash (Linux/macOS / Git Bash):**
```bash
# Non-default --base or --no-pr fallback (NEVER run for Refs #<N>)
gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)." && \
  gh issue edit <N> --remove-label status:in-review --remove-label status:in-progress --remove-label in-progress
```

**PowerShell (Windows):**
```powershell
# Non-default --base or --no-pr fallback (NEVER run for Refs #<N>)
gh issue close <N> --comment "Resolved in commit <SHA> (<summary>)."
if ($LASTEXITCODE -eq 0) {
  gh issue edit <N> --remove-label status:in-review --remove-label status:in-progress --remove-label in-progress
}
```

> For the full 4-stage issue lifecycle and post-merge label cleanup commands, see
> [`gh-cli-workflows/references/issues.md`](../../gh-cli-workflows/references/issues.md#stage-4--post-merge-cleanup-auto-closed-vs-non-default---base).

### Deterministic Task-to-Issue Lookup Ladder (`C-04`)

Never guess or invent issue numbers. Resolve issue references in strict order:

1. **Active `tasks.md`:** Check the `Issues` column or task header in the resolved
   `specs/phases/phase-<NN>/tasks.md`.
2. **Remediation plan / branch metadata:** Check `issue-remediation-plan.md`, branch metadata, or
   an existing PR body.
3. **Explicit caller/user input:** Use issue numbers explicitly provided by the caller or user.
4. **Omit & ask if ambiguous:** If no issue number is found, omit the closing keyword (`N/A` or
   `None`). If the mapping or partial-vs-full closure scope is ambiguous, ask via
   `ask_followup_question` before adding `Fixes` or `Closes`.

---

## Description Templates

A structured description makes reviews faster, reduces back-and-forth, and creates a searchable
record of why each change was made.

### Recommended template

```markdown
## Summary

A two-to-four sentence plain-English summary of the change. Answer: what does this PR do?

## Related Issues

<!-- One keyword per line; Refs #<N> for partial multi-task PRs. See #related-issues above. -->

Closes #<issue-number>

## Motivation & Context

Why is this change needed? Link to the task or conversation that prompted it.

Refs <TASK-ID>

## Changes Made

- <file or component>: <what changed and why>
- <file or component>: <what changed and why>

Use bullet points; keep each item to one line. Avoid restating the diff — explain intent.

## Testing Done

Describe what you tested manually and what is covered by automated tests.

- [ ] Unit tests pass (`go test ./...` / `npm test`)
- [ ] Integration tests pass
- [ ] Tested locally against [describe environment]
- [ ] No new linting warnings

## Checklist

- [ ] Tests pass
- [ ] No secrets or credentials in the diff
- [ ] Branch is up to date with `main`
- [ ] Self-reviewed the diff before requesting review
- [ ] Breaking changes are documented in the commit footer (`BREAKING CHANGE:`)
```

### Minimal template (for trivial changes)

```markdown
## Summary

<one sentence>

## Motivation

<issue or reason>

## Testing

<what you tested>
```

### Generating the commit log section

When reviewers need to trace individual commits within a PR, attach a log section:

```bash
# List commits on your branch not yet on main
git log main..HEAD --oneline
```

Example output to paste into the description:

```
a1b2c3d feat(auth): add PKCE challenge generator
7f8e9a1 test(auth): add PKCE round-trip tests
2d3e4f5 docs(auth): document PKCE parameter requirements
```

---

## Draft Pull Requests

A draft PR signals that the branch is not ready for review but benefits from early visibility
(CI runs, early feedback, cross-linking issues).

### When to open a draft

- Work in progress that may still change significantly.
- Blocked on another PR or external dependency.
- Requesting early architecture feedback, not line-by-line review.
- Running CI on a branch that is not yet complete.

### GitHub CLI — open as draft

```bash
# Open a new draft PR against main
gh pr create --draft --base main --title "feat(auth): add OAuth2 login" --body "WIP — see #42"

# Convert an existing open PR to draft
gh pr ready --undo <PR-number>

# Mark a draft PR as ready for review
gh pr ready <PR-number>
```

### Draft PR rules

- **Do not request reviewers** on a draft PR — it wastes attention.
- Add a `WIP:` or `[WIP]` prefix in the title as a secondary signal if your host does not support draft status.
- Convert to ready-for-review only when all of the following are true:
  - CI passes
  - Self-review of the diff is complete
  - Description is filled in
  - No obvious TODOs remain in the code

---

## Review Etiquette

Pull request review is a collaborative act. The goal is to ship correct, maintainable code — not
to demonstrate superiority or protect territory.

### For authors

**Before requesting review:**

- Self-review the diff. Read it from the reviewer's perspective. Remove noise (debug prints, commented-out code, stray whitespace changes).
- Fill in the description. An empty description is a red flag; it signals the author has not thought clearly about what they changed.
- Keep PRs small. A PR that touches ≤ 400 lines in ≤ 5 files is reviewable in one session. Larger PRs accumulate unreviewed comment threads and get rubber-stamped.
- Respond promptly. If you will not address a review comment immediately, say so and give an estimate.

**Responding to comments:**

- Resolve only comments you have addressed. Do not resolve a comment to make the thread go away.
- If you disagree with a comment, explain your reasoning — do not silently ignore it.
- Use a short acknowledgement ("Done", "Fixed in a1b2c3d", "Good catch") so reviewers know comments have been seen.

### For reviewers

**Comment tone conventions:**

Use prefixes to signal comment severity so authors can triage quickly.

| Prefix | Meaning |
|--------|---------|
| `nit:` | Minor style or formatting preference — author's call |
| `question:` | Genuine question; not necessarily a change request |
| `suggestion:` | Optional improvement; author should consider it |
| `must:` | Blocking issue; must be resolved before merge |
| `LGTM` | Approves the PR (may include minor nits) |

Examples:

```
nit: you can use `str.trimEnd()` instead of the regex here

question: is there a reason we're not using the shared `parseDate` utility?

must: this branch does not handle the case where `user` is null — will throw in production
```

**Response time targets:**

| PR size | Expected first response |
|---------|------------------------|
| ≤ 200 lines | Same business day |
| 200–600 lines | Next business day |
| > 600 lines | Discuss with author — consider splitting |

**What to look for:**

1. **Correctness** — does the code do what the description claims?
2. **Edge cases** — null inputs, empty collections, concurrent access, error paths.
3. **Tests** — are the new behaviours tested? Are the tests meaningful?
4. **Breaking changes** — does the change break callers, APIs, or database schemas?
5. **Security** — are secrets, PII, or injection vectors handled correctly?
6. **Naming** — are names accurate and consistent with the rest of the codebase?

**What reviewers are not responsible for:**

- Enforcing formatting or style that CI/linters should catch automatically.
- Approving PRs they have not read. Rubber-stamping is worse than slow review.
- Rewriting the code for the author — suggest, do not dictate.

---

## `--force-with-lease` vs `--force`

Force-pushing rewrites remote history. Done incorrectly, it destroys commits that colleagues
have already pulled. Use the safest option that satisfies your need.

### `--force` (unsafe in shared branches)

```bash
git push origin feature/my-feature --force
```

`--force` overwrites the remote ref unconditionally — even if someone else pushed commits to the
branch after your last fetch. Their commits are silently discarded. **Never use `--force` on `main`,
`develop`, or any branch another person is actively working on.**

### `--force-with-lease` (personal task/phase branches only, after `GATE-PUSH` (`C-19`) approval)

> **Mandatory gate (`C-02` / `C-19`):** `--force-with-lease` is permitted **only** on a personal
> task or phase branch after explicit **`GATE-PUSH` (`C-19`)** approval naming the target branch via
> `ask_followup_question`. Never run `--force` / `-f`, and never force-push to `<base-branch>`
> (`main`, `master`, `develop`, or any shared integration branch).

```bash
git push origin feature/my-feature --force-with-lease
```

`--force-with-lease` succeeds only if the remote ref still matches the value your local
remote-tracking ref recorded at last fetch. If someone pushed new commits to the branch since
your last `git fetch`, the push is rejected with:

```
 ! [rejected]  feature/my-feature -> feature/my-feature (stale info)
error: failed to push some refs to 'origin'
```

This protects against accidentally overwriting work you haven't seen.

### `--force-with-lease=<refname>:<expect>` (most precise, `GATE-PUSH` (`C-19`) required)

```bash
git push origin feature/my-feature --force-with-lease=feature/my-feature:<expected-sha>
```

Specifies the exact SHA the remote ref must be at for the push to succeed. Use this in CI or
scripts where you know the exact expected state (still restricted to personal task/phase branches
after `GATE-PUSH` (`C-19`) approval naming the branch; never on `<base-branch>`).

### Decision guide

| Scenario | Command |
|----------|---------|
| Rebase a personal feature/phase branch after review feedback | `--force-with-lease` (after `GATE-PUSH` (`C-19`) approval naming the branch) |
| Amend the last commit on your own branch | `--force-with-lease` (after `GATE-PUSH` (`C-19`) approval naming the branch) |
| Overwrite a CI bot's commit on your branch | `--force-with-lease` (after `GATE-PUSH` (`C-19`) approval naming the branch) |
| `<base-branch>` or shared branch (`main`, `master`, `develop`) | **Never force-push** — revert instead |
| You know no one else has touched the branch since your last fetch | `--force-with-lease` after `GATE-PUSH` (`C-19`) approval (never `--force` / `-f`) |

### Pair with a rebase workflow

```bash
# Rebase your personal branch onto <base-branch> after review feedback
git fetch origin
git rebase origin/<base-branch>

# Only AFTER explicit GATE-PUSH (C-19) approval naming feature/my-feature:
git push origin feature/my-feature --force-with-lease
```

### Configure as the default push behaviour (Git ≥ 2.30)

```bash
git config --global push.default simple
git config --global push.autoSetupRemote true
```

> **Note:** Do not add blind force-push shell aliases (such as `alias gpf='git push --force-with-lease'`)
> that risk bypassing **`GATE-PUSH` (`C-19`)** confirmation or accidentally targeting `<base-branch>`.
> Always pass the explicit branch name after obtaining `GATE-PUSH` (`C-19`) approval.

---

## Merge Strategy Trade-offs

When a PR is approved, the hosting platform offers multiple ways to integrate the changes.
Each strategy leaves a different history shape and has different implications for bisect, revert,
and changelog generation.

### Merge commit (`--no-ff`)

```bash
git merge --no-ff feature/my-feature
```

Creates a dedicated merge commit that ties the feature branch history to `main`. The full commit
history of the branch is preserved.

```
main:  A──B──────────────M──▶
                \       /
feature:         C──D──E
```

| ✅ Pros | ⚠️ Cons |
|--------|--------|
| Full branch history preserved | History is non-linear; harder to read in `git log --oneline` |
| Merge commit is a clear entry point for `git bisect` | Can become noisy if every small fix gets a merge commit |
| Easy to revert the entire feature (revert the merge commit) | |
| Reflects actual development timeline | |

**Best for:** large features where individual commits have meaning and traceability matters.

---

### Squash merge

```bash
git merge --squash feature/my-feature
git commit -m "feat(auth): add OAuth2 login with PKCE flow"
```

Collapses all feature branch commits into a single new commit on `main`. The branch history
is discarded from `main`'s perspective.

```
main:  A──B──────────────S──▶
                          (squashed from C+D+E)
```

| ✅ Pros | ⚠️ Cons |
|--------|--------|
| Clean, linear history on `main` | Individual commits lost on `main` |
| One commit = one logical change | Harder to attribute which sub-commit introduced a bug |
| Easier changelog generation | Branch must be deleted after merge to avoid double-merging |
| Great for PRs with messy WIP commits | |

**Best for:** trunk-based development teams that want a clean `main` history and treat the PR as
the unit of work rather than individual commits.

---

### Rebase merge

```bash
git rebase main
git merge --ff-only feature/my-feature
```

Replays the feature branch commits on top of `main` with new SHAs, producing a linear history
without a merge commit.

```
main:  A──B──C'──D'──E'──▶
             (rebased from feature branch)
```

| ✅ Pros | ⚠️ Cons |
|--------|--------|
| Linear history — `git log` is easy to read | Rewrites commit SHAs — invalidates earlier pull refs |
| All commits individually preserved | Commit timestamps change |
| Works naturally with `git bisect` | Conflicts must be resolved per-commit during rebase |
| No noisy merge commits | |

**Best for:** teams that value per-commit traceability and a linear history, and are comfortable
with rebase workflows.

---

### Decision guide

| Priority | Strategy |
|----------|----------|
| Single-task PR (default, linear history) | **Rebase merge** (`--strategy rebase`) |
| Divergent multi-commit phase branch (preserve task history) | **Merge commit** (`--strategy merge`, `--no-ff`) |
| Divergent multi-commit phase branch (clean single commit on base) | **Squash merge** (`--strategy squash`) |
| Easy single-commit revert | Squash merge (one commit to revert) |
| Preserve authorship per commit | Merge commit or rebase merge |
| Bisect-friendly history | Rebase merge or squash merge |

> **Guidance for divergent phase PRs:** Replaying many interdependent task commits onto a fast-moving
> `<base-branch>` can trigger repeated per-commit conflicts. Prefer **merge commit** (retains task
> commit granularity) or **squash merge** (single atomic commit on `<base-branch>`), and confirm the
> chosen strategy via `ask_followup_question` (`C-17`).

### Checking available merge options on GitHub

```bash
# View the current repo's merge settings via GitHub CLI
gh repo view --json squashMergeAllowed,mergeCommitAllowed,rebaseMergeAllowed
```

---

## Post-Merge Cleanup

After a PR is merged, clean up local and remote branches to keep the repository tidy.

### Standard cleanup sequence

```bash
# 1. Switch back to main
git checkout main

# 2. Pull the merged commit
git pull origin main

# 3. Delete the local feature branch
#    Use -d (safe) — it refuses if the branch has unmerged commits
git branch -d feature/my-feature

# 4. Prune the stale remote-tracking ref
#    (the remote branch is usually deleted automatically when the PR is merged)
git fetch --prune origin

# 5. Confirm cleanup
git branch -a | grep feature/my-feature    # should return nothing
```

### Delete the remote branch manually (if not auto-deleted)

```bash
git push origin --delete feature/my-feature
```

### Configure automatic remote branch deletion on merge (GitHub)

In the repository settings: **Settings → General → Pull Requests → Automatically delete head
branches**. Enable this to avoid manual remote cleanup entirely.

### Batch cleanup of merged local branches

```bash
# Delete all local branches already merged into main
git branch --merged main | grep -v '^\* \|^  main$' | xargs -r git branch -d
```

### Verify the merge landed correctly

```bash
# Confirm your feature commit is on main
git log main --oneline | head -10

# Confirm no divergence between local and remote main
git fetch origin
git status    # should show "Your branch is up to date with 'origin/main'."
```

---

## Quick Reference

```bash
# Open a PR with gh CLI
gh pr create --base main --title "feat(scope): summary" --body-file .github/PULL_REQUEST_TEMPLATE.md

# Open a draft PR
gh pr create --draft --base main --title "feat(scope): summary"

# Mark a draft PR ready for review
gh pr ready <PR-number>

# Force-push safely after rebase (personal branch only, AFTER GATE-PUSH / C-19 approval naming branch; never <base-branch>)
git push origin feature/my-feature --force-with-lease

# View PR merge settings for this repo
gh repo view --json squashMergeAllowed,mergeCommitAllowed,rebaseMergeAllowed

# Clean up after merge
git checkout main && git pull origin main
git branch -d feature/my-feature
git fetch --prune origin

# Batch-delete merged local branches
git branch --merged main | grep -v '^\* \|^  main$' | xargs -r git branch -d
```
