# Go QA Quick Reference Details

Extracted testing examples, CLI invocations, benchmarking snippets, and `.golangci.yml` starter
configuration for `qa-go`. See [`../SKILL.md`](../SKILL.md) for the main QA workflow and
mandatory delegation rules.

## Contents

- [Core Testing Examples](#core-testing-examples)
- [HTTP Handler Testing Example](#http-handler-testing-example)
- [Test Execution Commands](#test-execution-commands)
- [Benchmarking Example](#benchmarking-example)
- [golangci-lint Starter Config and Key Linters](#golangci-lint-starter-config-and-key-linters)
- [Static Analysis and Code Formatting](#static-analysis-and-code-formatting)

---

## Core Testing Examples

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

> For golden file tests, concurrent tests, and context-aware tests see
> [`testing-patterns.md`](testing-patterns.md).

---

## HTTP Handler Testing Example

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

---

## Test Execution Commands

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

---

## Benchmarking Example

```go
func BenchmarkCalculateSum(b *testing.B) {
    input := []int{1, 2, 3, 4, 5}
    b.ResetTimer()
    for i := 0; i < b.N; i++ {
        CalculateSum(input)
    }
}
```

> For table-driven benchmarks and setup patterns see [`testing-patterns.md`](testing-patterns.md).

---

## golangci-lint Starter Config and Key Linters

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

> For the full annotated config with all linter options and rationale see
> [`linting-config.md`](linting-config.md).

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

---

## Static Analysis and Code Formatting

### `go vet`

```bash
go vet ./...            # all checks
go vet -printf ./...    # printf format strings only
```

Detects: unreachable code, incorrect struct tags, misuse of sync/atomic, incorrect printf format
strings, shadowed variables, nil pointer dereferences.

### Code formatting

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
