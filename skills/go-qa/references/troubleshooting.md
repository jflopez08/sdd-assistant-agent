# Troubleshooting — `go-qa`

Common failure modes encountered when running Go testing, static analysis, linting, and
formatting checks through the `go-qa` skill, with diagnostic steps and remediation actions.

---

## Contents

- [Failure Mode 1 — `qa-runner-go` Persona Missing or Subagent Output Malformed](#failure-mode-1--qa-runner-go-persona-missing-or-subagent-output-malformed)
- [Failure Mode 2 — `go.mod` Not Found or Go Toolchain Version Mismatch](#failure-mode-2--gomod-not-found-or-go-toolchain-version-mismatch)
- [Failure Mode 3 — `golangci-lint` Missing or Config Schema Mismatch](#failure-mode-3--golangci-lint-missing-or-config-schema-mismatch)
- [Failure Mode 4 — Race Detector Fails Due to Missing CGo or Flaky Concurrency](#failure-mode-4--race-detector-fails-due-to-missing-cgo-or-flaky-concurrency)
- [Failure Mode 5 — Formatting Drift (`gofmt`) or Stale Coverage Threshold](#failure-mode-5--formatting-drift-gofmt-or-stale-coverage-threshold)
- [See Also](#see-also)

---

## Failure Mode 1 — `qa-runner-go` Persona Missing or Subagent Output Malformed

**Symptom**

Delegation fails because `qa-runner-go.md` is not installed in `~/.bob/agents/`, or the
spawned subagent returns prose instead of the required JSON summary defined in
[`subagent-guide.md`](subagent-guide.md).

**Diagnosis**

1. Check whether the persona definition is installed:
   ```bash
   ls -la "$HOME/.bob/agents/qa-runner-go.md"
   ```
2. Verify the returned payload contains the required fields (`status`, `checks`, `failures`, `summary`) and valid JSON syntax.

**Remediation**

- If the output is malformed on the first attempt, re-delegate **once** with explicit corrections pointing to the missing JSON keys.
- If the persona is missing or the second delegation attempt also fails, fall back to running `go test`, `go vet`, `golangci-lint`, and `gofmt -l` inline with the same read-only rules, and report to the user that delegation did not complete along with the reason.
- Never make a third delegation attempt.

---

## Failure Mode 2 — `go.mod` Not Found or Go Toolchain Version Mismatch

**Symptom**

`go test ./...` or `go vet ./...` exits immediately with `go: go.mod file not found in current directory or any parent directory`
or `go: module requires Go 1.24 (running Go 1.22)`.

**Diagnosis**

1. Confirm the active directory contains `go.mod`:
   ```bash
   find . -maxdepth 3 -name go.mod
   ```
2. Check the installed Go version against the `go` directive in `go.mod`:
   ```bash
   go version
   head -n 10 go.mod
   ```

**Remediation**

- If `go.mod` lives in a subdirectory (monorepo layout), re-run the check with `repositoryPath` set to that module directory.
- If the installed Go version is older than required, ask the user to upgrade Go or switch toolchains before re-running QA.
- If the repository has no `go.mod` at all, stop and confirm the target language before proceeding.

---

## Failure Mode 3 — `golangci-lint` Missing or Config Schema Mismatch

**Symptom**

`golangci-lint run` fails with `command not found`, `cannot parse config`, or `unknown linter`
errors after an upgrade.

**Diagnosis**

1. Check whether `golangci-lint` is installed and verify its version:
   ```bash
   which golangci-lint && golangci-lint --version
   ```
2. Validate the local configuration file, if present:
   ```bash
   ls -la .golangci.yml .golangci.yaml 2>/dev/null
   golangci-lint config verify
   ```

**Remediation**

- If `golangci-lint` is absent, report it as unavailable rather than silently skipping linting, and continue with built-in `go vet ./...` and `gofmt -l .`. Offer installation instructions only after reporting the gap.
- If the config schema mismatches the installed `golangci-lint` version, report the exact validation error and consult [`linting-config.md`](linting-config.md) before proposing config updates.
- Never silence linter failures with blanket `//nolint` directives or `_ =` error discarding without explicit user approval.

---

## Failure Mode 4 — Race Detector Fails Due to Missing CGo or Flaky Concurrency

**Symptom**

`go test ./... -race` fails with `-race requires cgo; enable cgo by setting CGO_ENABLED=1`,
or reports a `WARNING: DATA RACE` stack trace.

**Diagnosis**

1. Check CGo status and compiler availability:
   ```bash
   go env CGO_ENABLED CC
   ```
2. Re-run the failing package deterministically with verbose output to isolate the race:
   ```bash
   go test -race -count=1 -run TestTargetPackage ./pkg/target
   ```

**Remediation**

- If CGo or a C compiler is unavailable in the environment, report that `-race` could not execute and note the exact `go env` output; do not report race checks as passed.
- If a genuine data race is reported, list the conflicting goroutine read/write sites from the trace without modifying production files during read-only QA runs. Ask the user via `ask_followup_question` before fixing code.
- Never pass `-race=false` or add `t.Skip()` to hide a concurrency failure.

---

## Failure Mode 5 — Formatting Drift (`gofmt`) or Stale Coverage Threshold

**Symptom**

`gofmt -l .` prints unformatted file paths, or `go tool cover -func=coverage.out` reports
coverage below the project threshold or fails because `coverage.out` is stale or missing.

**Diagnosis**

1. List unformatted Go files (read-only):
   ```bash
   gofmt -l .
   ```
2. Regenerate and inspect coverage summary:
   ```bash
   go test ./... -coverprofile=coverage.out
   go tool cover -func=coverage.out | tail -n 1
   ```

**Remediation**

- During read-only QA runs, report the unformatted filenames from `gofmt -l .` without running `gofmt -w`. Offer to format only when the user authorizes edits.
- Remove stale `coverage.out` files only if generated during the current check and confirm the workspace stays clean afterward (no untracked coverage artifacts left behind).
- If coverage falls below threshold, list the lowest-covered exported functions and consult [`testing-patterns.md`](testing-patterns.md) when proposing new table-driven tests.

---

## See Also

- [`companion-skills.md`](companion-skills.md) — skills to invoke alongside `go-qa`
- [`subagent-guide.md`](subagent-guide.md) — `qa-runner-go` call pattern, schema, and fallback rules
- [`testing-patterns.md`](testing-patterns.md) — table-driven, golden file, and concurrent Go test patterns
- [`linting-config.md`](linting-config.md) — annotated `.golangci.yml` reference
- [`ci-templates.md`](ci-templates.md) — CI workflow, pre-commit, and Makefile templates
- [`quick-reference-details.md`](quick-reference-details.md) — concise CLI flags and pattern snippets
