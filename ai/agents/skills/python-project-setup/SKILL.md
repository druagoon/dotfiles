---
name: python-project-setup
description: >-
  Use this skill to initialize a new Python project with `uv`, migrate a legacy
  Python repository to modern packaging and tooling (`uv`, `isort`, `ruff`,
  `ty`, `pytest`, and optionally `typer`, `mypy`, `prek`), or sync `[tool.*]`
  configurations from `~/.dotfiles/languages/python/pyproject.toml`. Do not use
  it for non-Python repositories or routine feature and bug-fix edits.
---

# Python Project Setup

Standardize Python project bootstrapping, legacy migration, and tool-config sync using `~/.dotfiles` as the single source of truth.

## Authoritative Sources

Read these files directly when applying or diffing configurations; never reproduce rule lists from memory or copy duplicate rule presets into this skill:

- **Python tool configuration**: `~/.dotfiles/languages/python/pyproject.toml` (`[tool.pytest.ini_options]`, `[tool.isort]`, `[tool.ruff.*]`, `[tool.ty.*]`, `[tool.mypy]`).
- **Optional repo-local lint/format configs**: `~/.dotfiles/lint/{rumdl,ryl,taplo}/config/` and `~/.dotfiles/lint/editorconfig/`.
  Global defaults are already deployed under `~/.config/` via `rotz`, so copy a config into a repository only when repo-specific overrides or self-contained CI/contributor reproducibility is needed.

## Decisions to Confirm Upfront

Confirm only what is not already implied by the user request or repository:

- **Mode**: `init` (new project), `migrate` (legacy repository), or `sync` (align an existing modern repository).
- **Project shape**: library vs CLI.
  CLI projects add `typer`, `[project.scripts]`, a minimal `cli.py`, and a `CliRunner` test.
- **Build backend** (`init` or packaging migration): both `uv_build` and `hatchling` are supported, defaulting to **`uv_build`** (`--build-backend uv` for `uv_build`, `--build-backend hatch` for `hatchling`).
- **Optional tooling**: default dev set is `isort[colors]`, `pytest`, `ruff`, and `ty`; `mypy` and `prek` are opt-in.
  Repo-local `.rumdl.toml`/`.ryl.toml`/`.taplo.toml`, `.github/workflows/ci.yml`, and `Makefile` are strictly opt-in (never force a `Makefile`).

## Mode 1: `init` (New Project)

1. Initialize a `src/<pkg>/` package with `uv` (pass an optional `[path]`, adjust `--python` if needed, and add `--vcs none` when initializing inside an existing git repository):
   - Library projects (omits `[project.scripts]` and stub `main()`, creates `py.typed`):
     - Default (`uv_build`): `uv init --lib --build-backend uv --python 3.14`
     - Optional (`hatchling`): `uv init --lib --build-backend hatch --python 3.14`
   - CLI projects:
     - Default (`uv_build`): `uv init --package --build-backend uv --python 3.14`
     - Optional (`hatchling`): `uv init --package --build-backend hatch --python 3.14`
2. Install latest compatible dev dependencies dynamically:
   - `uv add --dev "isort[colors]" pytest ruff ty`
   - Append `mypy` and/or `prek` only when selected.
3. Add initial source docstrings and tests (the template enables Ruff `D` and `pytest` `testpaths = ["tests"]`, so an empty `tests/` fails with exit code 5):
   - Add a package docstring to `src/<pkg>/__init__.py` (and docstrings to any kept stub functions).
   - For library projects, add a minimal smoke test under `tests/`.
   - For CLI projects:
     - Run `uv add typer`.
     - Create `src/<pkg>/cli.py` using `typer.Typer(no_args_is_help=True)`, `Annotated` parameter metadata, and explicit `typer.Exit(code=1)` on boundary errors.
       Do **not** add `from __future__ import annotations` in `cli.py`, because Typer evaluates annotations at runtime.
     - Remove the unused stub `main()` from `src/<pkg>/__init__.py`, wire `[project.scripts]` to `<pkg>.cli:app`, and add a `typer.testing.CliRunner` test in `tests/test_cli.py`.
4. Read `~/.dotfiles/languages/python/pyproject.toml` and merge only the `[tool.*]` tables for the selected tools (`[tool.pytest.ini_options]`, `[tool.isort]`, `[tool.ruff.*]`, `[tool.ty.*]`, plus `[tool.mypy]` only when `mypy` is enabled) into the project `pyproject.toml`:
   - Align `target-version` (for example `"py312"`), `[tool.ty.environment].python-version` (`"3.12"`), and `[tool.mypy].python_version` (`"3.12"`) with `requires-python`.
   - For CLI projects using `typer`, also add `[tool.ruff.lint.flake8-type-checking]` with `runtime-evaluated-decorators = ["typer.Typer.command", "typer.Typer.callback"]` so Ruff's `TC` rules do not move runtime-evaluated annotation imports (such as `pathlib.Path`) under `if TYPE_CHECKING:` on Python 3.14+ (PEP 649).
5. Copy optional repo-local lint configs from `~/.dotfiles/lint/` or add CI workflow files only when requested.
6. Run the verification commands below (plus `uv run <entrypoint> --help` for CLI projects) until all checks pass.

## Mode 2: `migrate` (Legacy Project Modernization)

1. Inspect existing environment, build, lint, and test setups (for example: `requirements*.txt`, `setup.py`, `setup.cfg`, `Pipfile`, `poetry.lock`, `.flake8`, `.isort.cfg`, `mypy.ini`, `.pre-commit-config.yaml`).
2. Migrate project metadata and runtime dependencies into PEP 621 `pyproject.toml` before running `uv add`:
   - Preserve existing `requires-python` constraints unless an upgrade is requested, and run `uv python pin <version>` so `.python-version` matches instead of silently picking a newer installed Python.
   - Select the build backend (`uv_build` default, or `hatchling` when requested or required by build hooks) and write `[build-system]` explicitly:
     - `uv_build`: `requires = ["uv_build>=<major>.<minor>.0,<major>.<minor+1>.0"]` (matching `uv --version`) and `build-backend = "uv_build"`.
     - `hatchling`: `requires = ["hatchling"]` and `build-backend = "hatchling.build"`.
   - Ensure `.gitignore` ignores `.venv` and `dist/`.
   - Adopt `src/` layout only if safe or explicitly requested.
     When keeping a flat layout (package directory at repo root):
     - For `uv_build`, add `[tool.uv.build-backend]` with `module-root = ""` (and `module-name = "<pkg_dir>"` if the directory differs from the normalized project name); otherwise `uv add` / `uv build` fails looking for `src/<pkg>/__init__.py`.
     - For `hatchling`, add `[tool.hatch.build.targets.wheel]` with `packages = ["<pkg_dir>"]` if auto-detection would be ambiguous or the directory differs from the project name.
3. Install selected dev tools via `uv add --dev ...` (this also creates `uv.lock`) and merge the corresponding `[tool.*]` tables from `~/.dotfiles/languages/python/pyproject.toml`, aligning `target-version`, `python-version`, and `python_version` as in Mode 1.
   If the project uses `typer`, include the `runtime-evaluated-decorators` setting from Mode 1.
4. Remove replaced legacy configuration files and update any CI workflows or scripts referencing old tools.
5. Run fixers and the full verification gate (including `uv build` to verify wheel contents).
   Fix newly exposed lint and type issues cleanly instead of weakening rules or adding blanket `# type: ignore` comments.

## Mode 3: `sync` (Sync Tool Configs)

1. Read `~/.dotfiles/languages/python/pyproject.toml` and diff per `[tool.<name>]` table against the project's `pyproject.toml`.
2. Sync only tables for tools installed in the project.
   Preserve runtime dependencies, `[project.scripts]`, build-backend tables, `requires-python` / `target-version` / `python-version` / `python_version`, and project-specific overrides (such as repo-specific `per-file-ignores`, `known_first_party`, or `runtime-evaluated-decorators`).
3. Upgrade dev dependencies via `uv` only when requested.
4. Run the verification gate and fix any violations introduced by updated rules.

## Verification Commands

Run the underlying commands directly from the repository root; do not assume a `Makefile` exists.

Fix and format (`isort` must run before `ruff format`):

```bash
uv run ruff check --fix
uv run ty check --fix
uv run isort .
uv run ruff format
```

When matching non-Python files were edited and the tools are available:

```bash
taplo fmt
rumdl check --fix && rumdl fmt
ryl format .
```

Verification gate (must pass before finishing):

```bash
uv run isort --check --diff .
uv run ruff check
uv run ruff format --check
uv run ty check
uv run mypy .   # only if mypy is enabled
uv run pytest -v
uv build
```
