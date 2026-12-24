"""
Annotated pytest template — copy this file into your project and replace the
stub functions/classes with your real production code.

Covers:
  1. @pytest.mark.parametrize   — data-driven tests without code duplication
  2. Fixtures                   — shared setup/teardown with scope control
  3. unittest.mock / pytest-mock — isolating dependencies
  4. Exception testing          — asserting errors with pytest.raises

Run with:
  pytest tests/test_module.py -v
"""

from __future__ import annotations

from typing import Generator
from unittest.mock import MagicMock, patch

import pytest

# ---------------------------------------------------------------------------
# Production stub — replace with a real import in your project
# ---------------------------------------------------------------------------


class Calculator:
    """Minimal stub so the template is self-contained and importable."""

    def add(self, a: float, b: float) -> float:
        return a + b

    def divide(self, a: float, b: float) -> float:
        if b == 0:
            raise ValueError("Cannot divide by zero")
        return a / b


class FileProcessor:
    """Stub that delegates to an external I/O dependency."""

    def __init__(self, reader: object) -> None:
        self._reader = reader

    def word_count(self, path: str) -> int:
        content: str = self._reader.read(path)  # type: ignore[attr-defined]
        return len(content.split())


# ===========================================================================
# 1 — @pytest.mark.parametrize
#
# Use parametrize when the same assertion logic should run against multiple
# inputs. Each tuple in the list becomes one test case. Named IDs (pytest.param
# with id=) make failure output readable.
# ===========================================================================


@pytest.mark.parametrize(
    "a, b, expected",
    [
        (1, 2, 3),         # positive integers
        (-1, -2, -3),      # negative integers
        (0, 0, 0),         # zero identity
        (1.5, 2.5, 4.0),   # floats
    ],
)
def test_add(a: float, b: float, expected: float) -> None:
    """Basic parametrize: same logic, different inputs."""
    calc = Calculator()
    assert calc.add(a, b) == expected


@pytest.mark.parametrize(
    "numerator, denominator, expected",
    [
        pytest.param(10.0, 2.0, 5.0,  id="even-division"),
        pytest.param(7.0,  2.0, 3.5,  id="odd-division"),
        pytest.param(-6.0, 3.0, -2.0, id="negative-numerator"),
    ],
)
def test_divide_valid(numerator: float, denominator: float, expected: float) -> None:
    """Named IDs make it immediately clear which case failed in pytest output."""
    calc = Calculator()
    assert calc.divide(numerator, denominator) == expected


# ===========================================================================
# 2 — Fixtures
#
# Fixtures eliminate repeated setup code. The `scope` parameter controls how
# often pytest creates (and tears down) the fixture object:
#
#   "function" (default) — fresh instance per test        ← safest, most isolated
#   "class"              — shared within a test class
#   "module"             — shared across all tests in the file
#   "session"            — shared across the entire test run  ← use for expensive setup
#
# yield-based fixtures handle teardown: code after `yield` runs on cleanup.
# ===========================================================================


@pytest.fixture()  # scope="function" is the default
def calculator() -> Calculator:
    """Provide a fresh Calculator for each test that requests it."""
    return Calculator()


@pytest.fixture()
def temp_file(tmp_path: pytest.TempPathFactory) -> Generator[str, None, None]:
    """
    Create a temporary file, yield its path, then delete it.

    pytest's built-in `tmp_path` fixture supplies a Path to a unique temp
    directory; we construct a file inside it. The `yield` separator marks where
    teardown begins — anything after `yield` runs even if the test fails.
    """
    p = tmp_path / "sample.txt"  # type: ignore[operator]
    p.write_text("hello world pytest fixtures")
    yield str(p)
    # Teardown: tmp_path is cleaned up automatically by pytest; explicit
    # removal here is optional but illustrates the pattern.
    if p.exists():
        p.unlink()


def test_add_with_fixture(calculator: Calculator) -> None:
    """The `calculator` fixture is injected by name — no manual instantiation."""
    assert calculator.add(3, 4) == 7


def test_divide_with_fixture(calculator: Calculator) -> None:
    """Same fixture, different test — each gets its own Calculator instance."""
    assert calculator.divide(9.0, 3.0) == 3.0


def test_temp_file_exists(temp_file: str) -> None:
    """Fixture-supplied path is guaranteed to exist at test entry time."""
    import os
    assert os.path.isfile(temp_file)


# ===========================================================================
# 3 — Mocking dependencies
#
# Use mocks to replace real I/O, network calls, or slow operations with
# controlled stand-ins. Two common approaches:
#
#   unittest.mock.patch  — patches the name in a specific module's namespace
#   pytest-mock (mocker) — a pytest fixture wrapping unittest.mock; preferred
#                          when you already have pytest in your stack
# ===========================================================================


def test_word_count_with_mock_object() -> None:
    """
    unittest.mock.MagicMock — inject a fake reader directly.

    Use this when the dependency is passed into the constructor or function
    (dependency injection). No patching required.
    """
    mock_reader = MagicMock()
    mock_reader.read.return_value = "the quick brown fox"

    processor = FileProcessor(reader=mock_reader)
    result = processor.word_count("/any/path.txt")

    assert result == 4
    mock_reader.read.assert_called_once_with("/any/path.txt")  # assert side-effects


def test_word_count_with_patch() -> None:
    """
    unittest.mock.patch — replace a name in a module's namespace temporarily.

    Use this when you cannot inject the dependency (e.g., it is imported at
    module level or created inside the function under test). The `with` block
    scopes the patch to this test only.
    """
    with patch("builtins.open", MagicMock(return_value=MagicMock())):
        # In a real scenario you would patch `myapp.module.requests.get`, etc.
        # Here we just verify the pattern compiles and runs without error.
        pass  # replace with real assertion once you have a real module


# pytest-mock is an optional dependency.  Skip gracefully if not installed
# (pip install pytest-mock) so the rest of the template still runs cleanly.
_pytest_mock_available = True
try:
    import pytest_mock  # noqa: F401
except ImportError:
    _pytest_mock_available = False


@pytest.mark.skipif(not _pytest_mock_available, reason="pip install pytest-mock required")
def test_word_count_with_mocker(mocker: object) -> None:
    """
    pytest-mock `mocker` fixture — cleaner syntax, automatic cleanup.

    mocker.patch() is equivalent to unittest.mock.patch() but the patch is
    automatically removed after the test, even without a `with` statement.

    Install: pip install pytest-mock
    """
    mock_reader = mocker.MagicMock()  # type: ignore[attr-defined]
    mock_reader.read.return_value = "pytest mocker fixture example"

    processor = FileProcessor(reader=mock_reader)
    assert processor.word_count("/fake/path") == 4


# ===========================================================================
# 4 — Exception testing with pytest.raises
#
# pytest.raises() asserts that a specific exception is raised. The context
# manager form lets you inspect the exception after the block exits via
# `excinfo.value` (the exception instance) and `excinfo.type` (its class).
# ===========================================================================


def test_divide_by_zero_raises() -> None:
    """Basic form: assert that the expected exception type is raised."""
    calc = Calculator()
    with pytest.raises(ValueError):
        calc.divide(5.0, 0.0)


def test_divide_by_zero_message() -> None:
    """
    Inspect the exception message using `match` (a regex pattern).

    `match` is checked against the string representation of the exception.
    Prefer this over catching the exception and asserting on str(e) manually.
    """
    calc = Calculator()
    with pytest.raises(ValueError, match="Cannot divide by zero"):
        calc.divide(10.0, 0.0)


def test_divide_by_zero_excinfo() -> None:
    """
    Advanced: capture the ExceptionInfo object for deeper introspection.

    `excinfo.value` is the actual exception instance — useful when you need
    to assert on custom exception attributes beyond the message string.
    """
    calc = Calculator()
    with pytest.raises(ValueError) as excinfo:
        calc.divide(3.0, 0.0)

    assert excinfo.type is ValueError
    assert "zero" in str(excinfo.value).lower()
