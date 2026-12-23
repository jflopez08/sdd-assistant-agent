# rust-qa

Comprehensive Rust quality assurance covering testing, linting, and code quality.

## What it does

Provides complete guidance for Rust quality assurance including testing with `cargo test`, linting
with `clippy`, type checking with `rustc`, and formatting with `rustfmt`. Covers unit tests,
integration tests, doc tests, benchmarks, property-based testing with `proptest`, and CI/CD
integration. Also serves as the knowledge source for the `qa-runner-rust` agent persona, which
`task-verify` spawns to run Rust quality checks headlessly in parallel.

## How to invoke

```
create tests for this Rust code
set up clippy for Rust project
help with cargo test
add benchmarks
configure rustfmt
improve test coverage
help with Rust testing
```

## Example output

Question: "Create a test for this function"

Normal response:
> ```rust
> #[cfg(test)]
> mod tests {
>     use super::*;
>
>     #[test]
>     fn test_calculate_sum_valid_input_returns_correct_sum() {
>         // Arrange
>         let input = vec![1, 2, 3];
>         let expected = 6;
>
>         // Act
>         let result = calculate_sum(&input);
>
>         // Assert
>         assert_eq!(result, expected);
>     }
>
>     #[test]
>     fn test_calculate_sum_empty_input_returns_zero() {
>         let result = calculate_sum(&[]);
>         assert_eq!(result, 0);
>     }
>
>     #[test]
>     #[should_panic(expected = "overflow")]
>     fn test_calculate_sum_overflow_panics() {
>         let input = vec![i32::MAX, 1];
>         calculate_sum(&input);
>     }
> }
> ```
>
> Run with:
> ```bash
> cargo test -- --nocapture
> cargo test --release
> ```

## Workflow structure

1. **Analyze code** — identify public behavior, edge cases, and failure modes
2. **Choose scope** — unit (in `#[cfg(test)] mod tests`), integration (`tests/*.rs`), or doc test
3. **Write unit tests** — AAA pattern; descriptive `test_<function>_<scenario>_<result>` names
4. **Add error-path coverage** — `result.is_err()` assertions; `#[should_panic]` for panics
5. **Mock external dependencies** — `mockall` for traits; `wiremock` for HTTP boundaries
6. **Run and verify**:
   ```bash
   cargo test
   cargo clippy --all-targets -- -D warnings
   cargo fmt -- --check
   cargo build
   ```
7. **Add criterion benchmarks** for performance-critical paths
8. **Configure CI** — GitHub Actions / GitLab CI pipeline with all quality steps

## QA tools

| Tool | Purpose |
|------|---------|
| `cargo test` | Built-in testing — unit, integration, doc tests, benchmarks |
| `clippy` | Official linter; catches mistakes and suggests idiomatic style |
| `rustfmt` | Official formatter; enforces consistent style |
| `criterion` | Benchmarking framework (de facto standard) |
| `tarpaulin` / `llvm-cov` | Code coverage reporting |

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| task-verify | Run the full test suite and task-specific verification commands after implementation |
| git-workflows | Conventional commit conventions for test-fix commits |
| github-cli | Check CI status for Rust test and lint pipelines after pushing |

## Subagent usage

`rust-qa` runs inline in the main context. It does not spawn subagents itself.

It is the **knowledge source** for the `qa-runner-rust` agent persona, which `task-verify`
(and similar orchestrating skills) spawns via `spawn_subagent` to run Rust quality checks
headlessly when the project has independent test targets. Typical parallel dispatch:

- Subagent 1: `cargo test`
- Subagent 2: `cargo clippy --all-targets -- -D warnings`
- Subagent 3: `cargo fmt -- --check`

All three run concurrently; results are collected before continuing; fail-fast on any non-zero exit.

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
