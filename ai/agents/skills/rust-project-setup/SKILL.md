---
name: rust-project-setup
description: >-
  Use this skill to initialize a new Rust project (`cargo init` or
  `cargo-generate` with `druagoon/rust-cli-template`), modernize a legacy Rust
  repository to Edition 2024, `resolver = "3"`, workspace inheritance, and
  dependency governance (`cargo-deny`, `cargo-shear`, Cargo lints), or sync
  Rust tool configs from `~/.dotfiles/languages/rust/templates/`. Do not use
  it for non-Rust repositories or routine feature and bug-fix edits.
---

# Rust Project Setup

Standardize Rust project bootstrapping, legacy migration, config sync, and dependency governance using `~/.dotfiles` as the single source of truth.

## Authoritative Sources

Read these files directly when applying or diffing configurations; never reproduce rule lists from memory or copy duplicate rule presets into this skill:

- **Rust baseline templates**: `~/.dotfiles/languages/rust/templates/`:
  - Always applied: `rust-toolchain.toml`, `rustfmt.toml` (nightly formatting), `deny.toml`, `lints.toml`, and `cargo-config.toml` (or `cargo-config.bin.toml` for distributable binaries).
  - Opt-in templates: `ci.yml`, `dependabot.yml`.
- **Full CLI scaffold**: `druagoon/rust-cli-template` (invoked via `cargo generate`; use `--path ~/Code/druagoon/rust-cli-template` when offline).
  Do not duplicate its `cliff.toml`, `release.toml`, or multi-target `release.yml` into `~/.dotfiles`.
- **Optional repo-local lint/format configs**: `~/.dotfiles/lint/{rumdl,ryl,taplo}/config/` and `~/.dotfiles/lint/editorconfig/`.
  Global defaults are already deployed under `~/.config/` via `rotz`, so copy a config into a repository only when repo-specific overrides or self-contained CI reproducibility is needed.
- **Coding conventions**: `~/.agents/guides/rust.md` covers Rust implementation style; keep this skill scoped to project setup, migration, config sync, and dependency governance.

## Decisions to Confirm Upfront

Confirm only what is not already implied by the user request or repository:

- **Mode**: `init` (new project), `migrate` (legacy repository), or `sync` (align an existing modern repository).
- **Project shape** (`init`):
  - `lib`: single library crate (`cargo init --lib`).
  - `bin`: minimal single binary or simple CLI (`cargo init --bin`, optional `clap` + `anyhow`).
  - `cli-template`: full CLI application generated from `druagoon/rust-cli-template` (Clap + derive crate + `config`/`dev-tools` features + `git-cliff` + `cargo-release` + release workflows).
  - `workspace`: virtual workspace with `[workspace.package]`, `[workspace.dependencies]`, and `[workspace.lints]`.
- **Optional modules** (strictly opt-in; never force a `Makefile`):
  - `.github/workflows/ci.yml` (PR gate + daily `cargo deny check advisories`).
  - Dependency update bot: `.github/dependabot.yml` or `renovate.json` (choose at most one per manifest).
  - Static cross-target `rustflags` (`cargo-config.bin.toml`) for distributable Linux/Windows binaries.
  - Feature matrix checks (`cargo-hack`), public API semver checks (`cargo-semver-checks`, libraries), crates.io Trusted Publishing, supply-chain hardening (`cargo-auditable`, `cargo-cyclonedx`, `cargo-about`, `cargo-vet`), hooks (`prek` / `.pre-commit-config.yaml`), `Makefile`, or repo-local `.taplo.toml`/`.rumdl.toml`/`.ryl.toml`.

## Mode 1: `init` (New Project)

1. Scaffold the project by shape (add `--vcs none` when initializing inside an existing git repository):
   - `lib`: `cargo init --lib --edition 2024`
   - `bin`: `cargo init --bin --edition 2024` (add `clap` with `derive` and `anyhow` only when building a CLI).
   - `cli-template`: run `cargo generate --git https://github.com/druagoon/rust-cli-template --name <project-name> --define github_owner=<owner> --define description="<description>"` (or `--path ~/Code/druagoon/rust-cli-template` offline).
   - `workspace`: create a virtual root `Cargo.toml` with `resolver = "3"`, `[workspace.package]` (`edition = "2024"`, `rust-version`), `[workspace.dependencies]`, and `[workspace.lints.*]`, then create initial member crate(s) inheriting shared fields via `.workspace = true`.
2. Read `~/.dotfiles/languages/rust/templates/` and apply the baseline configs:
   - Copy `rust-toolchain.toml` (align `channel` with the latest stable toolchain if newer than the template, and set `rust-version` to match) and nightly `rustfmt.toml`.
   - Copy `deny.toml` and `.cargo/config.toml` from `cargo-config.toml` (or `cargo-config.bin.toml` when distributing static binaries).
   - Merge `lints.toml` into `Cargo.toml` as `[lints.*]` (single crate) or `[workspace.lints.*]` (workspace, with every member setting `[lints] workspace = true`).
   - For `cli-template`, keep its generated dependencies, features, release files, and `.cargo/config.toml` aliases, and layer on any missing baseline items (`deny.toml`, `[workspace.lints.*]`, `[registry] global-min-publish-age`, nightly `rustfmt.toml`, and latest `rust-toolchain.toml` / `rust-version`).
3. Generate `Cargo.lock` (`cargo check`) and ensure `.gitignore` does **not** ignore `Cargo.lock` (commit `Cargo.lock` for both binaries and libraries).
4. Add a minimal unit or integration smoke test (and verify `<bin> --help` for CLI projects).
5. Copy requested opt-in templates (`ci.yml`, `dependabot.yml`, repo-local lint configs) only when selected.
6. Run the verification commands below until all checks pass.

## Mode 2: `migrate` (Legacy Project Modernization)

1. Audit the existing setup: edition, `resolver`, `rust-version`, `rust-toolchain*`, `.gitignore` (`Cargo.lock` tracking), duplicated dependency declarations across workspace members, `rustfmt.toml`, `deny.toml`, `[lints]`, overlapping unused-dependency scanners (`cargo-machete`, `cargo-udeps`, `cargo-shear`), and CI/script commands missing `--locked`.
2. Modernize `Cargo.toml` and toolchain (target the latest stable Rust >= 1.100 without legacy MSRV shims unless an explicit MSRV must be preserved):
   - Set `edition = "2024"`, `resolver = "3"` (in workspaces), and align `rust-version` with `rust-toolchain.toml`.
   - Centralize shared versions into `[workspace.dependencies]` while keeping member-specific features in member manifests; centralize `[workspace.package]` and `[workspace.lints.*]`.
   - Stop ignoring `Cargo.lock` in `.gitignore` and commit the updated lockfile.
3. Apply `rust-toolchain.toml`, nightly `rustfmt.toml`, `deny.toml`, `lints.toml`, and `.cargo/config.toml` (`global-min-publish-age`) from `~/.dotfiles/languages/rust/templates/`.
4. Consolidate unused-dependency checks to Cargo's built-in `unused_dependencies` lint plus `cargo-shear`; remove redundant `cargo-machete` / `cargo-udeps` hooks or targets unless explicitly retained.
5. Update CI workflows and hooks to enforce `cargo +nightly fmt --all -- --check`, `--locked`, `cargo deny check`, and `cargo shear`.
6. Run fixers and the full verification gate.
   Fix newly exposed lints and dependency issues cleanly instead of weakening rules or adding blanket `#[allow(...)]` attributes.

## Mode 3: `sync` (Sync Tool Configs)

1. Read `~/.dotfiles/languages/rust/templates/` and diff `rust-toolchain.toml`, `rustfmt.toml`, `deny.toml`, `.cargo/config.toml`, and `[lints]` / `[workspace.lints]` against the project.
2. Sync baseline policies while preserving project-specific settings: dependencies, features, `[package]` metadata, build targets, crate-specific lint overrides, and `deny.toml` advisory/license exceptions (keep each exception's `reason` and absolute `expiry` date intact).
3. Upgrade dependencies (`cargo update` or manifest bumps) only when requested.
4. Run the verification gate and fix any violations introduced by updated rules.

## Verification Commands

Run the underlying commands directly from the repository root; do not assume a `Makefile` exists.

Fix and format:

```bash
cargo clippy --locked --workspace --all-targets --all-features --fix --allow-dirty
cargo shear --fix # review macro-related findings before accepting
cargo +nightly fmt --all
```

When matching non-Rust files were edited and the tools are available:

```bash
taplo fmt
rumdl check --fix && rumdl fmt
ryl format .
```

Verification gate (must pass before finishing):

```bash
cargo +nightly fmt --all -- --check
cargo check --locked --workspace --all-targets
cargo clippy --locked --workspace --all-targets --all-features -- -D warnings
cargo test --locked --workspace --all-features
cargo deny check
cargo shear
```

Conditional checks (run when applicable):

```bash
cargo hack check --workspace --each-feature --locked # crates with non-trivial features
cargo semver-checks                                  # published libraries
taplo fmt --check                                    # when TOML files were edited
```
