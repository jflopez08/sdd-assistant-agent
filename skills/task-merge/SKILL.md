---
name: task-merge
description: Use when the user wants to sync and merge an open task or phase pull request created by sdd-assistant or git-workflows (e.g. "merge the PR", "task-merge", "merge the feature branch", "merge T35-04", "merge phase/35-task-review-qa-shell-ci into develop with --strategy squash"). Runs lightweight pre-merge guardrails (review-status check recommending task-review if unreviewed, halting on BLOCKED or NEEDS CHANGES, and phase-PR completion checks), enforces confirmation gates (C-17 / C-19), then merges into the resolved base branch via rebase, squash, or merge commit. Do not use for read-only PR or diff reviews — route those to task-review.
metadata:
  author: "Product Excellence Office"
  version: "1.39.0"
  display_name: Task Merge
  short_description: Runs lightweight pre-merge guardrails and merges an open task or phase PR into the target base branch.
  iconName: merge
  example_prompts:
    - "Merge the PR for task T03-01"
    - "Merge phase/35-task-review-qa-shell-ci into develop with --strategy squash"
    - "Merge T-05 using --base release/2.0"
    - "task-merge — the PR is reviewed and ready"
    - "Sync and merge the open pull request into main"
---

# Task Merge

Executes **merge-only** integration for an open task or phase pull request produced by
`sdd-assistant` / `git-workflows` (Workflow 1), guarded by lightweight pre-merge safety checks
and explicit confirmation gates (`C-17` / `C-19`). Merges into `<base-branch>` via
**`gh pr merge --<strategy>`** so GitHub / GitHub Enterprise records the PR as **Merged** (not
merely closed).

> **Separation of concerns:** This skill does **not** perform a 5-dimension diff review. Run
> **`task-review`** first for read-only code, test, naming, security, architecture, and
> frozen-phase auditing.

⚠️ **Default merge strategy:** `rebase` (`gh pr merge --rebase`) for single-task PRs. For
multi-commit divergent phase PRs (`phase/<NN>-<slug>` or `feature/phase-<NN>`), recommend
`--strategy merge` or `--strategy squash` so conflicts are resolved once rather than per-commit.
Never override the default strategy without explicit user instruction.

### Supported Flags

| Flag | Purpose |
|------|---------|
| `--base <branch>` | Explicit target base branch (overrides `D-22` Steps 2–4 detection) |
| `--strategy rebase\|squash\|merge` | Merge strategy override (default: `rebase` for single-task PRs; recommend `merge` or `squash` for multi-commit divergent phase PRs) |
| `--phase <NN>` | Explicit phase number for phase-PR completion gate checks and `tasks.md` resolution |

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Task / Phase Integration — lightweight pre-merge guardrails, local sync, and PR merge into `<base-branch>` |
| Runs after | `task-review` (recommended read-only review gate) and `git-workflows` (Workflow 1 PR creation) |
| Runs before | Next `task-implement`, `release-prepare`, or `sdd-rotate-phase --stage post-merge` |
| Inputs expected | Feature (`feature/<task-id>`) or phase (`phase/<NN>-<slug>` / `feature/phase-<NN>`) branch with an open pull request, clean working tree, and ideally an `APPROVED` verdict from `task-review` |

## Use When

- An open task PR (`feature/<task-id>`) or phase PR (`phase/<NN>-<slug>` / `feature/phase-<NN>`) is ready to sync and merge.
- The user wants to run lightweight pre-merge checks and execute `gh pr merge --<strategy> --delete-branch`.
- Post-merge local `<base-branch>` fast-forward, branch cleanup, parity check, and final report are needed.

## Do Not Use When

- The user wants a **read-only PR or diff review** without merging (e.g., *"review the PR"*, *"audit the diff for security"*, *"check phase gates without merging"*) — route to **`task-review`**.
- The PR has not been created yet — use **`git-workflows`** (Workflow 1) first.
- Changes are being prepared into a tagged release or changelog — use **`release-prepare`** / **`release-publish`**.
- Post-merge shared root living files need rotation after a phase PR lands — run **`sdd-rotate-phase --stage post-merge`**.

## Operating Assumptions

- Commands run inside an initialized Git repository with remote `origin` configured.
- The `gh` CLI is available on `PATH` and authenticated (or the manual fallback in [`references/merge-strategies.md`](references/merge-strategies.md) is used).
- Target `<base-branch>` resolves per the canonical 5-step `D-22` order in `.bob/rules-sdd-assistant/sdd-rules.md` (see pre-merge resolution step below).
- Active phase files resolve via deterministic phase resolution including Step 1.5 branch-name inference (`^(feature/)?phase[-/]?0*([0-9]+)`), with legacy root `specs/tasks.md` fallback.
- Single-task PRs default to local rebase + `--force-with-lease` (on personal task/phase branches only, after explicit `GATE-PUSH` (`C-19`) approval naming the branch; never `--force`/`-f` and never on `<base-branch>`) + `gh pr merge --rebase`; phase-branch PRs support `--strategy merge` or `--strategy squash` to resolve conflicts once rather than per-commit.
- **Pre-approval handoff:** When invoked by `sdd-assistant` after parent `GATE-MERGE` / `GATE-PUSH` approval with an exact matching payload (branch, base branch, strategy, and merge command), do not re-prompt; re-prompt via `ask_followup_question` if the payload changes or in standalone use.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step (unreviewed PR recommendation, `NEEDS CHANGES` handling, strategy recommendation, and Confirmation Gate `C-17` / `C-19`). | Do not ask in plain prose or execute any mutating git or GitHub command without an explicit answer. |
| Halt immediately on any `BLOCKED` or `NEEDS CHANGES` review verdict, or on any unchecked task or pending/failing pre-tag gate on a phase-branch PR. Do not duplicate the 5-dimension diff review inline — route unreviewed or blocked reviews to `task-review`. | Do not merge a `BLOCKED` PR, bypass incomplete phase gates, silently merge an unreviewed PR without prompting, or re-run a full 5-dimension review inside `task-merge`. |
| Enforce Confirmation Gates (`C-17` / `C-19`) before mutating git or GitHub state (`git rebase`, `git merge`, `git push`, `gh pr merge`, `git branch -d`). | Do not mutate branches, push, or merge automatically without explicit confirmation. |
| Default to `rebase` (`gh pr merge --rebase`) after local rebase and `--force-with-lease` (permitted on personal task or phase branches only after explicit `GATE-PUSH` (`C-19`) approval naming the branch) for single-task PRs; honor `--strategy rebase\|squash\|merge` when explicitly requested (recommend `merge` or `squash` for multi-commit divergent phase PRs via `ask_followup_question`). | Do not silently squash-merge, merge-commit, fast-forward merge, push directly to `<base-branch>`, use `--force` / `-f`, or run `--force-with-lease` on `<base-branch>` or without explicit `GATE-PUSH` (`C-19`) approval naming the branch. |

---

## Phase 1 — Identify Branch, Base Branch, PR, and Merge Strategy

1. Check the current branch:
   ```bash
   git branch --show-current
   ```
   If detached or on a protected/base branch (`<resolved-base-branch> (D-22) ∪ {main, master, develop}`), call `ask_followup_question` to ask which branch to merge. Otherwise use
   the current branch (`<branch>`).

2. Classify `<branch>`:

   | Branch type | Pattern | Guardrails & default strategy |
   |---|---|---|
   | **Single-task branch** | `feature/<task-id>` (e.g., `feature/t35-04`) | Skip Phase 2.2 phase gate; keep Phase 2.1 review guardrail & Phase 3 confirmation; default strategy `rebase` |
   | **Phase branch** | `phase/<NN>-<slug>` or `feature/phase-<NN>` matching `^(feature/)?phase[-/]?0*([0-9]+)` (e.g., `phase/35-task-review-qa-shell-ci`, `feature/phase-35`) | Run Phase 2.2 phase gate, Phase 2.1 review guardrail & Phase 3 confirmation; recommend `merge` or `squash` if multi-commit/divergent |
   | **Non-task `S-25` branch** | `docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>` | Skip Phase 2.2 phase gate; keep Phase 2.1 review guardrail & Phase 3 confirmation; default strategy `rebase` unless `--strategy` or multi-commit divergence |

   If `<branch>` matches none of these patterns, confirm with the user via `ask_followup_question` before
   continuing.

3. Surface PR details via `gh` (including `baseRefName` and review state):
   ```bash
   gh pr view --json url,title,state,number,baseRefName,headRefName,reviewDecision 2>/dev/null || echo "gh CLI not available"
   # PowerShell: try { gh pr view --json url,title,state,number,baseRefName,headRefName,reviewDecision } catch { "gh CLI not available" }
   ```
   Display the PR number, title, URL, head/base branches, state, and `reviewDecision` (if present).
   Store the PR number — it is needed in Phase 4.

4. Resolve `<base-branch>` using the canonical 5-step `D-22` precedence order in `.bob/rules-sdd-assistant/sdd-rules.md` (global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux or `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows): explicit `--base` / caller → existing PR `baseRefName` → `specs/constitution.md` → `origin/HEAD` / `origin/main` / `origin/master` / local `main` or `master` → halt and call `ask_followup_question`.

5. Fetch `<base-branch>` and display commit and diff summaries (no full diff review):
   ```bash
   git fetch origin <base-branch>
   git log origin/<base-branch>..<branch> --oneline
   git diff origin/<base-branch>..<branch> --stat
   ```

6. Select `<strategy>`:
   - If the user passed `--strategy rebase|squash|merge`, use that value.
   - For a **single-task branch**, default to `rebase`.
   - For a **non-task `S-25` branch** (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`), default to `rebase` unless multi-commit divergence warrants recommending `merge` or `squash` via `ask_followup_question`.
   - For a **phase branch**, inspect commit count (`git rev-list --count origin/<base-branch>..<branch>`).
     If it has multiple commits or has diverged from `origin/<base-branch>`, recommend `merge` or
     `squash` via `ask_followup_question` so conflicts are resolved once rather than per-commit.

---

## Phase 2 — Lightweight Pre-Merge Guardrails

Perform these lightweight checks **without** duplicating `task-review`'s 5-dimension diff review.

### 1. Review Status Guardrail

Inspect whether the PR/branch has a recorded review verdict (from a `task-review` run in the current
session, a `task-reviewer` JSON result mapped via `task-review/references/review-checklist.md`,
a user-provided verdict, or `gh pr view --json reviewDecision,reviews`). **Persona JSON `"comment"`
is NEVER treated as approval.**

- **`BLOCKED` (GitHub `CHANGES_REQUESTED`, or persona JSON `"request-changes"` / any `"block"` or blocking diff/gate finding):**
  **Halt immediately.** Do not offer to merge. Report the blocking findings and direct the user to
  fix them and re-run **`task-review`**.
- **`INCOMPLETE / NOT REVIEWED` (persona JSON `"comment"` with non-empty `blocking_findings` — incomplete, missing input, or unresolved base):**
  **Halt immediately.** Do not offer to merge. Report the missing inputs / unresolved base and
  re-run **`task-review`** once resolved.
- **`NEEDS CHANGES` (or persona JSON `"comment"` with `0` `"block"`, `>= 1` `"warn"`, `blocking_findings: []`):**
  **Halt before merging.** Summarize the reported warnings and call `ask_followup_question` with
  options: fix warnings first and re-run `task-review` / explicitly accept the warnings and proceed
  to the Phase 3 confirmation gate / cancel.
- **Unreviewed (no `task-review` verdict and no approving PR review):**
  Do **not** perform a 5-dimension diff review inside `task-merge`. Call `ask_followup_question`
  recommending **`task-review`** first:
  - Run `task-review` first (recommended)
  - Proceed to merge without `task-review` (explicit user override)
  - Cancel
  If the user chooses to run `task-review`, stop here and hand off to **`task-review`**.
- **`APPROVED` (clean `task-review` verdict, persona JSON `"approve"` with all 5 dimensions `"pass"` and `blocking_findings: []`, or approved PR review):**
  Record `✅ REVIEW APPROVED` and proceed.

### 2. Phase-Branch Completion Gate (phase-branch PRs only)

Run whenever `<branch>` matches `^(feature/)?phase[-/]?0*([0-9]+)` or `--phase <NN>` is supplied:

- Infer `<NN>` from `--phase <NN>` if provided, otherwise from the Step 1.5 branch-name regex
  capture group, zero-padded to two digits (e.g., `phase/35-task-review-qa-shell-ci` → `35`).
- Check `specs/phases/phase-<NN>/tasks.md`: confirm every in-scope task is marked `[x]` (no
  unchecked `- [ ]` task rows or incomplete task blocks remain).
- Check `specs/phases/phase-<NN>/validation.md`: confirm all pre-tag / pre-merge validation gates
  are `✅ PASS` (no pending `[ ]` or failing `❌` gate items).
- Record the Phase Completion Gate verdict:
  - **`✅ PASS`** — all tasks `[x]` and all pre-tag gates `✅ PASS`.
  - **`❌ BLOCKED`** — list every unchecked task and pending/failing gate, **halt immediately**, and
    do not offer to merge.

---

## Phase 3 — Confirmation Gate (GATE-MERGE / GATE-PUSH, C-17 / C-19)

> If invoked by `sdd-assistant` with matching parent `GATE-MERGE` / `GATE-PUSH` pre-approval (see Operating Assumptions), skip re-prompting; otherwise wait for explicit approval below.

Present a concise pre-merge summary and wait for explicit approval via `ask_followup_question`:

```markdown
## Pre-Merge Check: <branch> → <base-branch> (strategy: <strategy>)

- **PR:** <#number> — <title> (<url>)
- **Review status:** ✅ APPROVED / ⚠️ NEEDS CHANGES (accepted) / ⚠️ Unreviewed (override requested) / ❌ BLOCKED / ❌ INCOMPLETE / NOT REVIEWED
- **Phase gate (`phase-<NN>`):** ✅ PASS / ❌ BLOCKED / N/A
- **Commits:** <count> commit(s) (see `git log --oneline` above)
- **Merge command:** `gh pr merge <pr-number> --<strategy> --delete-branch`

Proceed to sync and merge <branch> into <base-branch> with --strategy <strategy>?
```

**Rules:**
- If **Review status** is **`❌ BLOCKED`** or **`❌ INCOMPLETE / NOT REVIEWED`**, or **Phase gate** is **`❌ BLOCKED`**, **stop here** — never offer merge.
- If **Review status** is **`NEEDS CHANGES`** or **Unreviewed**, require explicit user override
  confirmation via `ask_followup_question` before proceeding.
- Otherwise call `ask_followup_question` with: Confirm sync & merge (`--strategy <strategy>`) /
  Run `task-review` first / Change strategy / Cancel.

**Wait for explicit user confirmation before executing any command in Phase 4.**

---

## Phase 4 — Sync Locally, then Merge via GitHub API

Only proceed after explicit user confirmation in Phase 3.

Syncing happens **locally first** so conflicts surface interactively and local/remote history stays
consistent. Once `<branch>` is pushed to `origin`, `gh pr merge` completes through the GitHub API
so GHE / GitHub records the PR as **Merged**.

Do **not** push directly to `<base-branch>` — that bypasses the GitHub API and leaves the PR open.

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
   - **After `rebase`:** use `--force-with-lease` on a personal task or phase branch **only after explicit `GATE-PUSH` (`C-19`) approval naming `<branch>`** (never `--force` / `-f`, and never on `<base-branch>`):
     ```bash
     git push origin <branch> --force-with-lease
     ```
     `--force-with-lease` refuses to overwrite if someone else pushed to the branch since the last
     fetch — safer than `--force`. If it fails, stop and report; do not force-push (`--force` / `-f`).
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
   - This call goes through the GitHub API, so GitHub / GHE records the PR as **Merged**.

   **If `gh` is unavailable**, activate the `gh-cli-workflows` companion skill or follow the manual
   fallback sequence in [`references/merge-strategies.md`](references/merge-strategies.md).

6. Fast-forward local `<base-branch>` to match `origin/<base-branch>`:
   ```bash
   git checkout <base-branch>
   git merge --ff-only origin/<base-branch>
   ```
   This is guaranteed to succeed because all commits already exist in your local history.

7. Delete the local branch:
   ```bash
   # Remote branch was already removed by --delete-branch; local copy may or may not exist.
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

9. **Reconcile linked GitHub issues (confirmation-gated, optional):**
   After merge verification succeeds, check linked issues on the merged PR (skip cleanly if `gh` is unavailable or none are linked). Never mutate GitHub issues silently — confirm proposed updates via `ask_followup_question` first, then run the paired Bash/PowerShell commands in `gh-cli-workflows/references/issues.md` (*Stage 4 — Post-Merge Cleanup*):
   - **Auto-closed on default branch (`Fixes #<N>` / `Closes #<N>`):** offer to strip remaining active `status:*` / legacy `in-progress` labels.
   - **Non-default `--base` branch:** offer `gh issue close <N>` citing the merged commit SHA, then strip active labels only if the close succeeded.
   - **Safety guard:** **Never close `Refs #<N>`** — leave referenced multi-task issues open until the final task PR merges.
   - Record the result (`none`, reconciled issue list, or `skipped`) for Phase 5. See [`references/merge-strategies.md`](references/merge-strategies.md#post-merge-linked-issue-reconciliation).

---

## Phase 5 — Final Report

Format the result using [`templates/final-report.md`](templates/final-report.md) and include:

- Branch merged: `<branch>` → `<base-branch>`
- Merge strategy: `<strategy>` (via `gh pr merge --<strategy>`)
- Review status recorded (`APPROVED`, `NEEDS CHANGES` override, or unreviewed override)
- Phase gate verdict (phase-branch PRs only): `phase-<NN>` tasks `[x]` and `validation.md` pre-tag gates `✅ PASS`
- PR status confirmed by running:
  ```bash
  gh pr view <pr-number> --json state,mergedAt,url
  ```
- Commit(s) landed (`git log <base-branch> -n 3 --oneline`)
- Branch cleanup: remote `origin/<branch>` (by `--delete-branch`) and local `<branch>` (or note if already absent)
- Linked issues reconciled: `none`, `#N` (label stripped / closed citing `<SHA>`), or `skipped`
- Suggested next step: next task ID from `<TASKS_FILE>` (or `sdd-rotate-phase --stage post-merge` after a phase-branch PR merges), resolved via the **deterministic 4-step phase resolution rule**:
  1. **Step 1:** Explicit `--phase <NN>` or task-ID prefix (`T<N>-XX` → `specs/phases/phase-<NN>/tasks.md`, zero-padded two digits).
  2. **Step 1.5:** Branch-name inference — if the merged/current branch matches `^(feature/)?phase[-/]?0*([0-9]+)`, target `specs/phases/phase-<NN>/tasks.md`.
  3. **Step 2:** Active status header scan across `specs/phases/phase-*/tasks.md` for `Status: 🔵 Active` or `Status: 🔵 In Progress` (halt and call `ask_followup_question` if > 1 match).
  4. **Step 3:** Legacy fallback to root `specs/tasks.md` (with migration hint pointing to `specs/phases/phase-<NN>/`).

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Merged PR on `<base-branch>`, synced local `<base-branch>`, deleted task/phase branch, and final report (`templates/final-report.md`) |
| Upstream review | `task-review` (run before `task-merge` whenever the PR is unreviewed or needs re-verification) |
| Next skill | `task-implement` (next task), `release-prepare`, or `sdd-rotate-phase --stage post-merge` (after a phase PR) |
| Hand-off condition | PR confirmed `MERGED`, local/remote `<base-branch>` diff empty, and branches cleaned up |

---

## Reference Files

| File | Contents |
|---|---|
| [`references/merge-strategies.md`](references/merge-strategies.md) | Rebase vs. merge vs. squash trade-offs, `GATE-PUSH` (`C-19`) `--force-with-lease` rules (personal branches only, never `--force`/`-f` or `<base-branch>`), GHE semantics, post-merge linked-issue reconciliation, manual fallback |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Common failure patterns with root cause and resolution (including pre-merge guardrail halts) |
| [`templates/final-report.md`](templates/final-report.md) | Canonical Markdown final merge report template |
