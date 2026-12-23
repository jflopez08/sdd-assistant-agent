# go-qa

Comprehensive Go quality assurance covering testing, linting, and code quality.

## What it does

Provides complete guidance for Go quality assurance including testing with `go test`, linting
with `golangci-lint`, static analysis with `go vet`, and formatting with `gofmt`/`goimports`.
Covers unit tests, integration tests, benchmarks, table-driven tests, mocking, and CI/CD
integration. Also serves as the knowledge source for the `qa-runner-go` agent persona, which
`task-verify` spawns to run Go quality checks headlessly in parallel.

## How to invoke

```
create tests for this Go code
set up linting for Go project
help with Go testing
add benchmarks
configure golangci-lint
improve test coverage
```

## Example output

Question: "Create a test for this function"

Normal response:
> ```go
> func TestCalculateSum_ValidInput_ReturnsCorrectSum(t *testing.T) {
>     tests := []struct {
>         name     string
>         input    []int
>         expected int
>     }{
>         {"positive numbers", []int{1, 2, 3}, 6},
>         {"with zero", []int{0, 5, 10}, 15},
>         {"negative numbers", []int{-1, -2, -3}, -6},
>     }
>
>     for _, tt := range tests {
>         t.Run(tt.name, func(t *testing.T) {
>             result := CalculateSum(tt.input)
>             if result != tt.expected {
>                 t.Errorf("got %d; want %d", result, tt.expected)
>             }
>         })
>     }
> }
> ```
>
> Run with:
> ```bash
> go test ./... -v -race -cover
> ```

## Workflow structure

1. **Analyze code** — identify public behavior, edge cases, and failure modes
2. **Choose scope** — unit vs integration test
3. **Write table-driven tests** — `tests := []struct{...}` pattern; subtests via `t.Run`
4. **Add error-path coverage** — test expected errors with `errors.Is`
5. **Mock external dependencies** — inject via interfaces; avoid global state
6. **Run and verify**:
   ```bash
   go test ./...
   go test ./... -race
   golangci-lint run
   go vet ./...
   ```
7. **Add benchmarks** for performance-critical paths — `Benchmark*` functions with `b.ResetTimer()`
8. **Configure CI** — GitHub Actions / GitLab CI pipeline with all quality steps

## QA tools

| Tool | Purpose |
|------|---------|
| `go test` | Testing, benchmarking, examples — built-in |
| `go vet` | Static analysis — suspicious constructs |
| `gofmt` / `goimports` | Formatting and import management |
| `golangci-lint` | Multi-linter aggregator with unified config |

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| task-verify | Run the full test suite and task-specific verification commands after implementation |
| git-workflows | Conventional commit conventions for test-fix commits |
| github-cli | Check CI status for Go test and lint pipelines after pushing |

## Subagent usage

`go-qa` runs inline in the main context. It does not spawn subagents itself.

It is the **knowledge source** for the `qa-runner-go` agent persona, which `task-verify`
(and similar orchestrating skills) spawns via `spawn_subagent` to run Go quality checks
headlessly when the project has independent test targets. Typical parallel dispatch:

- Subagent 1: `go test ./...`
- Subagent 2: `go vet ./...`
- Subagent 3: `golangci-lint run`

All three run concurrently; results are collected before continuing; fail-fast on any non-zero exit.

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
