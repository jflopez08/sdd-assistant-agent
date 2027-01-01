# Merge strategies

Choose a merge method that preserves the history the repository needs while keeping the target branch safe and understandable. Confirm the pull request is approved and its required checks pass before applying any strategy.

## Contents

- [Rebase, merge, and squash](#rebase-merge-and-squash)
- [Choosing a strategy (`--strategy`) for task vs. phase PRs](#choosing-a-strategy---strategy-for-task-vs-phase-prs)
- [Safe force updates](#safe-force-updates)
- [GitHub Enterprise merge semantics](#github-enterprise-merge-semantics)
- [Post-merge linked-issue reconciliation](#post-merge-linked-issue-reconciliation)
- [Manual fallback when `gh` is unavailable](#manual-fallback-when-gh-is-unavailable)

## Rebase, merge, and squash

### Rebase

Rebase replays a feature branch's commits on top of the current target branch, producing a linear history.

Use it when the feature's individual commits are meaningful, the repository prefers linear history, and the author can update the branch safely before merge. Rebase rewrites commit IDs, so do not rebase a branch that other contributors are actively basing work on without coordinating first.

### Merge commit

A merge commit joins the feature branch without rewriting its commits and preserves the branch topology.

Use it when preserving the complete development history matters, when the branch contains several useful commits, or when avoiding history rewrites is more important than a linear log. The target history gains an additional merge commit.

### Squash merge

A squash merge combines all branch changes into one new commit on `<base-branch>`.

Use it for small or noisy branch histories, or for multi-commit phase PRs where one cohesive reviewed change is easier to understand, revert, and bisect. Individual branch commits are not preserved in `<base-branch>`, so the final commit message must describe the complete change and reference the pull request, phase, or task.

## Choosing a strategy (`--strategy`) for task vs. phase PRs

Pass `--strategy rebase|squash|merge` to `task-merge` (applied as `gh pr merge <pr-number> --<strategy> --delete-branch`):

| PR type | Recommended default | When to override |
|---------|---------------------|------------------|
| Single-task PR (`feature/<task-id>`) | `rebase` | Use `squash` if the branch accumulated fixup commits; use `merge` if repository policy forbids rebasing |
| Phase-branch PR (`phase/<NN>-<slug>` or `feature/phase-<NN>`) | `merge` or `squash` | Only use `rebase` if the phase branch is strictly linear and has not diverged from `origin/<base-branch>` |

Rebasing a multi-commit divergent phase branch forces conflicts to be resolved **per commit** and rewrites commit SHAs that collaborators may reference. Syncing once with `git merge origin/<base-branch>` and finishing via `--strategy merge` or `--strategy squash` resolves conflicts **once** while keeping shared phase history intact.

## Safe force updates

Under `C-02` and `GATE-PUSH` (`C-19`):

- **Never use `git push --force` or `-f`.** Force-pushing overwrites the remote ref regardless of intervening commits and can permanently discard collaborators' work. There is no exception loophole.
- **`--force-with-lease` is permitted only on a personal task or phase branch after explicit `GATE-PUSH` (`C-19`) approval naming the branch** (via `ask_followup_question`).
- **Never run `--force-with-lease` on `<base-branch>`** (such as `main`, `master`, or `develop`) or on any shared integration branch.

Before running `git push origin <branch> --force-with-lease`:

1. Fetch the latest remote state (`git fetch origin`).
2. Confirm `<branch>` is a personal task or phase branch you own to rewrite (not `<base-branch>` or a shared branch).
3. Obtain explicit `GATE-PUSH` (`C-19`) approval naming `<branch>` via `ask_followup_question`.

If `--force-with-lease` is rejected (stale info / non-fast-forward), stop and report the divergence to the user — never retry with `--force` or `-f`.

## GitHub Enterprise merge semantics

In GitHub Enterprise, a pull request is recorded as **merged** only when its commits are integrated into the base branch through the pull request's merge action or an equivalent GitHub-recognized merge operation. The selected merge method determines whether GitHub records a merge commit, rebased commits, or a squash commit.

Closing a pull request without integrating its changes records it as **closed**, not merged. Pushing equivalent commits directly to the base branch does not automatically change a closed pull request to merged; use the repository's approved pull-request merge flow so review, checks, and audit history remain accurate.

## Post-merge linked-issue reconciliation

After the PR is confirmed `MERGED` and local/remote `<base-branch>` parity is clean, reconcile linked GitHub issues **only after explicit user confirmation via `ask_followup_question`**. Reuse the paired Bash/PowerShell commands in `gh-cli-workflows/references/issues.md` (*Stage 4 — Post-Merge Cleanup*) rather than duplicating them here:

| Scenario | Action (confirmation-gated) |
|----------|-----------------------------|
| Auto-closed on default branch (`Fixes #<N>` / `Closes #<N>`) | Strip remaining active `status:*` labels (or legacy `in-progress`) once the issue is confirmed closed |
| Non-default `--base` branch (`Fixes #<N>` / `Closes #<N>`) | GitHub does **not** auto-close; offer `gh issue close <N>` citing the merged commit SHA, and strip active labels only if closing succeeded |
| Partial / multi-task link (`Refs #<N>`) | **Safety guard — never close `Refs #<N>`.** Leave open until the final task PR merges |
| `gh` unavailable, no linked issues, or user declines | Skip cleanly and record `none` or `skipped` in the final report |

## Manual fallback when `gh` is unavailable

Use this fallback when the GitHub CLI is unavailable but the repository permits command-line Git merges. Complete repository-required review and checks in the GitHub Enterprise web interface before starting.

1. Fetch the latest remote state:
   ```bash
   git fetch origin
   ```
2. Check out `<base-branch>` and update it:
   ```bash
   git checkout <base-branch>
   git pull --ff-only origin <base-branch>
   ```
3. Create a local safety branch before merging:
   ```bash
   git branch backup/<base-branch>-before-merge
   ```
4. Merge the reviewed branch (`feature/<task-id>`, `phase/<NN>-<slug>`, or `feature/phase-<NN>`) using the approved strategy. For a merge commit:
   ```bash
   git merge --no-ff origin/<branch>
   ```
   For a squash merge:
   ```bash
   git merge --squash origin/<branch>
   git commit -m "<approved summary>"
   ```
   For a rebase integration (single-task PRs only):
   ```bash
   git checkout <branch>
   git rebase origin/<base-branch>
   git checkout <base-branch>
   git merge --ff-only <branch>
   ```
5. Run the required validation commands against the merged result.
6. Push only if validation succeeds:
   ```bash
   git push origin <base-branch>
   ```
7. Open the pull request in GitHub Enterprise and confirm its recorded state is **merged**. If the server does not associate the manual integration with the pull request, retain the merge commit and validation evidence, then follow the repository's documented process to close or annotate the pull request. Do not represent a closed pull request as merged.

If any command fails, stop. Restore or investigate from the safety branch rather than force-pushing the target branch.
