# Parallel Verification

Reference strategy for running independent verification suites concurrently while preserving
reliable results and clear failure reporting.

## Contents

- [Decide What Can Run in Parallel](#decide-what-can-run-in-parallel)
- [Execute Language-Specific QA Suites](#execute-language-specific-qa-suites)
- [Collect and Merge Results](#collect-and-merge-results)
- [Fail-Fast Semantics](#fail-fast-semantics)
- [Surface Partial Failures](#surface-partial-failures)

## Decide What Can Run in Parallel

Parallelize checks when each suite is independent and does not mutate shared state. Typical safe
pairs include:

- Unit tests and static analysis (for example, `go test ./...` alongside `go vet ./...`,
  `cargo test` alongside `cargo clippy`, or `pytest` alongside `ruff check .`).
- Tests for separate packages or workspaces that use isolated temporary directories.
- Language-specific suites in a polyglot repository when they use separate dependency caches,
  output directories, and fixtures.

Do not parallelize suites that contend for a shared resource. Run them sequentially when they:

- Bind the same port, use the same database, or depend on a shared external service.
- Write to the same fixture, generated file, coverage database, or cache without isolation.
- Require one suite to build, seed, migrate, or otherwise prepare state for another.
- Share a process-wide lock or have documented order-dependent setup.

When uncertain, run the suites sequentially. A small loss in runtime is preferable to flaky or
misleading verification.

## Execute Language-Specific QA Suites

After identifying the project toolchain, run language-specific checks inline using the matching
QA commands and guidance:

- **Go (`go.mod`):** follow `qa-go` (`go test ./...`, `go vet ./...`, `golangci-lint run`,
  `gofmt -l .`) and record test, lint, coverage, and blocking-issue results.
- **Rust (`Cargo.toml`):** follow `qa-rust` (`cargo test`, `cargo clippy --all-targets -- -D warnings`,
  `cargo fmt -- --check`) and record test, Clippy, formatting, coverage, unsafe-usage, and
  blocking-issue results.
- **Python (`pyproject.toml` / `setup.py`):** follow `qa-python` (`pytest`, `ruff check .`,
  `ruff format --check .`, `mypy`/`pyright`) and record test, Ruff, type, formatting, coverage,
  and blocking-issue results.

Run each applicable toolchain suite against the repository root without modifying source files;
a non-zero check result is a QA finding, while a missing input or unavailable tool is a blocking
issue.

## Collect and Merge Results

Each suite run records a structured result containing at least:

- The suite or toolchain name and scope.
- The command(s) executed.
- Exit status for each command.
- A concise stdout/stderr summary.
- Blocking issues, if the suite could not run.

The verification run collects results for all scheduled suites unless fail-fast policy applies. Merge results into
one report grouped by toolchain, preserving each suite's pass/fail status and its blocking issues.
Do not replace a failure with a later success or collapse distinct failures into one generic message.

Use a compact summary such as:

```text
Parallel verification result
- Go / unit: PASS (go test ./...)
- Go / lint: FAIL (go vet ./...; 2 findings)
- Python / unit: PASS (pytest; 18 passed)
- Python / lint: NOT RUN (ruff unavailable)
Overall: FAIL — 1 suite failed, 1 suite was not run
```

The final overall result is PASS only when every required suite passes and no blocking issue exists.

## Fail-Fast Semantics

Choose the policy before dispatching based on the suites and their side effects:

### Fail fast

Stop running remaining suites on the first failure when:

- The task explicitly requires fail-fast behavior.
- A prerequisite or environment failure makes remaining suites invalid.
- Continuing could corrupt shared state, waste significant resources, or produce unsafe results.

Record which suites were skipped and why. Skipped suites do not count as a pass; mark them as
`CANCELLED` or `NOT RUN` in the merged report.

### Collect all results

Run all scheduled suites to completion when:

- Suites are isolated and their independent results help diagnose the change.
- Failures do not affect the validity of other suites.
- The project or task asks for a complete verification picture.

Prefer collecting all results for parallel, read-only unit, lint, and type checks. If one suite fails,
continue collecting the other results, then report the overall failure and every individual outcome.

## Surface Partial Failures

Always distinguish `PASS`, `FAIL`, `BLOCKED`, `CANCELLED`, and `NOT RUN`. A partial failure is not a
successful verification run. The verification report should:

1. List every suite and its status, including suites that passed.
2. Identify the first failure and all additional failures or blocking issues.
3. Explain whether any suites were cancelled and why.
4. Provide the command or next action needed to resolve each failure.
5. State the overall status explicitly.

Example:

```text
Overall: FAIL
- Go / unit: PASS
- Go / lint: PASS
- Rust / unit: FAIL — 3 tests failed; rerun `cargo test`
- Python / lint: BLOCKED — `ruff` is not installed
Next actions: fix the Rust failures and install/configure Ruff, then rerun all required suites.
```

Never report `PASS` when a required suite is failed, blocked, cancelled, or not run. Preserve the
raw command and useful output excerpt so the user can reproduce the result.
