# Engineering Guide

Apply to non-trivial design, multi-module refactoring, complex root-cause debugging, and design review.
These rules follow global preferences and never expand authorization.

## Investigation & Design

Before finalizing a non-trivial plan, refactoring, diagnosis, or review:

1. Inspect affected architecture, contracts, manifests, tests, and runtime constraints before forming conclusions.
2. Focus on the forces that actually govern the change: state and resource ownership, module coupling, failure modes, and operational constraints.
3. Compare viable approaches by change locality — what maintainers must read, edit, and verify — and define validation upfront.

## Architecture & Evolution

- Match architectural rigor to actual use (production service versus internal tool or prototype); avoid both toy scaffolding and assumed enterprise scale.
- Make state and resource ownership explicit; introduce services, async workflows, or distributed coordination only for concrete needs.
- Avoid import- or class-definition-time runtime side effects (connections, order-dependent bindings, env/timezone mutation), mutable class/module singletons, and network I/O in persistence hooks; pass dependencies and business context explicitly, reserving ambient context (`contextvars`/task-local) for cross-cutting observability (e.g., trace/request IDs).
- Optimize boundaries for local reasoning: group code that changes for the same reason, isolate independently evolving behavior behind explicit contracts, and avoid sibling-feature coupling.
- Choose file and module granularity to minimize the context needed to change and verify code; wire small or closed sets explicitly, and reserve lightweight declarative conventions (decorators, `__init_subclass__`, module exports — not metaclasses) for high-churn extension points with static discoverability and startup/CI completeness checks.
- Address structural debt when leaving it compromises the outcome, and treat compatibility as a trade-off rather than a veto: plan migration for justified breaking changes (with authorization) and add shims or dual paths only for concrete rollout needs.

## Dependencies & APIs

- Respect declared runtime and version constraints from manifests and lockfiles; discuss upgrades when they materially affect the design.
- Prefer mature libraries when their value outweighs maintenance, security, licensing, and dependency costs.

## Implementation

- Parse and validate untrusted inputs into typed structures at external boundaries so internal code trusts invariants; use cohesive objects for shared state/lifecycles and pure functions for stateless transforms.
- Replace magic values and primitive obsession with typed enums or domain primitives (`StrEnum`/`IntEnum`, Rust enums/newtypes) that centralize closed value sets, predicates, and exhaustiveness checks; separate mutable business/runtime config from stable domain enums.
- Use exact domain types: integer minor units or decimals (never binary floats) for money/balances, and timezone-aware UTC internally, converting explicitly only at calendar/display boundaries.
- Separate complex deterministic logic from I/O or frameworks only when it meaningfully improves clarity, reuse, or testability; do not wrap simple calls in traits, protocols, or dependency injection solely to mock them.
- Preserve error context and distinguish validation, domain, dependency, and programming failures; fail fast on programming errors and broken invariants, never swallow cancellation/system signals, and fail closed at trust boundaries unless recovery or logged best-effort isolation (telemetry/audit) is intentional and safe.
- Keep functions focused with early returns rather than redundant defensive guards; explicitly distinguish missing from valid zero/falsy values, prefer named parameters or structs over multiple same-typed positional arguments, and abstract only real shared invariants or concrete extension points.
- Make concurrency, cleanup, and rollback explicit: use atomic conditional updates or idempotency constraints over check-then-act races, verify external callback invariants (signature, ownership, amount), batch data access to avoid N+1 queries, and check affected callers and contracts.
