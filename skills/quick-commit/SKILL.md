---
name: quick-commit
description: >
  Commit and push miscellaneous changes on any branch — changes that are unrelated to any
  task.md task. Invoked explicitly as /quick-commit. Detects the current branch automatically;
  surfaces an advisory confirmation when pushing directly to a protected branch (main, master,
  develop). Stages changed files, writes a conventional commit message, and pushes. No PR is
  opened. Use when the user says /quick-commit, "quick commit these changes", "push this hotfix
  directly", "commit and push without a PR", "stage everything and push", or any similar
  ad-hoc commit-and-push request outside of a tracked task workflow.
metadata:
  author: "Product Excellence Office"
  version: "1.23.0"
  display_name: Quick Commit
  short_description: Stages miscellaneous changes, writes a conventional commit message, and pushes on any branch — advisory warning on protected branches.
  iconName: upload
  example_prompts:
    - "/quick-commit"
    - "Quick commit these config changes"
    - "Push this hotfix directly — no PR needed"
    - "Commit and push these docs changes without a PR"
    - "Stage everything and push a quick fix"
  uses_subagents: true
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
- Commit validation, `git commit`, and `git push` are delegated to `quick-commit-agent`.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| **YOU MUST ALWAYS OFFLOAD AND DELEGATE commit validation, `git commit`, and `git push` execution TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL, using the `quick-commit-agent` agent persona (per `DEC-P29-01`), as a NON-NEGOTIABLE requirement.** | **NEVER run commit validation, `git commit`, or `git push` inline on the parent thread when input is valid and the persona is available. Never bypass `spawn_subagent`.** |
| Never push to `main`, `master`, or `develop` without explicit user confirmation via `ask_followup_question`, and never force-push. | Do not set `confirmed_main_push: true` automatically or retry a rejected push with `--force`. |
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

## Step 5 — Delegate Commit Validation and Commit

Delegate commit-message validation and `git commit` to the `quick-commit-agent` persona via
`spawn_subagent` (per `DEC-P29-01` — see `## Subagent Delegation` below and
[`references/subagent-guide.md`](references/subagent-guide.md)).

Pass these inputs to `quick-commit-agent`:

- `branch` — branch name detected in Step 2
- `staged_files` — files selected in Step 3 (or `["."]` for all changes)
- `change_summary` — summary of the approved commit message from Step 4
- `confirmed_main_push: true` — include **only** when `branch` is `main`, `master`, or `develop`
  and the user explicitly confirmed in Step 2 via `ask_followup_question`

The subagent validates the subject with `scripts/validate_commit.py` and creates the commit
(adding body/footer `-m` flags when needed). Do not run `git commit` inline unless the failure
fallback in `## Subagent Delegation` applies.

---

## Step 6 — Delegate Push and Handle Outcome

As part of the same `quick-commit-agent` delegation (or a follow-up push run if separated),
`quick-commit-agent` runs `git push origin <branch>` (or `git push --set-upstream origin <branch>`
when no upstream is set) and returns a structured JSON result with `commit_sha`, `pushed_branch`,
`push_outcome`, and `error`.

Inspect the returned JSON before proceeding:

- **`push_outcome: "success"`** — proceed to Step 7.
- **`push_outcome: "failed"`** — surface `error` and follow the remediation in
  [`references/subagent-guide.md`](references/subagent-guide.md):
  - **Protected branch missing confirmation:** collect explicit user confirmation via
    `ask_followup_question` before re-invoking with `confirmed_main_push: true`.
  - **Non-fast-forward failure:** stop and tell the user to pull and resolve divergence manually —
    never force-push.
  - **Invalid commit type / git error:** revise input or report the full error for resolution.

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

---

## Subagent Delegation

`uses_subagents` is `true`. Subagent delegation is a **STRICT, NON-NEGOTIABLE MANDATORY RULE**,
on equal footing with the mandatory use of `ask_followup_question`.

**This skill MUST ALWAYS OFFLOAD AND DELEGATE commit validation, `git commit`, and `git push`
execution TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL** (per `DEC-P29-01`). Run the
`quick-commit-agent` agent persona with the required inputs (`branch`, `staged_files`,
`change_summary`, and `confirmed_main_push: true` only after explicit user confirmation on
`main`, `master`, or `develop`). The call pattern, output schema, and failure handling are in
[`references/subagent-guide.md`](references/subagent-guide.md).

Running commit validation, `git commit`, or `git push` inline on the parent thread is strictly
prohibited when the input is valid and the persona is available. The parent thread only reviews
the working tree, detects the branch, asks questions and collects confirmation with
`ask_followup_question`, spawns `quick-commit-agent`, verifies the returned JSON result, and
reports the final outcome.

```text
spawn_subagent(name: "general", description:
  Act as the quick-commit-agent agent persona.
  branch: "feature/my-branch"
  staged_files: ["README.md"]
  change_summary: "fix typo in installation instructions")
```

Check that `quick-commit-agent.md` exists in `~/.bob/agents/` before the spawn. Verify the
returned JSON (`commit_sha`, `pushed_branch`, `push_outcome`, `error`) against the output
contract in [`references/subagent-guide.md`](references/subagent-guide.md) before reporting
success. On a malformed or failed output, re-delegate once with the specific corrections (never
auto-setting `confirmed_main_push: true` or retrying with `--force`). The only permitted inline
execution is the failure fallback: when the persona is not installed, or when a subagent failed
or returned a malformed result twice. In that case, perform Steps 5–6 inline with the same rules
and checks, and tell the user that delegation did not complete, with the reason. Never make a
third attempt.

---

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `quick-commit` for ad-hoc commit and push operations. For comprehensive details, see [`references/companion-skills.md`](references/companion-skills.md) if present.

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| git-workflows | Conventional commit message conventions and branch-naming guidance |
| task-commit | When the change belongs to a tracked task and a PR is required |
| github-cli | When the push must also open a PR despite the quick-commit context |

### Delegatable Agent Personas

`quick-commit` delegates commit validation, `git commit`, and `git push` (Steps 5–6) to the
`quick-commit-agent` persona via `spawn_subagent` (`DEC-P29-01`). For broader read-only local git
hygiene audits, `git-workflows-runner` may be used separately; for post-push GitHub operations,
use `gh-workflows-runner` (never invoke `gh` from `quick-commit`).

For the full `quick-commit-agent` invocation contract, output schema, and failure modes, see [`references/subagent-guide.md`](references/subagent-guide.md).

### Subagent Usage Patterns

Delegates Steps 5–6 (conventional commit validation via `validate_commit.py`, `git commit`, and
`git push`) to `quick-commit-agent` via `spawn_subagent` (name: `"general"`, no context fork
required), then inspects the returned JSON (`commit_sha`, `pushed_branch`, `push_outcome`,
`error`). See `## Subagent Delegation` above and
[`references/subagent-guide.md`](references/subagent-guide.md) for inputs, schema, and failure
handling.
