---
name: go-qa
description: >-
  Comprehensive Go quality assurance guidance covering testing (go test), linting (golangci-lint),
  type safety, formatting (gofmt/goimports), and code quality. Use when the user asks for test
  creation, linting setup, code quality improvements, or CI/CD quality checks for Go projects.
  Also trigger for phrases like "write a Go test", "set up golangci-lint", "add table-driven
  tests", "run go vet", "add benchmarks", "configure pre-commit hooks for Go", or "Go coverage".
metadata:
  author: "Product Excellence Office"
  version: "1.22.2"
  display_name: Go QA
  short_description: Comprehensive Go QA — go test, golangci-lint, gofmt, table-driven tests, benchmarks, and CI/CD integration.
  iconName: checkmark
  example_prompts:
    - "Write table-driven tests for this Go function"
    - "Set up golangci-lint for my Go project"
    - "How do I add benchmarks to my Go code?"
    - "Configure pre-commit hooks for Go formatting"
    - "Add race detection to my test suite"
  uses_subagents: true
---

Comprehensive Go quality assurance covering testing, linting, type safety, and code quality. Prefer automated tooling and clear standards.

## Companion references

For detailed examples and full config blocks, read these files as needed:

- [`references/testing-patterns.md`](references/testing-patterns.md) — table-driven tests, golden files, async/concurrent patterns, testify, benchmarks
- [`references/linting-config.md`](references/linting-config.md) — full `.golangci.yml` with all linter entries explained
- [`references/ci-templates.md`](references/ci-templates.md) — GitHub Actions, GitLab CI, pre-commit, and Makefile templates

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| **YOU MUST ALWAYS OFFLOAD AND DELEGATE running Go test, vet, lint, and format checks TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL, using the `go-qa-runner` agent persona, as a NON-NEGOTIABLE requirement.** | **NEVER run full Go QA suites inline on the parent thread when input is valid and the persona is available. Never bypass `spawn_subagent`.** |
| Never weaken, skip, or delete existing tests or disable linters without explicit user approval. | Do not remove assertions, add `t.Skip()` to mask failures, or silence errors with `_ =`. |
| Never modify source files or run git commands during read-only QA verification runs. | Do not mutate production code or stage/commit files while running checks. |

## Use When

Use this skill when the user:
- asks for test creation, coverage improvements, or TDD
- mentions go test, unit tests, integration tests, or test suites
- needs help with benchmarking or performance testing
- wants linting setup or code quality improvements (golangci-lint)
- requests code formatting guidance (gofmt, goimports)
- needs CI/CD quality check configuration
- requests help with test fixtures, mocking, or table-driven tests
- needs race condition detection

## Do Not Use When

- Python or Rust quality assurance — use `python-qa` or `rust-qa`.
- Full task verification orchestration across toolchains — use `task-verify`.

## Routed From

| Upstream | Why it routes here |
|----------|--------------------|
| task-verify | Step 4 Go test, vet, and lint verification |
| task-implement | Writing Go tests or running QA checks during implementation |
| task-merge | Re-running Go tests during Phase 2 code review |
| User request | Direct Go testing, linting, or CI QA setup |

## Operating Assumptions

- The target project contains a `go.mod` file and a working Go toolchain (`go`).
- Optional linters/formatters (`golangci-lint`, `goimports`) are installed when invoked.
- Read-only QA runs do not modify production files or execute Git commands.

## Quality assurance tools

| Tool | Purpose | Built-in |
|------|---------|----------|
| `go test` | Testing, benchmarking, examples | Yes |
| `go vet` | Static analysis — suspicious constructs | Yes |
| `gofmt` / `goimports` | Formatting and import management | Yes / No |
| **golangci-lint** | Multi-linter aggregator, unified config | No |

## Testing with go test

### File structure

```text
project/
├── main.go
├── main_test.go
├── pkg/
│   ├── module/
│   │   ├── module.go
│   │   └── module_test.go
│   └── integration/
│       └── integration_test.go
└── testdata/
    ├── sample.json
    └── test_data.csv
```

### Naming

- test files: `*_test.go` (same package or `_test` package)
- test functions: `Test<FunctionName>_<Scenario>_<ExpectedResult>`
- benchmark functions: `Benchmark<FunctionName>`
- example functions: `Example<FunctionName>`

### Table-driven tests

Preferred pattern — reduces duplication, makes cases self-documenting:

```go
func TestDouble(t *testing.T) {
    tests := []struct {
        name     string
        input    int
        expected int
    }{
        {"positive", 1, 2},
        {"zero", 0, 0},
        {"negative", -1, -2},
    }

    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            result := Double(tt.input)
            if result != tt.expected {
                t.Errorf("Double(%d) = %d; want %d", tt.input, result, tt.expected)
            }
        })
    }
}
```

### Error testing

```go
func TestProcessData_InvalidInput_ReturnsError(t *testing.T) {
    _, err := ProcessData(nil)
    if err == nil {
        t.Error("expected error for nil input; got nil")
    }
    if !errors.Is(err, ErrInvalidInput) {
        t.Errorf("expected ErrInvalidInput; got %v", err)
    }
}
```

### Mocking with interfaces

Prefer dependency injection over global state:

```go
type DataStore interface {
    Get(key string) (string, error)
    Set(key, value string) error
}

type MockDataStore struct {
    GetFunc func(key string) (string, error)
    SetFunc func(key, value string) error
}

func (m *MockDataStore) Get(key string) (string, error) { return m.GetFunc(key) }
func (m *MockDataStore) Set(key, value string) error    { return m.SetFunc(key, value) }

func TestService_WithMock(t *testing.T) {
    mock := &MockDataStore{
        GetFunc: func(key string) (string, error) { return "test-value", nil },
    }
    service := NewService(mock)
    result, err := service.Fetch("test-key")
    if err != nil {
        t.Fatalf("unexpected error: %v", err)
    }
    if result != "test-value" {
        t.Errorf("got %s; want test-value", result)
    }
}
```

### Testing with testify (optional)

```go
func TestWithTestify(t *testing.T) {
    result := Calculate(5, 3)
    assert.Equal(t, 8, result, "calculation should be correct")
    require.NotNil(t, result, "result should not be nil")
}
```

> For golden file tests, concurrent tests, and context-aware tests see [`references/testing-patterns.md`](references/testing-patterns.md).

## Project-type patterns

### Data-processing tools

Cover: happy path, empty/nil input, malformed input, boundary values, file I/O, CLI argument parsing, transformation correctness, concurrent access.

### CLI tools

Test via `os/exec` or framework helpers. Verify exit codes (0 / non-zero), stdout/stderr content, required arguments, invalid input, help text.

### HTTP handlers and APIs

```go
func TestHandler(t *testing.T) {
    req := httptest.NewRequest("GET", "/api/users", nil)
    w := httptest.NewRecorder()
    NewUserHandler().ServeHTTP(w, req)
    if w.Code != http.StatusOK {
        t.Errorf("got status %d; want %d", w.Code, http.StatusOK)
    }
}
```

Cover: 200/201, 400/404/500, request validation, auth, middleware, response schema, concurrent requests.

### External systems

Mock network, database, and external service boundaries using interfaces unless the user explicitly needs integration coverage.

## Test execution commands

```bash
# Run all tests
go test ./...

# Verbose output
go test ./... -v

# Coverage report
go test ./... -coverprofile=coverage.out
go tool cover -html=coverage.out

# Race detector (always add for concurrent code)
go test ./... -race

# Benchmarks
go test ./... -bench=. -benchmem

# Run specific test by name
go test ./... -run TestCalculate -v

# Fail fast
go test ./... -failfast

# Short mode (skip long tests)
go test ./... -short

# Timeout
go test ./... -timeout 30s
```

## Benchmarking

```go
func BenchmarkCalculateSum(b *testing.B) {
    input := []int{1, 2, 3, 4, 5}
    b.ResetTimer()
    for i := 0; i < b.N; i++ {
        CalculateSum(input)
    }
}
```

> For table-driven benchmarks and setup patterns see [`references/testing-patterns.md`](references/testing-patterns.md).

## Coverage checklist

- public functions covered
- happy paths and edge cases covered
- error handling tested
- repeated setup extracted into helper functions
- mocks/interfaces used for external dependencies
- tests independent and order-safe
- table-driven tests used where they reduce duplication
- race conditions tested with `-race`
- benchmarks for performance-critical code

## Linting with golangci-lint

### Minimal config

Create `.golangci.yml` at the project root. A concise starting config:

```yaml
run:
  timeout: 5m
  tests: true

linters:
  enable:
    - errcheck
    - gosimple
    - govet
    - ineffassign
    - staticcheck
    - unused
    - gofmt
    - goimports
    - misspell
    - revive
    - gosec

issues:
  exclude-rules:
    - path: _test\.go
      linters: [dupl, gosec, gocritic]
  max-issues-per-linter: 0
  max-same-issues: 0
```

> For the full annotated config with all linter options and rationale see [`references/linting-config.md`](references/linting-config.md).

### Key linters

| Linter | Catches |
|--------|---------|
| **errcheck** | unchecked error returns |
| **gosimple** | code simplification opportunities |
| **govet** | suspicious constructs |
| **ineffassign** | ineffectual assignments |
| **staticcheck** | comprehensive static analysis |
| **unused** | unused constants, variables, functions |
| `gofmt` / `goimports` | formatting and import issues |
| **gosec** | security vulnerabilities |
| **gocritic** | extensive diagnostics |
| **revive** | fast configurable linter (golint replacement) |

### Commands

```bash
golangci-lint run                              # all linters
golangci-lint run --fix                        # with auto-fix
golangci-lint run --enable=errcheck,gosimple   # specific linters
golangci-lint run ./pkg/...                    # specific path
```

## Static analysis with go vet

```bash
go vet ./...            # all checks
go vet -printf ./...    # printf format strings only
```

Detects: unreachable code, incorrect struct tags, misuse of sync/atomic, incorrect printf format strings, shadowed variables, nil pointer dereferences.

## Code formatting

```bash
# gofmt
gofmt -w .          # format in place
gofmt -l .          # list unformatted files
gofmt -s -w .       # simplify + format

# goimports (manages imports too)
goimports -w .
goimports -l .

# gofumpt (stricter)
go install mvdan.cc/gofumpt@latest
gofumpt -w .
```

## Quality checklist

Before committing:
- [ ] `go test ./...` passes
- [ ] `go test ./... -race` passes
- [ ] `golangci-lint run` clean
- [ ] `gofmt -l .` returns nothing
- [ ] `go vet ./...` clean
- [ ] Coverage meets threshold (typically 80%+)
- [ ] No security issues (`gosec ./...`)

## Common testing packages

- `testing` — standard library
- `net/http/httptest` — HTTP testing utilities
- `github.com/stretchr/testify` — assertions and mocking
- `github.com/golang/mock` — mock generation
- `github.com/DATA-DOG/go-sqlmock` — SQL mock driver
- `github.com/jarcoal/httpmock` — HTTP mock library

## Recommendation pattern

### Generating tests

1. Analyze the code to identify public behavior and failure modes
2. Choose scope (unit vs integration)
3. Create table-driven tests for multiple scenarios
4. Write the smallest useful happy-path tests first
5. Add edge-case and error-path coverage
6. Use interfaces for external dependencies
7. Ensure tests are independent and order-safe
8. Add benchmarks for performance-critical code
9. Include commands to run and verify the tests

### Setting up QA for a project

1. `go test` — built-in, no dependencies
2. `gofmt` + `goimports` — standard formatters
3. `go vet` — basic static analysis
4. `golangci-lint` — comprehensive linting
5. Pre-commit hooks for automatic checks
6. CI/CD pipeline with all quality checks
7. Race detector (`-race`) for concurrent code
8. Benchmarks for performance-critical paths

> For CI/CD YAML, pre-commit config, and Makefile templates see [`references/ci-templates.md`](references/ci-templates.md).

## Boundaries

This skill covers Go QA tooling and test-writing patterns. It does not cover:
- Go module management (`go mod`)
- Deployment or containerization
- Database schema migrations
- Performance profiling beyond basic benchmarks

---

## Subagent Delegation

`uses_subagents` is `true`. Subagent delegation is a **STRICT, NON-NEGOTIABLE MANDATORY RULE**,
on equal footing with the mandatory use of `ask_followup_question`.

**This skill MUST ALWAYS OFFLOAD AND DELEGATE running Go test, vet, lint, and format checks TO
SUBAGENTS THROUGH THE `spawn_subagent` TOOL.** Run one persona run per Go QA scope using the
`go-qa-runner` agent persona. The call pattern, variables, and failure handling are in
[`references/subagent-guide.md`](references/subagent-guide.md).

Running full Go QA suites inline on the parent thread is strictly prohibited when the input is
valid and the persona is available. The parent thread only resolves the repository path and
scope, asks questions with `ask_followup_question`, spawns subagents, verifies returned JSON
results, and reports findings.

```text
spawn_subagent(name: "general", description:
  Act as the go-qa-runner agent persona.
  repositoryPath: "."
  scope: "all")
```

Check that `go-qa-runner.md` exists in `~/.bob/agents/` before the spawn. Verify each returned
result against the output contract in [`references/subagent-guide.md`](references/subagent-guide.md)
before using it. On a failed check or malformed output, re-delegate once with the specific
corrections. The only permitted inline execution is the failure fallback: when the persona is
not installed, or when a subagent failed or returned a malformed result twice. In that case, run
the checks inline with the same rules and checks, and tell the user that delegation did not
complete, with the reason. Never make a third attempt.

---

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `go-qa` for comprehensive Go quality assurance. For comprehensive details, see [`references/ci-templates.md`](references/ci-templates.md) and [`references/companion-skills.md`](references/companion-skills.md) if present.

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| task-verify | Run the full test suite and task-specific verification commands after implementation |
| git-workflows | Conventional commit conventions for test-fix commits |
| github-cli | Check CI status for Go test and lint pipelines after pushing |

### Delegatable Agent Personas

When the project has independent test targets, the `go-qa-runner` subagent persona can be spawned via `spawn_subagent` by `task-verify` (and similar orchestrating skills) to run Go quality checks headlessly: `go test ./...`, `go vet ./...`, and `golangci-lint run` in parallel subagents.

For the full call pattern, output schema, and failure modes, see [`references/subagent-guide.md`](references/subagent-guide.md).

### Subagent Usage Patterns

Delegates Go test, `go vet`, `golangci-lint`, and formatting checks to `go-qa-runner` via
`spawn_subagent` (name: `"general"`, read-only, no context fork required). The parent thread
validates the returned JSON summary before reporting results. See `## Subagent Delegation` above
and [`references/subagent-guide.md`](references/subagent-guide.md) for scopes, schema, and
failure handling.
