# Rust Linting Configuration Reference

Companion reference for the `qa-rust` skill. Covers `clippy.toml` and `rustfmt.toml`
configuration — every knob explained with rationale — plus common Clippy lint categories
and known false-positive workarounds.

> **Quick check:** `cargo clippy -- -D warnings` treats every lint warning as a hard error.
> `cargo fmt --check` exits non-zero when formatting differs from `rustfmt.toml`. Both should
> pass in CI before a PR is merged.

---

## Contents

- [1. `clippy.toml` Reference](#1-clippytoml-reference)
- [2. `rustfmt.toml` Reference](#2-rustfmttoml-reference)
- [3. CI Integration](#3-ci-integration)
- [4. `deny.toml` (cargo-deny)](#4-denytoml-cargo-deny)
- [5. Quick Reference](#5-quick-reference)

---

## 1. `clippy.toml` Reference

`clippy.toml` (or `.clippy.toml`) lives at the crate root and configures Clippy's built-in
lints. It is **not** the place to enable or deny lints — do that in `lib.rs` / `main.rs` with
`#![deny(...)]` or via a `.cargo/config.toml` flag. `clippy.toml` tunes the *thresholds* and
*preferences* that shape how individual lints behave.

### 1.1 Annotated `clippy.toml`

```toml
# clippy.toml
# -----------
# Clippy configuration file. Values shown are non-default choices with rationale.

# ── Cognitive complexity ──────────────────────────────────────────────────────
# Clippy's cognitive_complexity lint fires when a function exceeds this value.
# Default is 25; tighter threshold catches hard-to-read functions earlier.
cognitive-complexity-threshold = 15

# ── Function / closure argument counts ───────────────────────────────────────
# Fires too_many_arguments when a function has more than this many parameters.
# Default is 7. Lowering to 6 nudges toward builder patterns or config structs.
too-many-arguments-threshold = 6

# ── Return type complexity ────────────────────────────────────────────────────
# Fires too_many_lines when a function body exceeds this many lines.
# Default is 100. 60 is aggressive but keeps functions scannable.
too-many-lines-threshold = 60

# ── Type complexity ───────────────────────────────────────────────────────────
# Fires type_complexity when a type expression score exceeds this.
# Default is 250. Lower values encourage named type aliases.
type-complexity-threshold = 200

# ── Single-char binding names ─────────────────────────────────────────────────
# List of single-character names that are acceptable (e.g. loop index, math vars).
# Add domain-specific letters here rather than suppressing the lint globally.
allowed-idents-below-min-chars = ["i", "j", "k", "x", "y", "z", "n", "e"]

# ── String-to-enum conversions ────────────────────────────────────────────────
# Fires large_stack_arrays when a stack-allocated array exceeds this byte count.
# Default is 512 KB. Tune down for embedded targets.
array-size-threshold = 524_288

# ── Wildcard imports ──────────────────────────────────────────────────────────
# Controls which modules are exempt from the wildcard_imports lint.
# Prelude-like modules (e.g. a crate's own `prelude`) are legitimate exceptions.
allowed-wildcard-imports = ["crate::prelude"]

# ── Arithmetic overflow ───────────────────────────────────────────────────────
# When true, the integer_arithmetic lint fires on every unchecked arithmetic op.
# Useful for safety-critical code; too noisy for general application code.
arithmetic-side-effects-allowed = []

# ── Enum variant count ────────────────────────────────────────────────────────
# Fires large_enum_variant when an enum has more than this many variants.
# Default is 200. Keep lower to force domain modelling discipline.
enum-variant-size-threshold = 200

# ── Doc coverage ─────────────────────────────────────────────────────────────
# Fires missing_docs_in_private_items only when enabled via lint deny.
# This setting controls whether Clippy also checks re-exported items.
# (No toml key — use #![deny(clippy::missing_docs_in_private_items)] instead.)

# ── Vec initialisation ────────────────────────────────────────────────────────
# Minimum capacity passed to Vec::with_capacity() before the
# large_include_file lint is triggered.
# Default is 1 MB.
max-include-file-size = 1_000_000

# ── MSRV ─────────────────────────────────────────────────────────────────────
# Minimum Supported Rust Version. Clippy uses this to suppress suggestions that
# require a newer Rust than the project targets. Keep in sync with Cargo.toml's
# `rust-version` field.
msrv = "1.75.0"
```

### 1.2 Lint Categories

Clippy ships hundreds of lints organised into groups. Apply groups in `lib.rs` or `main.rs`:

```rust
// Deny the most impactful groups in application / library code.
#![deny(clippy::all)]           // Correctness + style lints enabled by default
#![deny(clippy::pedantic)]      // Stricter style — often worth the noise
#![deny(clippy::nursery)]       // Experimental; some false-positives expected
#![warn(clippy::cargo)]         // Cargo.toml hygiene (missing fields, etc.)

// For safety-critical code, also add:
#![deny(clippy::arithmetic_side_effects)]
#![deny(clippy::indexing_slicing)]
#![deny(clippy::unwrap_used)]
#![deny(clippy::expect_used)]
#![deny(clippy::panic)]
```

| Group | Lints | When to use |
|---|---|---|
| `clippy::all` | ~400 | Always — enabled by default |
| `clippy::pedantic` | ~100 | Libraries and shared crates |
| `clippy::nursery` | ~40 | Opt-in; review each denial individually |
| `clippy::cargo` | ~10 | CI; catches Cargo.toml inconsistencies |
| `clippy::restriction` | ~100 | Individual opt-in only — too opinionated as a group |

### 1.3 Commonly Useful Individual Lints

```rust
// Error-handling discipline
#![deny(clippy::unwrap_used)]           // Use ? or match instead of .unwrap()
#![deny(clippy::expect_used)]           // Document the invariant in code, not a string
#![deny(clippy::panic)]                 // No panics in library code

// Correctness
#![deny(clippy::float_cmp)]             // f64 == f64 is almost always wrong
#![deny(clippy::lossy_float_literal)]   // 3.14_f32 loses precision silently
#![deny(clippy::integer_overflow)]      // Explicit checked/saturating arithmetic

// Performance
#![warn(clippy::inefficient_to_string)] // Prefer format! or Cow when String not needed
#![warn(clippy::large_enum_variant)]    // Box the large variant

// Style
#![warn(clippy::match_wildcard_for_single_variants)] // Exhaustive match > catch-all
#![warn(clippy::redundant_closure_for_method_calls)] // f(|x| foo(x)) → f(foo)
```

### 1.4 Known False Positives and Workarounds

#### `clippy::module_name_repetitions`

Fires when a type name starts with its module name (e.g., `parser::ParserError`). This is
idiomatic Rust — callers use the qualified `parser::Error` form and rustdoc renders it clearly.

```rust
// Suppress at the item level when the name is intentional:
#[allow(clippy::module_name_repetitions)]
pub struct ParserError { /* … */ }

// Or suppress for the whole module in lib.rs:
#![allow(clippy::module_name_repetitions)]
```

#### `clippy::missing_errors_doc`

Fires when a `pub` function returns `Result` but the doc comment lacks an `# Errors` section.
Correct approach: add the section. Suppress only for private or trivial wrappers.

```rust
/// Reads the config file.
///
/// # Errors
///
/// Returns `ConfigError::Io` if the file cannot be opened.
/// Returns `ConfigError::Parse` if the TOML is malformed.
pub fn load_config(path: &Path) -> Result<Config, ConfigError> { /* … */ }
```

#### `clippy::too_many_lines`

Often fires on `match` arms that are legitimately long. Refactor by extracting each arm into a
named function. If the match is data-driven (large state machine), use `#[allow]` with a comment:

```rust
#[allow(clippy::too_many_lines)] // State machine — each arm is a discrete transition
fn dispatch(event: Event) -> State { /* … */ }
```

#### `clippy::wildcard_imports`

Fires on `use foo::*`. Legitimate for test modules (bringing fixtures into scope) and
`prelude`-style re-exports. Suppress at the module level, not globally:

```rust
#[cfg(test)]
mod tests {
    #[allow(clippy::wildcard_imports)]
    use super::*;
    // …
}
```

#### `clippy::cast_precision_loss`

Fires on `as f64` from large integer types. If precision loss is acceptable and documented,
use an allow with a comment:

```rust
let ratio = count as f64 / total as f64; // precision loss acceptable for display
#[allow(clippy::cast_precision_loss)]
```

#### `clippy::must_use_candidate`

Fires on pure functions that return a value without `#[must_use]`. For internal helpers where
callers always use the return value, suppress it:

```rust
#[allow(clippy::must_use_candidate)]
fn compute_hash(data: &[u8]) -> u64 { /* … */ }
```

---

## 2. `rustfmt.toml` Reference

`rustfmt.toml` (or `.rustfmt.toml`) lives at the crate root. Many options require the nightly
toolchain with `unstable_features = true`; stable-only options are marked **stable**.

### 2.1 Annotated `rustfmt.toml`

```toml
# rustfmt.toml
# ------------
# All stable options that differ from rustfmt defaults, with rationale.

# ── Edition ───────────────────────────────────────────────────────────────────
# Must match the edition in Cargo.toml.
# rustfmt uses this to enable edition-specific formatting rules.
edition = "2021"  # stable

# ── Line length ───────────────────────────────────────────────────────────────
# Maximum line width before rustfmt wraps. Default is 100.
# 100 is a good balance for modern wide monitors; tighten to 80 for terminal-only work.
max_width = 100  # stable

# ── Trailing commas ───────────────────────────────────────────────────────────
# "Always"  — every multi-line list ends with a trailing comma (minimises diffs).
# "Never"   — no trailing commas.
# "Vertical"— trailing comma only on vertically formatted items (default).
trailing_comma = "Always"  # stable

# ── Import grouping ───────────────────────────────────────────────────────────
# "Preserve" — keep user-defined import order (default).
# "StdExternalCrate" — std first, then external crates, then crate-local.
imports_granularity = "Crate"  # stable: merge imports from the same crate into one use

# ── Import organisation ────────────────────────────────────────────────────────
group_imports = "StdExternalCrate"  # stable: std → external → local

# ── Struct field alignment ────────────────────────────────────────────────────
# false (default) — no special alignment; consistent with other Rust code.
# true  — aligns struct fields, making the layout visually columnar.
# Avoid true: diffs are noisy when a field name changes length.
struct_field_align_threshold = 0  # stable (0 = off)

# ── Comment wrapping ──────────────────────────────────────────────────────────
# When true, rustfmt wraps long doc comments at max_width.
# Requires unstable features on stable toolchain; leave false in stable configs.
wrap_comments = false  # stable

# ── Blank lines in blocks ─────────────────────────────────────────────────────
# Maximum consecutive blank lines allowed inside a block. Default is 1.
max_width = 100  # (repeated for visibility — set once)

# ── Tab width ─────────────────────────────────────────────────────────────────
# Number of spaces per indentation level. Rust convention is 4.
tab_spaces = 4  # stable

# ── Use fields ────────────────────────────────────────────────────────────────
# When true, rustfmt uses field init shorthand where possible.
use_field_init_shorthand = true  # stable

# ── Match arm blocks ──────────────────────────────────────────────────────────
# "Always"  — always wrap match arm bodies in blocks.
# "Never"   — never add extra blocks.
# "Preserve"— keep existing blocks (default).
match_block_trailing_comma = true  # stable: trailing comma after last match arm block

# ── Brace style ───────────────────────────────────────────────────────────────
# "SameLineWhere" — opening brace on same line (default, idiomatic Rust).
# "AlwaysNextLine"— opening brace on its own line (uncommon).
brace_style = "SameLineWhere"  # stable

# ── Where clause ──────────────────────────────────────────────────────────────
# "WithPredicate" — where clause follows the last predicate on same line.
# "SingleLine"    — where clause on same line as function signature if it fits.
where_single_line = false  # stable: multi-line where is more readable

# ── Unstable features ─────────────────────────────────────────────────────────
# Set true only on nightly to unlock options marked "unstable" above.
# Must be false in CI that uses the stable toolchain.
unstable_features = false  # stable
```

### 2.2 Nightly-only Options (require `unstable_features = true`)

| Option | Default | Recommended | Description |
|---|---|---|---|
| `format_code_in_doc_comments` | `false` | `true` | Formats Rust code blocks inside doc comments |
| `imports_granularity` = `"Module"` | `"Preserve"` | `"Crate"` | Merges imports to crate level |
| `group_imports` | `"Preserve"` | `"StdExternalCrate"` | Orders import groups |
| `wrap_comments` | `false` | `true` | Wraps long comments at `max_width` |
| `format_macro_matchers` | `false` | `true` | Formats macro `=>` arms |

---

## 3. CI Integration

### 3.1 Running Clippy in CI

```bash
# Fail the build on any warning (recommended):
cargo clippy --all-targets --all-features -- -D warnings

# With a specific lint set (use in addition to the above, not instead):
cargo clippy --all-targets -- \
  -D clippy::all \
  -D clippy::pedantic \
  -W clippy::nursery
```

### 3.2 Running rustfmt in CI

```bash
# Check only — do not write files (use in CI):
cargo fmt --all -- --check

# Fix in place (developer workflow):
cargo fmt --all
```

### 3.3 Combined pre-commit hook

```bash
#!/usr/bin/env bash
# .git/hooks/pre-commit
set -euo pipefail

echo "Running rustfmt check…"
cargo fmt --all -- --check

echo "Running Clippy…"
cargo clippy --all-targets --all-features -- -D warnings

echo "Pre-commit checks passed."
```

---

## 4. `deny.toml` (cargo-deny)

For supply-chain and licence auditing, pair Clippy + rustfmt with `cargo-deny`:

```toml
# deny.toml

[advisories]
# Deny crates with known security advisories (RUSTSEC database).
vulnerability = "deny"
unmaintained = "warn"
yanked = "deny"

[licenses]
# Only allow OSI-approved permissive licences.
allow = ["MIT", "Apache-2.0", "BSD-2-Clause", "BSD-3-Clause", "ISC", "Unicode-DFS-2016"]
deny = ["GPL-2.0", "GPL-3.0", "LGPL-2.0", "LGPL-2.1", "LGPL-3.0"]

[bans]
# Deny duplicate versions of the same crate (forces dependency resolution discipline).
multiple-versions = "warn"

[sources]
unknown-registry = "deny"
unknown-git = "deny"
```

Run: `cargo deny check`

---

## 5. Quick Reference

| Command | Purpose |
|---|---|
| `cargo clippy` | Run lints with default settings |
| `cargo clippy -- -D warnings` | Treat every warning as an error |
| `cargo clippy --fix` | Apply machine-applicable suggestions automatically |
| `cargo fmt` | Format all source files in place |
| `cargo fmt -- --check` | Verify formatting without writing (CI) |
| `cargo deny check` | Audit licences and security advisories |

**Suppress a lint for one item** — prefer the most-local scope:

```rust
#[allow(clippy::lint_name)]   // single item
```

**Suppress a lint for a block:**

```rust
#[allow(clippy::lint_name)]
mod generated { /* … */ }
```

**Suppress inline:**

```rust
let x = some_fn(); // clippy::lint_name — reason why this is acceptable
#[allow(clippy::lint_name)]
let x = some_fn();
```

Always add a comment explaining **why** the suppression is warranted — `#[allow]` without
context is a code smell.
