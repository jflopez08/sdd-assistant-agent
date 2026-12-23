---
name: task-commit
description: >
  Use when the user wants to commit, push, or create a PR for a completed and verified task from
  tasks.md (e.g. "commit the task", "push and open a PR", "create a pull request for T3A-01",
  "git commit for this task"). Stages changed files, writes a conventional commit message, pushes,
  and opens a PR against main/master.
metadata:
  author: "Product Excellence Office"
  version: "1.22.2"
  display_name: Task Commit
  short_description: Stages, commits, pushes, and opens a PR for a completed and verified task from tasks.md.
  iconName: commit
  example_prompts:
    - "Commit the task I just finished"
    - "Push and open a PR for T3A-01"
    - "Create a pull request for task T-05"
    - "git commit for this task"
    - "Stage and push task T-02 changes to GitHub"
  uses_subagents: false
---

# Task Commit

Follow these nine steps to commit and publish a completed, verified task from a `tasks.md` file.

⚠️ **Only run this skill after `task-verify` has passed.** Never commit code with failing tests.

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Task Delivery — stages, commits, pushes, and opens a PR for a verified task |
| Runs after | task-verify |
| Runs before | task-merge |
| Inputs expected | Passed `task-verify` result, clean diff of task changes, and task ID from `specs/tasks.md` |

## Operating Assumptions

- Commands run inside an initialized Git repository on a feature branch (or ready to create one).
- `task-verify` has already passed for the target task.
- Remote push access (and `gh` or native PR tooling) is available for opening the PR.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Commit only on a feature branch (e.g. `feature/<task-id>`) unless explicitly approved otherwise, and use conventional commit format (`<type>(<scope>): <imperative summary>`). | Do not commit directly to `main` without explicit approval or skip conventional commit format. |
| Confirm `task-verify` passed and review `git diff --stat` and `git status` before staging and committing. | Do not commit unverified work, failing tests, secrets, or sensitive files. |

---

## Step 1 — Ensure a Feature Branch Exists

```bash
git branch --show-current
```

- On `feature/<task-id>`: continue.
- On `main` or another branch: create and checkout the feature branch:

```bash
git checkout -b feature/<task-id-lowercased>
```

If the user is already on a differently-named branch, ask before creating a new one.

## Step 2 — Confirm Verification Passed

Ask: "Has `task-verify` passed for this task?"

If no → stop and direct the user to run `task-verify` first.
If yes → continue.

## Step 3 — Review the Diff

```bash
git diff --stat
git status
```

Review staged vs unstaged. Flag any unexpected files (unrelated changes, generated artifacts, temp
files) before staging. See [`troubleshooting.md`](./references/troubleshooting.md#unexpected-files-in-diff)
for resolution steps.

## Step 4 — Stage Changed Files

Stage only the files relevant to the task:

```bash
git add <file1> <file2> ...
```

If everything in `git status` belongs to this task, `git add .` is fine — state that reasoning.

## Step 5 — Write the Commit Message

Read the task's **Goal** from `tasks.md`. Write a conventional commit message following the rules in
[`references/commit-message-guide.md`](./references/commit-message-guide.md):

- **Subject**: `<type>(<scope>): <imperative summary>` — ≤ 50 chars, no trailing period
- **Type**: `feat`, `fix`, `perf`, `refactor`, `test`, `docs`, `chore`, `ci`, `build`
- **Body** (only if needed): explain *why*, not *what*. Include `Refs <TASK-ID>` in the footer.

Show the proposed message to the user before committing.

## Step 6 — Commit

```bash
git commit -m "<subject>" -m "<body>"
```

Use separate `-m` flags for subject and body. Build multi-line bodies correctly.

## Step 7 — Push

```bash
git push origin <current-branch>
```

If no upstream is set, run `git push --set-upstream origin <current-branch>`.
If push fails with a non-fast-forward error: stop and do **not** force-push. See
[`troubleshooting.md`](./references/troubleshooting.md#non-fast-forward-push-rejection).

## Step 8 — Open a Pull Request

Follow [`references/pr-creation-guide.md`](./references/pr-creation-guide.md) for the full
procedure. In summary:

1. Detect the base branch: `git branch -r | grep -E 'origin/main|origin/master'`
2. Use the `create_pull_request` tool when available (Bob Agent mode).
3. Fall back to `gh pr create` when the tool is unavailable.

PR body must include: task ID, goal, summary of changes, and verification status.

## Step 9 — Report

Confirm:
- Commit SHA
- Branch pushed to
- PR URL (or the `gh` command to run)
- Next task ID to work on (if listed in `tasks.md`)

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Committed feature branch, pushed remote ref, and opened pull request |
| Next skill | task-merge |
| Hand-off condition | Commit pushed and PR URL (or fallback `gh pr create` command) reported |

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `task-commit`. Invoke them when the indicated condition is met — they are never mandatory. For full descriptions, example invocations, and reference file links, see [`references/companion-skills.md`](./references/companion-skills.md).

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| git-workflows | Branching, commit history cleanup, rebase, push troubleshooting |
| github-cli | PR creation via `gh` CLI, reviewers, labels, milestones, draft PRs |
| go-qa | Go project — `go test`, `go vet`, `golangci-lint` |
| rust-qa | Rust project — `cargo test`, `cargo clippy`, `cargo fmt` |
| python-qa | Python project — `pytest`, `ruff`, `mypy` |
| release-prepare | Task completes a workstream and a version bump is needed |
| release-publish | Release notes exist and the version tag is ready to cut |

### Delegatable Agent Personas

`task-commit` does not spawn dedicated subagents. It executes the commit, push, and PR-creation steps inline in the main context.

### Subagent Usage Patterns

N/A — this skill runs entirely in the main context. No subagent delegation is performed by `task-commit`.
