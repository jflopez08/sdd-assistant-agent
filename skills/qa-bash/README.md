# qa-bash

Comprehensive Bash and POSIX shell quality assurance covering syntax validation, static analysis, formatting, unit testing, strict mode, and portability.

## What it does

Provides complete guidance for shell script quality assurance including syntax checking with `bash -n`, static analysis with `shellcheck`, formatting checks with `shfmt`, unit testing with `bats` (`bats-core`), strict-mode hardening (`set -euo pipefail`), safe quoting, POSIX vs Bash portability, and CI/CD integration.

## How to invoke

```text
write bats tests for this bash script
set up shellcheck and shfmt for my repo
lint my shell scripts and fix SC2086 warnings
check POSIX portability of this script
add set -euo pipefail strict mode safely
configure CI quality checks for bash scripts
```

## Example output

Question: "Write a bats test for a script that greets a user and fails when no name is passed"

Normal response:
> ```bash
> #!/usr/bin/env bats
>
> setup() {
>   SCRIPT="${BATS_TEST_DIRNAME}/../scripts/greet.sh"
> }
>
> @test "greet.sh prints greeting for valid name" {
>   run bash "${SCRIPT}" "Alice"
>   [ "${status}" -eq 0 ]
>   [ "${output}" = "Hello, Alice" ]
> }
>
> @test "greet.sh exits non-zero when name is missing" {
>   run bash "${SCRIPT}"
>   [ "${status}" -ne 0 ]
>   [[ "${output}" == *"Usage:"* ]]
> }
> ```
>
> Run with:
> ```bash
> bats tests/test_greet.bats
> ```

## Workflow structure

1. **Syntax check** — run `bash -n` on all `*.sh` files (zero external dependencies)
2. **Static analysis** — run `shellcheck` with `.shellcheckrc` and resolve `SC*` findings
3. **Formatting** — run `shfmt -d` against `.editorconfig` conventions
4. **Unit testing** — run `bats` against `tests/*.bats` using isolated temp dirs and mocked external commands
5. **CI enforcement** — wire all four checks into GitHub Actions, GitLab CI, pre-commit, or a `Makefile`

## QA tools

| Tool | Purpose |
|------|---------|
| `bash -n` | Built-in syntax parsing without execution |
| `shellcheck` | Static analysis for quoting, bug patterns, and portability |
| `shfmt` | Shell formatting and diff checking |
| `bats` (`bats-core`) | TAP-compliant unit testing framework |

## Bundled scripts and templates

- `scripts/run_checks.sh` — read-only QA runner supporting `--project-dir <path>` and `--scope syntax|lint|format|unit|all`
- `scripts/bootstrap_qa.sh` — idempotent starter config installer supporting `--project-dir <path>`, `--dry-run`, and `--force`
- `scripts/validate_skill.py` — JSON wrapper around `scripts/validate-skill.sh`
- `templates/.shellcheckrc` — starter ShellCheck configuration
- `templates/.editorconfig` — starter EditorConfig matching `shfmt`
- `templates/test_example.bats` — starter `bats-core` test file

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| task-verify | Run full task verification across toolchains after implementation |
| git-workflows | Conventional commit conventions for test and lint-fix commits |
| gh-cli-workflows | Check CI status for shell QA pipelines after pushing |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
