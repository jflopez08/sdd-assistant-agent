---
name: qa-bash
description: Comprehensive Bash and POSIX shell quality assurance guidance covering syntax checking (bash -n), static analysis (shellcheck), formatting (shfmt), unit testing (bats-core), strict mode (set -euo pipefail), safe quoting, and portability. Use when the user asks for shell script testing, shellcheck setup, shfmt formatting, bats tests, strict mode hardening, POSIX portability review, or CI/CD quality checks for Bash projects. Also trigger for phrases like "write a bats test", "set up shellcheck", "format shell scripts with shfmt", "fix SC2086", "add set -euo pipefail", "lint my bash script", or "CI checks for shell scripts".
metadata:
  author: "Product Excellence Office"
  version: "1.34.0"
  display_name: Bash QA
  short_description: Comprehensive Bash QA — bash -n, shellcheck, shfmt, bats-core, strict mode, quoting, and CI/CD integration.
  iconName: checkmark
  example_prompts:
    - "Write bats unit tests for this Bash script"
    - "Set up shellcheck and shfmt for my repository"
    - "Review this shell script for quoting and strict-mode issues"
    - "Fix the ShellCheck SC2086 and SC2046 warnings in this script"
    - "Add a GitHub Actions workflow for shell script QA"
---

Comprehensive Bash and POSIX shell quality assurance covering syntax validation, static analysis, formatting, unit testing, strict mode, and portability. Prefer automated tooling and safe defaults.

## Companion references

For detailed examples, full configurations, and troubleshooting, read these files as needed:

- [`references/testing-patterns.md`](references/testing-patterns.md) — `bats-core` structure, fixtures, temp directories, mocking external commands, exit-status and output assertions, helper libraries
- [`references/linting-config.md`](references/linting-config.md) — annotated `.shellcheckrc`, `.editorconfig`, `shfmt` flags, common `SC*` rules, and inline directive hygiene
- [`references/ci-templates.md`](references/ci-templates.md) — GitHub Actions, GitLab CI, pre-commit, and Makefile templates for shell QA
- [`references/quick-reference-details.md`](references/quick-reference-details.md) — strict-mode header, quoting cheat sheet, POSIX vs Bash portability table, and CLI flags
- [`references/troubleshooting.md`](references/troubleshooting.md) — common failure modes, diagnostics, and remediation steps

Templates and helper scripts bundled with this skill:

- [`templates/.shellcheckrc`](templates/.shellcheckrc) — starter ShellCheck configuration
- [`templates/.editorconfig`](templates/.editorconfig) — starter EditorConfig matching `shfmt` defaults
- [`templates/test_example.bats`](templates/test_example.bats) — starter `bats-core` unit test suite
- [`scripts/run_checks.sh`](scripts/run_checks.sh) — read-only QA runner (`--scope syntax|lint|format|unit|all`)
- [`scripts/bootstrap_qa.sh`](scripts/bootstrap_qa.sh) — idempotent QA config bootstrapper (supports `--dry-run`)
- [`scripts/validate_skill.py`](scripts/validate_skill.py) — JSON wrapper around `scripts/validate-skill.sh`

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Never weaken, skip, or delete existing tests or scatter blanket `# shellcheck disable=` directives without explicit user approval. | Do not remove `bats` assertions, add `skip` to hide failures, or disable entire classes of ShellCheck rules globally. |
| Never modify source files, install system packages, or run git commands during read-only QA verification runs. | Do not pass `-w` to `shfmt`, edit scripts in place, or stage/commit files while running `run_checks.sh` or verification checks. |

## Use When

Use this skill when the user:
- asks for `bats` (`bats-core`) unit test creation, coverage improvements, or TDD for shell scripts
- needs `bash -n` syntax validation across shell scripts
- wants `shellcheck` static analysis setup, `.shellcheckrc` configuration, or help resolving `SC*` warnings
- requests `shfmt` formatting rules or `.editorconfig` alignment
- wants strict mode (`set -euo pipefail`, `IFS`) hardening or safe quoting reviews
- needs POSIX (`#!/bin/sh`) vs Bash (`#!/usr/bin/env bash`) portability guidance
- wants CI/CD quality checks or pre-commit hooks for shell scripts

## Do Not Use When

- Python, Go, or Rust quality assurance — use `qa-python`, `qa-go`, or `qa-rust`.
- Full task verification orchestration across multiple toolchains — use `task-verify`.
- General git workflow or branch/PR operations — use `git-workflows`.

## Routed From

| Upstream | Why it routes here |
|----------|--------------------|
| task-verify | Step 4 shell script syntax, lint, format, and `bats` verification |
| task-implement | Writing `bats` tests or running shell QA checks during implementation |
| task-merge | Re-running shell QA checks during Phase 2 code review |
| User request | Direct Bash/POSIX testing, ShellCheck, `shfmt`, or CI QA setup |

## Operating Assumptions

- The target project contains `*.sh` (or `*.bash` / `*.bats`) shell scripts.
- `bash` is always available for syntax checks (`bash -n`; on Windows, run via Git Bash or WSL — `pwsh` is not a Bash interpreter); optional tools (`shellcheck`, `shfmt`, `bats`) may or may not be installed locally and missing tools must be reported cleanly rather than silently skipped or auto-installed during read-only checks.
- Read-only QA runs never modify script files, install packages, or execute Git commands.

## Quality assurance tools

| Tool | Purpose | Typical install |
|------|---------|-----------------|
| `bash -n` | Built-in syntax check (parses without executing) | Built-in with Bash |
| `shellcheck` | Static analysis for quoting, portability, and bug patterns (`SC*`) | OS package manager / release binary |
| `shfmt` | Canonical shell script formatter and diff checker | Go / OS package manager / release binary |
| `bats` (`bats-core`) | TAP-compliant unit testing framework for Bash/POSIX scripts | OS package manager / git submodule / npm |

## Strict mode and safe defaults

Start executable Bash scripts with a portable shebang and strict mode:

```bash
#!/usr/bin/env bash
set -euo pipefail
```

- **`-e` (`errexit`)** — exit immediately when a simple command fails (understand caveats in `if`, `&&`, `||`, and subshells).
- **`-u` (`nounset`)** — treat unset variables as errors (guard optional vars with `${var:-}` or `${var-}`).
- **`-o pipefail`** — fail a pipeline when any stage fails, not only the last command.
- **Cleanup traps** — register `trap 'rm -rf -- "${tmp_dir}"' EXIT` after creating temp files with `mktemp` (Windows PowerShell equivalents: `New-TemporaryFile` / `New-Item -ItemType Directory` and `Remove-Item -Recurse -Force`).
- **Safe options terminator** — pass `--` before dynamic filenames (`rm -rf -- "${path}"`, `grep -- "${pattern}" "${file}"`; PowerShell: `Select-String`).

## Quoting and portability rules

- Always double-quote parameter expansions and command substitutions (`"${var}"`, `"$(cmd)"`) to prevent word splitting and globbing (`SC2086`, `SC2046`).
- Use `printf '%s\n' "${var}"` instead of `echo "${var}"` for arbitrary data (flags like `-n`/`-e` and backslashes vary across shells).
- Use arrays in Bash (`args=("--flag" "${val}")`, `"${args[@]}"`), never space-joined strings.
- Prefer `$(...)` over backticks (`` `...` ``) for readability and clean nesting.
- Use `[[ ... ]]` in Bash scripts; use single `[ ... ]` with quoted operands in `#!/bin/sh` POSIX scripts.
- Avoid Bash-only features (`[[`, arrays, `pipefail`, `local` in strict POSIX, `process substitution <(...)`, `mapfile`) when targeting `#!/bin/sh`.
- Check target shell compatibility explicitly (`# shellcheck shell=sh` or `# shellcheck shell=bash`).

> See [`references/quick-reference-details.md`](references/quick-reference-details.md) for the full quoting cheat sheet and POSIX vs Bash comparison table.

## Testing with bats-core

### File structure

```text
project/
├── scripts/
│   ├── deploy.sh
│   └── lib.sh
└── tests/
    ├── test_helper/          # optional bats-support / bats-assert
    ├── test_deploy.bats
    └── fixtures/
        └── sample.conf
```

### Naming

- test files: `test_<script>.bats` or `<script>.bats`
- test cases: descriptive `@test "<function or flag>: <scenario> <expected result>"`
- fixtures: under `tests/fixtures/` or created per test inside `${BATS_TEST_TMPDIR}`

### Core testing patterns

- **Setup & teardown** — use `setup()` / `teardown()` with `${BATS_TEST_TMPDIR}` for isolated temporary state.
- **Capturing output and status** — invoke commands via `run my_cmd arg1` and assert `[ "${status}" -eq 0 ]` and `"${output}"` (or `bats-assert` helpers `assert_success`, `assert_failure`, `assert_output`).
- **Mocking external binaries** — prepend a temp directory containing stub executables to `PATH` inside `setup()`.
- **Sourcing libraries safely** — guard script entrypoints with `if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then main "$@"; fi` so functions can be sourced in tests without side effects.

> For full examples see [`references/testing-patterns.md`](references/testing-patterns.md) and [`templates/test_example.bats`](templates/test_example.bats).

## Running checks with bundled script

Run on macOS/Linux or via Git Bash/WSL on Windows:

```bash
./skills/qa-bash/scripts/run_checks.sh --project-dir scripts --scope syntax
./skills/qa-bash/scripts/run_checks.sh --project-dir . --scope lint
./skills/qa-bash/scripts/run_checks.sh --project-dir . --scope format
./skills/qa-bash/scripts/run_checks.sh --project-dir . --scope unit
./skills/qa-bash/scripts/run_checks.sh --project-dir . --scope all
```

`run_checks.sh` is strictly read-only, excludes `.git/`, discovers `*.sh` (and `*.bats` for `--scope unit`), prints `[PASS]` / `[FAIL]` lines with clear missing-tool diagnostics, and exits non-zero on any failure.

## Direct CLI commands

```bash
bash -n path/to/script.sh                  # syntax check without execution
shellcheck -x path/to/script.sh            # static analysis (follow sourced files)
shfmt -d -i 2 -ci path/to/script.sh        # check formatting diff without editing
bats tests/                                # run all .bats test files
```

> For CI workflows, pre-commit hooks, and Makefile targets see [`references/ci-templates.md`](references/ci-templates.md).

## Quality checklist

Before committing:
- [ ] `bash -n` passes on all `*.sh` files
- [ ] `shellcheck` reports zero warnings/errors (inline disables narrowly scoped with reason)
- [ ] `shfmt -d` returns no diff
- [ ] `bats` unit tests pass (happy path, error path, edge cases, missing args)
- [ ] Strict mode (`set -euo pipefail`) enabled for Bash scripts
- [ ] All expansions quoted and external calls checked
- [ ] Temp files cleaned up via `trap ... EXIT`
- [ ] Scripts are executable (`chmod +x` on macOS/Linux; not required on Windows PowerShell) where intended

## Setup recommendation

When setting up QA for shell scripts:
1. Run `bash -n` immediately (built-in, zero dependencies)
2. Add `.shellcheckrc` (template in [`templates/.shellcheckrc`](templates/.shellcheckrc)) and fix reported findings
3. Add `.editorconfig` (template in [`templates/.editorconfig`](templates/.editorconfig)) and enforce `shfmt -d`
4. Add `bats-core` tests under `tests/` (template in [`templates/test_example.bats`](templates/test_example.bats))
5. Configure pre-commit hooks and CI checks via [`references/ci-templates.md`](references/ci-templates.md)
6. Use `scripts/bootstrap_qa.sh --dry-run` to preview config installation before modifying a project

## Boundaries

This skill covers Bash/POSIX shell QA tooling, strict-mode hardening, portability checks, and `bats-core` test authoring. It does not cover:
- Shell interpreter internals or custom C extensions
- Infrastructure orchestration (Kubernetes, Terraform, Ansible)
- Secrets management or full security penetration testing beyond shell static analysis
