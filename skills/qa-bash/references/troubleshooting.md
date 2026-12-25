# Troubleshooting Shell QA Issues

## Contents

- [Missing CLI tools (`shellcheck`, `shfmt`, `bats`)](#missing-cli-tools-shellcheck-shfmt-bats)
- [`set -e` exits unexpectedly or fails to exit](#set--e-exits-unexpectedly-or-fails-to-exit)
- [`set -u` unbound variable errors](#set--u-unbound-variable-errors)
- [`SC1090` / `SC1091`: cannot follow sourced file](#sc1090--sc1091-cannot-follow-sourced-file)
- [`SC2155`: masked return values](#sc2155-masked-return-values)
- [CRLF line endings (`\r` syntax errors)](#crlf-line-endings-r-syntax-errors)
- [`bats` tests hang or fail silently](#bats-tests-hang-or-fail-silently)
- [Bash 3.2 portability failures on macOS](#bash-32-portability-failures-on-macos)

## Missing CLI tools (`shellcheck`, `shfmt`, `bats`)

Symptoms: `run_checks.sh` prints `[FAIL] shellcheck (binary not found ...)` or similar for `shfmt`/`bats`.

Remediation:
- Run syntax checks immediately with zero extra tools:
  ```bash
  ./skills/qa-bash/scripts/run_checks.sh --project-dir . --scope syntax
  ```
- Install missing tools via your OS package manager:
  - **Debian / Ubuntu:** `sudo apt-get install shellcheck shfmt bats`
  - **macOS (Homebrew):** `brew install shellcheck shfmt bats-core`
  - **Go (for `shfmt`):** `go install mvdan.cc/sh/v3/cmd/shfmt@latest`
- Never auto-install system packages during read-only QA runs.

## `set -e` exits unexpectedly or fails to exit

Common causes:
1. **Arithmetic increment from zero:** `(( count++ ))` evaluates to `0` (falsy exit status `1`) under `set -e`.
   - Fix: `count=$((count + 1))` or `(( count++ )) || true`.
2. **`grep` with no matches:** returns exit status `1` and aborts a pipeline under `set -eo pipefail`.
   - Fix: `if grep -q -- "${pattern}" "${file}"; then ...` or guard intentionally when empty matches are valid.
3. **Command inside `if` / `&&` / `||` / `!`:** `errexit` is disabled inside compound test contexts and functions called from them.
   - Fix: capture the exit code directly rather than relying on `set -e` inside helpers invoked from `if`.

## `set -u` unbound variable errors

Common causes:
- Empty array expansion on Bash < 4.4: `"${arr[@]}"` raises `unbound variable`.
  - Fix: `"${arr[@]+"${arr[@]}"}"`.
- Optional environment variables or positional args (`$1`).
  - Fix: `arg="${1:-}"` or explicit argument-count validation (`if [[ $# -lt 1 ]]; then ...`).

## `SC1090` / `SC1091`: cannot follow sourced file

ShellCheck does not execute scripts, so dynamic paths like `source "${LIB_DIR}/helpers.sh"` cannot be resolved automatically.

Fix:
- Enable `source-path=SCRIPTDIR` and `external-sources=true` in `.shellcheckrc`, or pass `shellcheck -x`.
- Add `# shellcheck source=./lib/helpers.sh` immediately above the `source` line.

## `SC2155`: masked return values

```bash
# Bad: `local` always exits 0, hiding a failing subcommand
local out="$(failing_cmd)"

# Good: separate declaration and assignment
local out
out="$(failing_cmd)"
```

## CRLF line endings (`\r` syntax errors)

Symptoms: `/usr/bin/env: 'bash\r': No such file or directory` or unexpected token errors on blank lines.

Fix:
- Configure `.editorconfig` with `end_of_line = lf` (see [`templates/.editorconfig`](../templates/.editorconfig)).
- Convert affected files with `dos2unix` or fix your editor/git line-ending settings (`.gitattributes`: `*.sh text eol=lf`).

## `bats` tests hang or fail silently

Common causes:
- **Background process inherits stdout/stderr FD 3:** `bats` waits for FD 3 to close. Close it (`cmd 3>&- &`) when spawning background helpers.
- **Forgetting `run`:** calling a failing command directly exits the test before assertions run; use `run` whenever checking non-zero exit codes.
- **Checking stderr on older `bats`:** versions `< 1.5` merge stderr into `$output` unless redirected explicitly or upgraded for `run --separate-stderr`.

## Bash 3.2 portability failures on macOS

Symptoms: `mapfile: command not found`, `declare: -A: invalid option`, or `bad substitution` for `${var,,}`.

Fix:
- Replace `mapfile` with `while IFS= read -r line; do arr+=("${line}"); done < <(cmd)`.
- Use `tr '[:upper:]' '[:lower:]'` instead of `${var,,}` when targeting Bash 3.2.
- Test with the minimum Bash version declared in your project's README or CI matrix.
