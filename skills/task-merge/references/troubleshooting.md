# task-merge Troubleshooting Reference

Common failure patterns encountered during the `task-merge` pipeline, each with symptom, root
cause, and resolution.

---

## Contents

- [1. Rebase conflicts during Phase 4 rebase](#1-rebase-conflicts-during-phase-4-rebase)
- [2. `--force-with-lease` rejection (remote diverged)](#2---force-with-lease-rejection-remote-diverged)
- [3. `gh` CLI unavailable — PR create/merge blocked](#3-gh-cli-unavailable--pr-createmerge-blocked)
- [4. Local branch already deleted before Step 7 cleanup](#4-local-branch-already-deleted-before-step-7-cleanup)
- [5. PR not found by `gh pr view`](#5-pr-not-found-by-gh-pr-view)
- [6. GitHub Enterprise records PR as closed vs. merged](#6-github-enterprise-records-pr-as-closed-vs-merged)
- [7. Phase-branch PR blocked by incomplete tasks or pending validation gates](#7-phase-branch-pr-blocked-by-incomplete-tasks-or-pending-validation-gates)
- [8. Repeated per-commit conflicts when rebasing a divergent phase branch](#8-repeated-per-commit-conflicts-when-rebasing-a-divergent-phase-branch)
- [9. Unreviewed, `NEEDS CHANGES`, or `BLOCKED` PR halted by pre-merge guardrails](#9-unreviewed-needs-changes-or-blocked-pr-halted-by-pre-merge-guardrails)

---

## 1. Rebase conflicts during Phase 4 rebase

**Symptom**
`git rebase origin/<base-branch>` halts with conflict markers in one or more files. The terminal shows:
```
CONFLICT (content): Merge conflict in <file>
error: could not apply <sha>... <message>
```

**Root cause**
The branch diverged from `<base-branch>` — changes were made to the same lines in both branches
since the branch was cut. This is normal when `<base-branch>` advances while a PR is in review.

**Resolution**
1. Open each conflicting file and resolve the markers (`<<<<<<<`, `=======`, `>>>>>>>`).
2. Stage the resolved files: `git add <file>`.
3. Continue the rebase: `git rebase --continue`.
4. If the conflict cannot be cleanly resolved, abort with `git rebase --abort` and coordinate with
   the author of the conflicting commits before retrying (for divergent multi-commit phase branches,
   see [Section 8](#8-repeated-per-commit-conflicts-when-rebasing-a-divergent-phase-branch)).
5. Once the rebase succeeds, re-run the full verification suite before proceeding to merge.

---

## 2. `--force-with-lease` rejection (remote diverged)

**Symptom**
`git push --force-with-lease origin <branch>` fails with:
```
error: failed to push some refs to 'origin/<repo>'
hint: Updates were rejected because the remote contains work that you do not have locally.
```

**Root cause**
Another commit was pushed to the remote feature branch after the local rebase started — typically
a reviewer's suggestion commit or an automated CI fix. `--force-with-lease` deliberately rejects
the push to prevent overwriting unmerged work.

**Resolution**
1. Fetch the remote state: `git fetch origin <branch>`.
2. Inspect the new commits: `git log HEAD..origin/<branch> --oneline`.
3. If the commits are expected (e.g., co-author changes), incorporate them:
   `git rebase origin/<branch>` or `git cherry-pick <sha>` as appropriate.
4. Re-run the rebase onto `origin/<base-branch>`, verify, then push again.
5. If the remote commits are erroneous (e.g., an accidental push), coordinate with the team
   before overwriting — never force-push without agreement.

---

## 3. `gh` CLI unavailable — PR create/merge blocked

**Symptom**
`gh pr merge` or `gh pr create` returns:
```
command not found: gh
```
or the `gh` tool is present but unauthenticated:
```
To get started with GitHub CLI, please run: gh auth login
```

**Root cause**
The GitHub CLI (`gh`) is not installed, not on `$PATH`, or not authenticated to the GitHub
instance (may be GitHub.com or a GitHub Enterprise host).

**Resolution**
1. **Not installed:** install from <https://cli.github.com/> or via the system package manager
   (`brew install gh`, `apt install gh`, etc.).
2. **Not on PATH:** add the install directory to `$PATH` and restart the shell session.
3. **Not authenticated:** run `gh auth login` and follow the prompts. For GitHub Enterprise,
   run `gh auth login --hostname <enterprise-host>`.
4. Once `gh auth status` shows an active account, retry the pipeline step.
5. As a manual fallback, open the PR in the browser and use the GitHub UI to complete the merge.

---

## 4. Local branch already deleted before Step 7 cleanup

**Symptom**
The pipeline's cleanup step (`git branch -d <branch>`) fails with:
```
error: branch '<branch>' not found
```

**Root cause**
The local feature or phase branch was deleted before the automated cleanup ran — either manually
by the engineer, by an earlier pipeline invocation, or by an IDE branch-management tool.

**Resolution**
This is a benign error — if the merge already completed successfully on the remote, the local
branch is safe to ignore. Proceed as follows:
1. Confirm the merge succeeded: `gh pr view <id>` should show `state: merged`.
2. Confirm the remote branch is gone or will be cleaned up by GitHub's "delete branch on merge"
   setting.
3. Skip the local delete step; mark the task complete.
4. If the branch was deleted but the merge did not happen, check `git reflog` to recover the
   commit SHA and open a new PR from that SHA.

---

## 5. PR not found by `gh pr view`

**Symptom**
`gh pr view` returns:
```
no open pull requests found for branch '<branch>'
```
or a 404/422 error.

**Root cause**
Several possible causes:
- The PR was never created (Phase 0 or an earlier pipeline run failed before the `gh pr create`
  step).
- The PR was closed (not merged) and is no longer in the `open` state.
- The `gh` client is pointing at a different remote or GitHub host than where the PR was created.
- The local branch name (`feature/<task-id>`, `phase/<NN>-<slug>`, or `feature/phase-<NN>`) does
  not match the remote tracking branch name.

**Resolution**
1. Check all PR states: `gh pr list --state all --head <branch>`.
2. If no PR exists, create one: `gh pr create --base <base-branch> --head <branch> --fill`.
3. If the PR was closed by mistake, reopen it from the GitHub UI or with
   `gh pr reopen <number>`.
4. If pointing at the wrong remote, set the correct host:
   `gh pr view --repo <owner>/<repo>`.
5. Verify branch names match with `git branch -vv` and `git remote -v`.

---

## 6. GitHub Enterprise records PR as closed vs. merged

**Symptom**
After a successful merge, `gh pr view <number>` reports:
```
state: closed
```
instead of `state: merged`, or the PR appears in the "Closed" tab rather than the "Merged" tab
in the GitHub Enterprise UI.

**Root cause**
Some GitHub Enterprise versions (especially older ones) have a known display inconsistency where
merge events via the API or `gh` CLI are recorded as `closed` in the REST response even though
the underlying commit history shows a merge. This is a GHE display/API bug, not a data-loss
issue.

**Resolution**
1. Verify the merge actually happened by checking the target branch:
   `git log origin/<base-branch> --oneline | grep <commit-sha>`.
2. Check the PR web URL directly — the UI often shows "Merged" even when the API returns
   "closed".
3. If the commit is present on `<base-branch>`, the merge succeeded — treat the PR as complete and
   proceed with post-merge cleanup.
4. Report the inconsistency to your GHE administrator; upgrading to a more recent GHE version
   typically resolves it.
5. Do not re-merge or reopen the PR — doing so may create a duplicate merge commit.

---

## 7. Phase-branch PR blocked by incomplete tasks or pending validation gates

**Symptom**
For a `phase/<NN>-<slug>` or `feature/phase-<NN>` PR, Phase 2 / Phase 3 Pre-Merge Guardrails report:
```
- Phase gate (phase-<NN>): ❌ BLOCKED
Unchecked tasks or pending pre-tag gates found.
```

**Root cause**
The branch name matched Step 1.5 phase inference (`^(feature/)?phase[-/]?0*([0-9]+)`), and either
`specs/phases/phase-<NN>/tasks.md` still contains unchecked `- [ ]` tasks or
`specs/phases/phase-<NN>/validation.md` still has pending `[ ]` / failing `❌` pre-tag gates.

**Resolution**
1. Complete any remaining tasks on the phase branch (commit via `git-workflows --no-pr`) and mark
   them `[x]` in `specs/phases/phase-<NN>/tasks.md`.
2. Re-run the failing or pending checks and record passing evidence in
   `specs/phases/phase-<NN>/validation.md`.
3. If the wrong phase number was inferred from a non-standard branch name, re-run `task-merge` with
   an explicit `--phase <NN>` override.
4. Re-run `task-merge` once all phase tasks are `[x]` and all pre-tag gates pass.

---

## 8. Repeated per-commit conflicts when rebasing a divergent phase branch

**Symptom**
A phase branch (`phase/<NN>-<slug>` or `feature/phase-<NN>`) with many commits hits similar
conflicts on commit after commit during `git rebase origin/<base-branch>`.

**Root cause**
Rebase replays each commit individually onto `origin/<base-branch>`. When multiple commits touch
files that also changed on `<base-branch>`, conflicts resurface repeatedly and history is rewritten.

**Resolution**
1. Abort the in-progress rebase: `git rebase --abort`.
2. Re-run `task-merge` with `--strategy merge` (preserves branch history) or `--strategy squash`
   (produces a single clean commit on `<base-branch>`).
3. Sync once against the base branch: `git merge origin/<base-branch>`, resolve conflicts once,
   commit, and push normally with `git push origin <branch>`.
4. Complete the PR merge with `gh pr merge <pr-number> --merge --delete-branch` (or `--squash`).

---

## 9. Unreviewed, `NEEDS CHANGES`, or `BLOCKED` PR halted by pre-merge guardrails

**Symptom**
Phase 2 Review Status Guardrail halts before Phase 3 Confirmation Gate because:
- No `task-review` verdict or approving GitHub PR review exists (unreviewed),
- The review verdict is `NEEDS CHANGES`, or
- The review verdict is `BLOCKED` (or `CHANGES_REQUESTED`).

**Root cause**
`task-merge` is merge-only and does not run the 5-dimension diff review inline. Guardrails prevent
merging unreviewed or blocked PRs silently.

**Resolution**
1. **Unreviewed:** Run **`task-review`** on the branch/PR first (recommended). If you intentionally
   want to proceed without running `task-review`, choose the explicit override option via
   `ask_followup_question`.
2. **`NEEDS CHANGES`:** Fix the reported warnings and re-run `task-review`, or explicitly accept
   the warnings via `ask_followup_question` before advancing to Phase 3.
3. **`BLOCKED`:** Resolve every blocking finding listed by `task-review`, commit and push updates,
   and re-run `task-review` until the verdict is `APPROVED`. Do not attempt to bypass a `BLOCKED`
   verdict.
