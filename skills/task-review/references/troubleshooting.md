# task-review Troubleshooting Reference

Common failure patterns encountered during read-only PR and diff reviews, each with symptom, root
cause, and resolution.

---

## Contents

- [1. Detached HEAD or currently on a protected/base branch](#1-detached-head-or-currently-on-a-protectedbase-branch)
- [2. Base branch cannot be resolved unambiguously](#2-base-branch-cannot-be-resolved-unambiguously)
- [3. `gh` CLI unavailable or unauthenticated](#3-gh-cli-unavailable-or-unauthenticated)
- [4. PR not found by `gh pr view`](#4-pr-not-found-by-gh-pr-view)
- [5. Wrong phase inferred from branch name](#5-wrong-phase-inferred-from-branch-name)
- [6. Phase-branch PR blocked by incomplete tasks or pending validation gates](#6-phase-branch-pr-blocked-by-incomplete-tasks-or-pending-validation-gates)
- [7. Unintended modifications detected in a frozen phase directory](#7-unintended-modifications-detected-in-a-frozen-phase-directory)
- [8. Missing scope inputs or empty diff](#8-missing-scope-inputs-or-empty-diff)

---

## 1. Detached HEAD or currently on a protected/base branch

**Symptom**
`git branch --show-current` returns empty output (detached HEAD) or a base branch (`main`,
`master`, `develop`, or `--base <branch>`), and no `--pr <number>` was provided.

**Root cause**
There is no unambiguous task or phase branch diff to compare against `<base-branch>`.

**Resolution**
1. Do not guess a branch or mutate git state by calling `git checkout` / `git switch`.
2. Call `ask_followup_question` asking the user for the PR number (`--pr <number>`), task/phase
   branch name, or confirmation to switch branches before re-running `task-review`.

---

## 2. Base branch cannot be resolved unambiguously

**Symptom**
No `--base` flag was passed, `gh pr view --json baseRefName` returned no value, and neither
`origin/HEAD`, `origin/main`, nor `origin/master` exists unambiguously.

**Root cause**
The repository uses a non-standard default branch (e.g., `develop`, `trunk`, `release/2.0`) or
has no `origin/HEAD` symbolic ref configured.

**Resolution**
1. Halt before diffing against an arbitrary branch.
2. Ask the user for the intended target branch via `ask_followup_question`.
3. Re-run with `--base <branch>`.

---

## 3. `gh` CLI unavailable or unauthenticated

**Symptom**
`gh pr view` or `gh pr diff` fails with `command not found: gh` or prompts to run `gh auth login`.

**Root cause**
The GitHub CLI is not installed, not on `PATH`, or not authenticated to the target GitHub host.

**Resolution**
1. Do not abort if the matching branch is available locally.
2. Fall back to strictly read-only local inspection:
   - `git log <base-ref>..HEAD --oneline`
   - `git diff <base-ref>...HEAD --stat`
   - `git diff <base-ref>...HEAD`
3. Disclose the fallback explicitly in the report's `Fallback:` line (or persona JSON `summary`).
4. If the requested PR is not checked out locally and `gh` is unavailable, return an incomplete
   review (`"comment"` in persona JSON) and note that PR diff access requires `gh auth login` or
   local branch checkout.

---

## 4. PR not found by `gh pr view`

**Symptom**
`gh pr view [<pr-number>]` returns `no open pull requests found for branch '<branch>'` or a 404.

**Root cause**
- No PR has been opened yet for the branch.
- The PR is already closed/merged.
- `gh` is targeting the wrong repository or host.

**Resolution**
1. Check PR states with `gh pr list --state all --head <branch>` (read-only).
2. If reviewing local commits before PR creation, fall back to `git diff <base-ref>...HEAD` and
   note `"local branch diff — no open PR found"`.
3. If targeting another remote, pass `-R <owner>/<repo>` to `gh pr view` / `gh pr diff`.

---

## 5. Wrong phase inferred from branch name

**Symptom**
Step 1.5 branch-name inference (`^(feature/)?phase[-/]?0*([0-9]+)`) selects the wrong
`specs/phases/phase-<NN>/` directory, or does not match a custom branch name.

**Root cause**
The branch name contains a non-standard number or omits the `phase-` prefix.

**Resolution**
1. Re-run `task-review` with an explicit `--phase <NN>` override (Step 1 takes precedence over
   Step 1.5).
2. Confirm the resolved `<TASKS_FILE>` path in the review header before auditing phase gates.

---

## 6. Phase-branch PR blocked by incomplete tasks or pending validation gates

**Symptom**
Phase 4 reports:
```
### ❌  Phase Completion Gate (phase-<NN>)
Overall: BLOCKED
```

**Root cause**
`specs/phases/phase-<NN>/tasks.md` still has unchecked `- [ ]` tasks in scope, or
`specs/phases/phase-<NN>/validation.md` still has pending `[ ]` or failing `❌` pre-tag/pre-merge
gates.

**Resolution**
1. List every exact unchecked task ID and pending/failing gate ID in the report.
2. Do not approve or recommend `task-merge`.
3. Complete the remaining tasks and record verified gate evidence on the phase branch, then
   re-run `task-review`.

---

## 7. Unintended modifications detected in a frozen phase directory

**Symptom**
The diff includes modified, added, or deleted files under a `specs/phases/phase-*/` directory whose
files contain `Status: 🔒 Frozen`.

**Root cause**
Frozen phase directories are immutable historical records (`specs/constitution.md` §2.6).

**Resolution**
1. Record every affected frozen-phase path as a `❌ Block` finding in the Phase Completion Gate
   and Architecture & Maintainability sections.
2. Recommend reverting the unintended edits on the task/phase branch (or opening an explicit
   governance-approved correction) before re-running `task-review`.

---

## 8. Missing scope inputs or empty diff

**Symptom**
No `task_id`, `phase`, or `pr_number` was supplied, or `<base-ref>...HEAD` produces an empty diff.

**Root cause**
The branch has no commits ahead of `<base-branch>`, the wrong `--base` was specified, or the
caller omitted all scope identifiers.

**Resolution**
1. Never fabricate findings or return `APPROVED` on an empty/missing diff.
2. Report clearly that no diff could be inspected (in persona JSON, return `verdict: "comment"`
   with the blocker recorded in `blocking_findings` and concise notes for all five dimensions).
3. Ask the user via `ask_followup_question` for the correct branch, `--base`, or `--pr <number>`.
