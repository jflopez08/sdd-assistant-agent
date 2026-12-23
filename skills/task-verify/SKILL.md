---
name: task-verify
description: >
  Use when the user wants to verify, test, or validate that a completed task from tasks.md is
  working correctly (e.g. "verify T3A-01", "run tests for this task", "validate the task", "check
  my implementation"). Runs the task's Verification block, then runs the broader test suite to
  ensure nothing regressed.
metadata:
  author: "Product Excellence Office"
  version: "1.24.0"
  display_name: Task Verify
  short_description: Validates a completed task by running its Verification block and the broader test suite to catch regressions.
  iconName: checkmark
  example_prompts:
    - "Verify task T3A-01"
    - "Run tests for this task"
    - "Validate my implementation of T-05"
    - "Check if task T-03 is working correctly"
    - "task-verify — make sure nothing is broken"
  uses_subagents: true
---

# Task Verify

Follow these steps to validate a completed task from a `tasks.md` file.

> **Reference docs:** For toolchain detection heuristics see
> [`references/toolchain-detection.md`](references/toolchain-detection.md). For parallel
> verification patterns see [`references/parallel-verification.md`](references/parallel-verification.md).
> For troubleshooting common failures see [`references/troubleshooting.md`](references/troubleshooting.md).

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Task Verification — runs task checks and broader regression suites |
| Runs after | task-implement |
| Runs before | task-commit |
| Inputs expected | Task ID, **Verification** block, and **Expected changes** from `specs/tasks.md` |

## Operating Assumptions

- The target task exists in `specs/tasks.md` and implementation changes are present locally.
- Project language toolchains are installed for detected manifests (`go.mod`, `Cargo.toml`, `pyproject.toml`).
- Step 4 QA suites are delegated in parallel to `*-qa-runner` personas via `spawn_subagent`.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| **YOU MUST ALWAYS OFFLOAD AND DELEGATE Step 4 QA test, lint, and type-check suites TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL, using the `go-qa-runner` and `python-qa-runner` agent personas (plus `rust-qa-runner` for `Cargo.toml` projects), as a NON-NEGOTIABLE requirement.** | **NEVER run full multi-suite QA checks inline on the parent thread when input is valid and the persona is available. Never bypass `spawn_subagent`.** |
| Never weaken, skip, or delete existing tests to force a passing verification. | Do not remove assertions, edit expected outputs without approval, or ignore failing checks. |
| Never treat `NOT_RUN` or `BLOCKED` results as passing, or recommend committing on failure. | Do not skip failed Step 3 commands or report verification complete with any non-PASS check. |

---

## Step 1 — Locate the Task's Verification Block

1. If the user provided a task ID, use `grep` to find it in `specs/tasks.md` (canonical SDD path)
   or the tasks file the user points at.
2. Read the full task block with `read_file` — extract the **Verification** commands verbatim.
3. Also note any **Expected changes** listed — use these to confirm the right files were touched.

## Step 2 — Confirm Expected Files Exist

For each file or path listed under **Expected changes** (or inferred from the task steps):
- Use `glob` or `read_file` to confirm the file exists and is non-empty.
- If a file is missing, report it immediately and stop — do not proceed to running tests.

## Step 3 — Run Task-Specific Verification

Run each command from the task's **Verification** block using `execute_command`, one at a time:

1. Print the command before running it.
2. On failure: show the error output, diagnose the likely cause, and stop. Do not continue to the
   next command.
3. On success: note the result and continue.

All task verification commands must pass before moving to Step 4.

## Step 4 — Run the Broader Test Suite

After task verification passes, run the project's standard test suite to check for regressions.
Detect the toolchain from project root files — see
[`references/toolchain-detection.md`](references/toolchain-detection.md) for the full heuristics.

**Parallel execution:** If the project has independent test targets (e.g., separate unit, lint, and
integration suites), spawn them as parallel subagents so they run concurrently. Collect all results
before continuing; fail-fast if any subagent reports a non-zero exit code. See
[`references/parallel-verification.md`](references/parallel-verification.md) for patterns.

**Companion skill delegation:** For language-specific QA details, activate the relevant companion
skill before running (see **Companion Skills** below).

## Step 5 — Report Results

Summarise verification outcome using the template in
[`templates/verification-report.md`](templates/verification-report.md):

- ✅ / ❌ for each task verification command (with output snippet on failure)
- ✅ / ❌ for the full test suite
- ✅ / ❌ for lint/vet (if run)
- List any test failures with file paths and line numbers
- Coverage delta if the test runner reported it

If everything passes, tell the user: **"Verification complete — ready for task-commit."**
If anything fails, do not suggest committing — fix the failures first.

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Verification report covering task commands, regression suites, and lint/vet status |
| Next skill | task-commit (on full pass) or task-implement (to fix failures) |
| Hand-off condition | Every required verification command and Step 4 suite reports `PASS` |

## Subagent Delegation

`uses_subagents` is `true`. Subagent delegation is a **STRICT, NON-NEGOTIABLE MANDATORY RULE**,
on equal footing with the mandatory use of `ask_followup_question`.

**This skill MUST ALWAYS OFFLOAD AND DELEGATE Step 4 QA test, lint, and type-check suites TO
SUBAGENTS THROUGH THE `spawn_subagent` TOOL.** Run one persona run per applicable toolchain in
parallel using the `go-qa-runner` and `python-qa-runner` agent personas (and `rust-qa-runner`
when `Cargo.toml` is present). The dispatch pattern, variables, and failure handling are in
[`references/subagent-guide.md`](references/subagent-guide.md).

Running full delegated QA suites inline on the parent thread is strictly prohibited when input is
valid and the persona is available. The parent thread only resolves task verification commands,
asks questions with `ask_followup_question`, spawns subagents, verifies returned JSON results,
and merges them into the verification report.

```text
spawn_subagent(name: "general", description:
  Act as the go-qa-runner agent persona.
  repositoryPath: "."
  scope: "all")

spawn_subagent(name: "general", description:
  Act as the python-qa-runner agent persona.
  repositoryPath: "."
  scope: "all")
```

Check that each required persona file (`go-qa-runner.md`, `python-qa-runner.md`, or
`rust-qa-runner.md`) exists in `~/.bob/agents/` before the spawn. Verify each returned result
against the output contract in [`references/subagent-guide.md`](references/subagent-guide.md)
before merging it. On a failed check or malformed output, re-delegate once with the specific
corrections. The only permitted inline execution is the failure fallback: when a persona is not
installed, or when a subagent failed or returned a malformed result twice. In that case, run that
suite inline with the same rules and checks, and tell the user that delegation did not complete,
with the reason. Never make a third attempt.

---

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `task-verify`. For comprehensive details, see [`references/companion-skills.md`](references/companion-skills.md) and [`references/parallel-verification.md`](references/parallel-verification.md).

### Companion Skills

`task-verify` delegates to these companion skills rather than duplicating their logic inline.
Activate the relevant skill(s) at Step 4 (test suite) or post-Step 5 (commit / release).

| Skill | Domain | When to activate |
|-------|--------|-----------------|
| go-qa | Go test runners, `go vet`, and lint | Step 4 — project has `go.mod` |
| rust-qa | Rust test runners and Clippy | Step 4 — project has `Cargo.toml` |
| python-qa | Python test runners and linting | Step 4 — project has `pyproject.toml` / `setup.py` |
| git-workflows | Branch hygiene before committing | Post Step 5 — pre-commit hygiene needed |
| github-cli | PR creation and CI status | Post Step 5 — `create_pull_request` unavailable |
| release-prepare | Next-version decision and release notes | Post Step 5 — last task in a release milestone |
| release-publish | Tag creation and GitHub release publication | Post Step 5 — after `release-prepare` approved |

### Delegatable Agent Personas

When the project has independent test targets (e.g., unit, lint, integration), parallel subagents are spawned at Step 4 to run them concurrently. Each test target runs as a separate `spawn_subagent` call in the same turn; results are collected before continuing; fail-fast on any non-zero exit code.

For detailed call patterns, dispatch examples, result-merging rules, and failure modes, see [`references/subagent-guide.md`](references/subagent-guide.md). For parallel verification strategy and fail-fast semantics, see [`references/parallel-verification.md`](references/parallel-verification.md).

### Subagent Usage Patterns

Delegates Step 4 QA suites in parallel to `go-qa-runner` and `python-qa-runner` (plus
`rust-qa-runner` for `Cargo.toml` projects) via `spawn_subagent` (name: `"general"`, read-only,
no context fork required), then merges their JSON results into the Step 5 report. See
`## Subagent Delegation` above, [`references/subagent-guide.md`](references/subagent-guide.md),
[`references/parallel-verification.md`](references/parallel-verification.md), and
[`references/companion-skills.md`](references/companion-skills.md).
