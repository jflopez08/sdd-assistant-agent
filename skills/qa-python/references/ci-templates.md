# CI Templates Reference

GitHub Actions and GitLab CI templates for `pytest`, `ruff check`, `ruff format --check`, and
`mypy`; includes matrix strategy examples for multiple Python versions.

---

## Contents

- [1 — GitHub Actions — single-version workflow](#1--github-actions--single-version-workflow)
- [2 — GitHub Actions — matrix strategy (multiple Python versions)](#2--github-actions--matrix-strategy-multiple-python-versions)
- [3 — GitHub Actions — reusable workflow](#3--github-actions--reusable-workflow)
- [4 — GitLab CI — single-version pipeline](#4--gitlab-ci--single-version-pipeline)
- [5 — GitLab CI — matrix strategy (parallel jobs)](#5--gitlab-ci--matrix-strategy-parallel-jobs)
- [6 — Job ordering and dependency patterns](#6--job-ordering-and-dependency-patterns)
- [7 — Caching strategies](#7--caching-strategies)
- [8 — Quick reference — command flags](#8--quick-reference--command-flags)

---

## 1 — GitHub Actions — single-version workflow

Minimal workflow that runs linting and tests on every push and pull request.

```yaml
# .github/workflows/qa.yml
name: QA

on:
  push:
    branches: ["main"]
  pull_request:

jobs:
  qa:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v4

      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: "3.12"

      - name: Install dependencies
        run: |
          python -m pip install --upgrade pip
          pip install -e ".[dev]"
          # Or, if you use a requirements file:
          # pip install -r requirements-dev.txt

      # ── Linting ───────────────────────────────────────────────────────────────
      - name: ruff check
        run: ruff check .
        # Exits non-zero on any lint violation; use --output-format=github for
        # inline annotation support in PR diff views.

      - name: ruff format check
        run: ruff format --check .
        # Does NOT reformat files; only reports files that would change.
        # Remove --check to auto-fix (not recommended in CI — commit the fix locally).

      # ── Type checking ─────────────────────────────────────────────────────────
      - name: mypy
        run: mypy .
        # mypy reads configuration from mypy.ini, setup.cfg [mypy], or pyproject.toml [tool.mypy].
        # --strict is recommended for new projects; add per-module overrides for legacy code.

      # ── Tests ─────────────────────────────────────────────────────────────────
      - name: pytest
        run: pytest --tb=short -q
        # --tb=short: compact tracebacks; use --tb=long for local debugging
        # -q: quiet output; remove for verbose CI logs
        # Add --cov=src --cov-report=xml for coverage uploads (see below)
```

---

## 2 — GitHub Actions — matrix strategy (multiple Python versions)

Use a matrix to validate compatibility across the Python versions your project supports.

```yaml
# .github/workflows/qa-matrix.yml
name: QA matrix

on:
  push:
    branches: ["main"]
  pull_request:

jobs:
  qa:
    runs-on: ubuntu-latest

    strategy:
      fail-fast: false          # Continue other matrix legs even if one fails
      matrix:
        python-version: ["3.9", "3.10", "3.11", "3.12"]
        # Add more axes if needed, e.g. os: [ubuntu-latest, windows-latest, macos-latest]

    steps:
      - uses: actions/checkout@v4

      - name: Set up Python ${{ matrix.python-version }}
        uses: actions/setup-python@v5
        with:
          python-version: ${{ matrix.python-version }}
          cache: pip              # Built-in pip cache; see section 7 for advanced caching

      - name: Install dependencies
        run: |
          python -m pip install --upgrade pip
          pip install -e ".[dev]"

      - name: ruff check
        run: ruff check .

      - name: ruff format check
        run: ruff format --check .

      - name: mypy
        run: mypy .
        # mypy target-version must be compatible with the lowest supported Python.
        # Set python_version in mypy.ini rather than relying on the runner's Python.

      - name: pytest
        run: pytest --tb=short -q

  # Optional: run a single coverage upload job on the latest Python only
  coverage:
    needs: qa
    runs-on: ubuntu-latest
    if: github.event_name == 'push'   # Only on pushes to main, not PRs

    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-python@v5
        with:
          python-version: "3.12"
          cache: pip

      - run: |
          python -m pip install --upgrade pip
          pip install -e ".[dev]"
          pip install coverage[toml]

      - name: Run tests with coverage
        run: pytest --cov=src --cov-report=xml -q

      - name: Upload coverage to Codecov
        uses: codecov/codecov-action@v4
        with:
          files: coverage.xml
          fail_ci_if_error: false   # Do not fail the build for coverage upload errors
```

### Matrix exclusions and inclusions

```yaml
strategy:
  matrix:
    python-version: ["3.9", "3.10", "3.11", "3.12"]
    os: [ubuntu-latest, windows-latest, macos-latest]
    exclude:
      # 3.9 on Windows has known pip resolver issues in this project
      - python-version: "3.9"
        os: windows-latest
    include:
      # Add an extra experimental leg without failing the build
      - python-version: "3.13-dev"
        os: ubuntu-latest
        continue-on-error: true
```

---

## 3 — GitHub Actions — reusable workflow

Extract the QA steps into a reusable workflow so multiple repositories can call it.

```yaml
# .github/workflows/_qa-reusable.yml
# Called by other workflows via `uses:` — not triggered directly.
name: QA (reusable)

on:
  workflow_call:
    inputs:
      python-version:
        description: Python version to test against
        type: string
        default: "3.12"
      working-directory:
        description: Directory containing pyproject.toml / setup.cfg
        type: string
        default: "."

jobs:
  qa:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: ${{ inputs.working-directory }}

    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-python@v5
        with:
          python-version: ${{ inputs.python-version }}
          cache: pip

      - run: pip install -e ".[dev]"

      - run: ruff check .
      - run: ruff format --check .
      - run: mypy .
      - run: pytest --tb=short -q
```

```yaml
# .github/workflows/qa.yml  (caller in any repo)
name: QA

on: [push, pull_request]

jobs:
  qa:
    uses: your-org/shared-workflows/.github/workflows/_qa-reusable.yml@main
    with:
      python-version: "3.12"
```

---

## 4 — GitLab CI — single-version pipeline

```yaml
# .gitlab-ci.yml
image: python:3.12-slim

# ── Default settings applied to all jobs unless overridden ────────────────────
default:
  before_script:
    - python -m pip install --upgrade pip
    - pip install -e ".[dev]"
  cache:
    key: "$CI_COMMIT_REF_SLUG"
    paths:
      - .cache/pip
    policy: pull-push          # Upload cache on first run, pull on subsequent runs

variables:
  PIP_CACHE_DIR: "$CI_PROJECT_DIR/.cache/pip"

stages:
  - lint
  - typecheck
  - test

# ── Lint ──────────────────────────────────────────────────────────────────────
ruff-check:
  stage: lint
  script:
    - ruff check .

ruff-format:
  stage: lint
  script:
    - ruff format --check .

# ── Type checking ─────────────────────────────────────────────────────────────
mypy:
  stage: typecheck
  script:
    - mypy .
  # Type checking runs after lint to avoid running on code with known syntax issues

# ── Tests ─────────────────────────────────────────────────────────────────────
pytest:
  stage: test
  script:
    - pytest --tb=short -q --junitxml=report.xml
  artifacts:
    when: always                # Upload the report even if the job fails
    reports:
      junit: report.xml         # GitLab parses this for inline test failure annotations
    expire_in: 1 week
```

---

## 5 — GitLab CI — matrix strategy (parallel jobs)

GitLab uses `parallel: matrix` (available in GitLab 13.3+) to fan out jobs across a value matrix.

```yaml
# .gitlab-ci.yml
stages:
  - lint
  - test

# ── Lint runs once on the default image ───────────────────────────────────────
ruff-check:
  stage: lint
  image: python:3.12-slim
  before_script:
    - pip install ruff
  script:
    - ruff check .

ruff-format:
  stage: lint
  image: python:3.12-slim
  before_script:
    - pip install ruff
  script:
    - ruff format --check .

# ── Tests run in parallel across Python versions ──────────────────────────────
pytest:
  stage: test
  parallel:
    matrix:
      - PYTHON_VERSION: ["3.9", "3.10", "3.11", "3.12"]
  image: python:${PYTHON_VERSION}-slim
  before_script:
    - python -m pip install --upgrade pip
    - pip install -e ".[dev]"
  script:
    - pytest --tb=short -q --junitxml=report-${PYTHON_VERSION}.xml
  artifacts:
    when: always
    reports:
      junit: report-${PYTHON_VERSION}.xml
    expire_in: 1 week
  # Each matrix combination creates a separate job, visible individually in the pipeline UI.
  # Example jobs: pytest: [3.9], pytest: [3.10], pytest: [3.11], pytest: [3.12]

# ── mypy runs on the minimum supported Python for strictest compat check ──────
mypy:
  stage: test
  image: python:3.9-slim
  before_script:
    - pip install -e ".[dev]"
  script:
    - mypy .
  needs: []   # Run concurrently with pytest matrix, not waiting for it
```

### Multi-axis matrix (Python version × OS)

GitLab CI does not have a native "OS matrix" the way GitHub Actions does, but you can combine
multiple variables in `parallel: matrix`:

```yaml
pytest:
  stage: test
  parallel:
    matrix:
      - PYTHON_VERSION: ["3.11", "3.12"]
        RUNNER_TAG: ["linux", "windows"]   # Requires runners with these tags registered
  tags:
    - $RUNNER_TAG
  image: python:${PYTHON_VERSION}-slim     # Image only applies to Linux runners
  script:
    - pytest --tb=short -q
```

---

## 6 — Job ordering and dependency patterns

### GitHub Actions — `needs`

```yaml
jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: |
          pip install ruff
          ruff check .
          ruff format --check .

  typecheck:
    runs-on: ubuntu-latest
    needs: lint          # Only runs if lint passes
    steps:
      - uses: actions/checkout@v4
      - run: |
          pip install -e ".[dev]"
          mypy .

  test:
    runs-on: ubuntu-latest
    needs: lint          # Runs in parallel with typecheck, both after lint
    steps:
      - uses: actions/checkout@v4
      - run: |
          pip install -e ".[dev]"
          pytest --tb=short -q
```

### GitLab CI — `needs`

```yaml
stages: [lint, check, test]

ruff:
  stage: lint
  script: [ruff check ., ruff format --check .]

mypy:
  stage: check
  needs: [ruff]         # Explicit DAG dependency — overrides stage ordering
  script: [mypy .]

pytest:
  stage: test
  needs: [ruff]         # Run after lint only, not waiting for mypy
  script: [pytest --tb=short -q]
```

---

## 7 — Caching strategies

### GitHub Actions — pip cache via `setup-python`

```yaml
- uses: actions/setup-python@v5
  with:
    python-version: "3.12"
    cache: pip                       # Caches ~/.cache/pip keyed on requirements files
    cache-dependency-path: |         # List all files that affect dependencies
      pyproject.toml
      requirements-dev.txt
```

### GitHub Actions — manual cache for virtual environments

```yaml
- name: Cache virtualenv
  uses: actions/cache@v4
  with:
    path: .venv
    key: venv-${{ runner.os }}-${{ matrix.python-version }}-${{ hashFiles('pyproject.toml') }}
    restore-keys: |
      venv-${{ runner.os }}-${{ matrix.python-version }}-

- name: Create venv and install
  run: |
    python -m venv .venv
    .venv/bin/pip install -e ".[dev]"
```

### GitLab CI — pip cache

```yaml
variables:
  PIP_CACHE_DIR: "$CI_PROJECT_DIR/.cache/pip"

cache:
  key:
    files:
      - pyproject.toml          # Cache invalidates when this file changes
  paths:
    - .cache/pip
```

---

## 8 — Quick reference — command flags

| Tool | Command | Key flags |
|------|---------|-----------|
| ruff | `ruff check .` | `--output-format=github` for inline PR annotations; `--fix` to auto-apply safe fixes (local only) |
| ruff | `ruff format --check .` | Omit `--check` to reformat in place (local only) |
| mypy | `mypy .` | `--strict` enables all optional checks; `--show-error-codes` aids suppression; `--ignore-missing-imports` silences missing stub errors |
| pytest | `pytest` | `--tb=short` compact tracebacks; `--q` quiet; `-x` stop on first failure; `--cov=src` enable coverage; `--junitxml=report.xml` JUnit output for CI |

### Recommended CI flags vs local flags

```bash
# CI — fail fast, structured output
ruff check . --output-format=github
ruff format --check .
mypy . --show-error-codes
pytest --tb=short -q --junitxml=report.xml

# Local development — auto-fix where safe
ruff check . --fix
ruff format .
mypy . --show-error-codes
pytest --tb=long -v
```
