# PR Creation Guide

> **Upstream source:** [`github-cli/SKILL.md`](../../github-cli/SKILL.md) contains the full
> authoritative reference for GitHub CLI operations. This document is a focused quick-reference
> for the `task-commit` pipeline — covering only the PR creation steps an agent needs.
> Do not duplicate upstream content; link instead.

---

## Contents

- [PR Body Structure](#pr-body-structure)
- [Base Branch Detection](#base-branch-detection)
- [Primary Path — `create_pull_request` Tool](#primary-path--create_pull_request-tool)
- [Fallback Path — `gh pr create`](#fallback-path--gh-pr-create)
- [Quick Checklist for `task-commit`](#quick-checklist-for-task-commit)
- [See Also](#see-also)

---

## PR Body Structure

Every PR opened by the `task-commit` pipeline must include:

| Field | Content |
|---|---|
| **Title** | Commit subject line (same string passed to `git commit -m`) |
| **Task ID** | Reference to the resolved `specs/phases/phase-<NN>/tasks.md` identifier (e.g. `T32-04`; legacy fallback: `specs/tasks.md`) |
| **Goal** | One-sentence description copied from the task's **Objective** / **Goal** field |
| **Summary of changes** | Bullet list of files created or modified, with a brief note on each |
| **Verification status** | Pass/fail result for each command in the task's **Verification** block |

Example PR body:

```markdown
**Task:** T16-02
**Goal:** Create `task-commit/references/pr-creation-guide.md`

## Changes

- `task-commit/references/pr-creation-guide.md` — new reference document covering PR creation

## Verification

- [x] File exists and is non-empty
- [x] `grep -i "create_pull_request\|gh pr create"` matches
- [x] Base branch detection command present
- [x] `grep -i "github-cli"` matches (cross-reference present)
```

---

## Base Branch Detection

Before opening a PR, detect the correct base branch:

```bash
git branch -r | grep -E 'origin/main|origin/master'
```

- If `origin/main` is listed → use `main` as the base.
- If only `origin/master` is listed → use `master`.
- If both are listed → prefer `main`.
- If neither is listed → stop and ask the user to confirm the base branch before proceeding.

---

## Primary Path — `create_pull_request` Tool

When the `create_pull_request` tool is available (Bob Agent mode), use it directly:

```
create_pull_request(
  head   = "<current branch>",        // e.g. "feature/t16-02"
  base   = "main",                    // or "master" — from base branch detection above
  title  = "<commit subject line>",
  body   = "<PR body from template>"
)
```

**Checklist before calling:**
- [ ] `head` branch has been pushed (`git push origin <branch>`)
- [ ] `base` branch confirmed via detection step
- [ ] Title matches the commit subject line exactly
- [ ] Body includes task ID, goal, change summary, and verification status

---

## Fallback Path — `gh pr create`

When `create_pull_request` is unavailable, output the equivalent `gh` CLI command for the user
to run manually:

```bash
gh pr create \
  --head feature/<task-id> \
  --base main \
  --title "<commit subject line>" \
  --body "$(cat <<'EOF'
**Task:** <TASK-ID>
**Goal:** <one-sentence goal>

## Changes
- <file> — <brief description>

## Verification
- [x] <command 1> passed
- [x] <command 2> passed
EOF
)"
```

Replace `<placeholders>` with the actual values for the task being committed.

> **Extended PR operations** (requesting reviewers, adding labels, setting milestones, managing
> draft PRs): see the [`github-cli` skill](../../github-cli/SKILL.md).

---

## Quick Checklist for `task-commit`

Before opening a PR, verify:

1. **Branch pushed** — `git push origin <branch>` succeeded with no non-fast-forward error
2. **Base detected** — `origin/main` or `origin/master` confirmed
3. **Title** matches the commit subject line
4. **Body** includes task ID, goal, change summary, and verification status
5. **`create_pull_request` available** — use it; otherwise output the `gh pr create` command
6. **PR URL recorded** — include in the final task completion report

---

## See Also

- [`github-cli` skill](../../github-cli/SKILL.md) — full reference for all `gh` PR operations:
  reviewers, labels, milestones, draft PRs, and merge strategies
- [`commit-message-guide.md`](./commit-message-guide.md) — rules for the commit message that
  becomes the PR title
