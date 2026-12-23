# Rust Testing Patterns Reference

Companion reference for the `rust-qa` skill. Contains annotated, copy-paste-ready examples for
the six core Rust testing pattern areas.

> Run tests with `cargo test`. Use `cargo test -- --nocapture` to print stdout from passing tests.

---

## Contents

- [1. Unit Tests](#1-unit-tests)
- [2. Integration Tests](#2-integration-tests)
- [3. Doc Tests](#3-doc-tests)
- [4. Async Testing](#4-async-testing)
- [5. Property-Based Tests with `proptest`](#5-property-based-tests-with-proptest)
- [6. Test Fixture Helpers](#6-test-fixture-helpers)
- [See also](#see-also)

---

## 1. Unit Tests

Unit tests live in the same file as the production code, inside a `#[cfg(test)]` module. This
keeps them close to the code they verify and lets them access private items without `pub`.

### 1.1 Basic unit test module

```rust
// src/math.rs

pub fn add(a: i32, b: i32) -> i32 {
    a + b
}

pub fn divide(a: f64, b: f64) -> Option<f64> {
    if b == 0.0 {
        None
    } else {
        Some(a / b)
    }
}

#[cfg(test)]
mod tests {
    use super::*; // bring the module under test into scope

    #[test]
    fn add_positive_numbers() {
        assert_eq!(add(2, 3), 5);
    }

    #[test]
    fn add_with_negative() {
        assert_eq!(add(-1, 1), 0);
    }

    #[test]
    fn divide_nonzero_returns_some() {
        let result = divide(10.0, 4.0);
        assert!(result.is_some());
        assert!((result.unwrap() - 2.5).abs() < f64::EPSILON);
    }

    #[test]
    fn divide_by_zero_returns_none() {
        assert_eq!(divide(1.0, 0.0), None);
    }
}
```

### 1.2 Table-driven unit tests

Rust does not have first-class table-driven syntax, but a `Vec` of `(input, expected)` tuples
gives the same benefit: new cases cost one line and all share the same assertion logic.

```rust
#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn add_table() {
        let cases: &[(i32, i32, i32)] = &[
            (1, 2, 3),
            (0, 0, 0),
            (-5, 5, 0),
            (i32::MAX - 1, 1, i32::MAX),
        ];

        for &(a, b, expected) in cases {
            assert_eq!(
                add(a, b),
                expected,
                "add({a}, {b}) should equal {expected}"
            );
        }
    }
}
```

### 1.3 Testing error paths with `should_panic`

Use `should_panic` sparingly — prefer returning `Result` and asserting the error variant instead.

```rust
pub fn parse_port(s: &str) -> u16 {
    s.parse().expect("invalid port number")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    #[should_panic(expected = "invalid port number")]
    fn parse_port_panics_on_garbage() {
        parse_port("not-a-number");
    }
}
```

### 1.4 Tests that return `Result`

When the function under test returns `Result`, returning `Result<(), E>` from the test function
gives cleaner failure messages than unwrapping manually.

```rust
use std::num::ParseIntError;

pub fn parse_positive(s: &str) -> Result<u32, ParseIntError> {
    s.parse::<u32>()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parse_valid() -> Result<(), std::num::ParseIntError> {
        let n = parse_positive("42")?; // `?` short-circuits into a test failure
        assert_eq!(n, 42);
        Ok(())
    }

    #[test]
    fn parse_negative_fails() {
        assert!(parse_positive("-1").is_err());
    }
}
```

---

## 2. Integration Tests

Integration tests live in the `tests/` directory at the crate root. Each `.rs` file is compiled
as a separate crate that can only access the public API — exactly what end-users see.

### 2.1 Basic integration test

```
my_crate/
├── src/
│   └── lib.rs
└── tests/
    └── integration_test.rs  ← lives here
```

```rust
// tests/integration_test.rs

// No `#[cfg(test)]` needed — this file is only compiled during `cargo test`.
use my_crate::add;

#[test]
fn integration_add() {
    assert_eq!(add(10, 20), 30);
}
```

### 2.2 Shared helpers with a `tests/common/` module

```
tests/
├── common/
│   └── mod.rs   ← helpers compiled once, not treated as a test binary
└── api_test.rs
```

```rust
// tests/common/mod.rs
pub fn setup_temp_dir() -> tempfile::TempDir {
    tempfile::tempdir().expect("failed to create temp dir")
}

pub fn assert_file_contains(path: &std::path::Path, needle: &str) {
    let content = std::fs::read_to_string(path).expect("read failed");
    assert!(
        content.contains(needle),
        "expected {needle:?} in {path:?}\nactual content:\n{content}"
    );
}
```

```rust
// tests/api_test.rs
mod common;

#[test]
fn writes_expected_content() {
    let dir = common::setup_temp_dir();
    let out = dir.path().join("out.txt");
    my_crate::write_greeting(&out, "Alice").unwrap();
    common::assert_file_contains(&out, "Hello, Alice");
}
```

### 2.3 Integration test for a binary (`[[bin]]`)

Test the CLI by spawning the binary as a child process.

```rust
// tests/cli_test.rs
use std::process::Command;

#[test]
fn cli_prints_version() {
    let output = Command::new(env!("CARGO_BIN_EXE_my_bin"))
        .arg("--version")
        .output()
        .expect("failed to run binary");

    assert!(output.status.success());
    let stdout = String::from_utf8_lossy(&output.stdout);
    assert!(stdout.contains(env!("CARGO_PKG_VERSION")));
}
```

---

## 3. Doc Tests

Doc tests are executable examples embedded in `///` documentation comments. They verify that
the documented usage actually compiles and produces the stated output.

### 3.1 Basic doc test

```rust
/// Doubles the given integer.
///
/// # Examples
///
/// ```
/// let result = my_crate::double(4);
/// assert_eq!(result, 8);
/// ```
pub fn double(x: i32) -> i32 {
    x * 2
}
```

Run doc tests with `cargo test --doc`.

### 3.2 Showing expected panics in doc tests

```rust
/// Returns the head of a non-empty slice.
///
/// # Panics
///
/// Panics if the slice is empty.
///
/// ```should_panic
/// my_crate::head::<i32>(&[]);
/// ```
pub fn head<T>(s: &[T]) -> &T {
    &s[0]
}
```

### 3.3 Hidden setup lines with `#`

Lines prefixed with `#` are compiled but not shown in rendered documentation — useful for imports
or boilerplate setup that would distract readers.

```rust
/// Parses a comma-separated list.
///
/// ```
/// # use my_crate::parse_csv;
/// let items = parse_csv("a,b,c");
/// assert_eq!(items, vec!["a", "b", "c"]);
/// ```
pub fn parse_csv(s: &str) -> Vec<&str> {
    s.split(',').collect()
}
```

### 3.4 Doc tests that should not be run

Mark with `no_run` (compiles but does not execute) or `ignore` (skips entirely).

```rust
/// Blocks indefinitely waiting for a signal.
///
/// ```no_run
/// my_crate::wait_for_signal(); // compiles but not executed
/// ```
///
/// ```ignore
/// // Platform-specific — only works on Linux
/// my_crate::linux_only_fn();
/// ```
pub fn wait_for_signal() { /* ... */ }
```

---

## 4. Async Testing

Async tests require a runtime executor. The two common choices are `tokio` (most popular) and
`async-std`. Both provide a proc-macro attribute that wraps the test body in a runtime.

### 4.1 `tokio::test` — basic async test

Add to `Cargo.toml`:
```toml
[dev-dependencies]
tokio = { version = "1", features = ["full"] }
```

```rust
// src/fetch.rs (simplified)
pub async fn fetch_length(url: &str) -> usize {
    // real impl would use reqwest, etc.
    url.len()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn fetch_length_returns_url_len() {
        let len = fetch_length("https://example.com").await;
        assert_eq!(len, 19);
    }
}
```

### 4.2 Controlling the runtime flavour

```rust
// Single-threaded (current_thread) — deterministic, no parallelism
#[tokio::test(flavor = "current_thread")]
async fn single_thread_test() {
    let result = some_async_fn().await;
    assert!(result.is_ok());
}

// Multi-threaded with a fixed worker count
#[tokio::test(flavor = "multi_thread", worker_threads = 2)]
async fn multi_thread_test() {
    let result = some_parallel_work().await;
    assert_eq!(result, 42);
}
```

### 4.3 Async test with timeout

```rust
use tokio::time::{timeout, Duration};

#[tokio::test]
async fn completes_within_deadline() {
    let result = timeout(
        Duration::from_millis(200),
        some_async_fn(),
    )
    .await;

    assert!(result.is_ok(), "operation timed out");
}
```

### 4.4 Mocking time with `tokio::time::pause`

```rust
use tokio::time::{self, Duration, Instant};

#[tokio::test(start_paused = true)] // clock starts frozen
async fn cache_expires_after_one_second() {
    let cache = Cache::new(Duration::from_secs(1));
    cache.set("k", "v");

    assert_eq!(cache.get("k"), Some("v"));

    time::advance(Duration::from_secs(2)).await; // jump clock forward

    assert_eq!(cache.get("k"), None); // entry should have expired
}
```

---

## 5. Property-Based Tests with `proptest`

Property-based testing generates hundreds of random inputs and verifies invariants (properties)
rather than specific outputs. `proptest` is the most widely-used library for this in Rust.

Add to `Cargo.toml`:
```toml
[dev-dependencies]
proptest = "1"
```

### 5.1 Basic property test

```rust
use proptest::prelude::*;

/// Invariant: reversing twice returns the original.
proptest! {
    #[test]
    fn reverse_twice_is_identity(s in ".*") {
        let reversed: String = s.chars().rev().collect();
        let double_rev: String = reversed.chars().rev().collect();
        prop_assert_eq!(s, double_rev);
    }
}
```

### 5.2 Constrained strategies

```rust
proptest! {
    #[test]
    fn add_is_commutative(a in 0_i32..1000, b in 0_i32..1000) {
        prop_assert_eq!(add(a, b), add(b, a));
    }

    #[test]
    fn add_non_negative_stays_non_negative(a in 0_i32.., b in 0_i32..) {
        prop_assert!(add(a, b) >= 0, "expected non-negative, got {}", add(a, b));
    }
}
```

### 5.3 Custom strategies with `prop_compose!`

```rust
use proptest::prelude::*;

#[derive(Debug)]
struct User {
    name: String,
    age: u8,
}

prop_compose! {
    // Generates a User with a non-empty alphabetic name and age 0–120.
    fn arb_user()(
        name in "[a-zA-Z]{1,32}",
        age in 0_u8..=120,
    ) -> User {
        User { name, age }
    }
}

proptest! {
    #[test]
    fn serialise_round_trips(user in arb_user()) {
        let json = serde_json::to_string(&user).unwrap();
        let back: User = serde_json::from_str(&json).unwrap();
        prop_assert_eq!(user.name, back.name);
        prop_assert_eq!(user.age, back.age);
    }
}
```

### 5.4 Persisting failure cases with `ProptestConfig`

When `proptest` finds a failure it writes a seed file to `proptest-regressions/`. On the next
run it replays the failing case first before generating new inputs.

```rust
use proptest::prelude::*;
use proptest::test_runner::Config;

proptest! {
    // Increase the default case count and set a fixed seed for determinism.
    #![proptest_config(Config {
        cases: 1_000,
        ..Config::default()
    })]

    #[test]
    fn sort_is_stable(mut v in proptest::collection::vec(0_i32..100, 0..50)) {
        let orig = v.clone();
        v.sort();
        // Invariant: every element in the original appears in the sorted output.
        for x in &orig {
            prop_assert!(v.contains(x));
        }
    }
}
```

---

## 6. Test Fixture Helpers

Fixtures set up and tear down test state. Rust's ownership model means teardown often happens
automatically via `Drop`, but explicit helpers keep tests readable.

### 6.1 `tempfile` for filesystem tests

```toml
[dev-dependencies]
tempfile = "3"
```

```rust
use std::fs;
use tempfile::TempDir;

/// Creates a temp directory pre-populated with fixture files.
fn fixture_dir() -> TempDir {
    let dir = tempfile::tempdir().expect("tempdir");
    fs::write(dir.path().join("config.toml"), b"[server]\nport = 8080\n")
        .expect("write config");
    fs::write(dir.path().join("data.json"), b"{\"key\":\"value\"}")
        .expect("write data");
    dir // Drop removes the directory automatically
}

#[test]
fn reads_config_port() {
    let dir = fixture_dir();
    let config = my_crate::load_config(dir.path()).unwrap();
    assert_eq!(config.port, 8080);
}
```

### 6.2 Setup/teardown with a helper struct

```rust
struct DbFixture {
    pub pool: sqlx::PgPool,
    schema: String,
}

impl DbFixture {
    async fn new() -> Self {
        let pool = sqlx::PgPool::connect(&std::env::var("TEST_DATABASE_URL").unwrap())
            .await
            .unwrap();
        let schema = format!("test_{}", uuid::Uuid::new_v4().simple());
        sqlx::query(&format!("CREATE SCHEMA {schema}"))
            .execute(&pool)
            .await
            .unwrap();
        Self { pool, schema }
    }
}

impl Drop for DbFixture {
    fn drop(&mut self) {
        // Synchronous cleanup — use a blocking runtime or tokio::runtime::Handle
        let schema = self.schema.clone();
        let pool = self.pool.clone();
        tokio::task::block_in_place(|| {
            tokio::runtime::Handle::current().block_on(async move {
                sqlx::query(&format!("DROP SCHEMA {schema} CASCADE"))
                    .execute(&pool)
                    .await
                    .ok();
            })
        });
    }
}

#[tokio::test]
async fn inserts_user() {
    let db = DbFixture::new().await;
    // Use db.pool for queries scoped to db.schema
    let id = my_crate::create_user(&db.pool, "alice").await.unwrap();
    assert!(id > 0);
} // Drop runs here — schema is cleaned up automatically
```

### 6.3 Environment variable fixtures

```rust
struct EnvGuard {
    key: &'static str,
    original: Option<String>,
}

impl EnvGuard {
    fn set(key: &'static str, value: &str) -> Self {
        let original = std::env::var(key).ok();
        std::env::set_var(key, value);
        Self { key, original }
    }
}

impl Drop for EnvGuard {
    fn drop(&mut self) {
        match &self.original {
            Some(v) => std::env::set_var(self.key, v),
            None => std::env::remove_var(self.key),
        }
    }
}

#[test]
fn reads_api_key_from_env() {
    let _guard = EnvGuard::set("API_KEY", "test-secret");
    // _guard holds the restore until end of scope
    let key = my_crate::read_api_key().unwrap();
    assert_eq!(key, "test-secret");
}
```

### 6.4 Shared global fixtures with `once_cell`

When initialisation is expensive (e.g., compiling a regex, reading a large fixture file) use
`once_cell::sync::Lazy` to run it exactly once across all tests in the process.

```toml
[dev-dependencies]
once_cell = "1"
```

```rust
use once_cell::sync::Lazy;

static FIXTURE_DATA: Lazy<Vec<String>> = Lazy::new(|| {
    std::fs::read_to_string("tests/fixtures/data.txt")
        .expect("fixture file missing")
        .lines()
        .map(str::to_owned)
        .collect()
});

#[test]
fn fixture_has_expected_lines() {
    assert!(!FIXTURE_DATA.is_empty());
    assert!(FIXTURE_DATA.iter().any(|l| l.contains("expected_token")));
}
```

### 6.5 Fake / stub implementations with traits

```rust
// Production trait
pub trait Mailer: Send + Sync {
    fn send(&self, to: &str, subject: &str, body: &str) -> Result<(), String>;
}

// Fake for tests — captures calls for assertion
#[cfg(test)]
pub struct FakeMailer {
    pub sent: std::sync::Mutex<Vec<(String, String)>>,
}

#[cfg(test)]
impl FakeMailer {
    pub fn new() -> Self {
        Self { sent: std::sync::Mutex::new(Vec::new()) }
    }
}

#[cfg(test)]
impl Mailer for FakeMailer {
    fn send(&self, to: &str, subject: &str, _body: &str) -> Result<(), String> {
        self.sent.lock().unwrap().push((to.to_owned(), subject.to_owned()));
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sends_welcome_email() {
        let mailer = FakeMailer::new();
        my_crate::register_user(&mailer, "alice@example.com").unwrap();
        let sent = mailer.sent.lock().unwrap();
        assert_eq!(sent.len(), 1);
        assert_eq!(sent[0].0, "alice@example.com");
        assert!(sent[0].1.contains("Welcome"));
    }
}
```

---

## See also

- [`references/linting-config.md`](linting-config.md) — `clippy.toml` and `rustfmt.toml` configuration
- [`references/ci-templates.md`](ci-templates.md) — GitHub Actions and GitLab CI templates for `cargo test`
- [`templates/unit_test.rs`](../templates/unit_test.rs) — copy-paste unit test scaffold
- [`templates/criterion_bench.rs`](../templates/criterion_bench.rs) — criterion benchmark scaffold
- [proptest book](https://proptest-rs.github.io/proptest/intro.html)
- [tokio testing guide](https://tokio.rs/tokio/topics/testing)
