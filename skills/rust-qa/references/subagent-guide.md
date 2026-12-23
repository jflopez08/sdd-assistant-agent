# Subagent Guide — `rust-qa`

Full call pattern, scope table, output schema, and failure modes for the `qa-runner-rust` persona. Orchestrating skills (such as `task-verify`) and `rust-qa` spawn this persona to run Rust quality checks headlessly in parallel with other toolchain runners.

---

## Contents

- [Persona inventory](#persona-inventory)
- [Required opener format](#required-opener-format)
- [Validation](#validation)
- [`qa-runner-rust`](#qa-runner-rust)

---

## Persona inventory

Personas are referenced **by name only**.

| Persona | Role | Access | Typical use |
|---------|------|--------|-------------|
| `qa-runner-rust` | Headless Rust QA runner | Execute-only (read-only on source) | Run `cargo test`, `cargo clippy`, and `cargo fmt --check` and return a structured JSON report |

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
./scripts/validate-skill.sh skills/rust-qa
./scripts/ci-validate-openers.sh
```

---

## `qa-runner-rust`

Runs Rust unit tests, Clippy lints, and formatting checks headlessly against a Cargo workspace and returns a structured JSON QA report without modifying source files.

### When to Spawn

Delegation is mandatory: ALWAYS spawn this persona through `spawn_subagent` when running Rust test, clippy, or format checks for a repository containing `Cargo.toml` (including Step 4 of `task-verify` or any orchestrating skill's QA step). Do not do this work inline on the parent thread. Inline execution is permitted only as the failure fallback: the persona is not installed, or the subagent failed or returned a malformed result twice. In that case, report the failure and its reason to the user. Never make a third attempt.

### Call Pattern

```javascript
spawn_subagent({
  name: "general",
  description: `
    **Act as the qa-runner-rust agent persona.**

    Run Rust quality checks in the repository at: ${repositoryPath}
    Scope: ${scope}

    Scope definitions:
    - "unit"    — Run: cargo test --all-features
    - "clippy"  — Run: cargo clippy --all-targets --all-features -- -D warnings
    - "fmt"     — Run: cargo fmt --all -- --check
    - "all"     — Run unit + clippy + fmt in sequence

    For each command:
    1. Report the exact command executed.
    2. Report the exit code.
    3. On failure, include the first 30 lines of stderr/stdout.
    4. On success, report the number of tests run.

    Return a JSON object exactly matching this schema:
    {
      "persona":         "qa-runner-rust",
      "scope":           "${scope}",
      "test_result":     "PASS | FAIL | NOT_RUN",
      "clippy_result":   "PASS | FAIL | NOT_RUN",
      "fmt_result":      "PASS | FAIL | NOT_RUN",
      "coverage":        "<coverage percentage or null>",
      "unsafe_usage":    "<number of unsafe blocks or null>",
      "blocking_issues": [],
      "summary":         "<one-line summary>"
    }

    Constraints:
    - Do NOT modify any source file.
    - Do NOT run git commands.
    - If cargo is not installed, set all results to "NOT_RUN" and populate blocking_issues.
  `
})
```

### Variables to Populate Before Calling

| Variable | Source |
|----------|--------|
| `repositoryPath` | Workspace root (e.g. `.` or absolute path) |
| `scope` | One of: `"unit"`, `"clippy"`, `"fmt"`, `"all"` |

### Expected Output Schema

| Field | Meaning |
|-------|---------|
| `persona` | Always `"qa-runner-rust"` |
| `scope` | The scope value passed in |
| `test_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `clippy_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `fmt_result` | `"PASS"`, `"FAIL"`, or `"NOT_RUN"` |
| `coverage` | Coverage percentage string or `null` if not reported |
| `unsafe_usage` | Count of `unsafe` blocks found, or `null` if not checked |
| `blocking_issues` | Array of strings describing anything that prevented a check from running |
| `summary` | Human-readable one-line outcome |

### Failure Modes

| Failure | Recovery |
|---------|----------|
| `test_result: "FAIL"` | Fix reported test failures; re-spawn with scope `"unit"` to confirm |
| `clippy_result: "FAIL"` | Fix reported Clippy lints; re-spawn with scope `"clippy"` to confirm |
| `fmt_result: "FAIL"` | Run `cargo fmt --all` to apply formatting; re-spawn with scope `"fmt"` to confirm |
| Non-zero exit on any command | Check `blocking_issues`; do not proceed to commit |
