---
name: task-merge
description: >
  Use when the user wants to review and merge a PR that was created by the sdd-workflower mode or task-commit
  (e.g. "merge the PR", "review and merge", "task-merge", "merge the feature branch into main",
  "approve and merge T3A-01"). Reviews the diff thoroughly for quality, security, and architectural
  alignment, then merges via rebase onto main if approved.
metadata:
  author: "Product Excellence Office"
  version: "1.24.0"
  display_name: Task Merge
  short_description: Reviews a feature branch PR for quality and security, then merges it into main via rebase.
  iconName: merge
  example_prompts:
    - "Merge the PR for task T3A-01"
    - "Review and merge the feature branch into main"
    - "Approve and merge T-05"
    - "task-merge — the PR is ready"
    - "Merge the pull request after reviewing the diff"
  uses_subagents: false
---

# Task Merge

Reviews the open PR produced by the `sdd-workflower` mode / `task-commit`, gates on an explicit approval step,
then merges the feature branch into `main` using **`gh pr merge --rebase`** so that GitHub
Enterprise records the PR as **Merged** (not just closed).

⚠️ **Never fast-forward merge or squash-merge without user instruction.** The default is always
rebase (`gh pr merge --rebase`).

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Task Integration — reviews, rebases, and merges an open task PR into `main` |
| Runs after | task-commit |
| Runs before | Next task-implement, release-prepare, or sdd-rotate-phase |
| Inputs expected | Feature branch with an open pull request and clean working tree |

## Operating Assumptions

- Commands run inside an initialized Git repository with remote `origin` configured.
- The `gh` CLI is available on `PATH` and authenticated (or manual fallback is used).
- Merging defaults to local rebase + `--force-with-lease` + `gh pr merge --rebase`.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Stop and report whenever the review contains any ❌ blocking finding; require explicit confirmation before merging. | Do not merge a PR with ❌ blocking review findings or merge automatically without approval. |
| Default to rebase merge (`gh pr merge --rebase`) after local rebase and `--force-with-lease`. | Do not squash-merge, fast-forward merge, or `--force` push without explicit user approval. |

---

## Phase 1 — Identify the Branch and PR

1. Check the current branch:
   ```bash
   git branch --show-current
   ```
   If on `main`, ask the user which feature branch to review. Otherwise use the current branch.

2. Confirm the branch name matches the expected `feature/<task-id>` pattern. If not, confirm with
   the user before continuing.

3. Show the diff summary between the feature branch and `main`:
   ```bash
   git log main..<branch> --oneline
   git diff main..<branch> --stat
   ```

4. Surface the PR details via `gh`:
   ```bash
   gh pr view --json url,title,state,number 2>/dev/null || echo "gh CLI not available"
   ```
   If available, display the PR number, title, URL, and current state. Store the PR number — it is
   needed in Phase 4.

---

## Phase 2 — Thorough Code Review

Read the full diff:
```bash
git diff main..<branch>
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

If the test suite needs to be re-run, activate the appropriate QA companion skill (`go-qa`,
`rust-qa`, or `python-qa`) before recording the Tests verdict.

---

## Phase 3 — Review Gate

Present the review findings:

```markdown
## PR Review: <branch>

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

Proceed to merge? (yes / no / fix first)
```

**Legend:** ✅ = clean  ⚠️ = minor issue (merge allowed with note)  ❌ = blocking issue

**Rules:**
- Any ❌ means **BLOCKED** — do not offer to merge. Stop here and list what must be fixed.
- One or more ⚠️ means **NEEDS CHANGES** — present the issues, but let the user decide whether to
  merge anyway.
- All ✅ means **APPROVED** — proceed to Phase 4 after user confirms.

**Wait for explicit user confirmation before proceeding.** Do not merge automatically.

---

## Phase 4 — Rebase Locally, then Merge via GitHub API

Only proceed if the user said **yes** (or explicitly accepted ⚠️ findings).

The rebase is performed **locally first** so conflicts surface interactively and local/remote
history stays in sync. Once the rebased branch is on `origin`, `gh pr merge` does a trivial
fast-forward through the GitHub API — GHE records the PR as **Merged** with no server-side
transformation.

Do **not** push to `main` manually — that bypasses the GitHub API and leaves the PR open.

1. Ensure the working tree is clean:
   ```bash
   git status --short
   ```
   If dirty, stop and ask the user to stash or commit first.

2. Switch to the feature branch (if not already on it):
   ```bash
   git checkout <branch>
   ```

3. Fetch and rebase onto the latest `main` **locally**:
   ```bash
   git fetch origin
   git rebase origin/main
   ```
   If rebase conflicts occur: stop, display the conflicting files, and ask the user to resolve
   them manually. Do not attempt to auto-resolve conflicts. Once the user signals resolution is
   done, resume with `git rebase --continue`. Do not proceed until the rebase completes cleanly.

4. Push the rebased branch to `origin` using `--force-with-lease`:
   ```bash
   git push origin <branch> --force-with-lease
   ```
   `--force-with-lease` refuses to overwrite if someone else pushed to the branch since the last
   fetch — safer than `--force`. If it fails, stop and report; do not force-push.

5. Merge the PR via `gh` — since the branch is already rebased, this is a clean fast-forward
   through the GitHub API:
   ```bash
   gh pr merge <pr-number> --rebase --delete-branch
   ```
   - `--delete-branch` deletes the remote branch after a successful merge.
   - This call goes through the GitHub API, so GHE records the PR as **Merged**.

   **If `gh` is unavailable**, activate the `github-cli` companion skill or follow the manual
   fallback sequence in [`task-merge/references/merge-strategies.md`](references/merge-strategies.md).

6. Fast-forward local `main` to match `origin/main`:
   ```bash
   git checkout main
   git merge --ff-only origin/main
   ```
   This is guaranteed to succeed because all commits already exist in your local history.

7. Delete the local feature branch:
   ```bash
   # The remote branch was already removed by `--delete-branch`; the local
   # copy may or may not exist — check first to avoid a fatal error.
   git branch --list <branch>
   # Only delete if the branch is present locally (non-empty output from above)
   git branch -d <branch>
   ```

8. Verify local and remote `main` are identical:
   ```bash
   git fetch origin
   git diff main origin/main
   ```
   The diff must be empty. If it is not, stop and report — do not proceed to Phase 5.

---

## Phase 5 — Final Report

Summarise:

- Branch merged: `<branch>` → `main`
- Merge strategy: rebase (via `gh pr merge --rebase`)
- PR status: confirm **Merged** on GHE by running:
  ```bash
  gh pr view <pr-number> --json state,mergedAt,url
  ```
- Commit(s) landed (run `git log main -n 3 --oneline`)
- Branch deleted: remote `origin/<branch>` (by `--delete-branch`) and local `<branch>`
- Suggested next step: next task ID from `tasks.md` (if applicable)

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Merged PR on `main`, synced local `main`, deleted feature branch, and final report |
| Next skill | task-implement (next task), release-prepare, or sdd-rotate-phase |
| Hand-off condition | PR confirmed `MERGED`, local/remote `main` diff empty, and branches cleaned up |

---

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `task-merge`. Activate the relevant skill for the pipeline phase noted — do not activate all at once. For full usage notes and example invocation patterns, see [`references/companion-skills.md`](references/companion-skills.md).

### Companion Skills

| Skill | When to activate |
|-------|-----------------|
| git-workflows | Phase 4 — rebase, conflict resolution, branch hygiene, `force-with-lease` patterns |
| github-cli | Phase 1 (surface PR), Phase 4 (`gh pr merge`), Phase 5 (confirm state), `gh` fallback |
| go-qa | Phase 2 Tests dimension — re-run `go test ./...` on a Go repository |
| rust-qa | Phase 2 Tests dimension — re-run `cargo test` on a Rust repository |
| python-qa | Phase 2 Tests dimension — re-run `pytest` on a Python repository |
| release-prepare | Post-Phase 5 — draft release notes when this merge closes a workstream |
| release-publish | Post-Phase 5 — tag, build, and publish after `release-prepare` is complete |

### Delegatable Agent Personas

`task-merge` does not spawn dedicated subagents. It reviews and merges PRs inline in the main context. If the test suite must be re-run before approval, activate the appropriate QA companion skill (`go-qa`, `rust-qa`, or `python-qa`) directly.

### Subagent Usage Patterns

N/A — this skill runs entirely in the main context. No subagent delegation is performed by `task-merge`.

---

## Reference Files

| File | Contents |
|---|---|
| [`references/review-checklist.md`](references/review-checklist.md) | Full five-dimension checklist, scoring guide, blocking rules, example findings |
| [`references/merge-strategies.md`](references/merge-strategies.md) | Rebase vs. merge vs. squash trade-offs, `force-with-lease` guidance, GHE semantics, manual fallback |
| [`references/companion-skills.md`](references/companion-skills.md) | Detailed invocation guidance for all companion skills |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Common failure patterns with root cause and resolution |
