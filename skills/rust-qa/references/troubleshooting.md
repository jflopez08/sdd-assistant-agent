# Troubleshooting — `rust-qa`

Common failure modes encountered when running Cargo testing, Clippy linting, `rustfmt`
formatting, and unsafe-code audits through the `rust-qa` skill, with diagnostic steps and
remediation actions.

---

## Contents

- [Failure Mode 1 — `qa-runner-rust` Persona Missing or Subagent Output Malformed](#failure-mode-1--qa-runner-rust-persona-missing-or-subagent-output-malformed)
- [Failure Mode 2 — `Cargo.toml` Not Found or Missing Toolchain Components](#failure-mode-2--cargotoml-not-found-or-missing-toolchain-components)
- [Failure Mode 3 — Clippy Warnings Promoted to Errors Fail CI](#failure-mode-3--clippy-warnings-promoted-to-errors-fail-ci)
- [Failure Mode 4 — `rustfmt` Formatting Drift or Unstable Config Options](#failure-mode-4--rustfmt-formatting-drift-or-unstable-config-options)
- [Failure Mode 5 — Undocumented `unsafe` Blocks or Missing Safety Comments](#failure-mode-5--undocumented-unsafe-blocks-or-missing-safety-comments)
- [See Also](#see-also)

---

## Failure Mode 1 — `qa-runner-rust` Persona Missing or Subagent Output Malformed

**Symptom**

Delegation fails because `qa-runner-rust.md` is not present in `~/.bob/agents/`, or the spawned
subagent returns prose instead of the JSON summary specified in
[`subagent-guide.md`](subagent-guide.md).

**Diagnosis**

1. Verify whether the persona file is installed:
   ```bash
   ls -la "$HOME/.bob/agents/qa-runner-rust.md"
   ```
2. Check that the returned payload is valid JSON containing the required check statuses and failure details.

**Remediation**

- On malformed or failed output, re-delegate **once** with specific corrections.
- If the persona is missing or fails twice, run the read-only Rust checks inline (`cargo test`, `cargo clippy --all-targets -- -D warnings`, `cargo fmt -- --check`) with the same rules, and inform the user that delegation did not complete along with the reason.
- Never make a third delegation attempt.

---

## Failure Mode 2 — `Cargo.toml` Not Found or Missing Toolchain Components

**Symptom**

`cargo test` fails with `error: could not find Cargo.toml`, or `cargo clippy` / `cargo fmt`
fails with `no such command: clippy` or `component 'rustfmt' is not installed`.

**Diagnosis**

1. Locate `Cargo.toml` manifests in the repository:
   ```bash
   find . -maxdepth 3 -name Cargo.toml
   ```
2. Inspect installed `rustup` toolchain and components:
   ```bash
   rustc --version && cargo --version
   rustup component list --installed
   ```

**Remediation**

- If `Cargo.toml` lives in a subdirectory, pass that path as `repositoryPath` when re-running QA.
- If `clippy` or `rustfmt` is missing, report it as unavailable rather than silently skipping the check. Ask the user via `ask_followup_question` before installing components with `rustup component add clippy rustfmt`.
- Do not modify `rust-toolchain.toml` during read-only QA runs.

---

## Failure Mode 3 — Clippy Warnings Promoted to Errors Fail CI

**Symptom**

`cargo clippy --all-targets -- -D warnings` exits non-zero because pedantic, style, or
correctness lints are promoted to errors.

**Diagnosis**

1. List affected lint codes and file locations (read-only):
   ```bash
   cargo clippy --all-targets --message-format=short -- -D warnings
   ```
2. Inspect `[lints.clippy]` in `Cargo.toml` and any `clippy.toml` configuration:
   ```bash
   grep -n -A 15 '\[lints\.clippy\]' Cargo.toml 2>/dev/null || true
   ls -la clippy.toml .clippy.toml 2>/dev/null || true
   ```

**Remediation**

- Report exact lint names, file paths, and line numbers without mutating source files during read-only QA runs.
- Never add blanket `#[allow(...)]` attributes or downgrade `-D warnings` without explicit user approval.
- Consult [`linting-config.md`](linting-config.md) when proposing rule adjustments or targeted fixes.

---

## Failure Mode 4 — `rustfmt` Formatting Drift or Unstable Config Options

**Symptom**

`cargo fmt -- --check` exits `1` showing formatting diffs, or emits warnings about unstable
options inside `rustfmt.toml` on the stable toolchain.

**Diagnosis**

1. Preview formatting drift (read-only):
   ```bash
   cargo fmt -- --check
   ```
2. Check for `rustfmt.toml` and confirm active toolchain channel:
   ```bash
   ls -la rustfmt.toml .rustfmt.toml 2>/dev/null || true
   rustup show active-toolchain
   ```

**Remediation**

- During read-only QA runs, report the files with diffs without running `cargo fmt`. Offer to format only when the user authorizes edits.
- If unstable `rustfmt.toml` keys trigger warnings on stable Rust, report them and consult [`linting-config.md`](linting-config.md) to align options with stable defaults.

---

## Failure Mode 5 — Undocumented `unsafe` Blocks or Missing Safety Comments

**Symptom**

Unsafe-code audit flags `unsafe {` blocks lacking `// SAFETY:` invariant comments, or
`#![deny(unsafe_code)]` fails compilation in crates that forbid unsafe code.

**Diagnosis**

1. Search source files for `unsafe` usage:
   ```bash
   grep -rn '\bunsafe\b' src/ tests/ 2>/dev/null || echo "No unsafe occurrences found"
   ```
2. Verify whether `#![deny(unsafe_code)]` or `unsafe_code = "forbid"` is set:
   ```bash
   grep -rn 'unsafe_code' Cargo.toml src/ 2>/dev/null || true
   ```

**Remediation**

- List every `unsafe` block missing a clear `// SAFETY:` comment explaining the invariants upheld by the caller and block.
- Never suppress unsafe findings with `#[allow(unsafe_code)]` or delete existing `#[test]` cases without explicit user approval.
- Consult [`unsafe-guidelines.md`](unsafe-guidelines.md) for required safety-comment phrasing and safe-abstraction patterns.

---

## See Also

- [`companion-skills.md`](companion-skills.md) — skills to invoke alongside `rust-qa`
- [`subagent-guide.md`](subagent-guide.md) — `qa-runner-rust` call pattern, schema, and fallback rules
- [`testing-patterns.md`](testing-patterns.md) — unit, integration, async, doc test, and `proptest` patterns
- [`linting-config.md`](linting-config.md) — annotated `clippy.toml` and `rustfmt.toml` reference
- [`unsafe-guidelines.md`](unsafe-guidelines.md) — `unsafe` invariants and safety-comment rules
- [`ci-templates.md`](ci-templates.md) — GitHub Actions, GitLab CI, and pre-commit templates
- [`quick-reference-details.md`](quick-reference-details.md) — concise CLI flags and pattern snippets
