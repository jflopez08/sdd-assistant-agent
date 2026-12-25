---
name: task-merge
description: Use when the user wants to review and merge a PR that was created by the sdd-workflower mode or git-workflows (e.g. "merge the PR", "review and merge", "task-merge", "merge the feature branch", "approve and merge T3A-01", "merge phase/33-consolidation into develop"). Reviews the diff thoroughly for quality, security, and architectural alignment, validates phase completion gates on phase-branch PRs, then merges into the resolved base branch via rebase, squash, or merge commit.
metadata:
  author: "Product Excellence Office"
  version: "1.28.0"
  display_name: Task Merge
  short_description: Reviews a task or phase PR for quality and security, then merges it into the target base branch.
  iconName: merge
  example_prompts:
    - "Merge the PR for task T3A-01"
    - "Review and merge phase/33-consolidation into develop with --strategy squash"
    - "Approve and merge T-05 using --base release/2.0"
    - "task-merge — the PR is ready"
    - "Merge the pull request after reviewing the diff"
---

# Task Merge

Reviews the open PR produced by the `sdd-workflower` mode / `git-workflows` (Workflow 1), runs a
phase-completion gate on phase-branch PRs, gates on an explicit approval step, then merges the
branch into `<base-branch>` using **`gh pr merge --<strategy>`** so that GitHub Enterprise records
the PR as **Merged** (not just closed).

⚠️ **Default merge strategy:** `rebase` (`gh pr merge --rebase`) for single-task PRs. For
multi-commit divergent phase PRs (`phase/<NN>-<slug>` or `feature/phase-<NN>`), recommend
`--strategy merge` or `--strategy squash` so conflicts are resolved once rather than per-commit.
Never override the default strategy without explicit user instruction.

### Supported Flags

| Flag | Purpose |
|------|---------|
| `--base <branch>` | Explicit target base branch (overrides `gh pr view --json baseRefName` and default `origin/main` / `origin/master` detection) |
| `--strategy rebase\|squash\|merge` | Merge strategy override (default: `rebase` for single-task PRs; recommend `merge` or `squash` for multi-commit divergent phase PRs) |
| `--phase <NN>` | Explicit phase number for phase-PR verification and `tasks.md` resolution |

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Task / Phase Integration — reviews, syncs, and merges an open task or phase PR into `<base-branch>` |
| Runs after | git-workflows (Workflow 1) |
| Runs before | Next task-implement, release-prepare, or sdd-rotate-phase (`--stage post-merge`) |
| Inputs expected | Feature (`feature/<task-id>`) or phase (`phase/<NN>-<slug>` / `feature/phase-<NN>`) branch with an open pull request and clean working tree |

## Operating Assumptions

- Commands run inside an initialized Git repository with remote `origin` configured.
- The `gh` CLI is available on `PATH` and authenticated (or manual fallback is used).
- Target `<base-branch>` resolves via `--base <branch>` → `gh pr view --json baseRefName` → detected remote default (`origin/main` or `origin/master`).
- When resolving `specs/phases/phase-<NN>/tasks.md` (and `validation.md` for phase PRs), use the phase resolution rule with Step 1.5 branch-name inference (`^(feature/)?phase[-/]?0*([0-9]+)`), with legacy root `specs/tasks.md` fallback.
- Single-task PRs default to local rebase + `--force-with-lease` + `gh pr merge --rebase`; phase-branch PRs support `--strategy merge` or `--strategy squash` to resolve conflicts once rather than per-commit.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Stop and report whenever the review contains any ❌ blocking finding (including incomplete phase tasks or failed pre-tag gates on phase-branch PRs); require explicit confirmation before merging. | Do not merge a PR with ❌ blocking review findings, unchecked phase tasks, failed pre-tag gates, or without approval. |
| Default to `rebase` (`gh pr merge --rebase`) after local rebase and `--force-with-lease` for single-task PRs; honor `--strategy rebase\|squash\|merge` when explicitly requested (recommend `merge` or `squash` for multi-commit divergent phase PRs via `ask_followup_question`). | Do not silently squash-merge, merge-commit, fast-forward merge, or `--force` push without explicit user instruction/approval. |

---

## Phase 1 — Identify the Branch, Base Branch, and PR

1. Check the current branch:
   ```bash
   git branch --show-current
   ```
   If detached or on a protected/base branch (`main`, `master`, `develop`, or the explicit `--base`
   branch), call `ask_followup_question` to ask which task or phase branch to review. Otherwise use
   the current branch (`<branch>`).

2. Classify `<branch>`:
   - **Single-task branch:** `feature/<task-id>` (e.g. `feature/t33-06`)
   - **Phase branch:** `phase/<NN>-<slug>` or `feature/phase-<NN>` matching
     `^(feature/)?phase[-/]?0*([0-9]+)` (e.g. `phase/33-consolidation`, `feature/phase-33`)
   If `<branch>` matches neither pattern, confirm with the user via `ask_followup_question` before
   continuing.

3. Surface the PR details via `gh` (including `baseRefName` for base-branch resolution):
   ```bash
   gh pr view --json url,title,state,number,baseRefName,headRefName 2>/dev/null || echo "gh CLI not available"
   ```
   If available, display the PR number, title, URL, head/base branches, and current state. Store
   the PR number — it is needed in Phase 4.

4. Resolve `<base-branch>` using this precedence order:
   1. Explicit `--base <branch>` argument.
   2. PR target branch from `gh pr view --json baseRefName --jq '.baseRefName'`.
   3. Detected default remote branch: check `git symbolic-ref --short refs/remotes/origin/HEAD`
      (stripping `origin/`), or fall back to whichever of `origin/main` or `origin/master` exists.
   If `<base-branch>` still cannot be determined unambiguously, halt and ask via
   `ask_followup_question`.

5. Fetch `<base-branch>` and show the diff summary between `<branch>` and `origin/<base-branch>`:
   ```bash
   git fetch origin <base-branch>
   git log origin/<base-branch>..<branch> --oneline
   git diff origin/<base-branch>..<branch> --stat
   ```

6. Select `<strategy>`:
   - If the user passed `--strategy rebase|squash|merge`, use that value.
   - For a **single-task branch**, default to `rebase`.
   - For a **phase branch**, inspect the commit count (`git rev-list --count origin/<base-branch>..<branch>`).
     If it has multiple commits or has diverged from `origin/<base-branch>`, recommend `merge` or
     `squash` via `ask_followup_question` so conflicts are resolved once rather than per-commit.

7. **Phase-branch PR pre-merge verification gate** (only when `<branch>` matches
   `^(feature/)?phase[-/]?0*([0-9]+)`):
   - Infer `<NN>` from `--phase <NN>` if provided, otherwise from the branch-name regex capture
     group (Step 1.5), zero-padded to two digits (e.g. `phase/33-consolidation` → `33`).
   - Check `specs/phases/phase-<NN>/tasks.md`: confirm every task is marked `[x]` (no unchecked
     `- [ ]` task completion rows or incomplete task blocks remain).
   - Check `specs/phases/phase-<NN>/validation.md`: confirm all pre-tag / pre-merge validation
     gates pass (no pending `[ ]` or failing `❌` gate items).
   - Record the phase-gate verdict (`✅ PASS` or `❌ BLOCKED`). Any unchecked task or pending/failing
     pre-tag gate is a **blocking** finding in Phase 3 — list every incomplete item so it can be
     resolved before merging.

---

## Phase 2 — Thorough Code Review

Read the full diff:
```bash
git diff origin/<base-branch>..<branch>
```

Review across all five dimensions. Produce a structured report — do not skip any category, even if
it passes cleanly. Full checklist, scoring guide, blocking rules, and example findings are in
[`task-merge/references/review-checklist.md`](references/review-checklist.md).

**Dimensions:**

- **Correctness & Code Quality** — logic is correct; no debug output, dead code, or unrelated changes
- **Tests** — new behaviour is covered; existing tests not deleted or weakened; suite is green
- **Naming & Style** — names are clear and consistent; formatting follows project conventions
- **Security** — no hardcoded secrets; input validated; no new attack surface; sensitive data not logged
- **Architecture & Alignment** — respects layer boundaries; no unjustified new dependencies; aligns with scope

If the test suite needs to be re-run, activate the appropriate QA companion skill (`qa-go`,
`qa-rust`, or `qa-python`) before recording the Tests verdict.

---

## Phase 3 — Review Gate

Present the review findings (include the **Phase Completion Gate** block for phase-branch PRs):

```markdown
## PR Review: <branch> → <base-branch> (strategy: <strategy>)

### ✅ / ❌  Phase Completion Gate (phase-branch PRs only — phase-<NN>)
<all tasks [x] and validation.md pre-tag gates PASS, or list of incomplete items>

### ✅ / ⚠️ / ❌  Correctness & Code Quality
<findings or "Clean — no issues found">

### ✅ / ⚠️ / ❌  Tests
<findings>

### ✅ / ⚠️ / ❌  Naming & Style
<findings>

### ✅ / ⚠️ / ❌  Security
<findings>

### ✅ / ⚠️ / ❌  Architecture & Alignment
<findings>

---
Overall: APPROVED / NEEDS CHANGES / BLOCKED

Proceed to merge into <base-branch> with --strategy <strategy>? (yes / no / fix first)
```

**Legend:** ✅ = clean  ⚠️ = minor issue (merge allowed with note)  ❌ = blocking issue

**Rules:**
- Any ❌ (including a failed Phase Completion Gate) means **BLOCKED** — do not offer to merge.
  Stop here and list what must be fixed.
- One or more ⚠️ means **NEEDS CHANGES** — present the issues, but let the user decide via
  `ask_followup_question` whether to merge anyway.
- All ✅ means **APPROVED** — proceed to Phase 4 after user confirms via `ask_followup_question`.

**Wait for explicit user confirmation before proceeding.** Do not merge automatically.

---

## Phase 4 — Sync Locally, then Merge via GitHub API

Only proceed if the user confirmed **yes** (or explicitly accepted ⚠️ findings).

Syncing is performed **locally first** so conflicts surface interactively and local/remote
history stays in sync. Once `<branch>` is pushed to `origin`, `gh pr merge` completes through the
GitHub API — GHE records the PR as **Merged** with no unexpected server-side failure.

Do **not** push to `<base-branch>` manually — that bypasses the GitHub API and leaves the PR open.

1. Ensure the working tree is clean:
   ```bash
   git status --short
   ```
   If dirty, stop and ask the user to stash or commit first.

2. Switch to `<branch>` (if not already on it):
   ```bash
   git checkout <branch>
   ```

3. Fetch and sync with the latest `origin/<base-branch>` **locally** according to `<strategy>`:
   - **If `<strategy>` is `rebase` (default for single-task PRs):**
     ```bash
     git fetch origin <base-branch>
     git rebase origin/<base-branch>
     ```
     If rebase conflicts occur: stop, display the conflicting files, and ask the user to resolve
     them manually. Do not attempt to auto-resolve conflicts. Once resolved, resume with
     `git rebase --continue`. Do not proceed until the rebase completes cleanly.
   - **If `<strategy>` is `merge` or `squash` (recommended for multi-commit divergent phase PRs):**
     Do not rebase (avoids per-commit conflict replay and history rewriting on shared phase
     branches). Fetch `origin/<base-branch>`; if updates or conflicts exist, merge once:
     ```bash
     git fetch origin <base-branch>
     git merge origin/<base-branch>
     ```
     If conflicts occur: stop, display the conflicting files, and ask the user to resolve them
     manually. Once resolved, complete the merge commit (`git commit`) before proceeding.

4. Push the updated branch to `origin`:
   - **After `rebase`:** use `--force-with-lease`:
     ```bash
     git push origin <branch> --force-with-lease
     ```
     `--force-with-lease` refuses to overwrite if someone else pushed to the branch since the last
     fetch — safer than `--force`. If it fails, stop and report; do not force-push.
   - **After `merge` (or when no history rewrite occurred):** push normally:
     ```bash
     git push origin <branch>
     ```

5. Merge the PR via `gh` using `<strategy>`:
   ```bash
   # Use --rebase (default), --squash, or --merge to match <strategy>
   gh pr merge <pr-number> --<strategy> --delete-branch
   ```
   - `--delete-branch` deletes the remote branch after a successful merge.
   - This call goes through the GitHub API, so GHE records the PR as **Merged**.

   **If `gh` is unavailable**, activate the `github-cli` companion skill or follow the manual
   fallback sequence in [`task-merge/references/merge-strategies.md`](references/merge-strategies.md).

6. Fast-forward local `<base-branch>` to match `origin/<base-branch>`:
   ```bash
   git checkout <base-branch>
   git merge --ff-only origin/<base-branch>
   ```
   This is guaranteed to succeed because all commits already exist in your local history.

7. Delete the local branch:
   ```bash
   # The remote branch was already removed by `--delete-branch`; the local
   # copy may or may not exist — check first to avoid a fatal error.
   git branch --list <branch>
   # Only delete if the branch is present locally (non-empty output from above)
   git branch -d <branch>
   ```

8. Verify local and remote `<base-branch>` are identical:
   ```bash
   git fetch origin <base-branch>
   git diff <base-branch> origin/<base-branch>
   ```
   The diff must be empty. If it is not, stop and report — do not proceed to Phase 5.

---

## Phase 5 — Final Report

Summarise:

- Branch merged: `<branch>` → `<base-branch>`
- Merge strategy: `<strategy>` (via `gh pr merge --<strategy>`)
- Phase gate verdict (phase-branch PRs only): `phase-<NN>` tasks `[x]` and `validation.md` pre-tag gates PASS
- PR status: confirm **Merged** on GHE by running:
  ```bash
  gh pr view <pr-number> --json state,mergedAt,url
  ```
- Commit(s) landed (run `git log <base-branch> -n 3 --oneline`)
- Branch deleted: remote `origin/<branch>` (by `--delete-branch`) and local `<branch>` (or note if already absent)
- Suggested next step: next task ID from `<TASKS_FILE>` (or `sdd-rotate-phase --stage post-merge` after a phase-branch PR merges, to update shared root living files), resolved via the **phase resolution rule (with Step 1.5 branch-name inference)**:
  1. **Step 1:** Explicit `--phase <NN>` or task-ID prefix (`T<N>-XX` → `specs/phases/phase-<NN>/tasks.md`, zero-padded two digits).
  2. **Step 1.5:** Branch-name inference — if the merged/current branch matches `^(feature/)?phase[-/]?0*([0-9]+)` (e.g. `phase/33-consolidation`, `feature/phase-33`), target `specs/phases/phase-<NN>/tasks.md`.
  3. **Step 2:** Active status header scan across `specs/phases/phase-*/tasks.md` for `Status: 🔵 Active` or `Status: 🔵 In Progress` (halt and call `ask_followup_question` if > 1 match).
  4. **Step 3:** Legacy fallback to root `specs/tasks.md` (with migration hint pointing to `specs/phases/phase-<NN>/`).

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Merged PR on `<base-branch>`, synced local `<base-branch>`, deleted task/phase branch, and final report |
| Next skill | task-implement (next task), release-prepare, or sdd-rotate-phase (`--stage post-merge` after a phase PR) |
| Hand-off condition | PR confirmed `MERGED`, local/remote `<base-branch>` diff empty, and branches cleaned up |

---

## Reference Files

| File | Contents |
|---|---|
| [`references/review-checklist.md`](references/review-checklist.md) | Full five-dimension checklist, scoring guide, blocking rules, example findings |
| [`references/merge-strategies.md`](references/merge-strategies.md) | Rebase vs. merge vs. squash trade-offs, `force-with-lease` guidance, GHE semantics, manual fallback |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Common failure patterns with root cause and resolution |
