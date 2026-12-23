# Rust QA Quick Reference Details

Extracted reference examples, configuration snippets, CLI invocations, and crate tables for
`rust-qa`. See [`../SKILL.md`](../SKILL.md) for the main QA workflow and mandatory delegation
rules.

## Contents

- [Core Testing Patterns](#core-testing-patterns)
- [Test Execution Commands](#test-execution-commands)
- [Code Coverage Commands](#code-coverage-commands)
- [Clippy Configuration and Lint Categories](#clippy-configuration-and-lint-categories)
- [Code Formatting Commands](#code-formatting-commands)
- [Criterion Benchmarking Setup](#criterion-benchmarking-setup)
- [Type Checking Patterns](#type-checking-patterns)
- [Security Checks](#security-checks)
- [Common Testing Crates](#common-testing-crates)

---

## Core Testing Patterns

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

> For full patterns including fixtures, doc tests, and wiremock HTTP mocking, see
> [`testing-patterns.md`](testing-patterns.md).

---

## Test Execution Commands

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

---

## Code Coverage Commands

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

---

## Clippy Configuration and Lint Categories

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

> For a full annotated `clippy.toml`, all lint categories explained, and common false-positive
> workarounds, see [`linting-config.md`](linting-config.md). For a ready-to-use file, see
> [`../templates/clippy.toml`](../templates/clippy.toml).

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

---

## Code Formatting Commands

```bash
cargo fmt                               # format all files
cargo fmt -- --check                   # check only (CI)
rustfmt src/main.rs                    # single file
cargo fmt -- --check --verbose         # show diff
```

> For the full annotated `rustfmt.toml` reference and all configuration options, see
> [`linting-config.md`](linting-config.md). For a ready-to-use file, see
> [`../templates/rustfmt.toml`](../templates/rustfmt.toml).

---

## Criterion Benchmarking Setup

```bash
cargo bench                            # run all benchmarks
cargo bench expensive_function         # single benchmark
cargo bench -- --save-baseline main    # save baseline
cargo bench -- --baseline main         # compare
```

> For the full criterion setup and `benches/benchmark.rs` scaffold, see
> [`../templates/criterion_bench.rs`](../templates/criterion_bench.rs).

Minimal `Cargo.toml` addition:

```toml
[dev-dependencies]
criterion = "0.5"

[[bench]]
name = "benchmark"
harness = false
```

---

## Type Checking Patterns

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

---

## Security Checks

```bash
cargo install cargo-audit && cargo audit
cargo install cargo-outdated && cargo outdated
cargo install cargo-deny && cargo deny check
```

---

## Common Testing Crates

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
