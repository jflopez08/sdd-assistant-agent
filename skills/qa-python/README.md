# qa-python

Comprehensive Python quality assurance covering testing, linting, and type checking.

## What it does

Provides complete guidance for Python quality assurance including testing with `pytest`, linting
with `ruff`, type checking with `mypy`/`pyright`, and formatting with `ruff format`/`black`.
Covers unit tests, integration tests, fixtures, parametrization, mocking, and CI/CD integration.

## How to invoke

```
create tests for this Python code
set up linting for Python project
help with pytest
add type annotations
configure ruff
improve test coverage
set up mypy
```

## Example output

Question: "Create a test for this function"

Normal response:
> ```python
> import pytest
>
> @pytest.mark.parametrize("input_val,expected", [
>     ([1, 2, 3], 6),
>     ([0, 5, 10], 15),
>     ([-1, -2, -3], -6),
>     ([], 0),
> ])
> def test_calculate_sum_returns_correct_sum(input_val, expected):
>     # Act
>     result = calculate_sum(input_val)
>
>     # Assert
>     assert result == expected
>
> def test_calculate_sum_with_none_raises_error():
>     # Act & Assert
>     with pytest.raises(TypeError):
>         calculate_sum(None)
> ```
>
> Run with:
> ```bash
> pytest tests/ -v --cov=src --cov-report=html
> ```

## Workflow structure

1. **Analyze code** — identify public behavior, edge cases, and failure modes
2. **Choose scope** — unit vs integration test
3. **Write parametrized tests** — `@pytest.mark.parametrize` for multiple cases
4. **Add fixtures** — `@pytest.fixture` for shared setup; `conftest.py` for project-wide fixtures
5. **Mock external dependencies** — `unittest.mock.patch` or `pytest-mock`'s `mocker` fixture
6. **Run and verify**:
   ```bash
   pytest tests/ -v
   ruff check .
   ruff format --check .
   mypy .    # or: pyright
   ```
7. **Configure pre-commit hooks** — enforce ruff + mypy on every commit
8. **Configure CI** — GitHub Actions / GitLab CI pipeline with all quality steps

## QA tools

| Tool | Role |
|------|------|
| `pytest` | Testing — fixtures, parametrize, plugins |
| `ruff` | Lint + format — replaces flake8/isort/black |
| `mypy` | Type checking — mature, broad ecosystem |
| `pyright` | Type checking — faster, stricter, VS Code native |

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| task-verify | Run the full test suite and task-specific verification commands after implementation |
| git-workflows | Conventional commit conventions for test-fix commits |
| gh-cli-workflows | Check CI status for Python test and lint pipelines after pushing |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
