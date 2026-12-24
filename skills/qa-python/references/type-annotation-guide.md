# Python Type Annotation Guide

Common annotation patterns for modern Python, including Protocol-based structural typing,
TypeVar and generics, overload signatures, and `typing_extensions` backward-compatibility shims.

---

## Contents

- [1 — Basic annotations](#1--basic-annotations)
- [2 — Protocol — structural subtyping](#2--protocol--structural-subtyping)
- [3 — TypeVar — generic functions and classes](#3--typevar--generic-functions-and-classes)
- [4 — ParamSpec and Concatenate — higher-order functions](#4--paramspec-and-concatenate--higher-order-functions)
- [5 — overload — multiple call signatures](#5--overload--multiple-call-signatures)
- [6 — TypedDict — typed dictionaries](#6--typeddict--typed-dictionaries)
- [7 — Literal, Final, and ClassVar](#7--literal-final-and-classvar)
- [8 — `typing_extensions` backward-compatibility guide](#8--typing_extensions-backward-compatibility-guide)
- [9 — Quick reference — when to use which construct](#9--quick-reference--when-to-use-which-construct)

---

## 1 — Basic annotations

### Variables and return types

```python
# Simple scalar annotations
name: str = "alice"
count: int = 0
ratio: float = 0.5
active: bool = True

# Container annotations (Python 3.9+ — use built-in generics directly)
names: list[str] = []
scores: dict[str, float] = {}
tags: set[str] = set()
pair: tuple[int, str] = (1, "a")

# Optional / nullable — prefer X | None over Optional[X] in Python 3.10+
def find_user(uid: int) -> str | None:
    ...

# Union types
def coerce(value: str | int | float) -> float:
    return float(value)
```

### Collections before Python 3.9

```python
from __future__ import annotations  # enables postponed evaluation — works back to Python 3.7
# After this import, built-in generics (list[str], dict[str, int]) work in annotations
# even on Python 3.7/3.8 without importing from typing.

def process(items: list[str]) -> dict[str, int]:  # fine on 3.7+ with the future import
    return {item: len(item) for item in items}
```

### Function annotations

```python
def greet(name: str, greeting: str = "Hello") -> str:
    return f"{greeting}, {name}!"


def log(*messages: str, level: str = "INFO") -> None:
    for msg in messages:
        print(f"[{level}] {msg}")


def identity(x: object) -> object:  # use object, not Any, for truly unconstrained params
    return x
```

---

## 2 — Protocol — structural subtyping

A `Protocol` describes a structural interface (duck-typing) without requiring inheritance.
Use it instead of an ABC when you do not control the implementing classes.

### Defining a Protocol

```python
from typing import Protocol, runtime_checkable


class Drawable(Protocol):
    """Anything that can draw itself to a surface."""

    def draw(self, surface: "Surface") -> None:
        ...


class Resizable(Protocol):
    def resize(self, factor: float) -> None:
        ...


# Compose protocols via inheritance
class Widget(Drawable, Resizable, Protocol):
    ...
```

### Using a Protocol as a parameter type

```python
class Circle:
    """Satisfies Drawable without inheriting from it."""

    def draw(self, surface: "Surface") -> None:
        surface.render_circle(self)


def render_all(items: list[Drawable]) -> None:
    for item in items:
        item.draw(surface=Surface())


render_all([Circle()])  # ✅ — Circle is structurally compatible
```

### `@runtime_checkable` — use with `isinstance`

```python
from typing import Protocol, runtime_checkable


@runtime_checkable
class Sized(Protocol):
    def __len__(self) -> int:
        ...


assert isinstance([], Sized)   # ✅ True — list has __len__
assert isinstance(42, Sized)   # ✅ False — int has no __len__
```

> **Note:** `@runtime_checkable` only checks for the *presence* of methods, not their
> signatures. It is appropriate for defensive guards, not exhaustive type validation.

### Protocol with properties

```python
from typing import Protocol


class Named(Protocol):
    @property
    def name(self) -> str:
        ...


class User:
    def __init__(self, name: str) -> None:
        self._name = name

    @property
    def name(self) -> str:
        return self._name


def display(entity: Named) -> str:
    return entity.name


display(User("alice"))  # ✅
```

---

## 3 — TypeVar — generic functions and classes

`TypeVar` lets you express that two or more parameters or return values share the same type
without fixing what that type is.

### Basic TypeVar

```python
from typing import TypeVar

T = TypeVar("T")


def first(items: list[T]) -> T:
    """Return the first element, preserving its type."""
    return items[0]


result: int = first([1, 2, 3])     # inferred as int ✅
result2: str = first(["a", "b"])   # inferred as str ✅
```

### Bounded TypeVar — restrict to a type hierarchy

```python
from typing import TypeVar


class Animal:
    def speak(self) -> str:
        return "..."


class Dog(Animal):
    def speak(self) -> str:
        return "woof"


A = TypeVar("A", bound=Animal)


def make_speak(animal: A) -> A:
    """Returns the same concrete type, not just Animal."""
    print(animal.speak())
    return animal


dog: Dog = make_speak(Dog())  # ✅ — returns Dog, not Animal
```

### Constrained TypeVar — allow only specific types

```python
from typing import TypeVar

Numeric = TypeVar("Numeric", int, float)


def double(x: Numeric) -> Numeric:
    return x * 2  # type: ignore[operator]  # multiplication is valid for both int and float


double(3)     # int
double(3.14)  # float
double("x")  # ✅ mypy error — str not in constraint set
```

### Generic class

```python
from typing import Generic, TypeVar

T = TypeVar("T")


class Stack(Generic[T]):
    def __init__(self) -> None:
        self._items: list[T] = []

    def push(self, item: T) -> None:
        self._items.append(item)

    def pop(self) -> T:
        return self._items.pop()

    def peek(self) -> T | None:
        return self._items[-1] if self._items else None


stack: Stack[int] = Stack()
stack.push(1)
value: int = stack.pop()  # inferred as int ✅
```

### Multiple TypeVars

```python
from typing import TypeVar

K = TypeVar("K")
V = TypeVar("V")


def zip_dicts(keys: list[K], values: list[V]) -> dict[K, V]:
    return dict(zip(keys, values))


result: dict[str, int] = zip_dicts(["a", "b"], [1, 2])  # ✅
```

---

## 4 — ParamSpec and Concatenate — higher-order functions

`ParamSpec` captures the full parameter specification of a callable so decorators can
preserve the original function's signature end-to-end.

```python
from typing import Callable, TypeVar
from typing_extensions import ParamSpec  # use typing_extensions on Python < 3.10

P = ParamSpec("P")
R = TypeVar("R")


def retry(fn: Callable[P, R]) -> Callable[P, R]:
    """Retry decorator that preserves the wrapped function's full signature."""
    import functools

    @functools.wraps(fn)
    def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
        for attempt in range(3):
            try:
                return fn(*args, **kwargs)
            except Exception:
                if attempt == 2:
                    raise
        raise RuntimeError("unreachable")

    return wrapper


@retry
def fetch(url: str, timeout: float = 5.0) -> bytes:
    ...


fetch("https://example.com", timeout=10.0)  # ✅ — full signature preserved
```

---

## 5 — overload — multiple call signatures

Use `@overload` when a function's return type depends on its input types in a way that
a single signature cannot express.

### Classic overload example — return type depends on input type

```python
from typing import overload


@overload
def parse(value: str) -> int: ...
@overload
def parse(value: bytes) -> str: ...


def parse(value: str | bytes) -> int | str:
    """Implementation — not seen by type checkers (only the @overload stubs are)."""
    if isinstance(value, bytes):
        return value.decode()
    return int(value)


result1: int = parse("42")    # ✅ — mypy infers int
result2: str = parse(b"hi")  # ✅ — mypy infers str
```

### Overload with optional parameters

```python
from typing import overload


@overload
def get_value(data: dict[str, int], key: str) -> int: ...
@overload
def get_value(data: dict[str, int], key: str, default: int) -> int: ...
@overload
def get_value(data: dict[str, int], key: str, default: None) -> int | None: ...


def get_value(
    data: dict[str, int],
    key: str,
    default: int | None = None,
) -> int | None:
    return data.get(key, default)


v1: int        = get_value({"a": 1}, "a")        # ✅ int
v2: int        = get_value({"a": 1}, "b", 0)     # ✅ int (default provided)
v3: int | None = get_value({"a": 1}, "b", None)  # ✅ int | None
```

### Rules for using `@overload`

1. All `@overload` stubs must appear **before** the implementation.
2. The implementation signature must accept the *union* of all overload argument types.
3. The implementation body is the only one that runs — overloads are type-check-only stubs.
4. At minimum two `@overload` stubs are required (mypy rejects a single overload).

---

## 6 — TypedDict — typed dictionaries

Use `TypedDict` to give a precise type to dictionaries with a fixed schema (e.g., JSON
payloads, config objects, API responses).

```python
from typing import TypedDict


class UserPayload(TypedDict):
    id: int
    name: str
    email: str


class UserPatchPayload(TypedDict, total=False):
    """All keys optional — for PATCH-style partial updates."""
    name: str
    email: str


def create_user(payload: UserPayload) -> None:
    print(f"Creating {payload['name']} <{payload['email']}>")


create_user({"id": 1, "name": "Alice", "email": "a@example.com"})  # ✅
create_user({"id": 1, "name": "Alice"})  # ✅ mypy error — 'email' missing
```

### Extending TypedDict

```python
from typing import TypedDict


class BaseEvent(TypedDict):
    event_type: str
    timestamp: float


class ClickEvent(BaseEvent):
    x: int
    y: int
    element_id: str
```

---

## 7 — Literal, Final, and ClassVar

### `Literal` — restrict to specific values

```python
from typing import Literal


Direction = Literal["north", "south", "east", "west"]


def move(direction: Direction) -> None:
    print(f"Moving {direction}")


move("north")   # ✅
move("up")      # ✅ mypy error — "up" not in Literal set
```

### `Final` — immutable variables

```python
from typing import Final

MAX_RETRIES: Final = 3
BASE_URL: Final[str] = "https://api.example.com"

MAX_RETRIES = 5  # ✅ mypy error — cannot assign to Final variable
```

### `ClassVar` — class-level attributes (not instance attributes)

```python
from typing import ClassVar


class Config:
    default_timeout: ClassVar[int] = 30   # shared across all instances
    instance_id: int                       # per-instance

    def __init__(self, instance_id: int) -> None:
        self.instance_id = instance_id
```

---

## 8 — `typing_extensions` backward-compatibility guide

`typing_extensions` backports new `typing` additions to older Python versions.
The rule of thumb: **import from `typing_extensions` by default** if the construct was
added after Python 3.8; switch to `typing` only once your minimum supported version
catches up.

### Installation

```toml
# pyproject.toml
[project]
dependencies = ["typing_extensions>=4.0"]
```

### Feature availability matrix

| Construct | Added to `typing` | Use `typing_extensions` when |
|---|---|---|
| `Protocol` | 3.8 | 3.7 |
| `Literal` | 3.8 | 3.7 |
| `TypedDict` | 3.8 | 3.7 |
| `Final`, `ClassVar` | 3.8 | 3.7 |
| `Annotated` | 3.9 | < 3.9 |
| `ParamSpec` | 3.10 | < 3.10 |
| `TypeAlias` | 3.10 | < 3.10 |
| `TypeGuard` | 3.10 | < 3.10 |
| `Self` | 3.11 | < 3.11 |
| `Never` | 3.11 | < 3.11 |
| `LiteralString` | 3.11 | < 3.11 |
| `TypeVarTuple`, `Unpack` | 3.11 | < 3.11 |
| `override` | 3.12 | < 3.12 |
| `TypeAliasType` | 3.12 | < 3.12 |

### Recommended import pattern — version guard

```python
import sys

if sys.version_info >= (3, 11):
    from typing import Self
else:
    from typing_extensions import Self


class Builder:
    def set_name(self, name: str) -> Self:
        self._name = name
        return self
```

### Recommended import pattern — unconditional (simpler, preferred for libraries)

```python
# Always import from typing_extensions — it is a zero-overhead shim on newer Pythons.
from typing_extensions import ParamSpec, Self, TypeAlias, override

Vector: TypeAlias = list[float]


class Animal:
    def speak(self) -> str:
        return "..."


class Dog(Animal):
    @override  # mypy / pyright flag a missing base method if the name is wrong
    def speak(self) -> str:
        return "woof"
```

### `Annotated` — attaching metadata to types

```python
from typing_extensions import Annotated


class Gt:
    def __init__(self, value: float) -> None:
        self.value = value


PositiveFloat = Annotated[float, Gt(0)]


def set_price(price: PositiveFloat) -> None:
    ...
```

> Runtime libraries (Pydantic, FastAPI, attrs) read `Annotated` metadata at runtime to
> drive validation, serialisation, and dependency injection. Mypy and pyright treat the
> first argument as the actual type and ignore the rest.

### `Self` — fluent / builder APIs

```python
from typing_extensions import Self


class QueryBuilder:
    def __init__(self) -> None:
        self._filters: list[str] = []

    def where(self, condition: str) -> Self:
        self._filters.append(condition)
        return self

    def build(self) -> str:
        return " AND ".join(self._filters)


class AdvancedQueryBuilder(QueryBuilder):
    def having(self, condition: str) -> Self:  # Self resolves to AdvancedQueryBuilder here
        self._filters.append(f"HAVING {condition}")
        return self


# Method chaining preserves the concrete subtype
result = AdvancedQueryBuilder().where("age > 18").having("count > 5").build()
```

### `TypeGuard` — narrowing with custom predicates

```python
from typing_extensions import TypeGuard


def is_string_list(val: list[object]) -> TypeGuard[list[str]]:
    return all(isinstance(item, str) for item in val)


def process(items: list[object]) -> None:
    if is_string_list(items):
        # items is narrowed to list[str] inside this block
        for item in items:
            print(item.upper())  # ✅ — no error
```

---

## 9 — Quick reference — when to use which construct

| Situation | Construct |
|---|---|
| Share a type across params / return | `TypeVar` |
| Restrict to a type hierarchy | `TypeVar(bound=...)` |
| Restrict to two–three specific types | `TypeVar("T", int, float)` |
| Generic class | `Generic[T]` |
| Structural / duck-typed interface | `Protocol` |
| Runtime `isinstance` with Protocol | `@runtime_checkable` |
| Return type depends on input type | `@overload` |
| Fixed-schema dict (e.g. JSON payload) | `TypedDict` |
| Value must be one of a fixed set | `Literal` |
| Module/class constant that must not change | `Final` |
| Class-level attribute (not per-instance) | `ClassVar` |
| Preserve decorator signature | `ParamSpec` |
| Fluent API / builder chains | `Self` |
| Custom type narrowing predicate | `TypeGuard` |
| Add runtime metadata to a type | `Annotated` |
| Backport any of the above | `typing_extensions` |
