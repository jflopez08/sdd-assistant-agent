# Subagent Guide — `task-verify`

Full dispatch patterns, result-merging rules, and failure modes for parallel QA runner subagents used in Step 4 of the `task-verify` workflow.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`qa-runner-go`](#qa-runner-go)
- [`qa-runner-python`](#qa-runner-python)
- [`qa-runner-rust`](#qa-runner-rust)
- [Merging results](#merging-results)
- [Fail-fast vs collect-all](#fail-fast-vs-collect-all)
- [Failure modes](#failure-modes)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `qa-runner-go` | Headless Go QA runner | Execute-only (read-only on source) | Run Go test and `go vet` checks in parallel at Step 4 for `go.mod` projects |
| `qa-runner-python` | Headless Python QA runner | Execute-only (read-only on source) | Run `pytest`, `ruff`, and `mypy` checks in parallel at Step 4 for Python projects |
| `qa-runner-rust` | Headless Rust QA runner | Execute-only (read-only on source) | Run `cargo test`, `clippy`, and `fmt --check` in parallel at Step 4 for `Cargo.toml` projects |

---

## Required opener format

The first non-blank line of every `spawn_subagent` `description` block must be exactly one of:

```text
**Act as the <persona-name> agent persona.**
Act as the <persona-name> agent persona.
```

- `<persona-name>` is lowercase letters, digits, and hyphens, starting with a letter
  (regex fragment: `[a-z][a-z0-9-]+`).
- The sentence ends with a period; nothing else may share the line.
- The named persona must exist as a persona definition file in the `agent_personas` directory.

---

## Validation

Two scripts enforce the opener rules. Run both before committing changes to this guide.

| Script | What it checks |
|--------|----------------|
| `scripts/validate-skill.sh` (check 10) | Every `description` block in the skill's `references/subagent-guide.md` starts with the canonical opener and names an existing persona |
| `scripts/ci-validate-openers.sh` | The same opener rule, swept across every `subagent-guide.md` under `skills/` (used in CI) |

A guide whose body is only the line `Not applicable` is skipped by both scripts.

```bash
./scripts/validate-skill.sh skills/task-verify
./scripts/ci-validate-openers.sh
```

---

## `qa-runner-go`

Runs Go quality checks headlessly as the Go lane during Step 4 parallel verification. Spawn all applicable runners in the **same turn** (parallel, not sequential). See [`parallel-verification.md`](parallel-verification.md) for the full decision guide (do not parallelize when suites share a database, port, or output directory, or when one suite depends on state produced by another).

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when running Step 4 QA test and lint checks for a project containing `go.mod`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
// Go project — spawn unit and lint in parallel
spawn_subagent({
  name: "general",
  description: `
    **Act as the qa-runner-go agent persona.**

    Run Go quality checks in the repository at: ${repositoryPath}
    Scope: all

    Run go test ./... -race -count=1 and go vet ./...
    Return a JSON result with persona, scope, test_result, lint_result, coverage, blocking_issues, and summary.
    Do NOT modify any source file. Do NOT run git commands.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `repositoryPath` | Workspace root (e.g. `.` or absolute path) |

Scope is always `"all"` unless the task's Verification block specifies a narrower check. For the full schema, see [`../go-qa/references/subagent-guide.md`](../go-qa/references/subagent-guide.md).

---

## `qa-runner-python`

Runs Python quality checks headlessly as the Python lane during Step 4 parallel verification. Spawn alongside other applicable runners in the **same turn**.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when running Step 4 QA test, lint, and type checks for a project containing `pyproject.toml`, `setup.py`, or `setup.cfg`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
// Python project — spawn alongside qa-runner-go in the same turn
spawn_subagent({
  name: "general",
  description: `
    **Act as the qa-runner-python agent persona.**

    Run Python quality checks in the repository at: ${repositoryPath}
    Scope: all

    Run pytest --tb=short -q, ruff check ., and mypy src/
    Return a JSON result with persona, scope, test_result, lint_result, type_result, coverage, blocking_issues, and summary.
    Do NOT modify any source file. Do NOT run git commands.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `repositoryPath` | Workspace root (e.g. `.` or absolute path) |

Scope is always `"all"` unless the task's Verification block specifies a narrower check. For the full schema, see [`../python-qa/references/subagent-guide.md`](../python-qa/references/subagent-guide.md).

---

## `qa-runner-rust`

Runs Rust quality checks headlessly as the Rust lane during Step 4 parallel verification. Spawn alongside other applicable runners in the **same turn**.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when running Step 4 QA test, clippy, and format checks for a project containing `Cargo.toml`. Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
// Rust project — spawn alongside other applicable runners in the same turn
spawn_subagent({
  name: "general",
  description: `
    **Act as the qa-runner-rust agent persona.**

    Run Rust quality checks in the repository at: ${repositoryPath}
    Scope: all

    Run cargo test --all-features, cargo clippy --all-targets --all-features -- -D warnings, and cargo fmt --all -- --check
    Return a JSON result with persona, scope, test_result, clippy_result, fmt_result, coverage, unsafe_usage, blocking_issues, and summary.
    Do NOT modify any source file. Do NOT run git commands.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `repositoryPath` | Workspace root (e.g. `.` or absolute path) |

Scope is always `"all"` unless the task's Verification block specifies a narrower check. For the full schema, see [`../rust-qa/references/subagent-guide.md`](../rust-qa/references/subagent-guide.md).

---

## Merging results

After all subagents return, merge their results into one report:

1. Collect JSON results from each runner.
2. Map each runner's fields to a row in the verification summary table.
3. Overall result is **PASS** only when every required runner returns PASS on every relevant check.
4. Report `NOT_RUN` and `BLOCKED` separately — they are not passes.

Example merged summary:

```text
Parallel verification result
- Go / unit: PASS (go test ./...)
- Go / lint: FAIL (go vet ./...; 2 findings)
- Python / unit: PASS (pytest; 18 passed)
- Python / lint: NOT RUN (ruff unavailable)
Overall: FAIL — 1 suite failed, 1 suite was not run
```

---

## Fail-fast vs collect-all

| Policy | Use when |
|--------|----------|
| **Fail-fast** | A prerequisite failure makes other suites invalid, or task explicitly requires it |
| **Collect all** | Suites are isolated read-only checks (preferred for unit + lint + type) |

See [`parallel-verification.md`](parallel-verification.md) for the complete fail-fast semantics guide.

---

## Failure modes

| Failure | Recovery |
|---------|----------|
| Any runner returns `"FAIL"` | Fix the reported issues; re-spawn only that runner to confirm |
| Any runner returns `"BLOCKED"` | Resolve the blocking issue (missing tool, missing env); re-spawn |
| Subagent returns no JSON | Runner failed to start; run the check inline and report |
| All runners pass but task verification fails | Task-specific Verification commands failed — fix those separately |
