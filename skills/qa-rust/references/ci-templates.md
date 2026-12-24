# CI Templates for Rust Projects

Templates for running `cargo test`, `cargo clippy`, `cargo fmt --check`, and criterion benchmark
jobs in GitHub Actions and GitLab CI. Each template is parameterised for Rust edition and
toolchain channel.

---

## Contents

- [GitHub Actions](#github-actions)
- [GitLab CI](#gitlab-ci)
- [Toolchain pin via `rust-toolchain.toml`](#toolchain-pin-via-rust-toolchaintoml)
- [Tips](#tips)

---

## GitHub Actions

### Minimal quality gate (test + clippy + fmt)

```yaml
# .github/workflows/qa-rust.yml
name: Rust QA

on:
  push:
    branches: [main]
  pull_request:

env:
  RUST_EDITION: "2021"           # change to 2018 if needed
  RUST_TOOLCHAIN: "stable"       # stable | beta | nightly | 1.78.0

jobs:
  test:
    name: Test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Install Rust (${{ env.RUST_TOOLCHAIN }})
        uses: dtolnay/rust-toolchain@master
        with:
          toolchain: ${{ env.RUST_TOOLCHAIN }}

      - name: Cache cargo registry
        uses: actions/cache@v4
        with:
          path: |
            ~/.cargo/registry
            ~/.cargo/git
            target
          key: ${{ runner.os }}-cargo-${{ hashFiles('**/Cargo.lock') }}

      - name: cargo test
        run: cargo test --all-features --workspace

  clippy:
    name: Clippy
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Install Rust (${{ env.RUST_TOOLCHAIN }}) with clippy
        uses: dtolnay/rust-toolchain@master
        with:
          toolchain: ${{ env.RUST_TOOLCHAIN }}
          components: clippy

      - name: cargo clippy
        # treat warnings as errors in CI
        run: cargo clippy --all-targets --all-features --workspace -- -D warnings

  fmt:
    name: Format
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Install Rust (${{ env.RUST_TOOLCHAIN }}) with rustfmt
        uses: dtolnay/rust-toolchain@master
        with:
          toolchain: ${{ env.RUST_TOOLCHAIN }}
          components: rustfmt

      - name: cargo fmt --check
        run: cargo fmt --all --check
```

---

### Criterion benchmark job (separate workflow, only on main)

Benchmarks are slow and non-deterministic on shared runners; run them on push to main only,
and capture the output as an artifact rather than asserting specific numbers.

```yaml
# .github/workflows/bench.yml
name: Benchmarks

on:
  push:
    branches: [main]

env:
  RUST_TOOLCHAIN: "stable"

jobs:
  bench:
    name: Criterion benchmarks
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Install Rust (${{ env.RUST_TOOLCHAIN }})
        uses: dtolnay/rust-toolchain@master
        with:
          toolchain: ${{ env.RUST_TOOLCHAIN }}

      - name: Cache cargo registry
        uses: actions/cache@v4
        with:
          path: |
            ~/.cargo/registry
            ~/.cargo/git
            target
          key: ${{ runner.os }}-cargo-bench-${{ hashFiles('**/Cargo.lock') }}

      - name: Run criterion benchmarks
        # --bench flag runs only Criterion bench targets; no --release needed — Criterion sets it
        run: cargo bench --workspace 2>&1 | tee bench-output.txt

      - name: Upload benchmark results
        uses: actions/upload-artifact@v4
        with:
          name: bench-results
          path: |
            bench-output.txt
            target/criterion/
```

---

### Matrix build — multiple toolchains and OS targets

Use this when you need to verify MSRV (minimum supported Rust version) or cross-platform
compatibility.

```yaml
# .github/workflows/matrix.yml
name: Matrix

on: [push, pull_request]

jobs:
  build:
    name: ${{ matrix.os }} / ${{ matrix.toolchain }}
    runs-on: ${{ matrix.os }}
    strategy:
      fail-fast: false
      matrix:
        os: [ubuntu-latest, macos-latest, windows-latest]
        toolchain: [stable, beta, "1.75.0"]   # 1.75.0 = project MSRV
        edition: ["2021"]

    steps:
      - uses: actions/checkout@v4

      - name: Install Rust ${{ matrix.toolchain }}
        uses: dtolnay/rust-toolchain@master
        with:
          toolchain: ${{ matrix.toolchain }}

      - name: cargo test
        run: cargo test --all-features --workspace

      - name: cargo clippy
        if: matrix.toolchain == 'stable'    # clippy only on stable to avoid noise
        run: cargo clippy --all-targets --all-features --workspace -- -D warnings
```

---

## GitLab CI

### Minimal quality gate (test + clippy + fmt)

```yaml
# .gitlab-ci.yml
variables:
  RUST_TOOLCHAIN: "stable"        # stable | beta | nightly | 1.78.0
  RUST_EDITION: "2021"
  CARGO_HOME: "$CI_PROJECT_DIR/.cargo"

default:
  image: "rust:${RUST_TOOLCHAIN}"
  cache:
    key: "$CI_COMMIT_REF_SLUG"
    paths:
      - .cargo/registry/
      - .cargo/git/
      - target/

stages:
  - check

test:
  stage: check
  script:
    - cargo test --all-features --workspace

clippy:
  stage: check
  script:
    - rustup component add clippy
    - cargo clippy --all-targets --all-features --workspace -- -D warnings

fmt:
  stage: check
  script:
    - rustup component add rustfmt
    - cargo fmt --all --check
```

---

### Criterion benchmark job (scheduled, not on every MR)

```yaml
# Append to .gitlab-ci.yml or use a separate include file

bench:
  stage: check
  rules:
    - if: '$CI_PIPELINE_SOURCE == "schedule"'   # only scheduled pipelines
    - if: '$CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH'
  script:
    - cargo bench --workspace 2>&1 | tee bench-output.txt
  artifacts:
    name: "bench-$CI_COMMIT_SHORT_SHA"
    paths:
      - bench-output.txt
      - target/criterion/
    expire_in: 7 days
```

---

### Matrix build — multiple toolchains via parallel jobs

GitLab does not have a native `matrix` key in all runners; use `parallel: matrix` (GitLab ≥ 14.3)
or duplicate jobs for older runners.

```yaml
# .gitlab-ci.yml  (GitLab 14.3+)
variables:
  CARGO_HOME: "$CI_PROJECT_DIR/.cargo"

default:
  cache:
    key: "$RUST_TOOLCHAIN-$CI_COMMIT_REF_SLUG"
    paths:
      - .cargo/registry/
      - target/

test-matrix:
  stage: check
  image: "rust:${RUST_TOOLCHAIN}"
  parallel:
    matrix:
      - RUST_TOOLCHAIN: ["stable", "beta", "1.75.0"]
  script:
    - cargo test --all-features --workspace
```

---

## Toolchain pin via `rust-toolchain.toml`

Commit a `rust-toolchain.toml` at the repository root to pin all contributors and CI to the
same toolchain automatically (both GitHub Actions with `dtolnay/rust-toolchain` and GitLab with
the official `rust` image respect this file when `RUSTUP_TOOLCHAIN` is unset):

```toml
# rust-toolchain.toml
[toolchain]
channel = "1.78.0"          # or "stable"
components = ["rustfmt", "clippy"]
targets = []                # add cross-compilation targets here if needed
```

When this file is present you can remove the explicit toolchain env vars from the CI templates
above and let rustup pick it up automatically.

---

## Tips

| Concern | Recommendation |
|---------|----------------|
| Caching on GitHub Actions | Use `actions/cache` keyed on `Cargo.lock` hash; add `target/` only for large workspaces |
| Caching on GitLab | Set `CARGO_HOME` to a project-local path so it falls inside the GitLab cache volume |
| `--all-features` vs `--no-default-features` | Run both in the matrix to catch feature-flag bugs |
| MSRV enforcement | Pin the minimum version explicitly in the matrix; fail fast if it breaks |
| Benchmark regression detection | Use `cargo-criterion` with `--message-format=json` and a comparison script, or integrate with Bencher.dev |
| Windows CI | Path separators in `CARGO_HOME` and cache keys differ — quote paths and test locally with `act` if possible |
