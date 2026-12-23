# Linting Configuration Reference

Full annotated `ruff.toml` and `mypy.ini` configuration with rule category explanations
and known false-positive suppression patterns.

---

## Contents

- [1 — `ruff.toml` annotated full configuration](#1--rufftoml-annotated-full-configuration)
- [2 — Ruff rule categories](#2--ruff-rule-categories)
- [3 — `mypy.ini` annotated full configuration](#3--mypyini-annotated-full-configuration)
- [4 — mypy per-module override examples](#4--mypy-per-module-override-examples)
- [5 — Known false-positive suppression patterns](#5--known-false-positive-suppression-patterns)
- [6 — Quick reference — inline suppression syntax](#6--quick-reference--inline-suppression-syntax)

---

## 1 — `ruff.toml` annotated full configuration

```toml
# ruff.toml
# Ruff replaces flake8, isort, pyupgrade, pydocstyle, and several other tools
# in a single fast pass. Version: ruff >= 0.4.0

# ── Target ────────────────────────────────────────────────────────────────────
target-version = "py311"          # Minimum Python version; affects rule applicability
                                  # Valid: "py38" | "py39" | "py310" | "py311" | "py312"

line-length = 88                  # Black-compatible default (PEP 8 recommends 79)
indent-width = 4                  # Spaces per indent level

# ── File selection ─────────────────────────────────────────────────────────────
extend-exclude = [
    ".git",
    ".venv",
    "__pycache__",
    "*.egg-info",
    "dist",
    "build",
    "migrations",         # Django / Alembic auto-generated migrations
    "typeshed",           # Third-party stub packages
]

[lint]
# ── Rule selection ─────────────────────────────────────────────────────────────
# Rules are prefixed by their category code. Enabling a category prefix (e.g. "E")
# enables all rules in that category. List individual rule codes to be surgical.

select = [
    "E",        # pycodestyle — PEP 8 style errors
    "W",        # pycodestyle — PEP 8 style warnings
    "F",        # Pyflakes — undefined names, unused imports, etc.
    "I",        # isort — import order
    "N",        # pep8-naming — naming conventions
    "UP",       # pyupgrade — modern Python syntax upgrades
    "B",        # flake8-bugbear — likely bugs and design issues
    "SIM",      # flake8-simplify — simplifiable code patterns
    "C4",       # flake8-comprehensions — comprehension improvements
    "DTZ",      # flake8-datetimez — timezone-aware datetime enforcement
    "T20",      # flake8-print — print statement detection
    "PT",       # flake8-pytest-style — pytest best practices
    "RET",      # flake8-return — return statement improvements
    "ANN",      # flake8-annotations — type annotation coverage
    "D",        # pydocstyle — docstring conventions
    "PL",       # Pylint — a subset of pylint checks
    "RUF",      # Ruff-specific rules
]

ignore = [
    "D100",     # Missing docstring in public module — often intentional for __init__.py
    "D101",     # Missing docstring in public class — handled by D102/D103 at method level
    "D107",     # Missing docstring in __init__ — noisy; class docstring suffices
    "D203",     # One blank line before class docstring — conflicts with D211
    "D213",     # Multi-line docstring summary on second line — conflicts with D212
    "ANN101",   # Missing type annotation for self — redundant for class methods
    "ANN102",   # Missing type annotation for cls — redundant for class methods
    "ANN401",   # Dynamically typed expressions (Any) — sometimes necessary
    "E501",     # Line too long — delegated to formatter (black/ruff format)
    "PLR0913",  # Too many arguments — overly strict for real-world functions
    "B008",     # Do not perform function calls in default arguments — triggers on FastAPI Depends()
]

# Allow these rules to be auto-fixed by `ruff check --fix`
fixable = ["ALL"]

# Never auto-fix these (too risky or changes semantics)
unfixable = [
    "F841",     # Local variable assigned but never used — may be intentional (e.g. _)
    "B",        # Bugbear fixes can change semantics; review manually
]

# ── Per-file overrides ─────────────────────────────────────────────────────────
[lint.per-file-ignores]
"tests/**/*.py" = [
    "ANN",      # Test functions rarely need full annotation
    "D",        # Docstrings optional in test files
    "S101",     # assert is fine in tests
    "PLR2004",  # Magic values OK in test assertions
]
"scripts/**/*.py" = [
    "T20",      # print() is fine in scripts
    "ANN",      # Scripts don't need annotation
]
"conftest.py" = [
    "ANN",      # Fixtures don't need return type annotations
    "D",        # conftest.py rarely warrants docstrings
]
"__init__.py" = [
    "F401",     # Imported but unused — re-exports are intentional in __init__.py
]

# ── isort configuration (I rules) ─────────────────────────────────────────────
[lint.isort]
known-first-party = ["mypackage"]   # Replace with your package name(s)
force-sort-within-sections = true
split-on-trailing-comma = true

# ── pycodestyle (E/W rules) ───────────────────────────────────────────────────
[lint.pycodestyle]
max-doc-length = 100   # Separate limit for docstrings

# ── pydocstyle (D rules) ──────────────────────────────────────────────────────
[lint.pydocstyle]
convention = "google"  # Enforces Google-style docstrings
                       # Options: "google" | "numpy" | "pep257"

# ── flake8-annotations (ANN rules) ────────────────────────────────────────────
[lint.flake8-annotations]
suppress-none-returning = true     # Don't require `-> None` for obvious cases
allow-star-arg-any = true          # *args: Any and **kwargs: Any are allowed

# ── flake8-pytest-style (PT rules) ────────────────────────────────────────────
[lint.flake8-pytest-style]
fixture-parentheses = false        # Allow @pytest.fixture without ()
mark-parentheses = false           # Allow @pytest.mark.foo without ()

# ── Pylint (PL rules) ─────────────────────────────────────────────────────────
[lint.pylint]
max-args = 8            # Threshold before PLR0913 fires (ignored above, kept for reference)
max-branches = 12
max-returns = 6
max-statements = 50

# ── Ruff formatter ────────────────────────────────────────────────────────────
[format]
quote-style = "double"            # Match Black's default
indent-style = "space"
skip-magic-trailing-comma = false # Preserve trailing commas that expand collections
line-ending = "auto"
```

---

## 2 — Ruff rule categories

| Prefix | Source tool | What it checks |
|--------|-------------|----------------|
| `E` / `W` | pycodestyle | PEP 8 whitespace, indentation, blank lines, line length |
| `F` | Pyflakes | Undefined names, unused imports/variables, redefined names |
| `I` | isort | Import grouping, ordering, and blank-line separation |
| `N` | pep8-naming | Class, function, variable, and constant naming conventions |
| `UP` | pyupgrade | Replaces legacy syntax with modern equivalents (`f""` strings, `|` union types) |
| `B` | flake8-bugbear | Likely bugs: mutable default args, loop variable capture, bare `except` |
| `SIM` | flake8-simplify | Simplifiable conditions, `if`/`else` collapsing, unnecessary `pass` |
| `C4` | flake8-comprehensions | Redundant comprehension constructs (e.g. `list(x for x in ...)` → `[x for x in ...]`) |
| `DTZ` | flake8-datetimez | Naive datetime usage without timezone (use `datetime.now(tz=timezone.utc)`) |
| `T10` | flake8-debugger | `breakpoint()` and `pdb` imports left in code |
| `T20` | flake8-print | `print()` and `pprint()` calls in production code |
| `PT` | flake8-pytest-style | Pytest idioms: fixture naming, `raises()` usage, `parametrize` style |
| `RET` | flake8-return | Unnecessary `elif` after `return`, implicit `None` returns |
| `ANN` | flake8-annotations | Missing type annotations on function parameters and return types |
| `D` | pydocstyle | Docstring presence, formatting, and content conventions |
| `S` | bandit | Security: hardcoded secrets, `eval`, `subprocess` usage, SQL injection risks |
| `PL` | Pylint | Complexity metrics, duplicate code, incorrect usage |
| `RUF` | Ruff-native | Ruff-specific improvements not covered by other tools |
| `ERA` | eradicate | Commented-out code detection |
| `ARG` | flake8-unused-arguments | Unused function arguments |
| `C90` | mccabe | Cyclomatic complexity (use `max-complexity` to configure threshold) |

### Key individual rules to know

| Rule | Category | Description |
|------|----------|-------------|
| `E711` | pycodestyle | Comparison to `None` using `==` — use `is None` instead |
| `E712` | pycodestyle | Comparison to `True`/`False` using `==` — use truthiness or `is` |
| `F401` | Pyflakes | Imported but unused — safe to auto-fix in most cases |
| `F811` | Pyflakes | Redefinition of an unused name (e.g. duplicate import) |
| `B006` | bugbear | Mutable default argument — classic Python footgun |
| `B007` | bugbear | Loop control variable not used in loop body — use `_` |
| `B023` | bugbear | Function defined in loop body captures loop variable by reference |
| `UP006` | pyupgrade | Use `list` instead of `List` from `typing` (Python 3.9+) |
| `UP007` | pyupgrade | Use `X \| Y` instead of `Union[X, Y]` (Python 3.10+) |
| `SIM108` | simplify | Use ternary instead of `if`/`else` block for simple assignments |
| `RUF100` | Ruff | Unused `# noqa` directive — clean up suppression comments |

---

## 3 — `mypy.ini` annotated full configuration

```ini
; mypy.ini
; Static type checker for Python. Version: mypy >= 1.9.0
; Alternative: put these settings under [tool.mypy] in pyproject.toml

[mypy]
; ── Python version ────────────────────────────────────────────────────────────
python_version = 3.11             ; Must match your runtime Python version

; ── Strictness ────────────────────────────────────────────────────────────────
; Start with warn_* flags and graduate to strict = True once the codebase is clean.

strict = False                    ; Enables all strict flags at once (see below)
                                  ; Equivalent to setting all warn_* and disallow_* flags

; Individual strict flags (use these instead of strict = True for incremental adoption):
disallow_untyped_defs = True      ; All functions must have type annotations
disallow_incomplete_defs = True   ; Partial annotations are not allowed
disallow_untyped_decorators = True; Decorators must be typed (or use @overload)
disallow_any_generics = False     ; Allow List, Dict without type params (less strict)
no_implicit_optional = True       ; def f(x: str = None) is an error; use Optional[str]
warn_return_any = True            ; Warn when a typed function returns Any
warn_unused_ignores = True        ; Flag # type: ignore comments that are no longer needed
warn_redundant_casts = True       ; Flag cast(T, x) where x is already T
warn_unused_configs = True        ; Warn about config options that have no effect

; ── Import handling ───────────────────────────────────────────────────────────
ignore_missing_imports = False    ; Set to True to silence errors for untyped third-party libs
                                  ; Better: install stubs (pandas-stubs, types-requests, etc.)
follow_imports = normal           ; normal | silent | skip | error
                                  ; "normal" follows and checks all imports
                                  ; "silent" follows but suppresses errors (useful for migration)

; ── Output ────────────────────────────────────────────────────────────────────
show_error_codes = True           ; Include error codes like [assignment] in output
show_column_numbers = True        ; Show column number in error messages
pretty = False                    ; Fancy output — set True for local dev, False in CI
color_output = False              ; Disable colour in CI logs

; ── Error suppression ─────────────────────────────────────────────────────────
; Avoid blanket ignore_missing_imports = True.
; Use per-module overrides (Section 4) instead.

; ── Plugins ───────────────────────────────────────────────────────────────────
; Uncomment plugins relevant to your stack:
; plugins = pydantic.mypy               ; Pydantic v1 model support
; plugins = mypy_django_plugin.main     ; Django model and ORM support
; plugins = numpy.typing.mypy_plugin    ; NumPy typing integration

; ── Cache ─────────────────────────────────────────────────────────────────────
cache_dir = .mypy_cache           ; Where mypy stores its incremental cache
sqlite_cache = False              ; Use SQLite for cache — faster on large codebases
```

---

## 4 — mypy per-module override examples

Per-module overrides let you tighten or relax mypy rules for specific files or packages
without affecting the global configuration. This is essential during incremental adoption.

### Silence missing stubs for a third-party library

```ini
[mypy-boto3.*]
ignore_missing_imports = True

[mypy-botocore.*]
ignore_missing_imports = True
```

### Allow untyped code in a legacy module

```ini
[mypy-mypackage.legacy.*]
ignore_errors = True              ; Ignore ALL errors in this subpackage
disallow_untyped_defs = False     ; Do not require annotations
```

### Relax strictness for auto-generated code

```ini
[mypy-mypackage.generated.*]
ignore_errors = True

[mypy-migrations.*]
ignore_errors = True
```

### Tighten strictness for a critical module

```ini
[mypy-mypackage.core.*]
disallow_untyped_defs = True
disallow_any_generics = True
warn_return_any = True
strict_equality = True
```

### Common third-party libraries that need overrides

```ini
; Libraries without bundled stubs and without a types-* package on PyPI:

[mypy-celery.*]
ignore_missing_imports = True

[mypy-redis.*]
ignore_missing_imports = True        ; Use 'types-redis' if available

[mypy-yaml.*]
ignore_missing_imports = True        ; Install 'types-PyYAML' instead

[mypy-PIL.*]
ignore_missing_imports = True        ; Pillow has no bundled stubs

[mypy-cv2.*]
ignore_missing_imports = True        ; OpenCV has no bundled stubs
```

### Recommended stub packages (install instead of suppressing)

```
pip install types-requests types-PyYAML types-boto3 pandas-stubs
```

Check https://pypi.org/search/?q=types- for available stub packages before adding
`ignore_missing_imports = True`.

---

## 5 — Known false-positive suppression patterns

### ruff false positives

#### `B008` — function call in default argument (FastAPI)

FastAPI uses `Depends()`, `Query()`, `Body()` etc. as default argument values.
Ruff B008 flags these as errors.

```python
from fastapi import APIRouter, Depends, Query
from mypackage.auth import get_current_user

router = APIRouter()

@router.get("/items")
async def list_items(
    skip: int = Query(0, ge=0),           # noqa: B008
    limit: int = Query(100, le=1000),     # noqa: B008
    user=Depends(get_current_user),       # noqa: B008
) -> list[dict]:
    ...
```

**Better solution:** Add `B008` to `ignore` globally (see `ruff.toml` example above).

---

#### `F401` — imported but unused in `__init__.py`

`__init__.py` re-exports are intentional but look unused to ruff.

```python
# mypackage/__init__.py
from mypackage.client import Client  # noqa: F401
from mypackage.errors import NotFoundError  # noqa: F401
```

**Better solution:** Use `__all__` — ruff respects it and suppresses F401 automatically:

```python
# mypackage/__init__.py
from mypackage.client import Client
from mypackage.errors import NotFoundError

__all__ = ["Client", "NotFoundError"]
```

---

#### `ANN` — annotation rules on `Protocol` methods

Protocol methods don't always benefit from return type annotations when the intent is
structural subtyping.

```python
from typing import Protocol


class Readable(Protocol):
    def read(self, n: int = -1) -> bytes: ...   # annotations required by ANN
    def close(self) -> None: ...                # fine
```

For abstract stubs that intentionally return `...`, the type annotation still satisfies ANN.

---

#### `D` — docstring rules in `conftest.py` and test files

pytest conftest fixtures and test functions rarely warrant docstrings.
Suppress per-file in `ruff.toml` (shown above) rather than adding inline `# noqa`.

---

#### `RET504` — unnecessary assignment before return

```python
def get_value() -> int:
    result = expensive_computation()
    return result  # RET504: could write `return expensive_computation()`
```

Suppress when the intermediate variable improves debuggability (e.g. setting breakpoints):

```python
    result = expensive_computation()
    return result  # noqa: RET504
```

---

### mypy false positives

#### Narrowing doesn't carry through `assert`

```python
from typing import Optional


def process(value: Optional[str]) -> str:
    assert value is not None
    return value.upper()  # mypy may still flag: Item "None" has no attribute "upper"
```

**Fix:** Use an explicit `if` guard instead:

```python
def process(value: Optional[str]) -> str:
    if value is None:
        raise ValueError("value must not be None")
    return value.upper()
```

---

#### `TypedDict` with optional keys

```python
from typing import TypedDict


class Config(TypedDict, total=False):
    timeout: int
    retries: int


def connect(cfg: Config) -> None:
    timeout = cfg.get("timeout", 30)   # mypy may report: TypedDict key "timeout" is not found
```

**Fix:** Use `total=False` correctly or split into required/optional:

```python
class ConfigRequired(TypedDict):
    host: str

class ConfigOptional(TypedDict, total=False):
    timeout: int
    retries: int

class Config(ConfigRequired, ConfigOptional):
    pass
```

---

#### Decorator return type stripping

When a decorator wraps a function, mypy may lose the inner function's return type.

```python
import functools
from typing import Any, Callable, TypeVar

F = TypeVar("F", bound=Callable[..., Any])


def log_call(func: F) -> F:
    @functools.wraps(func)
    def wrapper(*args: Any, **kwargs: Any) -> Any:
        print(f"Calling {func.__name__}")
        return func(*args, **kwargs)
    return wrapper  # type: ignore[return-value]
```

**Better fix (Python 3.10+):** Use `ParamSpec` for accurate decorator typing:

```python
from typing import ParamSpec, TypeVar, Callable
import functools

P = ParamSpec("P")
R = TypeVar("R")


def log_call(func: Callable[P, R]) -> Callable[P, R]:
    @functools.wraps(func)
    def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
        print(f"Calling {func.__name__}")
        return func(*args, **kwargs)
    return wrapper
```

---

#### `# type: ignore` without error code

Bare `# type: ignore` silences all mypy errors on the line. Always include the error code:

```python
# Bad: silences everything
x: int = some_function()  # type: ignore

# Good: scoped suppression with explanation
x: int = some_function()  # type: ignore[assignment]
```

Find the error code in mypy output when `show_error_codes = True` is set.

---

#### Overloaded functions

```python
from typing import overload, Union


@overload
def parse(value: str) -> int: ...
@overload
def parse(value: bytes) -> int: ...


def parse(value: Union[str, bytes]) -> int:
    if isinstance(value, bytes):
        value = value.decode()
    return int(value)
```

If mypy complains about the implementation signature, add `# type: ignore[misc]` on the
implementation `def` line only — not on the `@overload` stubs.

---

## 6 — Quick reference — inline suppression syntax

### ruff inline suppression

```python
x = some_call()  # noqa: F841              — suppress single rule
y = other_call() # noqa: F841, E501        — suppress multiple rules
z = bad()        # noqa                    — suppress ALL rules (avoid; use sparingly)
```

**File-level suppression:** Not supported inline. Use `per-file-ignores` in `ruff.toml`.

### mypy inline suppression

```python
x: int = value  # type: ignore[assignment]    — suppress with error code
y = func()      # type: ignore[no-untyped-call] — specific rule
z = call()      # type: ignore                 — suppress all (avoid)
```

**Module-level suppression:** Add `# mypy: ignore-errors` at the top of the file (use rarely).

### Priority order

When suppressing a ruff or mypy warning, prefer in this order:

1. **Fix the root cause** — the code has a real problem
2. **Per-file config override** in `ruff.toml` / `mypy.ini` — affects a whole file class
3. **Inline suppression with specific code** — one-off, documented exception
4. **Broad suppression** (`# noqa`, `# type: ignore`) — last resort; add a comment explaining why
