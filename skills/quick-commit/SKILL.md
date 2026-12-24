---
name: quick-commit
description: Commit and push miscellaneous changes on any branch — changes that are unrelated to any task.md task. Invoked explicitly as /quick-commit. Detects the current branch automatically; surfaces an advisory confirmation when pushing directly to a protected branch (main, master, develop). Stages changed files, writes a conventional commit message, and pushes. No PR is opened. Use when the user says /quick-commit, "quick commit these changes", "push this hotfix directly", "commit and push without a PR", "stage everything and push", or any similar ad-hoc commit-and-push request outside of a tracked task workflow.
metadata:
  author: "Product Excellence Office"
  version: "1.25.0"
  display_name: Quick Commit
  short_description: Stages miscellaneous changes, writes a conventional commit message, and pushes on any branch — advisory warning on protected branches.
  iconName: upload
  example_prompts:
    - "/quick-commit"
    - "Quick commit these config changes"
    - "Push this hotfix directly — no PR needed"
    - "Commit and push these docs changes without a PR"
    - "Stage everything and push a quick fix"
  disable-model-invocation: false
---

# Quick Commit

Commit and push miscellaneous changes directly from the current branch. No PR, no task context.

> **Scope:** Use this skill for ad-hoc, out-of-band changes (typos, config tweaks, version bumps)
> that don't belong to a tracked task. For task-scoped work use the `sdd-workflower` mode (full pipeline) or `task-commit` (commit step only).
> For common failure modes and recovery steps, see [`references/troubleshooting.md`](references/troubleshooting.md).

---

## Operating Assumptions

- Commands run inside an initialized Git repository with a configured remote.
- Changes are miscellaneous/out-of-band (not belonging to an active `specs/tasks.md` task).
- Commit validation, `git commit`, and `git push` run inline in the active context.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Never push to `main`, `master`, or `develop` without explicit user confirmation via `ask_followup_question`, and never force-push. | Do not proceed on a protected branch without explicit approval or retry a rejected push with `--force`. |
| Never stage or commit secrets, credentials, build artifacts, or temporary files. | Do not run `git add .` blindly when flagged files appear in `git status`. |

---

## Step 1 — Review the Working Tree

Run both commands and review the output:

```bash
git status
git diff --stat
```

Show the user what is staged, unstaged, and untracked. If there are changes the user may not
intend to commit (build artifacts, temp files, secrets), flag them explicitly before proceeding.

---

## Step 2 — Detect the Current Branch

Run:

```bash
git branch --show-current
```

**Detached HEAD (empty output):** Stop immediately. Tell the user they are in a detached HEAD
state and ask them to checkout a named branch before proceeding.

**Protected branch detected:** If the output matches `main`, `master`, or `develop`, surface
the advisory warning block below and wait for explicit confirmation before continuing.

```text
⚠️  ADVISORY WARNING ─────────────────────────────────────────────────────────
You are about to push directly to '<branch-name>'.

This branch is treated as protected at most remotes. Direct pushes bypass
pull-request review and may trigger branch-protection rules.

Remote branch protection rules are the authoritative gate — if protections
are enabled on the remote, this push will be rejected regardless.

Do you want to proceed? (yes / no)
─────────────────────────────────────────────────────────────────────────────
```

Proceed only if the user responds **yes**. On **no**, stop here and summarise that the push
was cancelled — the staged changes are preserved locally.

**Any other branch:** Confirm the branch name and continue without a warning.

> **Reference:** `git-workflows/reference/branching.md` documents which branch patterns trigger
> the advisory, the full branch-naming convention, and the bypass guidance in full.
> `references/branch-strategy.md` remains available for a concise summary.

---

## Step 3 — Stage Files

Ask the user: "Should I stage all changes (`git add .`) or only specific files?"

- If all: run `git add .`
- If specific: run `git add <file1> <file2> ...` using the files the user names

---

## Step 4 — Write the Commit Message

Write a [Conventional Commits](https://www.conventionalcommits.org/) message based on the diff:

- **Subject line:** `<type>(<scope>): <imperative summary>` — ≤72 chars, no trailing period
- **Type:** choose the best fit for out-of-band work:
  - `fix` — patches a bug
  - `feat` — introduces a new capability
  - `feat!` — breaking change (appends `BREAKING CHANGE:` footer automatically)
  - `chore` — maintenance, dependency bumps, tooling
  - `docs` — documentation only
  - `refactor` — restructures code without behaviour change
  - `style` — formatting, whitespace (no logic change)
  - `test` — adds or updates tests
  - `build` — build system or external dependency changes
  - `ci` — CI/CD configuration changes
- **Body:** include only when the *why* is non-obvious; omit for trivial changes
- **Footer:** required for `feat!`; add `BREAKING CHANGE: <description>`

**Examples:**

```text
docs(readme): fix typo in installation section

chore(deps): bump pyyaml from 6.0.1 to 6.0.2

feat(skill): add detached-HEAD guard to quick-commit

feat!(api): remove deprecated /v1/commit endpoint

BREAKING CHANGE: /v1/commit is no longer served; migrate to /v2/commit
```

Show the proposed message to the user and wait for approval before committing.

> **Reference:** `git-workflows/reference/commits.md` is the canonical Conventional Commits
> reference — full type taxonomy, scope guidelines, subject/body/footer rules, and annotated
> examples. `references/conventional-commits.md` is a thin adapter that summarises the key
> types and defers to `git-workflows/reference/commits.md` for the full specification.
> `scripts/validate_commit.py` can validate a message before committing.

---

## Step 5 — Validate and Commit

Run commit-message validation and create the commit inline:

1. Validate the approved subject line with `scripts/validate_commit.py`:
   ```bash
   python3 scripts/validate_commit.py "<subject>"
   ```
   (If invoked from the repository root, use `python3 skills/quick-commit/scripts/validate_commit.py "<subject>"`.)
   If validation fails, revise the message, get approval via `ask_followup_question`, and re-validate before committing.
2. Confirm the current branch is not a protected branch (`main`, `master`, or `develop`) without explicit user confirmation from Step 2.
3. Create the commit (adding additional `-m` flags for body/footer when needed):
   ```bash
   git commit -m "<subject>"
   ```

---

## Step 6 — Push and Handle Outcome

Push the current branch inline:

```bash
git push origin <branch>
```

If no upstream branch is configured, run:

```bash
git push --set-upstream origin <branch>
```

Handle the outcome:

- **Push succeeded** — proceed to Step 7.
- **Protected branch missing confirmation:** stop and collect explicit user confirmation via
  `ask_followup_question` before pushing.
- **Non-fast-forward failure:** stop and tell the user to pull and resolve divergence manually —
  never force-push.
- **Remote branch-protection rejection / git error:** keep the local commit intact, report the
  full error, and offer to create a feature branch and open a PR using `task-commit` or `github-cli`.

> **Reference:** `git-workflows/reference/troubleshooting.md` contains detailed recovery
> patterns for non-fast-forward rejections, missing upstream configuration, and other common
> push failure modes.

---

## Step 7 — Confirm

Report:

- Commit SHA (from `git log -1 --oneline`)
- Branch pushed to
- Files committed
- Push result
