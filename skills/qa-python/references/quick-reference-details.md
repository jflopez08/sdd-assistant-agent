# Python QA Quick Reference Details

Extracted testing examples, pytest plugins, ruff/mypy/pyright minimal configurations, formatting
snippets, CI snippet, and development dependencies for `qa-python`. See [`../SKILL.md`](../SKILL.md)
for the main QA workflow and mandatory delegation rules.

## Contents

- [Core Testing Examples](#core-testing-examples)
- [Test Execution Commands](#test-execution-commands)
- [Common pytest Plugins](#common-pytest-plugins)
- [Ruff Configuration and Rule Categories](#ruff-configuration-and-rule-categories)
- [mypy Configuration and Type Annotation Patterns](#mypy-configuration-and-type-annotation-patterns)
- [pyright Configuration and Commands](#pyright-configuration-and-commands)
- [Code Formatting Snippets](#code-formatting-snippets)
- [CI Single-Job Snippet](#ci-single-job-snippet)
- [Development Dependencies](#development-dependencies)

---

## Core Testing Examples

### Parametrized tests

```python
import pytest

@pytest.mark.parametrize("value,expected", [
    (1, 2), (2, 4), (0, 0), (-1, -2),
])
def test_double(value, expected):
    assert double(value) == expected
```

→ Full patterns (fixture scopes, async, snapshot): [`testing-patterns.md`](testing-patterns.md)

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

---

## Test Execution Commands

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

---

## Common pytest Plugins

| Plugin | Purpose |
|--------|---------|
| **pytest-cov** | Coverage reporting |
| **pytest-mock** | Enhanced mocking (`mocker` fixture) |
| **pytest-xdist** | Parallel execution |
| **pytest-asyncio** | Async test support |
| **pytest-timeout** | Per-test timeout |
| **pytest-benchmark** | Performance benchmarking |

---

## Ruff Configuration and Rule Categories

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

→ Full annotated config with rule explanations: [`linting-config.md`](linting-config.md)
→ Template: [`../templates/ruff.toml`](../templates/ruff.toml)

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

---

## mypy Configuration and Type Annotation Patterns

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

→ Full config with per-module overrides and false-positive suppression: [`linting-config.md`](linting-config.md)
→ Template: [`../templates/mypy.ini`](../templates/mypy.ini)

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

→ Full patterns (Protocol, TypeVar, overload, typing_extensions): [`type-annotation-guide.md`](type-annotation-guide.md)

---

## pyright Configuration and Commands

### Minimal config (`pyrightconfig.json`)

```json
{
  "include": ["src"],
  "exclude": ["**/__pycache__", "build", "dist"],
  "pythonVersion": "3.11",
  "typeCheckingMode": "strict"
}
```

→ Starter config example shown above (`pyrightconfig.json` is not bundled under `templates/`).

### Commands

```bash
pyright             # check all
pyright src/mod.py  # single file
pyright --watch     # watch mode
```

---

## Code Formatting Snippets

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

---

## CI Single-Job Snippet

```yaml
- name: QA
  run: |
    ruff check .
    ruff format --check .
    mypy .
    pytest --cov=src --cov-report=xml
```

---

## Development Dependencies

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

→ Add the block above to `pyproject.toml` (full template not bundled under `templates/`).
