# Go QA CI Templates Reference

Ready-to-copy GitHub Actions and GitLab CI YAML snippets for Go projects. Each snippet is
parameterised for Go version and module path. This file supplements
[`../SKILL.md`](../SKILL.md) — the skill keeps the decision logic; this file holds the
authoritative pipeline templates.

---

## Contents

- [Parameters](#parameters)
- [1. GitHub Actions](#1-github-actions)
- [2. GitLab CI](#2-gitlab-ci)
- [3. Quick-reference: common `go test` flags](#3-quick-reference-common-go-test-flags)
- [4. Caching strategy cheat sheet](#4-caching-strategy-cheat-sheet)

---

## Parameters

All snippets use two placeholder values — substitute them before committing:

| Placeholder | Example | Description |
|---|---|---|
| `$GO_VERSION` | `1.22` | Go toolchain version; must match your `go.mod` `go` directive |
| `$MODULE_PATH` | `github.com/example/myapp` | Your Go module path from `go.mod` |

---

## 1. GitHub Actions

### 1.1 Full QA workflow (test + vet + lint + coverage)

Runs on every pull request and on pushes to `main`. Caches the Go module cache and the
golangci-lint binary cache independently so warm runs complete in under a minute.

```yaml
# .github/workflows/qa-go.yml
name: Go QA

on:
  pull_request:
  push:
    branches: [main]

env:
  GO_VERSION: "$GO_VERSION"     # ← replace with your Go version, e.g. "1.22"

jobs:
  test:
    name: Test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-go@v5
        with:
          go-version: ${{ env.GO_VERSION }}
          # Caches the module download cache (~/.cache/go/mod) and the build cache
          # (~/.cache/go/build) automatically. Safe to leave on for public repos.
          cache: true

      - name: Run tests
        run: go test -race -count=1 ./...
        # -race: enables the data-race detector. Mandatory for concurrent code.
        # -count=1: disables test result caching so every run is a fresh execution.

      - name: Run go vet
        run: go vet ./...

  coverage:
    name: Coverage
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-go@v5
        with:
          go-version: ${{ env.GO_VERSION }}
          cache: true

      - name: Generate coverage report
        run: |
          go test -race -count=1 -coverprofile=coverage.out -covermode=atomic ./...
          go tool cover -func=coverage.out

      - name: Upload coverage artifact
        uses: actions/upload-artifact@v4
        with:
          name: coverage-report
          path: coverage.out
          retention-days: 7

  lint:
    name: Lint
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-go@v5
        with:
          go-version: ${{ env.GO_VERSION }}
          cache: true

      - uses: golangci/golangci-lint-action@v6
        with:
          # Pin the linter version. Floating "latest" causes unpredictable CI failures
          # when new linters are added with rules enabled by default.
          version: v1.59.1
          # Only report issues introduced by the current PR (not pre-existing issues).
          only-new-issues: true
          # Emit GitHub inline annotations on the PR diff view.
          args: --out-format github-actions
```

---

### 1.2 Test-only workflow (minimal)

Use when you want a lightweight check without linting — for example, on a library that
enforces lint locally but not in CI.

```yaml
# .github/workflows/test.yml
name: Test

on:
  pull_request:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-go@v5
        with:
          go-version: "$GO_VERSION"   # ← replace with your Go version
          cache: true

      - run: go test -race -count=1 ./...
```

---

### 1.3 Matrix test (multiple Go versions)

Use when your library must support multiple Go versions (e.g. the two latest stable releases).

```yaml
# .github/workflows/matrix-test.yml
name: Matrix Test

on:
  pull_request:
  push:
    branches: [main]

jobs:
  test:
    name: Test Go ${{ matrix.go }}
    runs-on: ubuntu-latest
    strategy:
      fail-fast: false          # let all matrix legs run even if one fails
      matrix:
        go: ["1.21", "1.22"]   # ← replace with the versions you support

    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-go@v5
        with:
          go-version: ${{ matrix.go }}
          cache: true

      - run: go test -race -count=1 ./...
```

---

### 1.4 Release workflow (tag-triggered binary build)

Builds platform binaries and attaches them to a GitHub Release when a `v*` tag is pushed.
Replace `$MODULE_PATH` with your module path and adjust the `BINARY_NAME` env var.

```yaml
# .github/workflows/release.yml
name: Release

on:
  push:
    tags:
      - "v*"

env:
  GO_VERSION: "$GO_VERSION"         # ← replace
  BINARY_NAME: myapp                # ← replace with your binary name

jobs:
  release:
    runs-on: ubuntu-latest
    permissions:
      contents: write               # required to create a GitHub Release
    strategy:
      matrix:
        include:
          - goos: linux
            goarch: amd64
          - goos: linux
            goarch: arm64
          - goos: darwin
            goarch: amd64
          - goos: darwin
            goarch: arm64
          - goos: windows
            goarch: amd64

    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-go@v5
        with:
          go-version: ${{ env.GO_VERSION }}
          cache: true

      - name: Build
        env:
          GOOS: ${{ matrix.goos }}
          GOARCH: ${{ matrix.goarch }}
          CGO_ENABLED: "0"          # static binary; remove if cgo is required
        run: |
          EXT=""
          [ "$GOOS" = "windows" ] && EXT=".exe"
          go build -trimpath \
            -ldflags="-s -w -X $MODULE_PATH/internal/version.Version=${GITHUB_REF_NAME}" \
            -o dist/${{ env.BINARY_NAME }}-${{ matrix.goos }}-${{ matrix.goarch }}${EXT} \
            ./cmd/${{ env.BINARY_NAME }}

      - name: Upload release asset
        uses: softprops/action-gh-release@v2
        with:
          files: dist/*
```

---

## 2. GitLab CI

### 2.1 Full QA pipeline (test + vet + lint + coverage)

Uses the official `golang` Docker image and caches the Go module cache between pipeline runs.

```yaml
# .gitlab-ci.yml
image: golang:$GO_VERSION   # ← replace with your Go version, e.g. golang:1.22

stages:
  - qa

variables:
  GOPATH: "$CI_PROJECT_DIR/.cache/go"
  GOFLAGS: "-mod=readonly"
  # Disable CGO for reproducible builds in the alpine-based image.
  CGO_ENABLED: "0"

.go-cache: &go-cache
  cache:
    key: go-$CI_COMMIT_REF_SLUG
    paths:
      - .cache/go/pkg/mod    # module download cache
      - .cache/go/build      # build cache

test:
  stage: qa
  <<: *go-cache
  script:
    - go test -race -count=1 -coverprofile=coverage.out -covermode=atomic ./...
    - go tool cover -func=coverage.out
  artifacts:
    reports:
      coverage_report:
        coverage_format: cobertura
        path: coverage.xml
    paths:
      - coverage.out
    expire_in: 7 days
  coverage: '/total:\s+\(statements\)\s+(\d+\.\d+)%/'
  # The regex above extracts the total coverage percentage for the GitLab badge.

vet:
  stage: qa
  <<: *go-cache
  script:
    - go vet ./...

lint:
  stage: qa
  # Use the golangci-lint image directly — avoids installing it on every run.
  image: golangci/golangci-lint:v1.59.1
  <<: *go-cache
  script:
    # --out-format gitlab emits a GitLab Code Quality report (JSON).
    - golangci-lint run --out-format gitlab ./... | tee gl-code-quality-report.json
  artifacts:
    reports:
      codequality: gl-code-quality-report.json
    expire_in: 7 days
  allow_failure: false
```

---

### 2.2 Minimal test-only pipeline

```yaml
# .gitlab-ci.yml
image: golang:$GO_VERSION   # ← replace with your Go version

stages:
  - test

variables:
  GOPATH: "$CI_PROJECT_DIR/.cache/go"
  CGO_ENABLED: "0"

test:
  stage: test
  cache:
    key: go-$CI_COMMIT_REF_SLUG
    paths:
      - .cache/go/pkg/mod
  script:
    - go test -race -count=1 ./...
```

---

### 2.3 Release pipeline (tag-triggered binary build)

Builds Linux amd64 and arm64 binaries and attaches them to a GitLab Release when a `v*` tag
is created. Requires a `CI_JOB_TOKEN` with the `write_repository` scope and the GitLab
Release CLI (`release-cli`).

```yaml
# .gitlab-ci.yml (release job excerpt — add after your test/lint stages)
stages:
  - qa
  - release

variables:
  BINARY_NAME: myapp            # ← replace with your binary name
  GO_VERSION: "$GO_VERSION"     # ← replace with your Go version

build:
  stage: release
  image: golang:$GO_VERSION
  rules:
    - if: $CI_COMMIT_TAG =~ /^v/   # only run on version tags
  variables:
    CGO_ENABLED: "0"
  script:
    - |
      for GOARCH in amd64 arm64; do
        GOOS=linux go build -trimpath \
          -ldflags="-s -w -X $MODULE_PATH/internal/version.Version=${CI_COMMIT_TAG}" \
          -o dist/${BINARY_NAME}-linux-${GOARCH} \
          ./cmd/${BINARY_NAME}
      done
  artifacts:
    paths:
      - dist/
    expire_in: 1 day

release:
  stage: release
  image: registry.gitlab.com/gitlab-org/release-cli:latest
  needs: [build]
  rules:
    - if: $CI_COMMIT_TAG =~ /^v/
  script:
    - echo "Creating release $CI_COMMIT_TAG"
  release:
    tag_name: $CI_COMMIT_TAG
    name: "Release $CI_COMMIT_TAG"
    description: "Automated release for $CI_COMMIT_TAG"
    assets:
      links:
        - name: "$BINARY_NAME-linux-amd64"
          url: "$CI_PROJECT_URL/-/jobs/artifacts/$CI_COMMIT_TAG/raw/dist/$BINARY_NAME-linux-amd64?job=build"
        - name: "$BINARY_NAME-linux-arm64"
          url: "$CI_PROJECT_URL/-/jobs/artifacts/$CI_COMMIT_TAG/raw/dist/$BINARY_NAME-linux-arm64?job=build"
```

---

## 3. Quick-reference: common `go test` flags

| Flag | Purpose |
|---|---|
| `-race` | Enable the data-race detector. Always use in CI. |
| `-count=1` | Disable test result caching — force a fresh run every time. |
| `-coverprofile=coverage.out` | Write per-statement coverage data to a file. |
| `-covermode=atomic` | Thread-safe coverage counters. Required when combined with `-race`. |
| `-run TestFoo` | Run only tests whose name matches the regex `TestFoo`. |
| `-timeout 5m` | Override the default 10-minute test timeout. |
| `-short` | Skip long-running tests that call `testing.Short()`. |
| `-v` | Verbose output — print each test name and its pass/fail result. |
| `-bench ./...` | Run all benchmarks (disabled by default). |
| `-benchmem` | Include memory allocation statistics in benchmark output. |

---

## 4. Caching strategy cheat sheet

| Scenario | GitHub Actions | GitLab CI |
|---|---|---|
| Module download cache | `setup-go` `cache: true` (automatic) | Cache `.cache/go/pkg/mod` |
| Build cache | `setup-go` `cache: true` (automatic) | Cache `.cache/go/build` |
| golangci-lint cache | `golangci-lint-action` manages it | Mount `.cache/golangci-lint` |
| Cache key granularity | Per `go.sum` hash (handled by action) | Per branch slug (`$CI_COMMIT_REF_SLUG`) |

> **Tip:** In GitLab CI, set `GOPATH: "$CI_PROJECT_DIR/.cache/go"` so the module cache lands
> inside the project directory and is picked up by the `cache.paths` list automatically.
