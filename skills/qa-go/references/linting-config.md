# Go Linting Configuration Reference

Full annotated `.golangci.yml` reference covering linter selection, per-linter settings,
severity levels, and rationale. This file supplements [`../SKILL.md`](../SKILL.md) — the
skill keeps the decision logic; this file holds the authoritative configuration examples.

---

## Contents

- [1. `.golangci.yml` Structure](#1-golangciyml-structure)
- [2. Annotated Full Configuration](#2-annotated-full-configuration)
- [3. Linter Quick-Reference](#3-linter-quick-reference)
- [4. Running golangci-lint](#4-running-golangci-lint)
- [5. CI Integration](#5-ci-integration)
- [6. Suppressing False Positives](#6-suppressing-false-positives)
- [7. Adding a New Linter](#7-adding-a-new-linter)

---

## 1. `.golangci.yml` Structure

A `.golangci.yml` file lives at the repository root. It is picked up automatically when you
run `golangci-lint run`. The top-level sections are:

| Section | Purpose |
|---------|---------|
| `run` | Timeout, Go version, build tags, modules mode |
| `linters` | Enable / disable specific linters |
| `linters-settings` | Per-linter tuning |
| `issues` | Path exclusions, per-linter severity overrides, deduplication |
| `output` | Report format (text, json, github-actions, …) |

---

## 2. Annotated Full Configuration

```yaml
# .golangci.yml
# Place this file at the repository root.
# Run: golangci-lint run ./...

run:
  # Hard deadline for the entire lint run.
  # Increase for large monorepos; 5m is a safe default.
  timeout: 5m

  # Minimum Go version that golangci-lint will target.
  # Must match your go.mod `go` directive.
  go: "1.22"

  # By default golangci-lint uses module-aware mode automatically.
  # Explicit setting removes ambiguity in scripts.
  modules-download-mode: readonly

  # Allow running on vendored dependencies.
  # Set to true if your project vendors with `go mod vendor`.
  allow-parallel-runners: false

# ─────────────────────────────────────────────
# Linter selection
# ─────────────────────────────────────────────
linters:
  # Disable the default set so you have full, explicit control.
  disable-all: true

  enable:
    # ── Correctness ────────────────────────────────────────────────────────────
    - errcheck      # Catches unhandled errors. Critical for production code.
    - gosimple      # Suggests simpler Go constructs (e.g. s += x → strings.Builder).
    - govet         # Runs `go vet`: catches shadowed variables, misaligned structs, etc.
    - ineffassign   # Flags assignments whose value is never used.
    - staticcheck   # SA* checks: misuse of sync.Mutex, broken format strings, unreachable code.
    - unused        # Reports unexported identifiers (types, funcs, consts) that are never used.

    # ── Style & Readability ────────────────────────────────────────────────────
    - gofmt         # Enforces canonical gofmt formatting. Zero tolerance — CI should fail on diff.
    - goimports     # Superset of gofmt: also groups and sorts imports.
    - godot         # Requires comments to end with a period. Keeps doc comments uniform.
    - misspell      # Detects common English spelling mistakes in identifiers and comments.
    - whitespace    # Flags unnecessary blank lines at the start/end of functions.

    # ── Complexity & Maintainability ──────────────────────────────────────────
    - cyclop        # Cyclomatic complexity per function. Default threshold: 10.
    - funlen        # Maximum function length (lines + statements). Encourages decomposition.
    - gocognit      # Cognitive complexity — harder to game than cyclomatic; catches deeply nested logic.
    - nestif        # Maximum nesting depth of if-else chains.

    # ── Security ──────────────────────────────────────────────────────────────
    - gosec         # G-series checks: hardcoded credentials, unsafe cipher modes, SQL injection risk.

    # ── Performance ───────────────────────────────────────────────────────────
    - prealloc      # Suggests pre-allocating slices with `make([]T, 0, n)` where size is known.

    # ── Error handling ────────────────────────────────────────────────────────
    - wrapcheck     # Ensures errors from external packages are wrapped with %w / errors.As context.

    # ── Testing ───────────────────────────────────────────────────────────────
    - testifylint   # Enforces correct use of testify assertions (e.g. assert.NoError vs assert.Nil).

# ─────────────────────────────────────────────
# Per-linter settings
# ─────────────────────────────────────────────
linters-settings:

  errcheck:
    # Report when the return value of a function call is assigned to `_`.
    # Prevents silently discarding errors from fmt.Fprintf, io.WriteCloser, etc.
    check-blank: true
    # Also check type-assertion results: `v, _ := x.(T)` — risky in production paths.
    check-type-assertions: true

  govet:
    # Enable all optional govet analysers, including shadow detection.
    enable-all: true
    # Shadow detection catches variables that silently shadow outer-scope names.
    # This is a common source of bugs in err-handling blocks.
    settings:
      shadow:
        strict: true

  staticcheck:
    # Target the same Go version as `run.go` above.
    go: "1.22"
    # "all" enables every SA*, S*, QF*, ST* check.
    # Drop individual checks under `issues.exclude-rules` if they are too noisy.
    checks: ["all"]

  cyclop:
    # Functions above complexity 10 are hard to test exhaustively.
    # Increase to 15 temporarily when refactoring legacy code.
    max-complexity: 10
    # Skip auto-generated files (e.g. protobuf stubs, mock files).
    skip-tests: false

  funlen:
    # Lines-of-code limit per function body (excluding blank lines and comments).
    lines: 80
    # Statement limit is usually the tighter constraint for Go.
    statements: 50

  gocognit:
    # Cognitive complexity above 15 is associated with high defect rates in studies.
    min-complexity: 15

  nestif:
    # More than 4 levels of nesting hurts readability significantly.
    min-complexity: 4

  gosec:
    # Exclude low-signal rules to keep the noise low.
    # G104: errors unhandled — already covered by errcheck.
    # G304: file path provided as taint input — too broad for internal tools.
    excludes:
      - G104
      - G304
    # Report confidence levels: low, medium, high.
    # Only report high-confidence findings on first introduction.
    confidence: medium

  misspell:
    locale: US

  wrapcheck:
    # List packages whose errors must be wrapped when bubbled up.
    # Add your own internal packages here to enforce consistent error context.
    ignoreSigs:
      - .Errorf(
      - errors.New(
      - errors.Unwrap(
      - .Wrap(
      - .Wrapf(

  testifylint:
    # Enforce the "expected, actual" argument order in all assertion calls.
    enable-all: true

  prealloc:
    # Only flag for-range loops, not simple for loops (less false positives).
    for-loops: true
    # Ignore range loops that iterate over channels.
    range-loops: true

# ─────────────────────────────────────────────
# Issue filtering & exclusions
# ─────────────────────────────────────────────
issues:
  # Maximum issues reported per linter. 0 = unlimited.
  max-issues-per-linter: 0
  # Maximum issues per source line. 0 = unlimited.
  max-same-issues: 0

  # Exclude generated files from all linters.
  exclude-dirs:
    - vendor
    - third_party
    - .bob

  exclude-files:
    - ".*\\.pb\\.go$"       # protobuf generated code
    - ".*\\_mock\\.go$"     # auto-generated mocks
    - ".*\\_gen\\.go$"      # any other generated file

  exclude-rules:
    # Test files: relax errcheck and wrapcheck — test helpers often
    # discard errors intentionally (e.g. defer f.Close()).
    - path: "_test\\.go"
      linters:
        - errcheck
        - wrapcheck
        - funlen    # test functions can be long (table-driven cases)

    # Main packages: wrapcheck is less meaningful for top-level entry points.
    - path: "cmd/"
      linters:
        - wrapcheck

    # Silence a specific staticcheck warning that is too noisy for generated
    # code that cannot be changed.
    # SA1019 = deprecated API usage.
    - linters:
        - staticcheck
      text: "SA1019:"
      path: "internal/legacy/"

output:
  # "colored-line-number" for local development.
  # Use "github-actions" in CI to get inline PR annotations.
  format: colored-line-number

  # Print the linter name beside each issue. Useful when learning new linters.
  print-linter-name: true

  # Sort output by file path → line number for reproducible diffs.
  sort-results: true
```

---

## 3. Linter Quick-Reference

| Linter | Category | Why it matters |
|--------|----------|----------------|
| `errcheck` | Correctness | Unhandled errors are the single most common class of Go bugs. Mandatory in all production code. |
| `govet` | Correctness | Catches structural problems (`go vet` equivalent). Always enabled. |
| `staticcheck` | Correctness | Deep static analysis: broken format strings, mutex copies, unreachable code, deprecated APIs. |
| `gosimple` | Correctness | Suggests canonical Go idioms. Reduces maintenance cost. |
| `ineffassign` | Correctness | Assignments whose value is immediately overwritten without being read — usually a logic error. |
| `unused` | Correctness | Dead code at the package level. Reduces binary size and review surface area. |
| `gofmt` | Style | Canonical formatting. Non-negotiable in CI. |
| `goimports` | Style | `gofmt` + grouped, sorted imports following Go conventions. |
| `godot` | Style | Uniform doc comment punctuation. Keeps `godoc` output consistent. |
| `misspell` | Style | Catches typos in identifiers and comments before they become API surface. |
| `whitespace` | Style | Removes unnecessary blank lines at function boundaries. |
| `cyclop` | Complexity | Cyclomatic complexity > 10 strongly correlates with defects and untestability. |
| `funlen` | Complexity | Long functions resist refactoring and testing. 80 lines is a reasonable default. |
| `gocognit` | Complexity | Cognitive complexity penalises nesting more than cyclomatic complexity does. Better predictor of review difficulty. |
| `nestif` | Complexity | Deep nesting (> 4 levels) is a code smell. Flatten with early returns or helper functions. |
| `gosec` | Security | G-series checks: hardcoded secrets, weak ciphers, command injection, unsafe filepath operations. |
| `prealloc` | Performance | Pre-allocating slices avoids repeated heap allocations in hot paths. |
| `wrapcheck` | Error handling | Errors from external packages need context (`%w`) to be useful in logs and `errors.As` chains. |
| `testifylint` | Testing | Prevents `assert.True(t, err == nil)` anti-patterns; enforces `assert.NoError(t, err)`. |

---

## 4. Running golangci-lint

```bash
# Lint all packages (recommended default)
golangci-lint run ./...

# Lint a single package
golangci-lint run ./internal/auth/...

# Fix auto-fixable issues (formatting, import order)
golangci-lint run --fix ./...

# Output annotations for GitHub Actions
golangci-lint run --out-format github-actions ./...

# Show which linters are enabled
golangci-lint linters

# Explain a specific linter
golangci-lint help linters | grep -A3 gosec
```

---

## 5. CI Integration

### GitHub Actions

```yaml
# .github/workflows/lint.yml
name: Lint

on:
  pull_request:
  push:
    branches: [main]

jobs:
  golangci-lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-go@v5
        with:
          go-version-file: go.mod
          cache: true

      - uses: golangci/golangci-lint-action@v6
        with:
          version: v1.59.1
          # Only report new issues introduced by the PR.
          only-new-issues: true
          # Output inline PR annotations.
          args: --out-format github-actions
```

### GitLab CI

```yaml
# .gitlab-ci.yml (excerpt)
lint:
  image: golangci/golangci-lint:v1.59.1
  stage: test
  script:
    - golangci-lint run --out-format gitlab ./...
  artifacts:
    reports:
      codequality: gl-code-quality-report.json
```

> **Tip:** Pin the linter version (`v1.59.1`) in CI. Floating `latest` will cause
> unpredictable failures when new linters are added with default-enabled rules.

---

## 6. Suppressing False Positives

Suppress individual issues with an inline `//nolint` comment. Always include the linter name
and a brief justification:

```go
//nolint:gosec // G304: path is validated by the caller before reaching this point
f, err := os.Open(userPath)
```

For entire functions or blocks, scope the suppression to the smallest possible region:

```go
func generateInsecureTokenForTests() string { //nolint:gosec
    // Intentionally weak RNG — used only in unit tests, never in production.
    return fmt.Sprintf("%d", rand.Int()) //nolint:gosec
}
```

Never suppress `errcheck` without a comment explaining why the error is safe to ignore.

---

## 7. Adding a New Linter

1. Search the [golangci-lint linter list](https://golangci-lint.run/usage/linters/) for the
   linter name and confirm it is compatible with your Go version.
2. Add it under `linters.enable` in `.golangci.yml`.
3. Run `golangci-lint run ./...` locally and fix or suppress any new issues.
4. Add per-linter settings under `linters-settings` if defaults are too strict.
5. Update this reference file with a row in the table in §3.
