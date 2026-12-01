# Python Guide

Apply to Python implementation, refactoring, code review, and new Python project setup.
Follow existing repository conventions first; these defaults apply when the repo does not specify otherwise and never expand authorization.

## Toolchain & Baseline

- Default new projects to `uv` with `pyproject.toml` as the single config entry (`uv.lock` committed), `ruff` for linting and formatting, `ty` (or `mypy`) for static typing, and `pytest` for tests; in existing repos, respect declared tools and run commands via the repo environment (e.g., `uv run`).
- Match syntax and stdlib choices to `requires-python` (defaulting to Python 3.13+ for new projects): use built-in generics (`list[str]`, `X | None`, PEP 695 type parameters), `collections.abc` interfaces (`Sequence`, `Mapping`, `Iterable`), `pathlib.Path`, and stdlib `tomllib` / `zoneinfo`.

## Modeling, Typing & Conventions

- Parse and validate untrusted payloads and settings at boundaries with `Pydantic v2` (or `msgspec` when hot-path throughput matters) rather than manual `dict` unpacking or reflection-based injection.
- Use `@dataclass(slots=True, frozen=True)` for internal value objects and `StrEnum`/`IntEnum` for closed domain sets and predicates; separate mutable runtime/business config from stable enums, and introduce `Protocol` only for real multi-implementation boundaries.
- Type public APIs explicitly without leaking `Any` or mutable default arguments; use keyword-only parameters (`*`) for boolean flags or multiple same-typed arguments, and check `is None` / `is not None` instead of truthiness when `0`, `""`, or empty collections are valid.
- Keep `__init__.py` thin and side-effect-free; avoid star imports, import-time I/O, or order-dependent import chains, and declare `__all__` at public package boundaries.
- Wire small or closed sets explicitly; for high-churn extension points, prefer decorators, `__init_subclass__`, or explicit module registries over metaclasses, keeping registrations statically discoverable and verified at startup or in tests.

## Runtime, Async & Testing

- Use timezone-aware `datetime.now(UTC)` (never `datetime.utcnow()` or naive datetimes) with `zoneinfo.ZoneInfo` at calendar/display boundaries; initialize `Decimal` from `int` or `str` (never `float`) or use `int` minor units for money/balances.
- Catch specific exceptions rather than bare `except:`; in broad boundaries catch `Exception` so `asyncio.CancelledError` and system signals propagate, and preserve tracebacks with `raise ... from err`.
- Bind clients, pools, and producers to explicit context managers or app lifespan hooks rather than mutable class/module singletons or ORM hooks; keep event loops non-blocking (async drivers or `asyncio.to_thread`) and prefer `asyncio.TaskGroup` over untracked background tasks.
- Write concise `pytest` tests using narrow fixtures and `@pytest.mark.parametrize` for boundary and failure cases (`None`, zero/empty, timezones, rollback); isolate external I/O boundaries instead of mocking internal helpers.
