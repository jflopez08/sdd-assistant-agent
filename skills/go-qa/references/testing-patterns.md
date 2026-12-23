# Go Testing Patterns Reference

Detailed annotated examples for every major Go testing pattern. This file supplements
[`../SKILL.md`](../SKILL.md) — the skill keeps the decision logic; this file holds the
full worked examples.

---

## Contents

- [1. Table-Driven Tests](#1-table-driven-tests)
- [2. Golden File Tests](#2-golden-file-tests)
- [3. Async / Concurrent Testing Patterns](#3-async--concurrent-testing-patterns)
- [4. Race Detection](#4-race-detection)
- [5. Testify Usage](#5-testify-usage)
- [6. Benchmark Templates](#6-benchmark-templates)
- [See also](#see-also)

---

## 1. Table-Driven Tests

Table-driven tests encode every case as a named row in a slice of structs. One loop body runs
all cases identically, so you get parallel coverage with minimal repetition.

### 1.1 Basic table-driven test

```go
package math_test

import (
    "testing"

    "github.com/example/myapp/math"
)

func TestAdd(t *testing.T) {
    // Each row is a named test case.
    tests := []struct {
        name     string
        a, b     int
        want     int
        wantErr  bool
    }{
        // name        a   b   want  wantErr
        {"positive",   1,  2,  3,    false},
        {"zero sum",   0,  0,  0,    false},
        {"negative",  -3,  1, -2,    false},
        {"overflow",   math.MaxInt, 1, 0, true}, // expected to error
    }

    for _, tt := range tests {
        // t.Run creates a subtest — name appears in -v output and -run filter.
        t.Run(tt.name, func(t *testing.T) {
            // Parallel subtests: each case runs concurrently after t.Run returns.
            // Only add t.Parallel() here when cases share no mutable state.
            got, err := math.Add(tt.a, tt.b)
            if (err != nil) != tt.wantErr {
                t.Fatalf("Add(%d, %d) error = %v, wantErr %v", tt.a, tt.b, err, tt.wantErr)
            }
            if !tt.wantErr && got != tt.want {
                t.Errorf("Add(%d, %d) = %d, want %d", tt.a, tt.b, got, tt.want)
            }
        })
    }
}
```

### 1.2 Parallel subtests with shared setup

When setup is expensive (e.g. DB connection), do it once before the loop, then let subtests run
in parallel. Use a **copy** of the loop variable to avoid the classic closure capture bug.

```go
func TestProcessor_Parallel(t *testing.T) {
    p := NewProcessor() // expensive: create once

    tests := []struct {
        name  string
        input string
        want  string
    }{
        {"trim",   "  hello  ", "hello"},
        {"upper",  "world",     "WORLD"},
        {"empty",  "",          ""},
    }

    for _, tt := range tests {
        tt := tt // capture loop variable — required for t.Parallel()
        t.Run(tt.name, func(t *testing.T) {
            t.Parallel() // run all subtests concurrently
            got := p.Process(tt.input)
            if got != tt.want {
                t.Errorf("Process(%q) = %q, want %q", tt.input, got, tt.want)
            }
        })
    }
}
```

### 1.3 Error sentinel table

```go
var (
    ErrEmpty    = errors.New("empty input")
    ErrTooLong  = errors.New("input exceeds limit")
)

func TestValidate(t *testing.T) {
    tests := []struct {
        name    string
        input   string
        wantErr error // nil means expect success
    }{
        {"valid",      "hello",           nil},
        {"empty",      "",                ErrEmpty},
        {"too long",   strings.Repeat("x", 300), ErrTooLong},
    }

    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            err := Validate(tt.input)
            if !errors.Is(err, tt.wantErr) {
                t.Errorf("Validate(%q) = %v, want %v", tt.input, err, tt.wantErr)
            }
        })
    }
}
```

---

## 2. Golden File Tests

Golden files store expected output on disk. They are ideal for large/complex outputs (HTML,
JSON, proto messages, generated code) where an inline `want` string would be unreadable.

### 2.1 Basic golden file pattern

```go
package render_test

import (
    "flag"
    "os"
    "path/filepath"
    "testing"

    "github.com/example/myapp/render"
)

// -update flag regenerates golden files instead of comparing.
// Usage: go test ./... -update
var update = flag.Bool("update", false, "update golden files")

func TestRenderHTML(t *testing.T) {
    tests := []struct {
        name  string
        input render.Page
    }{
        {"simple",  render.Page{Title: "Hello", Body: "World"}},
        {"empty",   render.Page{}},
        {"special", render.Page{Title: "A & B < C", Body: "<b>bold</b>"}},
    }

    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            got, err := render.ToHTML(tt.input)
            if err != nil {
                t.Fatalf("ToHTML: %v", err)
            }

            // Golden file path: testdata/TestRenderHTML/<name>.html
            golden := filepath.Join("testdata", t.Name()+".html")

            if *update {
                // Regenerate: write current output as the new baseline.
                if err := os.MkdirAll(filepath.Dir(golden), 0o755); err != nil {
                    t.Fatalf("mkdir: %v", err)
                }
                if err := os.WriteFile(golden, got, 0o644); err != nil {
                    t.Fatalf("write golden: %v", err)
                }
                return
            }

            want, err := os.ReadFile(golden)
            if err != nil {
                t.Fatalf("read golden %s: %v (run with -update to create)", golden, err)
            }

            if string(got) != string(want) {
                // Show a diff-friendly error.
                t.Errorf("output mismatch for %s\ngot:\n%s\nwant:\n%s", tt.name, got, want)
            }
        })
    }
}
```

**Directory layout expected:**

```text
render/
├── render.go
├── render_test.go
└── testdata/
    └── TestRenderHTML/
        ├── simple.html
        ├── empty.html
        └── special.html
```

### 2.2 Updating golden files safely

```bash
# Regenerate all golden files after intentional output changes:
go test ./render/... -update

# Verify no unintended changes survived:
git diff testdata/
```

---

## 3. Async / Concurrent Testing Patterns

Concurrent code needs deterministic tests. Avoid `time.Sleep` — use channels, `sync.WaitGroup`,
or polling helpers instead.

### 3.1 Channel synchronisation

```go
func TestWorker_ProcessesJob(t *testing.T) {
    jobs := make(chan string, 1)
    done := make(chan string, 1)

    w := NewWorker(jobs, done)
    go w.Run()

    jobs <- "hello"
    close(jobs)

    select {
    case result := <-done:
        if result != "HELLO" {
            t.Errorf("got %q, want %q", result, "HELLO")
        }
    case <-time.After(2 * time.Second):
        t.Fatal("timed out waiting for worker")
    }
}
```

### 3.2 WaitGroup + result slice

```go
func TestParallelFetch(t *testing.T) {
    urls := []string{"/a", "/b", "/c"}
    results := make([]string, len(urls))

    var wg sync.WaitGroup
    for i, u := range urls {
        wg.Add(1)
        go func(idx int, url string) {
            defer wg.Done()
            results[idx] = fetch(url) // each goroutine writes its own slot — no race
        }(i, u)
    }
    wg.Wait()

    for i, r := range results {
        if r == "" {
            t.Errorf("results[%d] is empty for URL %s", i, urls[i])
        }
    }
}
```

### 3.3 Polling helper (avoid sleep)

```go
// waitFor polls cond until it returns true or timeout expires.
// Use instead of time.Sleep when the exact completion time is unknown.
func waitFor(t *testing.T, timeout time.Duration, cond func() bool) {
    t.Helper()
    deadline := time.Now().Add(timeout)
    for time.Now().Before(deadline) {
        if cond() {
            return
        }
        time.Sleep(10 * time.Millisecond) // short polling interval only
    }
    t.Fatal("condition never became true within", timeout)
}

func TestCache_EventuallyEvicts(t *testing.T) {
    c := NewCache(ttl(50 * time.Millisecond))
    c.Set("key", "value")

    waitFor(t, 500*time.Millisecond, func() bool {
        _, ok := c.Get("key")
        return !ok // true once the entry is evicted
    })
}
```

### 3.4 Testing with context cancellation

```go
func TestLongRunning_ContextCancelled(t *testing.T) {
    ctx, cancel := context.WithTimeout(context.Background(), 100*time.Millisecond)
    defer cancel()

    err := LongRunningOperation(ctx)
    if !errors.Is(err, context.DeadlineExceeded) {
        t.Errorf("got %v, want context.DeadlineExceeded", err)
    }
}
```

---

## 4. Race Detection

Always run `go test -race` for concurrent code. The race detector adds ~5–10× overhead but
catches data races the compiler cannot.

### 4.1 Triggering the detector

```bash
# Per-run:
go test ./... -race

# In CI — add to the quality step:
go test ./... -race -count=1
```

### 4.2 Counter with race — wrong version

```go
// BAD: concurrent writes without synchronisation — race detector fires.
func BrokenCounter() {
    var counter int
    for i := 0; i < 100; i++ {
        go func() { counter++ }() // DATA RACE on counter
    }
}
```

### 4.3 Counter with race — fixed version

```go
// GOOD: atomic operation.
func SafeCounter() {
    var counter int64
    var wg sync.WaitGroup
    for i := 0; i < 100; i++ {
        wg.Add(1)
        go func() {
            defer wg.Done()
            atomic.AddInt64(&counter, 1) // atomic — no race
        }()
    }
    wg.Wait()
}
```

### 4.4 Test helper for race-prone types

```go
// TestSafeMap verifies concurrent reads+writes are race-free.
// Run with: go test -race -run TestSafeMap
func TestSafeMap_ConcurrentAccess(t *testing.T) {
    m := NewSafeMap()
    var wg sync.WaitGroup

    // Launch 50 writers and 50 readers concurrently.
    for i := 0; i < 50; i++ {
        wg.Add(2)
        go func(n int) {
            defer wg.Done()
            m.Set(fmt.Sprintf("k%d", n), n)
        }(i)
        go func(n int) {
            defer wg.Done()
            m.Get(fmt.Sprintf("k%d", n)) // ignore result — just stress-test for races
        }(i)
    }
    wg.Wait()
}
```

---

## 5. Testify Usage

[`github.com/stretchr/testify`](https://github.com/stretchr/testify) provides `assert`,
`require`, `mock`, and `suite` sub-packages. Install once per module:

```bash
go get github.com/stretchr/testify
```

### 5.1 assert vs require

`assert` — records a failure and continues the test.  
`require` — records a failure and stops the test immediately (calls `t.FailNow`).

Use `require` when later assertions would panic if the previous one fails (e.g. nil pointer).

```go
import (
    "testing"

    "github.com/stretchr/testify/assert"
    "github.com/stretchr/testify/require"
)

func TestUser_Create(t *testing.T) {
    u, err := CreateUser("alice@example.com", "Alice")

    // require.NoError stops the test if err != nil,
    // preventing a nil-dereference on the next line.
    require.NoError(t, err, "CreateUser should not fail for valid input")
    require.NotNil(t, u, "returned user must not be nil")

    // assert continues even on failure — all checks run.
    assert.Equal(t, "alice@example.com", u.Email)
    assert.Equal(t, "Alice", u.Name)
    assert.False(t, u.CreatedAt.IsZero(), "CreatedAt must be set")
}
```

### 5.2 Struct comparison with assert.Equal

```go
func TestOrder_Total(t *testing.T) {
    o := Order{
        Lines: []LineItem{
            {SKU: "A", Qty: 2, Price: 10_00}, // cents
            {SKU: "B", Qty: 1, Price: 5_00},
        },
    }
    got := o.Total()
    assert.Equal(t, 25_00, got, "total should be sum of lines")
}
```

### 5.3 Testify mocks

```go
// Define the interface to mock.
type EmailSender interface {
    Send(to, subject, body string) error
}

// Generate a mock: testify/mock uses embed and method stubs.
type MockEmailSender struct {
    mock.Mock
}

func (m *MockEmailSender) Send(to, subject, body string) error {
    // Args() records the call so expectations can be verified.
    args := m.Called(to, subject, body)
    return args.Error(0)
}

func TestNotify_SendsWelcomeEmail(t *testing.T) {
    sender := new(MockEmailSender)

    // Set expectation: Send must be called once with these exact args.
    sender.On("Send",
        "alice@example.com",
        "Welcome!",
        mock.AnythingOfType("string"), // body can be anything
    ).Return(nil)

    svc := NewNotificationService(sender)
    err := svc.WelcomeUser("alice@example.com")

    require.NoError(t, err)
    sender.AssertExpectations(t) // fails if Send was not called as expected
}
```

### 5.4 Test suites

Suites are useful when many tests share setup/teardown logic that would otherwise be duplicated
across individual `TestXxx` functions.

```go
type DBTestSuite struct {
    suite.Suite
    db *sql.DB
}

func (s *DBTestSuite) SetupSuite() {
    // Called once before all tests in the suite.
    db, err := sql.Open("postgres", testDSN)
    s.Require().NoError(err)
    s.db = db
}

func (s *DBTestSuite) TearDownSuite() {
    s.db.Close()
}

func (s *DBTestSuite) SetupTest() {
    // Called before each test — reset to a known state.
    _, err := s.db.Exec("TRUNCATE TABLE users CASCADE")
    s.Require().NoError(err)
}

func (s *DBTestSuite) TestInsertUser() {
    u := &User{Email: "alice@example.com"}
    err := InsertUser(s.db, u)
    s.Require().NoError(err)
    s.NotZero(u.ID, "ID must be populated after insert")
}

// Entry point — go test calls this.
func TestDBTestSuite(t *testing.T) {
    suite.Run(t, new(DBTestSuite))
}
```

---

## 6. Benchmark Templates

Benchmarks measure allocations and throughput. Run with `go test -bench=. -benchmem`.

### 6.1 Minimal benchmark

```go
func BenchmarkFibonacci(b *testing.B) {
    // b.N is set automatically by the testing framework.
    // The loop runs until timing stabilises.
    for i := 0; i < b.N; i++ {
        Fibonacci(20)
    }
}
```

### 6.2 Benchmark with setup

```go
func BenchmarkSort(b *testing.B) {
    // Generate input once — exclude from timing.
    data := generateRandomSlice(10_000)

    b.ResetTimer() // start timing after setup
    for i := 0; i < b.N; i++ {
        // Copy so each iteration sorts a fresh unsorted slice.
        input := make([]int, len(data))
        copy(input, data)
        sort.Ints(input)
    }
}
```

### 6.3 Table-driven benchmarks (sub-benchmarks)

```go
func BenchmarkMarshal(b *testing.B) {
    sizes := []struct {
        name  string
        n     int
    }{
        {"small",  10},
        {"medium", 100},
        {"large",  1000},
    }

    for _, s := range sizes {
        s := s // capture
        b.Run(s.name, func(b *testing.B) {
            payload := generatePayload(s.n)
            b.ResetTimer()
            for i := 0; i < b.N; i++ {
                _, err := json.Marshal(payload)
                if err != nil {
                    b.Fatal(err)
                }
            }
        })
    }
}
```

### 6.4 Memory allocation benchmarks

```go
func BenchmarkConcat(b *testing.B) {
    words := []string{"foo", "bar", "baz", "qux"}

    b.Run("plus-operator", func(b *testing.B) {
        b.ReportAllocs() // print allocs/op in addition to ns/op
        for i := 0; i < b.N; i++ {
            result := ""
            for _, w := range words {
                result += w // allocates on each concatenation
            }
            _ = result
        }
    })

    b.Run("strings.Builder", func(b *testing.B) {
        b.ReportAllocs()
        for i := 0; i < b.N; i++ {
            var sb strings.Builder
            for _, w := range words {
                sb.WriteString(w) // single allocation
            }
            _ = sb.String()
        }
    })
}
```

**Expected output format:**

```
BenchmarkConcat/plus-operator-8     3000000    450 ns/op    128 B/op    4 allocs/op
BenchmarkConcat/strings.Builder-8   5000000    280 ns/op     32 B/op    1 allocs/op
```

### 6.5 Benchmark commands reference

```bash
# Run all benchmarks (unit tests skipped):
go test ./... -bench=. -benchmem -run='^$'

# Run specific benchmark:
go test ./... -bench=BenchmarkConcat -benchmem

# Profile CPU during benchmark:
go test ./... -bench=BenchmarkSort -cpuprofile=cpu.prof
go tool pprof cpu.prof

# Profile memory:
go test ./... -bench=BenchmarkSort -memprofile=mem.prof
go tool pprof mem.prof

# Compare two runs with benchstat:
go test ./... -bench=. -count=5 > before.txt
# (make changes)
go test ./... -bench=. -count=5 > after.txt
benchstat before.txt after.txt
```

---

## See also

- [`../SKILL.md`](../SKILL.md) — decision logic and tool commands
- [`linting-config.md`](linting-config.md) — full `.golangci.yml` reference
- [`ci-templates.md`](ci-templates.md) — GitHub Actions, GitLab CI, Makefile templates
- [`../templates/table_test.go`](../templates/table_test.go) — copy-paste ready table-driven test scaffold
