---
name: python-qa
description: >-
  Comprehensive Python quality assurance guidance covering testing (pytest), linting (ruff),
  type checking (mypy/pyright), formatting, and code quality. Use when the user asks for test
  creation, type annotations, linting setup, code quality improvements, or CI/CD quality checks
  for Python projects. Also trigger for phrases like "write a pytest test", "set up ruff",
  "add type hints", "configure mypy", "parametrize a test", "add fixtures", or "Python coverage".
metadata:
  author: "Product Excellence Office"
  version: "1.22.2"
  display_name: Python QA
  short_description: Comprehensive Python QA — pytest, ruff, mypy/pyright, fixtures, parametrization, and CI/CD integration.
  iconName: checkmark
  example_prompts:
    - "Write pytest tests for this Python function"
    - "Set up ruff linting for my Python project"
    - "Add type hints and configure mypy"
    - "Create parametrized test cases with pytest"
    - "Configure pre-commit hooks for Python"
  uses_subagents: true
---

Comprehensive Python quality assurance covering testing, linting, type checking, and code quality.
Prefer automated tooling and clear standards.

> **Companion references** (created in T12-02 – T12-05 / T12-06 – T12-11):
> - `references/testing-patterns.md` — parametrize, fixtures, async, snapshot patterns
> - `references/linting-config.md` — full `ruff.toml` and `mypy.ini` with rule explanations
> - `references/ci-templates.md` — GitHub Actions and GitLab CI workflow templates
> - `references/type-annotation-guide.md` — Protocol, TypeVar, overload, typing_extensions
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
| **YOU MUST ALWAYS OFFLOAD AND DELEGATE running pytest, ruff, mypy/pyright, and format checks TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL, using the `python-qa-runner` agent persona, as a NON-NEGOTIABLE requirement.** | **NEVER run full Python QA suites inline on the parent thread when input is valid and the persona is available. Never bypass `spawn_subagent`.** |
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

- Go or Rust quality assurance — use `go-qa` or `rust-qa`.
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

### Parametrized tests

```python
import pytest

@pytest.mark.parametrize("value,expected", [
    (1, 2), (2, 4), (0, 0), (-1, -2),
])
def test_double(value, expected):
    assert double(value) == expected
```

→ Full patterns (fixture scopes, async, snapshot): `references/testing-patterns.md`

### Fixtures

```python
@pytest.fixture
def sample_data():
    return {"name": "test", "value": 42}

@pytest.fixture
def temp_file(tmp_path):
    path = tmp_path / "data.txt"
    path.write_text("content")
    yield path
    # tmp_path cleans up automatically
```

### Exception testing

```python
def test_process_raises_on_none():
    with pytest.raises(ValueError, match="Invalid input"):
        process_data(None)
```

### Mocking

```python
from unittest.mock import patch

@patch("module.external_api_call")
def test_with_mock(mock_api):
    mock_api.return_value = {"status": "ok"}
    result = function_using_api()
    assert result["status"] == "ok"
    mock_api.assert_called_once()

# pytest-mock alternative
def test_with_mocker(mocker):
    mock_api = mocker.patch("module.external_api_call")
    mock_api.return_value = {"status": "ok"}
    assert function_using_api()["status"] == "ok"
```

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

## Test execution

```bash
pytest tests/ -v                              # run all, verbose
pytest tests/ --cov=src --cov-report=html    # with coverage
pytest tests/test_module.py -v               # single file
pytest tests/ -k "test_calculate" -v        # pattern match
pytest tests/ -x                             # stop on first failure
pytest tests/ --lf                           # re-run last failures
pytest tests/ -n auto                        # parallel (pytest-xdist)
pytest tests/ -m "slow" -v                  # by marker
```

## Common pytest plugins

| Plugin | Purpose |
|--------|---------|
| **pytest-cov** | Coverage reporting |
| **pytest-mock** | Enhanced mocking (`mocker` fixture) |
| **pytest-xdist** | Parallel execution |
| **pytest-asyncio** | Async test support |
| **pytest-timeout** | Per-test timeout |
| **pytest-benchmark** | Performance benchmarking |

## Testing best practices

- Test behaviour, not implementation details
- Keep tests small and focused
- Use `tmp_path` for file operations
- Mock external dependencies in unit tests
- Use markers (`@pytest.mark.slow`, `@pytest.mark.integration`)
- Isolate tests (no shared mutable state)

## Linting with ruff

### Minimal config (`pyproject.toml`)

```toml
[tool.ruff]
line-length = 88
target-version = "py311"

[tool.ruff.lint]
select = ["E", "W", "F", "I", "N", "UP", "B", "C4", "SIM"]
ignore = ["E501"]

[tool.ruff.lint.per-file-ignores]
"tests/**/*.py" = ["S101"]
```

→ Full annotated config with rule explanations: `references/linting-config.md`  
→ Template: `templates/ruff_toml.toml`

### Commands

```bash
ruff check .                    # lint
ruff check --fix .              # lint + auto-fix
ruff format .                   # format
ruff check --fix . && ruff format .   # both
```

### Key rule categories

| Code | Checks |
|------|--------|
| `E`, `W` | PEP 8 style |
| `F` | Undefined names, unused imports |
| `I` | Import sorting |
| `N` | Naming conventions |
| `UP` | Modern Python syntax |
| `B` | Bug-prone patterns |
| `C4` | Comprehension improvements |
| `SIM` | Simplification opportunities |

## Type checking with mypy

### Minimal config (`pyproject.toml`)

```toml
[tool.mypy]
python_version = "3.11"
disallow_untyped_defs = true
warn_return_any = true
strict_equality = true

[[tool.mypy.overrides]]
module = "tests.*"
disallow_untyped_defs = false
```

→ Full config with per-module overrides and false-positive suppression: `references/linting-config.md`  
→ Template: `templates/mypy_ini.ini`

### Commands

```bash
mypy .                           # check all
mypy src/module.py               # single file
mypy --show-error-codes .        # with error codes
mypy --html-report ./mypy-report . # HTML report
```

### Key type annotation patterns

```python
from typing import Optional

def process(items: list[str], config: Optional[dict[str, int]] = None) -> dict[str, list[str]]:
    result: dict[str, list[str]] = {}
    return result

# Type alias
UserId = int
def get_user(uid: UserId) -> dict[str, str | int]:
    return {"name": "Alice", "age": 30}
```

→ Full patterns (Protocol, TypeVar, overload, typing_extensions): `references/type-annotation-guide.md`

## Type checking with pyright

### Minimal config (`pyrightconfig.json`)

```json
{
  "include": ["src"],
  "exclude": ["**/__pycache__", "build", "dist"],
  "pythonVersion": "3.11",
  "typeCheckingMode": "strict"
}
```

→ Template: `templates/pyrightconfig.json`

### Commands

```bash
pyright             # check all
pyright src/mod.py  # single file
pyright --watch     # watch mode
```

### mypy vs pyright

- **mypy**: mature, large ecosystem, more configuration options — preferred for CI
- **pyright**: faster, stricter defaults, VS Code native — preferred for editor integration

## Code formatting

```bash
# ruff format (preferred)
ruff format .                # format all
ruff format --check .        # check without changes

# black (alternative)
black .                      # format all
black --check .              # check
```

Minimal black config in `pyproject.toml`:
```toml
[tool.black]
line-length = 88
target-version = ['py311']
```

## Pre-commit hooks

Install: `pip install pre-commit && pre-commit install`

Run manually: `pre-commit run --all-files`

→ Full `.pre-commit-config.yaml` with ruff, mypy, and pytest hooks: `templates/pre_commit_config.yaml`

## CI/CD integration

→ Full GitHub Actions and GitLab CI templates with matrix strategy: `references/ci-templates.md`

Quick single-job snippet:

```yaml
- name: QA
  run: |
    ruff check .
    ruff format --check .
    mypy .
    pytest --cov=src --cov-report=xml
```

## Quality checklist

Before committing:
- [ ] Tests pass (`pytest`)
- [ ] No lint errors (`ruff check`)
- [ ] Code formatted (`ruff format --check`)
- [ ] Types pass (`mypy` or `pyright`)
- [ ] Coverage meets threshold (≥ 80%)
- [ ] Docs updated if behaviour changed

## Development dependencies

```toml
[project.optional-dependencies]
dev = [
    "pytest>=7.4",
    "pytest-cov>=4.1",
    "pytest-mock>=3.11",
    "pytest-asyncio>=0.21",
    "ruff>=0.1.9",
    "mypy>=1.8",
    "pre-commit>=3.6",
]
```

→ Full template: `templates/pyproject_qa.toml`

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

---

## Subagent Delegation

`uses_subagents` is `true`. Subagent delegation is a **STRICT, NON-NEGOTIABLE MANDATORY RULE**,
on equal footing with the mandatory use of `ask_followup_question`.

**This skill MUST ALWAYS OFFLOAD AND DELEGATE running pytest, ruff, mypy/pyright, and format
checks TO SUBAGENTS THROUGH THE `spawn_subagent` TOOL.** Run one persona run per Python QA scope
using the `python-qa-runner` agent persona. The call pattern, variables, and failure handling are
in [`references/subagent-guide.md`](references/subagent-guide.md).

Running full Python QA suites inline on the parent thread is strictly prohibited when the input is
valid and the persona is available. The parent thread only resolves the repository path and
scope, asks questions with `ask_followup_question`, spawns subagents, verifies returned JSON
results, and reports findings.

```text
spawn_subagent(name: "general", description:
  Act as the python-qa-runner agent persona.
  repositoryPath: "."
  scope: "all")
```

Check that `python-qa-runner.md` exists in `~/.bob/agents/` before the spawn. Verify each returned
result against the output contract in [`references/subagent-guide.md`](references/subagent-guide.md)
before using it. On a failed check or malformed output, re-delegate once with the specific
corrections. The only permitted inline execution is the failure fallback: when the persona is
not installed, or when a subagent failed or returned a malformed result twice. In that case, run
the checks inline with the same rules and checks, and tell the user that delegation did not
complete, with the reason. Never make a third attempt.

---

## Companion Skills and Agent Personas

Use these skills and agent personas alongside `python-qa` for comprehensive Python quality assurance. For comprehensive details, see [`references/ci-templates.md`](references/ci-templates.md) and [`references/companion-skills.md`](references/companion-skills.md) if present.

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| task-verify | Run the full test suite and task-specific verification commands after implementation |
| git-workflows | Conventional commit conventions for test-fix commits |
| github-cli | Check CI status for Python test and lint pipelines after pushing |

### Delegatable Agent Personas

When the project has independent test targets, the `python-qa-runner` subagent persona can be spawned via `spawn_subagent` by `task-verify` (and similar orchestrating skills) to run Python quality checks headlessly: `pytest`, `ruff check`, and `mypy` in parallel subagents.

For the full call pattern, output schema, and failure modes, see [`references/subagent-guide.md`](references/subagent-guide.md).

### Subagent Usage Patterns

Delegates `pytest`, `ruff`, `mypy`/`pyright`, and formatting checks to `python-qa-runner` via
`spawn_subagent` (name: `"general"`, read-only, no context fork required). The parent thread
validates the returned JSON summary before reporting results. See `## Subagent Delegation` above
and [`references/subagent-guide.md`](references/subagent-guide.md) for scopes, schema, and
failure handling.
