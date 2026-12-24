---
name: qa-python
description: Comprehensive Python quality assurance guidance covering testing (pytest), linting (ruff), type checking (mypy/pyright), formatting, and code quality. Use when the user asks for test creation, type annotations, linting setup, code quality improvements, or CI/CD quality checks for Python projects. Also trigger for phrases like "write a pytest test", "set up ruff", "add type hints", "configure mypy", "parametrize a test", "add fixtures", or "Python coverage".
metadata:
  author: "Product Excellence Office"
  version: "1.25.0"
  display_name: Python QA
  short_description: Comprehensive Python QA — pytest, ruff, mypy/pyright, fixtures, parametrization, and CI/CD integration.
  iconName: checkmark
  example_prompts:
    - "Write pytest tests for this Python function"
    - "Set up ruff linting for my Python project"
    - "Add type hints and configure mypy"
    - "Create parametrized test cases with pytest"
    - "Configure pre-commit hooks for Python"
---

Comprehensive Python quality assurance covering testing, linting, type checking, and code quality.
Prefer automated tooling and clear standards.

> **Companion references** (created in T12-02 – T12-05 / T12-06 – T12-11):
> - `references/testing-patterns.md` — parametrize, fixtures, async, snapshot patterns
> - `references/linting-config.md` — full `ruff.toml` and `mypy.ini` with rule explanations
> - `references/ci-templates.md` — GitHub Actions and GitLab CI workflow templates
> - `references/type-annotation-guide.md` — Protocol, TypeVar, overload, typing_extensions
> - [`references/quick-reference-details.md`](references/quick-reference-details.md) — core pytest snippets, plugin table, minimal ruff/mypy/pyright/black/CI configs, dev deps
> - [`references/troubleshooting.md`](references/troubleshooting.md) — common failure modes, diagnostics, and remediation steps
> - `templates/test_module.py` — annotated test file template
> - `templates/conftest.py` — project conftest template
> - `templates/pyproject_qa.toml` — minimal QA pyproject.toml
> - `templates/pre_commit_config.yaml` — pre-commit hook config
> - `templates/ruff_toml.toml` — ruff configuration template
> - `templates/mypy_ini.ini` — mypy configuration template
> - `templates/pyrightconfig.json` — pyright configuration template

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Never weaken, skip, or delete existing tests or suppress lint/type errors without explicit user approval. | Do not remove assertions, add `@pytest.mark.skip`, or scatter blanket `# type: ignore` or `# noqa`. |
| Never modify source files or run git commands during read-only QA verification runs. | Do not mutate production code or stage/commit files while running checks. |

## Use When

Activate this skill when the user:
- asks for test creation, coverage improvements, or TDD guidance
- needs help with pytest fixtures, mocking, or parametrization
- wants linting, formatting, or type checking setup (ruff, mypy, pyright)
- needs CI/CD quality check configuration
- wants pre-commit hooks for automatic quality enforcement

## Do Not Use When

- Go or Rust quality assurance — use `qa-go` or `qa-rust`.
- Full task verification orchestration across toolchains — use `task-verify`.

## Routed From

| Upstream | Why it routes here |
|----------|--------------------|
| task-verify | Step 4 Python test, lint, and type-check verification |
| task-implement | Writing pytest tests or running QA checks during implementation |
| task-merge | Re-running Python tests during Phase 2 code review |
| User request | Direct Python testing, linting, typing, or CI QA setup |

## Operating Assumptions

- The target project has Python tooling configured (`pyproject.toml`, `setup.py`, or `tests/`).
- Required CLI tools (`pytest`, `ruff`, `mypy`, or `pyright`) are installed in the active environment.
- Read-only QA runs do not modify production files or execute Git commands.

## Quality assurance tools

| Tool | Role | Key feature |
|------|------|-------------|
| pytest | Testing | Fixtures, parametrize, plugins |
| ruff | Lint + Format | Replaces flake8/isort/black |
| mypy | Type checking | Mature, broad ecosystem |
| pyright | Type checking | Faster, stricter, VS Code native |

Choose **ruff** for linting and formatting. Choose **mypy** for mature CI pipelines or **pyright**
for strict mode + IDE integration. Use both only when needed.

## Testing with pytest

### File structure

```text
tests/
├── __init__.py
├── conftest.py          # shared fixtures
├── test_module.py
├── test_integration.py
└── fixtures/
    ├── sample.csv
    └── test_data.json
```

### Naming

- Files: `test_*.py` or `*_test.py`
- Functions: `test_<function>_<scenario>_<expected>`
- Classes: `Test<ClassName>` (optional grouping)

### Test shape — AAA pattern

```python
def test_calculate_sum_with_positives_returns_total():
    # Arrange
    items = [1, 2, 3]
    # Act
    result = calculate_sum(items)
    # Assert
    assert result == 6
```

### Core testing patterns

Cover parametrized tests (`@pytest.mark.parametrize`), fixtures (`@pytest.fixture` and `tmp_path`), exception checks (`pytest.raises`), and mocking (`unittest.mock.patch` or `pytest-mock`'s `mocker`). See [`references/quick-reference-details.md`](references/quick-reference-details.md#core-testing-examples) for inline snippets and [`references/testing-patterns.md`](references/testing-patterns.md) for full patterns (fixture scopes, async, snapshot).

## Project-type patterns

### Data-processing tools
Test: happy path, empty / `None` input, malformed input, boundary values,
file I/O (missing files, permissions), transformation correctness.

### CLI tools
Test exit codes, stdout/stderr content, required vs optional args, invalid input.
Use subprocess or the framework's native CLI test helpers.

### API endpoints
Test: 200/201 successes, 400/404/500 errors, request validation, auth, rate limiting,
response schema.

### External systems
Mock network, database, and subprocess boundaries in unit tests. Use
[`responses`](https://github.com/getsentry/responses) for HTTP or `pytest-mock` for general mocking.

## Coverage checklist

- [ ] Public functions covered
- [ ] Happy paths and edge cases
- [ ] Error handling tested
- [ ] Repeated setup in fixtures
- [ ] Mocks for external dependencies
- [ ] Tests independent and order-safe
- [ ] Parametrize to reduce duplication

## Test execution and plugins

```bash
pytest tests/ -v                              # run all, verbose
pytest tests/ --cov=src --cov-report=html     # with coverage
pytest tests/ -k "test_calculate" -v          # pattern match
pytest tests/ -x --lf                         # fail fast / re-run failures
```

Common plugins: `pytest-cov`, `pytest-mock`, `pytest-xdist`, `pytest-asyncio`, `pytest-timeout`, and `pytest-benchmark`. See [`references/quick-reference-details.md`](references/quick-reference-details.md#test-execution-commands) for additional flags (`-n auto`, `-m`) and the full plugin table.

## Testing best practices

- Test behaviour, not implementation details
- Keep tests small and focused
- Use `tmp_path` for file operations
- Mock external dependencies in unit tests
- Use markers (`@pytest.mark.slow`, `@pytest.mark.integration`)
- Isolate tests (no shared mutable state)

## Linting with ruff

```bash
ruff check . && ruff format --check .     # CI check
ruff check --fix . && ruff format .       # auto-fix and format
```

> Minimal `[tool.ruff]` `pyproject.toml` config and key rule categories (`E`, `W`, `F`, `I`, `N`, `UP`, `B`, `C4`, `SIM`): [`references/quick-reference-details.md`](references/quick-reference-details.md#ruff-configuration-and-rule-categories). Full annotated config: [`references/linting-config.md`](references/linting-config.md) and [`templates/ruff.toml`](templates/ruff.toml).

## Type checking with mypy

```bash
mypy --show-error-codes .        # check all with error codes
mypy src/module.py               # single file
```

> Minimal `[tool.mypy]` config and annotation snippet: [`references/quick-reference-details.md`](references/quick-reference-details.md#mypy-configuration-and-type-annotation-patterns). Full config: [`references/linting-config.md`](references/linting-config.md) and [`templates/mypy.ini`](templates/mypy.ini). Full annotation patterns: [`references/type-annotation-guide.md`](references/type-annotation-guide.md).

## Type checking with pyright

```bash
pyright             # check all
pyright --watch     # watch mode
```

- **mypy**: mature, large ecosystem, more configuration options — preferred for CI
- **pyright**: faster, stricter defaults, VS Code native — preferred for editor integration

> Minimal `pyrightconfig.json`: [`references/quick-reference-details.md`](references/quick-reference-details.md#pyright-configuration-and-commands).

## Code formatting

Use `ruff format .` / `ruff format --check .` (preferred) or `black .` / `black --check .`. See [`references/quick-reference-details.md`](references/quick-reference-details.md#code-formatting-snippets) for the minimal `[tool.black]` snippet.

## Pre-commit hooks

Install: `pip install pre-commit && pre-commit install`
Run manually: `pre-commit run --all-files`
Template: `templates/pre_commit_config.yaml`

## CI/CD integration

Full GitHub Actions and GitLab CI templates: [`references/ci-templates.md`](references/ci-templates.md). Single-job CI snippet and `[project.optional-dependencies]` dev deps: [`references/quick-reference-details.md`](references/quick-reference-details.md#ci-single-job-snippet) and `templates/pyproject_qa.toml`.

## Quality checklist

Before committing:
- [ ] Tests pass (`pytest`)
- [ ] No lint errors (`ruff check`)
- [ ] Code formatted (`ruff format --check`)
- [ ] Types pass (`mypy` or `pyright`)
- [ ] Coverage meets threshold (≥ 80%)
- [ ] Docs updated if behaviour changed

## Setup recommendation

When setting up QA for a Python project:
1. Add **pytest** + `pytest-cov` for testing
2. Add **ruff** for linting and formatting (replaces flake8/isort/black)
3. Choose **mypy** (mature) or **pyright** (faster) for type checking
4. Configure **pre-commit** hooks for automatic enforcement
5. Add a **CI pipeline** with all quality steps
6. Increase strictness gradually as the codebase matures
7. Document quality standards in `CONTRIBUTING.md`

## Boundaries

Provide quality assurance guidance and tooling recommendations. Do not invent behaviour not
supported by the code or requirements. When quality requirements are ambiguous, ask clarifying
questions before generating configurations or tests.
