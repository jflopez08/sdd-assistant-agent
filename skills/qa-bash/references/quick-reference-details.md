# Quick Reference Details

## Contents

- [Strict-mode script template](#strict-mode-script-template)
- [Safe quoting cheat sheet](#safe-quoting-cheat-sheet)
- [POSIX `sh` vs Bash portability table](#posix-sh-vs-bash-portability-table)
- [CLI flags quick reference](#cli-flags-quick-reference)
- [Safe temporary file and trap pattern](#safe-temporary-file-and-trap-pattern)

## Strict-mode script template

```bash
#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cleanup() {
  if [[ -n "${TMP_DIR:-}" && -d "${TMP_DIR}" ]]; then
    rm -rf -- "${TMP_DIR}"
  fi
}
trap cleanup EXIT

main() {
  TMP_DIR="$(mktemp -d)"
  printf '%s\n' "Working in ${TMP_DIR}"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
```

Notes:
- Setting `IFS=$'\n\t'` prevents accidental splitting on spaces, though double-quoting every expansion remains mandatory.
- Avoid `trap ... EXIT` double-quote expansion bugs (`SC2064`): keep the handler in a function or single quotes.
- Guard optional variables with `${var:-}` when `set -u` is enabled.
- Under `set -e`, `cmd || true` ignores failures intentionally; document why when used.

## Safe quoting cheat sheet

| Unsafe | Safe | Reason |
|--------|------|--------|
| `cp $src $dst` | `cp -- "${src}" "${dst}"` | Prevents word splitting, globbing, and leading-dash option parsing |
| `for f in $(ls *.sh)` | `for f in *.sh; do` | Handles spaces, newlines, and special characters safely |
| `echo $msg` | `printf '%s\n' "${msg}"` | Avoids `-n`/`-e` flag interpretation and backslash escaping |
| `args="--a $val"; cmd $args` | `args=("--a" "${val}"); cmd "${args[@]}"` | Preserves argument boundaries |
| ``result=`cmd` `` | `result="$(cmd)"` | Readable, nestable, standard POSIX |
| `[ $x = "foo" ]` | `[ "${x}" = "foo" ]` or `[[ "${x}" == "foo" ]]` | Prevents unary operator error on empty `$x` |
| `read line` | `IFS= read -r line` | Preserves leading/trailing spaces and backslashes |
| `cd $dir` | `cd "${dir}" \|\| exit 1` | Stops execution if directory change fails |
| `rm -rf $TMP_DIR/` | `rm -rf -- "${TMP_DIR:?}/"` | Refuses to run if `TMP_DIR` is empty or unset |

## POSIX `sh` vs Bash portability table

| Feature | POSIX `#!/bin/sh` | Bash `#!/usr/bin/env bash` |
|---------|-------------------|----------------------------|
| Test brackets | `[ "${a}" = "${b}" ]` | `[[ "${a}" == "${b}" ]]` |
| String equality | `=` (not `==`) | `=` or `==` |
| Arrays | Not available | `arr=("a" "b"); "${arr[@]}"` |
| Strict mode | `set -eu` (no `pipefail` in POSIX) | `set -euo pipefail` |
| Function syntax | `fn() { ...; }` | `fn() { ...; }` (preferred) or `function fn` |
| Local variables | Not standardized in strict POSIX | `local x="1"` |
| Process substitution | Not available | `<(cmd)` |
| Reading lines into array | Not available | `mapfile -t lines < <(cmd)` (Bash 4+) |
| Arithmetic | `$((a + b))` | `$((a + b))` or `(( a += 1 ))` |
| Regex match | `case` or `expr`/`awk` | `[[ "${s}" =~ ^[0-9]+$ ]]` |

For macOS compatibility, remember `/bin/bash` is Bash 3.2 (no `mapfile`, associative arrays `declare -A`, or `${var,,}`). Use `while IFS= read -r line` loops when Bash 3.2 support is required.

## CLI flags quick reference

| Tool | Command | Purpose |
|------|---------|---------|
| `bash` | `bash -n script.sh` | Parse script for syntax errors without executing |
| `bash` | `bash -x script.sh` | Trace expanded commands during debugging |
| `shellcheck` | `shellcheck -x script.sh` | Follow sourced files and lint |
| `shellcheck` | `shellcheck -S warning script.sh` | Report `warning` and `error` only |
| `shellcheck` | `shellcheck -s sh script.sh` | Check strict POSIX `sh` compatibility |
| `shfmt` | `shfmt -d -i 2 -ci .` | Show formatting diff without modifying files |
| `shfmt` | `shfmt -l -i 2 -ci .` | List unformatted files |
| `shfmt` | `shfmt -w -i 2 -ci .` | Format files in place (not for read-only QA) |
| `bats` | `bats tests/` | Run all `.bats` files in directory |
| `bats` | `bats -r tests/` | Recursively discover `.bats` files |
| `bats` | `bats --filter "regex" tests/` | Run matching test names only |
| `bats` | `bats --tap tests/` | Emit raw TAP output for CI logs |

## Safe temporary file and trap pattern

```bash
tmp_file="$(mktemp)"
trap 'rm -f -- "${tmp_file}"' EXIT
```

Always check that the variable is declared before the `trap` runs (or guard with `${tmp_file:-}` under `set -u`) so an early exit before assignment does not trigger an unbound-variable error.
