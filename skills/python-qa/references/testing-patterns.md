# Python Testing Patterns Reference

Annotated examples for the five core pytest pattern areas: parametrized tests, fixture scopes,
mock patterns, async testing, and snapshot testing.

---

## Contents

- [1 — Parametrized Tests](#1--parametrized-tests)
- [2 — Fixture Scopes](#2--fixture-scopes)
- [3 — Mock Patterns](#3--mock-patterns)
- [4 — Async Testing](#4--async-testing)
- [5 — Snapshot Testing](#5--snapshot-testing)
- [Cross-pattern example — combining parametrize, fixtures, and mocks](#cross-pattern-example--combining-parametrize-fixtures-and-mocks)
- [Quick reference — when to use which pattern](#quick-reference--when-to-use-which-pattern)

---

## 1 — Parametrized Tests

Parametrize a test to run the same logic against multiple inputs without duplicating code.

### Basic `@pytest.mark.parametrize`

```python
import pytest


def add(a: int, b: int) -> int:
    return a + b


@pytest.mark.parametrize(
    "a, b, expected",
    [
        (1, 2, 3),       # positive numbers
        (-1, -2, -3),    # negative numbers
        (0, 0, 0),       # zero identity
        (100, -100, 0),  # cancellation
    ],
)
def test_add(a: int, b: int, expected: int) -> None:
    assert add(a, b) == expected
```

### Named parameter sets with `pytest.param` and `id`

```python
@pytest.mark.parametrize(
    "value, is_valid",
    [
        pytest.param("alice@example.com", True,  id="valid-email"),
        pytest.param("not-an-email",      False, id="missing-at"),
        pytest.param("",                  False, id="empty-string"),
        pytest.param(None,                False, id="none-value"),
    ],
)
def test_email_validation(value: str | None, is_valid: bool) -> None:
    from myapp.validators import validate_email
    assert validate_email(value) == is_valid
```

### Marking individual cases (e.g. `xfail`, `skip`)

```python
@pytest.mark.parametrize(
    "divisor, expected",
    [
        (2, 5),
        (5, 2),
        pytest.param(0, None, marks=pytest.mark.xfail(raises=ZeroDivisionError)),
    ],
)
def test_divide(divisor: int, expected: int | None) -> None:
    assert 10 // divisor == expected
```

### Indirect parametrize (pass params through a fixture)

```python
@pytest.fixture
def user(request: pytest.FixtureRequest) -> dict:
    """Builds a user dict from the indirect param."""
    return {"name": request.param, "active": True}


@pytest.mark.parametrize("user", ["alice", "bob"], indirect=True)
def test_user_is_active(user: dict) -> None:
    assert user["active"] is True
```

### Combinatorial / matrix parametrize

```python
@pytest.mark.parametrize("protocol", ["http", "https"])
@pytest.mark.parametrize("port", [8080, 443])
def test_endpoint_matrix(protocol: str, port: int) -> None:
    url = f"{protocol}://example.com:{port}"
    assert url.startswith(protocol)
    # generates 4 test cases (2 × 2)
```

---

## 2 — Fixture Scopes

Fixtures are cached and torn down according to their `scope`. Choose the widest scope that
keeps tests correct and independent.

| Scope | Lifetime | Typical use |
|-------|----------|-------------|
| `function` (default) | Each test function | Short-lived objects, stateful DB transactions |
| `class` | Each test class | Shared setup across related test methods |
| `module` | Each `.py` file | Expensive object constructed once per file |
| `package` | Each package | Rare; shared across a whole `tests/` subdirectory |
| `session` | Entire test run | Database connections, containers, network services |

### Function scope (default)

```python
import pytest


@pytest.fixture
def fresh_list() -> list[int]:
    """A new list for every test — no cross-test contamination."""
    return []


def test_append(fresh_list: list[int]) -> None:
    fresh_list.append(1)
    assert fresh_list == [1]


def test_still_empty(fresh_list: list[int]) -> None:
    assert fresh_list == []   # unaffected by previous test
```

### Module scope — expensive one-time setup

```python
import pytest
from myapp.db import create_engine, SessionLocal


@pytest.fixture(scope="module")
def db_engine():
    """Create the engine once for all tests in this module."""
    engine = create_engine("sqlite:///:memory:")
    Base.metadata.create_all(engine)
    yield engine
    engine.dispose()


@pytest.fixture
def db_session(db_engine):
    """Per-test session that rolls back after each test."""
    connection = db_engine.connect()
    transaction = connection.begin()
    session = SessionLocal(bind=connection)
    yield session
    session.close()
    transaction.rollback()
    connection.close()
```

### Session scope — container or server started once

```python
import pytest
import subprocess
import time


@pytest.fixture(scope="session")
def redis_server():
    """Start a Redis process for the entire test session."""
    proc = subprocess.Popen(["redis-server", "--port", "6399"])
    time.sleep(0.5)           # wait for server to be ready
    yield "redis://localhost:6399"
    proc.terminate()
    proc.wait()
```

### `autouse` fixtures — applied to all tests without explicit request

```python
@pytest.fixture(autouse=True)
def reset_settings(monkeypatch: pytest.MonkeyPatch) -> None:
    """Ensure env vars are clean for every test."""
    monkeypatch.delenv("MY_APP_DEBUG", raising=False)
    monkeypatch.setenv("MY_APP_ENV", "test")
```

### Fixture factory pattern

```python
@pytest.fixture
def make_user():
    """Returns a factory so tests can create customised users."""
    created: list[dict] = []

    def _make(name: str = "alice", role: str = "viewer") -> dict:
        user = {"name": name, "role": role}
        created.append(user)
        return user

    return _make


def test_admin_can_delete(make_user) -> None:
    admin = make_user(role="admin")
    assert admin["role"] == "admin"
```

---

## 3 — Mock Patterns

Use `unittest.mock` for standard library mocking and `pytest-mock` for the ergonomic `mocker`
fixture. Both use the same underlying `MagicMock` / `patch` machinery.

### `unittest.mock.patch` as decorator

```python
from unittest.mock import patch, MagicMock


@patch("myapp.services.email.send_email")
def test_signup_sends_email(mock_send: MagicMock) -> None:
    from myapp.services.auth import signup
    signup("alice@example.com")
    mock_send.assert_called_once_with("alice@example.com", subject="Welcome")
```

### `patch` as context manager (finer scope)

```python
from unittest.mock import patch


def test_fetch_uses_requests() -> None:
    from myapp.client import fetch_data

    with patch("myapp.client.requests.get") as mock_get:
        mock_get.return_value.json.return_value = {"status": "ok"}
        result = fetch_data("https://api.example.com/status")

    assert result == {"status": "ok"}
    mock_get.assert_called_once()
```

### `pytest-mock` `mocker` fixture

```python
def test_payment_calls_gateway(mocker) -> None:
    mock_charge = mocker.patch("myapp.payments.gateway.charge")
    mock_charge.return_value = {"id": "ch_123", "status": "succeeded"}

    from myapp.payments import process_payment
    result = process_payment(amount=1000, currency="usd")

    assert result["status"] == "succeeded"
    mock_charge.assert_called_once_with(amount=1000, currency="usd")
```

### `MagicMock` spec — fail fast on wrong attribute access

```python
from unittest.mock import MagicMock, create_autospec
from myapp.repositories import UserRepository


def test_service_calls_repo() -> None:
    # create_autospec enforces the real interface — wrong method names raise AttributeError
    mock_repo = create_autospec(UserRepository, instance=True)
    mock_repo.find_by_id.return_value = {"id": 1, "name": "alice"}

    from myapp.services.user import get_user
    user = get_user(repo=mock_repo, user_id=1)

    assert user["name"] == "alice"
    mock_repo.find_by_id.assert_called_once_with(1)
```

### Mocking `datetime.now` with `freezegun` (recommended alternative)

```python
from freezegun import freeze_time
from datetime import datetime


@freeze_time("2024-01-15 12:00:00")
def test_scheduled_at_is_now() -> None:
    from myapp.scheduler import create_job
    job = create_job("export")
    assert job["scheduled_at"] == datetime(2024, 1, 15, 12, 0, 0)
```

### Side effects — raise exceptions or return sequences

```python
from unittest.mock import patch, MagicMock
import requests


def test_retry_on_timeout(mocker) -> None:
    mock_get = mocker.patch("myapp.client.requests.get")
    # First call raises, second succeeds
    mock_get.side_effect = [requests.Timeout, MagicMock(status_code=200)]

    from myapp.client import fetch_with_retry
    result = fetch_with_retry("https://api.example.com")

    assert result.status_code == 200
    assert mock_get.call_count == 2
```

---

## 4 — Async Testing

Use `pytest-anyio` (recommended) or `pytest-asyncio` to run `async def` tests natively.

### Setup: `pytest-anyio` (backend-agnostic)

```toml
# pyproject.toml
[tool.pytest.ini_options]
anyio_mode = "auto"   # mark all async tests automatically
```

```python
# conftest.py
import pytest

@pytest.fixture(scope="session")
def anyio_backend():
    return "asyncio"   # or "trio"
```

### Basic async test with `anyio`

```python
import pytest
import httpx


@pytest.mark.anyio
async def test_health_endpoint() -> None:
    async with httpx.AsyncClient(base_url="http://localhost:8000") as client:
        response = await client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}
```

### Async fixture

```python
import pytest
from myapp.db import async_engine, AsyncSessionLocal


@pytest.fixture(scope="module")
async def async_db():
    async with async_engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    yield
    async with async_engine.begin() as conn:
        await conn.run_sync(Base.metadata.drop_all)


@pytest.fixture
async def session(async_db):
    async with AsyncSessionLocal() as session:
        yield session
        await session.rollback()
```

### Mocking async functions

```python
from unittest.mock import AsyncMock


def test_async_notification(mocker) -> None:
    mock_send = mocker.patch(
        "myapp.notifications.send_push",
        new_callable=AsyncMock,
    )
    mock_send.return_value = {"delivered": True}

    import asyncio
    from myapp.notifications import notify_user

    result = asyncio.run(notify_user(user_id=42, message="Hello"))
    assert result["delivered"] is True
    mock_send.assert_awaited_once_with(user_id=42, message="Hello")
```

### `pytest-asyncio` alternative (when using asyncio only)

```toml
# pyproject.toml
[tool.pytest.ini_options]
asyncio_mode = "auto"
```

```python
import pytest


@pytest.mark.asyncio
async def test_async_add() -> None:
    from myapp.utils import async_add
    result = await async_add(1, 2)
    assert result == 3
```

### Testing async generators / streaming

```python
@pytest.mark.anyio
async def test_streaming_response() -> None:
    from myapp.streaming import generate_tokens

    tokens: list[str] = []
    async for token in generate_tokens(prompt="hello"):
        tokens.append(token)

    assert len(tokens) > 0
    assert all(isinstance(t, str) for t in tokens)
```

---

## 5 — Snapshot Testing

Snapshot tests capture the output of a function on the first run and compare future runs against
that saved snapshot. Use `syrupy` (recommended) or `pytest-snapshot`.

### Setup: `syrupy`

```bash
pip install syrupy
```

```toml
# pyproject.toml
[tool.pytest.ini_options]
# no extra ini needed for syrupy; it auto-registers the snapshot fixture
```

### Basic snapshot assertion

```python
def render_card(title: str, body: str) -> str:
    return f"<div class='card'><h2>{title}</h2><p>{body}</p></div>"


def test_render_card_snapshot(snapshot) -> None:
    output = render_card("Hello", "World")
    assert output == snapshot   # writes snapshot on first run; compares on subsequent runs
```

On first run, syrupy creates `tests/__snapshots__/test_cards.ambr`.
To update a snapshot after an intentional change:
```bash
pytest --snapshot-update
```

### Snapshot with structured data (dicts, dataclasses)

```python
from myapp.models import Invoice
from decimal import Decimal


def test_invoice_snapshot(snapshot) -> None:
    invoice = Invoice(
        id="INV-001",
        amount=Decimal("99.99"),
        currency="USD",
        line_items=[{"desc": "Widget", "qty": 1, "unit": Decimal("99.99")}],
    )
    assert invoice.to_dict() == snapshot
```

### Custom snapshot serializer

```python
from syrupy.extensions.single_file import SingleFileSnapshotExtension
import pytest


class SVGSnapshot(SingleFileSnapshotExtension):
    @property
    def _file_extension(self) -> str:
        return "svg"


@pytest.fixture
def snapshot_svg(snapshot):
    return snapshot.use_extension(SVGSnapshot)


def test_chart_svg(snapshot_svg) -> None:
    from myapp.charts import render_bar_chart
    svg = render_bar_chart(data=[1, 2, 3])
    assert svg == snapshot_svg
```

### Snapshot review workflow

```bash
# 1. Run tests — failing snapshots listed with diff
pytest tests/

# 2. Review the diff carefully; update only intentional changes
pytest --snapshot-update tests/test_cards.py::test_render_card_snapshot

# 3. Commit updated snapshot files alongside the code change
git add tests/__snapshots__/
git commit -m "test: update render_card snapshot after CSS class rename"
```

> **Rule:** never commit a snapshot update without also reviewing the diff. Snapshot files belong
> in version control — they are the test assertion.

---

## Cross-pattern example — combining parametrize, fixtures, and mocks

```python
import pytest
from unittest.mock import MagicMock, create_autospec
from myapp.repositories import OrderRepository
from myapp.services.orders import calculate_total


@pytest.fixture
def mock_order_repo():
    return create_autospec(OrderRepository, instance=True)


@pytest.mark.parametrize(
    "line_items, expected_total",
    [
        ([{"price": 10, "qty": 2}], 20),
        ([{"price": 5, "qty": 3}, {"price": 2, "qty": 1}], 17),
        ([], 0),
    ],
)
def test_calculate_total(
    mock_order_repo: MagicMock,
    line_items: list[dict],
    expected_total: int,
) -> None:
    mock_order_repo.get_line_items.return_value = line_items
    total = calculate_total(repo=mock_order_repo, order_id=999)
    assert total == expected_total
```

---

## Quick reference — when to use which pattern

| Situation | Pattern |
|-----------|---------|
| Same logic, many inputs | `@pytest.mark.parametrize` |
| Expensive shared resource | Fixture with `scope="session"` |
| Per-test isolation needed | Fixture with `scope="function"` (default) |
| Replace external service | `mocker.patch` / `unittest.mock.patch` |
| Enforce interface contracts | `create_autospec` |
| Raise on wrong call | `spec=True` on `MagicMock` |
| `async def` functions | `pytest-anyio` + `@pytest.mark.anyio` |
| Mock coroutines | `AsyncMock` |
| Complex rendered output | `syrupy` snapshot |
| Intentional output change | `pytest --snapshot-update` + review diff |
