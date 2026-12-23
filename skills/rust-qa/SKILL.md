---
name: rust-qa
description: >-
  Comprehensive Rust quality assurance guidance covering testing (cargo test), linting (clippy),
  type checking (rustc), formatting (rustfmt), and code quality. Use when the user asks for test
  creation, clippy setup, code quality improvements, or CI/CD quality checks for Rust projects.
  Also trigger for phrases like "write a Rust test", "run clippy", "add property tests",
  "configure rustfmt", "add criterion benchmarks", "check unsafe code", or "Rust coverage".
metadata:
  author: "Product Excellence Office"
  version: "1.22.2"
  display_name: Rust QA
  short_description: Comprehensive Rust QA — cargo test, clippy, rustfmt, criterion benchmarks, property tests, and CI/CD integration.
  iconName: checkmark
  example_prompts:
    - "Write unit tests for this Rust module"
    - "Configure clippy with strict settings"
    - "Add criterion benchmarks to my Rust project"
    - "Set up property-based tests with proptest"
    - "Configure pre-commit hooks for Rust"
  uses_subagents: true
---

Comprehensive Rust quality assurance covering testing, linting, type checking, and code quality. Prefer automated tooling and clear standards.

> **Companion files** (read these when you need full examples):
> - [`references/testing-patterns.md`](references/testing-patterns.md) — unit, integration, async, doc tests, fixtures, proptest
> - [`references/linting-config.md`](references/linting-config.md) — full `clippy.toml`, `rustfmt.toml`, lint categories
> - [`references/ci-templates.md`](references/ci-templates.md) — GitHub Actions and GitLab CI YAML
> - [`references/unsafe-guidelines.md`](references/unsafe-guidelines.md) — unsafe rules, safety comments, deny patterns
> - [`templates/unit_test.rs`](templates/unit_test.rs) — copy-paste unit test scaffold
> - [`templates/criterion_bench.rs`](templates/criterion_bench.rs) — criterion benchmark scaffold
> - [`templates/clippy.toml`](templates/clippy.toml) — ready-to-use clippy configuration
> - [`templates/rustfmt.toml`](templates/rustfmt.toml) — ready-to-use rustfmt configuration

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| **YOU MUST ALWAYS OFFLOAD AND DELEGATE running cargo test, clippy, rustfmt, and unsafe checks TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL, using the `rust-qa-runner` agent persona, as a NON-NEGOTIABLE requirement.** | **NEVER run full Rust QA suites inline on the parent thread when input is valid and the persona is available. Never bypass `spawn_subagent`.** |
| Never weaken, skip, or delete existing tests, or add `unsafe` without a safety comment. | Do not mask failures with `#[ignore]`, blanket `#[allow(...)]`, or undocumented `unsafe`. |
| Never modify source files or run git commands during read-only QA runs. | Do not mutate production code or stage/commit files while running checks. |

## Use When

Use this skill when the user:
- asks for test creation, coverage improvements, or test-driven development (TDD)
- mentions cargo test, unit tests, integration tests, or test suites
- needs help with type safety, trait bounds, or lifetime annotations
- wants linting setup or code quality improvements (clippy)
- requests code formatting guidance (rustfmt)
- needs CI/CD quality check configuration
- wants to improve code maintainability and catch bugs early
- requests help with test fixtures, mocking, or property-based testing
- mentions benchmarking or performance testing

## Do Not Use When

- Go or Python quality assurance — use `go-qa` or `python-qa`.
- Full task verification orchestration across toolchains — use `task-verify`.

## Routed From

| Upstream | Why it routes here |
|----------|--------------------|
| task-verify | Step 4 Rust test, clippy, and rustfmt verification |
| task-implement | Writing Rust tests or running QA checks during implementation |
| task-merge | Re-running Rust tests during Phase 2 code review |
| User request | Direct Rust testing, linting, formatting, or CI QA setup |

## Operating Assumptions

- The target project contains a `Cargo.toml` and a working Rust toolchain (`cargo`, `rustc`).
- Optional components (`clippy`, `rustfmt`, `cargo-tarpaulin`/`cargo-llvm-cov`) are installed when used.
- Read-only QA runs do not modify production files or execute Git commands.

## Quality assurance tools

| Tool | Purpose |
|------|---------|
| `cargo test` | Built-in testing — unit, integration, doc tests, benchmarks |
| **clippy** | Official linter; catches common mistakes and suggests idiomatic style |
| **rustfmt** | Official formatter; enforces consistent style |
| **rustc** | Compiler; strong static types, ownership, lifetimes |
| **criterion** | Benchmarking framework (de facto standard) |
| `tarpaulin` / `llvm-cov` | Code coverage reporting |

## Testing with cargo test

### File structure

```text
src/
├── lib.rs
├── main.rs
└── module.rs
tests/
├── integration_test.rs
├── common/
│   └── mod.rs
└── fixtures/
benches/
└── benchmark.rs
```

### Naming

- test files: `tests/*.rs` for integration tests
- test functions: `#[test] fn test_<function>_<scenario>_<expected>()`
- test modules: `#[cfg(test)] mod tests { ... }` for unit tests
- prefer descriptive names over short names

### Test shape — AAA pattern

```rust
#[test]
fn test_function_scenario_result() {
    // Arrange
    let input = vec![1, 2, 3];
    let expected = 6;

    // Act
    let result = calculate_sum(&input);

    // Assert
    assert_eq!(result, expected);
}
```

## Core testing patterns

### Unit tests

```rust
#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_add_positive_numbers() {
        assert_eq!(add(2, 3), 5);
    }

    #[test]
    fn test_add_zero() {
        assert_eq!(add(0, 5), 5);
    }
}
```

### Integration tests

```rust
// tests/integration_test.rs
use my_crate::public_api_function;

#[test]
fn test_public_api_integration() {
    let result = public_api_function("input");
    assert!(result.is_ok());
}
```

### Error testing

```rust
#[test]
fn test_function_returns_error() {
    let result = parse_data("invalid");
    assert!(result.is_err());
}

#[test]
#[should_panic(expected = "Invalid input")]
fn test_function_panics() {
    process_data(None);
}
```

### Async testing

```rust
#[tokio::test]
async fn test_async_function() {
    let result = fetch_data().await;
    assert!(result.is_ok());
}
```

### Property-based testing (proptest)

```rust
use proptest::prelude::*;

proptest! {
    #[test]
    fn test_reversing_twice_gives_original(s in "\\PC*") {
        let reversed: String = s.chars().rev().collect::<String>().chars().rev().collect();
        assert_eq!(s, reversed);
    }
}
```

> For full patterns including fixtures, doc tests, and wiremock HTTP mocking, see [`references/testing-patterns.md`](references/testing-patterns.md).

## Project patterns

### Library crates — test focus areas

- public API behavior and all exported types
- edge cases (empty input, `None`, boundary values)
- error handling and error types
- trait implementations and generic constraints
- lifetime correctness and thread safety (`Send`/`Sync`)

### Binary crates — test focus areas

- CLI argument parsing and exit codes
- stdout/stderr output
- file I/O behavior and configuration loading

### Web services (actix-web, axum, rocket)

- response codes (200/201/400/404/500)
- request validation and auth middleware
- JSON serialization/deserialization
- database interactions (with mocks)

### External systems

Mock network, database, and filesystem boundaries unless the user explicitly wants integration coverage. Use [`mockall`](https://docs.rs/mockall/) for trait mocking or [`wiremock`](https://docs.rs/wiremock/) for HTTP mocking.

## Coverage checklist

- public functions covered
- happy paths and edge cases covered
- error handling tested
- repeated setup extracted into helpers
- mocks used for external dependencies
- tests independent and order-safe
- doc tests for public API examples
- benchmarks for performance-critical code

## Test execution commands

```bash
cargo test                               # run all tests
cargo test -- --nocapture               # with output
cargo test test_function_name           # single test
cargo test calculate                    # pattern match
cargo test --lib                        # unit tests only
cargo test --test integration_test      # integration only
cargo test --doc                        # doc tests only
cargo test --release                    # release mode (faster)
cargo test -- --test-threads=4          # parallel
cargo test -- --ignored                 # run #[ignore] tests
```

## Code coverage

```bash
# tarpaulin
cargo install cargo-tarpaulin
cargo tarpaulin --out Html --output-dir coverage
cargo tarpaulin --out Xml --out Lcov

# llvm-cov (alternative)
cargo install cargo-llvm-cov
cargo llvm-cov --html
cargo llvm-cov --lcov --output-path lcov.info
cargo llvm-cov --summary-only
```

## Linting with clippy

### Quick start

```bash
cargo clippy                            # run clippy
cargo clippy --all-targets              # all targets
cargo clippy -- -D warnings            # warnings as errors (CI standard)
cargo clippy --fix                      # auto-fix
cargo clippy --workspace               # workspace-wide
```

### Minimal `Cargo.toml` configuration

```toml
[lints.clippy]
all = "warn"
pedantic = "warn"
nursery = "warn"
cargo = "warn"
too_many_arguments = "allow"
module_name_repetitions = "allow"
```

> For a full annotated `clippy.toml`, all lint categories explained, and common false-positive workarounds, see [`references/linting-config.md`](references/linting-config.md). For a ready-to-use file, see [`templates/clippy.toml`](templates/clippy.toml).

### Key lint categories

| Category | Purpose |
|----------|---------|
| `clippy::correctness` | Outright wrong code — always fix |
| `clippy::suspicious` | Likely wrong or useless |
| `clippy::style` | Idiomatic improvements |
| `clippy::complexity` | Simpler alternatives exist |
| `clippy::perf` | Performance improvements |
| `clippy::pedantic` | Strict; may have false positives |
| `clippy::nursery` | New/experimental lints |
| `clippy::cargo` | Cargo.toml hygiene |

## Code formatting with rustfmt

```bash
cargo fmt                               # format all files
cargo fmt -- --check                   # check only (CI)
rustfmt src/main.rs                    # single file
cargo fmt -- --check --verbose         # show diff
```

> For the full annotated `rustfmt.toml` reference and all configuration options, see [`references/linting-config.md`](references/linting-config.md). For a ready-to-use file, see [`templates/rustfmt.toml`](templates/rustfmt.toml).

## Benchmarking with criterion

```bash
cargo bench                            # run all benchmarks
cargo bench expensive_function         # single benchmark
cargo bench -- --save-baseline main    # save baseline
cargo bench -- --baseline main         # compare
```

> For the full criterion setup and `benches/benchmark.rs` scaffold, see [`templates/criterion_bench.rs`](templates/criterion_bench.rs).

Minimal `Cargo.toml` addition:

```toml
[dev-dependencies]
criterion = "0.5"

[[bench]]
name = "benchmark"
harness = false
```

## Type checking patterns

```rust
// Newtype pattern for type safety
struct UserId(u64);
struct OrderId(u64);

// Enums for state machines
enum ConnectionState {
    Disconnected,
    Connecting,
    Connected { session_id: String },
}

// Prefer Result/Option over panicking
fn parse_config(path: &str) -> Result<Config, ConfigError> { /* ... */ }
fn find_user(id: u64) -> Option<User> { /* ... */ }
```

Key compiler flags to add for stricter checks:

```rust
// At crate root
#![deny(missing_docs)]
#![deny(unsafe_code)]          // for safe-only crates
#![warn(clippy::all)]
```

## Unsafe code

Keep unsafe blocks minimal and always document the invariants. See [`references/unsafe-guidelines.md`](references/unsafe-guidelines.md) for the full safety-comment convention and `#[deny(unsafe_code)]` patterns.

## Pre-commit hooks

```bash
# Install pre-commit
pip install pre-commit
pre-commit install
pre-commit run --all-files
```

Add `.pre-commit-config.yaml` with `cargo-fmt`, `cargo-clippy -- -D warnings`, and `cargo test` hooks. For the full YAML, see [`references/ci-templates.md`](references/ci-templates.md).

## CI/CD integration

Minimum CI pipeline for any Rust project:

```bash
cargo fmt -- --check
cargo clippy --all-targets -- -D warnings
cargo build
cargo test
```

For complete GitHub Actions and GitLab CI YAML, see [`references/ci-templates.md`](references/ci-templates.md).

## Security checks

```bash
cargo install cargo-audit && cargo audit
cargo install cargo-outdated && cargo outdated
cargo install cargo-deny && cargo deny check
```

## Common testing crates

| Crate | Purpose |
|-------|---------|
| **proptest** | Property-based testing |
| **mockall** | Mocking framework |
| **wiremock** | HTTP mocking |
| **tempfile** | Temporary files/directories |
| **rstest** | Fixture-based testing |
| **criterion** | Benchmarking |
| **tokio-test** | Async testing utilities |
| `pretty_assertions` | Better assertion output |

Typical `[dev-dependencies]`:

```toml
proptest = "1.4"
mockall = "0.12"
wiremock = "0.6"
tempfile = "3.8"
rstest = "0.18"
criterion = "0.5"
tokio-test = "0.4"
pretty_assertions = "1.4"
```

## Quality checklist

Before committing:
- [ ] `cargo test` — all pass
- [ ] `cargo clippy -- -D warnings` — clean
- [ ] `cargo fmt -- --check` — formatted
- [ ] `cargo build` — no warnings
- [ ] Coverage meets threshold (80%+ typical)
- [ ] No unsafe code without justification and safety comment
- [ ] Public API has doc comments with examples

## Best practices

- test behavior, not implementation details
- keep tests small and focused
- prefer `assert_eq!` over `assert!` for better error messages
- use `#[ignore]` for slow tests; run with `cargo test -- --ignored`
- mock external dependencies in unit tests
- cover edge cases: empty input, `None`, boundary values
- keep unit tests fast (< 1 ms each)
- use doc tests for public API examples
- isolate tests — no shared mutable state
- prefer `Result<T, E>` over panicking in library code

## Recommendation pattern

When setting up QA for a Rust project:
1. `cargo test` — testing (built-in, no setup)
2. `clippy` — linting (catches common mistakes)
3. `rustfmt` — formatting (enforces consistency)
4. Add property-based tests for complex logic (`proptest`)
5. Add benchmarks for performance-critical paths (`criterion`)
6. Wire CI with `fmt --check`, `clippy -D warnings`, `cargo test`
7. Add coverage (`tarpaulin` or `llvm-cov`)
8. Optionally add `cargo-audit` and `cargo-deny` for supply chain

When generating tests:
1. analyze the code for public behavior and failure modes
2. choose scope (unit vs integration vs doc test)
3. extract repeated setup into helper functions
4. write the smallest happy-path tests first
5. add edge-case and error-path coverage
6. mock external dependencies appropriately
7. include commands to run and verify the tests

## Subagent Delegation

`uses_subagents` is `true`. Subagent delegation is a **STRICT, NON-NEGOTIABLE MANDATORY RULE**, on equal footing with `ask_followup_question`. **This skill MUST ALWAYS OFFLOAD AND DELEGATE running cargo test, clippy, rustfmt, and unsafe checks TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL** using the `rust-qa-runner` persona ([`references/subagent-guide.md`](references/subagent-guide.md)). Inline execution is strictly prohibited when input is valid and the persona is available; the parent thread only resolves scope, calls `ask_followup_question`, spawns subagents, and verifies JSON results.

```text
spawn_subagent(name: "general", description:
  Act as the rust-qa-runner agent persona.
  repositoryPath: "."
  scope: "all")
```

Check that `rust-qa-runner.md` exists in `~/.bob/agents/` before spawning. Verify returned JSON against the output contract; on malformed or failed output, re-delegate once with specific corrections. Only if the persona is missing or fails twice, run inline with the same rules and report that delegation did not complete and why. Never make a third attempt.

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `rust-qa` for comprehensive Rust quality assurance. For comprehensive details, see [`references/ci-templates.md`](references/ci-templates.md) and [`references/companion-skills.md`](references/companion-skills.md) if present.

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| task-verify | Run the full test suite and task-specific verification commands after implementation |
| git-workflows | Conventional commit conventions for test-fix commits |
| github-cli | Check CI status for Rust test and lint pipelines after pushing |

### Delegatable Agent Personas

When the project has independent test targets, the `rust-qa-runner` subagent persona can be spawned via `spawn_subagent` by `task-verify` (and similar orchestrating skills) to run Rust quality checks headlessly: `cargo test`, `cargo clippy -- -D warnings`, and `cargo fmt -- --check` in parallel subagents.

For the full call pattern, output schema, and failure modes, see [`references/subagent-guide.md`](references/subagent-guide.md).

### Subagent Usage Patterns

Delegates `cargo test`, `clippy`, `rustfmt`, and unsafe checks to `rust-qa-runner` via `spawn_subagent` (`"general"`, read-only). See `## Subagent Delegation` and [`references/subagent-guide.md`](references/subagent-guide.md).
