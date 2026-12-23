# Troubleshooting

> This reference covers common failures in the `task-commit` pipeline. For general Git guidance,
> see [`git-workflows`](../../git-workflows/SKILL.md).

## Contents

- [No upstream set — push rejected](#no-upstream-set--push-rejected)
- [Non-fast-forward push rejection](#non-fast-forward-push-rejection)
- [`create_pull_request` tool unavailable](#create_pull_request-tool-unavailable)
- [Unexpected files in diff](#unexpected-files-in-diff)

## No upstream set — push rejected

**Symptom:** `git push origin <branch>` fails with `fatal: The current branch has no upstream branch`.

**Root cause:** The local feature branch has not been associated with its remote tracking branch.
This commonly happens on the first push of a newly created branch.

**Resolution:** Push the branch and set its upstream in one command:

```bash
git push --set-upstream origin <branch>
```

After the upstream is set, later pushes can use `git push` or the explicit `git push origin <branch>`.

## Non-fast-forward push rejection

**Symptom:** Push fails with a message such as `! [rejected] ... (non-fast-forward)` because the
remote branch contains commits that are not present locally.

**Root cause:** The remote branch diverged from the local branch, possibly because another commit
was pushed to the same branch or the branch was recreated remotely.

**Resolution:** Stop and inspect the divergence before changing history. Fetch the remote branch,
then integrate it deliberately:

```bash
git fetch origin
git log --oneline --left-right HEAD...origin/<branch>
git rebase origin/<branch>
# Resolve conflicts, then continue the rebase
git push origin <branch>
```

Do not force-push. If the rebase cannot be completed safely, stop and ask the user for direction.

## `create_pull_request` tool unavailable

**Symptom:** The built-in `create_pull_request` tool is not available when the branch has already
been committed and pushed.

**Root cause:** The current Bob environment does not expose the PR creation tool, or the tool is
unavailable for the current session.

**Resolution:** Detect the base branch, then use the GitHub CLI fallback:

```bash
git branch -r | grep -E 'origin/main|origin/master'

gh pr create \
  --head <branch> \
  --base main \
  --title "<commit subject>" \
  --body "<task ID, goal, changes, and verification results>"
```

Use `master` instead of `main` when that is the repository's available base branch. If neither
remote branch exists, stop and ask the user to confirm the intended base.

## Unexpected files in diff

**Symptom:** `git status` or `git diff --stat` shows untracked files, generated artifacts, or
changes unrelated to the task.

**Root cause:** Other work was present in the working tree, or a verification/build command created
files that are not part of the requested task.

**Resolution:** Stop before staging. Review each path with `git status --short` and `git diff`.
Stage only the files belonging to the task:

```bash
git add path/to/task-file.md
```

Leave unrelated work unstaged and ask the user how it should be handled. Remove generated artifacts
only when they were created by this task and are safe to discard; do not delete the user's work.
