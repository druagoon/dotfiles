# Rust Guide

Apply to Rust implementation, refactoring, code review, and new Rust project setup.
Follow existing repository conventions first; these defaults apply when the repo does not specify otherwise and never expand authorization.

## Toolchain & Baseline

- Target the latest stable Rust toolchain (`>= 1.100`) with Edition 2024, `resolver = "3"` in workspaces, explicit `rust-toolchain.toml` (`minimal` profile + `clippy` + `rustfmt`), and nightly `rustfmt.toml` (`cargo +nightly fmt`).
- Commit `Cargo.lock` for both binaries and libraries, require `--locked` in verification and CI, configure pragmatic `[lints]` / `[workspace.lints]`, and enforce dependency hygiene with `cargo-deny`, Cargo's built-in `unused_dependencies` lint, and `cargo-shear`.

## Types, Ownership & API Design

- Model closed states and validated domain values with enums and newtypes so invalid states are unrepresentable; prefer exhaustive `match` over catch-all `_ =>` arms on local enums when adding a variant should force review.
- Borrow in function parameters (`&str`, `&[T]`, `&Path`, or `impl AsRef<Path>` at public boundaries) and take owned values only when storing, transforming, or transferring ownership; avoid gratuitous `.clone()`, `String` allocations, or `Arc<Mutex<T>>` where structured ownership suffices.
- Derive standard traits (`Debug`, `Clone`, `PartialEq`, `Eq`) on data types where semantically sound, implement `From`/`TryFrom` for clean conversions, and keep module visibility tight (`pub(crate)` by default, exposing `pub` only at intentional crate boundaries).
- Keep `unsafe` denied by default (`unsafe_code = "deny"`); when genuinely required (FFI or profiled hot paths), isolate it in a small safe wrapper with an explicit `// SAFETY:` comment documenting every upheld invariant.
- Introduce traits only for real polymorphism or external I/O boundaries, not to wrap concrete internal helpers solely for mocking.

## Errors, Async & Concurrency

- Use `thiserror` for typed library and domain errors, and `anyhow` (attaching `.context(...)` at I/O and boundary calls) in binaries and CLI entrypoints; never discard error sources or return opaque strings when callers must branch on failure modes.
- Never `.unwrap()` or `.expect()` on untrusted input, user configuration, or fallible I/O; reserve `.expect("invariant: ...")` for provable internal invariants and tests.
- Keep async executors non-blocking (offload blocking I/O or CPU work with `spawn_blocking`), prefer bounded channels and structured concurrency (`JoinSet` / scoped tasks) over detached background tasks, and keep `tokio::select!` arms cancellation-safe.

## Testing & Dependencies

- Keep unit tests in `#[cfg(test)] mod tests` alongside private invariants and put public-API or CLI contract tests under `tests/`; test empty/zero inputs, boundary values, and real failure paths deterministically without mocking internal helpers.
- Centralize versions shared across workspace members in `[workspace.dependencies]` while keeping member-specific features local and minimal (`default-features = false` when opting into specific capabilities).
