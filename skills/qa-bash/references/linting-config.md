# Linting and Formatting Configuration (`shellcheck` & `shfmt`)

## Contents

- [Annotated `.shellcheckrc`](#annotated-shellcheckrc)
- [Inline directive hygiene](#inline-directive-hygiene)
- [High-signal ShellCheck rules](#high-signal-shellcheck-rules)
- [`shfmt` formatting flags and `.editorconfig`](#shfmt-formatting-flags-and-editorconfig)
- [Checking files without modifying them](#checking-files-without-modifying-them)
- [Handling sourced files and dynamic paths](#handling-sourced-files-and-dynamic-paths)

## Annotated `.shellcheckrc`

Place `.shellcheckrc` at the repository root so both local runs and CI enforce identical rules:

```ini
# Default shell dialect when a file lacks a shebang
shell=bash

# Resolve sourced files relative to each script
source-path=SCRIPTDIR
external-sources=true

# Optional checks that catch subtle bugs and improve consistency
enable=add-default-case
enable=avoid-nullary-conditions
enable=check-unassigned-uppercase
enable=quote-safe-variables
enable=require-variable-braces

# Minimum severity (error | warning | info | style)
severity=style
```

Key options:
- `shell=` — sets default dialect (`sh`, `bash`, `dash`, `ksh`); overridden by each script's shebang.
- `source-path=SCRIPTDIR` — lets ShellCheck follow `source ./lib.sh` relative to the script rather than the caller's working directory.
- `external-sources=true` — equivalent to passing `-x` on the CLI.
- `enable=` — opts into stricter optional checks (run `shellcheck --list-optional` to inspect all).
- `severity=` — set to `warning` for gradual adoption in legacy repos, or `style` for strict repos.

## Inline directive hygiene

Never suppress warnings globally just to make CI green. When a finding is an intentional false positive, place the directive directly above the single affected line and explain why:

```bash
# shellcheck disable=SC2034 # Read by sourced consumer script deploy.sh
readonly DEFAULT_TIMEOUT=30
```

Rules for disables:
- Scope to a single command/line rather than the whole file.
- Include a concise reason after the rule code.
- Never stack unrelated rule codes without checking each one individually.
- Do not use `# shellcheck disable=SC2086` when quoting `"${var}"` works.

## High-signal ShellCheck rules

| Code | Meaning | Typical fix |
|------|---------|-------------|
| `SC2006` | Legacy backtick command substitution | Replace `` `cmd` `` with `$(cmd)` |
| `SC2015` | `A && B \|\| C` is not if-then-else | Use explicit `if A; then B; else C; fi` |
| `SC2034` | Variable appears unused | Remove, use, or document export/sourced usage |
| `SC2046` | Quote to prevent word splitting | Quote `"$(cmd)"` or read into an array |
| `SC2064` | Trap expands early under double quotes | Use single quotes: `trap 'rm -rf -- "${tmp}"' EXIT` |
| `SC2068` | Double-quote array expansions | Use `"${args[@]}"` instead of `${args[@]}` |
| `SC2086` | Double-quote to prevent globbing/splitting | Use `"${var}"` instead of `$var` |
| `SC2155` | Declare and assign separately | `local out; out="$(cmd)"` so exit code is preserved |
| `SC2162` | `read` without `-r` mangles backslashes | Use `IFS= read -r line` |
| `SC2164` | `cd` without fallback on failure | Use `cd "${dir}" \|\| exit 1` |
| `SC2181` | Check exit code directly with `if` | Replace `cmd; if [ $? -ne 0 ]` with `if ! cmd; then` |

## `shfmt` formatting flags and `.editorconfig`

Recommended `shfmt` flags matching [`templates/.editorconfig`](../templates/.editorconfig):

| Flag | Effect |
|------|--------|
| `-d` | Diff mode (read-only; prints unified diff and exits non-zero if changes needed) |
| `-l` | List unformatted files without modifying them |
| `-w` | Write formatted output in place (developer opt-in only, never in read-only QA runs) |
| `-i 2` | Indent with 2 spaces (`-i 0` uses tabs) |
| `-ci` | Indent `case` switch arms |
| `-sr` | Put spaces after redirect operators (optional; omit if `.editorconfig` sets `space_redirects = false`) |
| `-bn` | Binary ops like `&&`/`\|\|` may start a line (optional) |
| `-ln bash` | Set parser language dialect (`bash`, `posix`, `mksh`, `bats`) |

When an `.editorconfig` file is present, `shfmt` reads it automatically so flags and editor formatting stay synchronized.

## Checking files without modifying them

```bash
# Static analysis (read-only)
shellcheck -x scripts/*.sh

# Formatting verification (read-only, exits 1 if any file differs)
shfmt -d -i 2 -ci scripts/*.sh

# List only offending files
shfmt -l -i 2 -ci scripts/*.sh
```

To check `*.bats` files with `shfmt`, pass `-ln bats` explicitly or rely on `.editorconfig`'s `[*.{sh,bash,bats}]` section.

## Handling sourced files and dynamic paths

For dynamic `source` targets that ShellCheck cannot resolve statically (`SC1090`), annotate the exact file path:

```bash
# shellcheck source=./lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"
```

Use `# shellcheck source=/dev/null` only for genuinely generated or runtime-external files (such as user rc files or optional `.env` files).
