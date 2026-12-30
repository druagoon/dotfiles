# Maintaining the Brewfile

Homebrew Bundle includes explicitly requested formulae in the [Brewfile](Brewfile).
Keep tools you use directly marked as requested, even when other packages depend on them.
For example, [install.sh](../../install.sh) installs `bash`, `gawk`, `gnu-sed` and `uv`, and the [Makefile](../../Makefile) uses `shfmt` and `uv`.
Homebrew handles casks separately.

## Mark dependencies

Review the `dependencies` array in [mark-dependencies.sh](mark-dependencies.sh) before running it.
Exclude formulae that are missing locally or that you use directly.

| Formula           | Example consumers                          |
| ----------------- | ------------------------------------------ |
| `ca-certificates` | `curl` and `ffmpeg` via `openssl@4`        |
| `libssh2`         | `aria2`, `curl` and `nmap`                 |
| `libtiff`         | `pngquant` via `little-cms2`               |
| `little-cms2`     | `pngquant`                                 |
| `openjpeg`        | No installed dependents                    |
| `openssl@3`       | `druagoon/brew/icli`                       |
| `webp`            | `pngquant` via `little-cms2` and `libtiff` |

The script updates installation flags without uninstalling packages.
Unused dependencies such as `openjpeg` are eligible for `brew autoremove`.
If you use `opj_compress` or `opj_decompress` directly, remove `openjpeg` from the array and run `brew tab --formula --installed-on-request openjpeg`.

## Refresh the Brewfile

Run from the repository root.
Review the removal preview and the diff before running `brew bundle install`, which can mark listed formulae as requested again.

```bash
./pkg/brew/mark-dependencies.sh
brew autoremove --dry-run
brew bundle dump --force --file=pkg/brew/Brewfile
git diff -- pkg/brew/Brewfile
```

## Review installation flags

To find explicitly requested formulae that also have dependents, compare full names in Bash or Zsh.

```bash
comm -23 \
    <(brew list --formula --full-name --installed-on-request -1 | sort) \
    <(brew leaves --installed-on-request | sort)
```

Check each candidate with `brew uses --installed --recursive FORMULA` and verify runtime dependencies with `brew deps --installed`.
