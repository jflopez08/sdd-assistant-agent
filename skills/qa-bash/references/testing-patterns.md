# Bash Testing Patterns (`bats-core`)

## Contents

- [Test file layout and naming](#test-file-layout-and-naming)
- [Setup, teardown, and temp directories](#setup-teardown-and-temp-directories)
- [Using `run`, `$status`, `$output`, and `$lines`](#using-run-status-output-and-lines)
- [Testing stdout and stderr separately](#testing-stdout-and-stderr-separately)
- [Sourcing functions without running `main`](#sourcing-functions-without-running-main)
- [Mocking external commands via `PATH`](#mocking-external-commands-via-path)
- [Using `bats-support` and `bats-assert`](#using-bats-support-and-bats-assert)
- [Testing CLI flags, exit codes, and error paths](#testing-cli-flags-exit-codes-and-error-paths)
- [Fixtures and golden files](#fixtures-and-golden-files)

## Test file layout and naming

```text
project/
├── scripts/
│   ├── deploy.sh
│   └── lib.sh
└── tests/
    ├── test_helper/
    │   ├── bats-support/
    │   └── bats-assert/
    ├── fixtures/
    │   └── sample.conf
    ├── test_deploy.bats
    └── test_lib.bats
```

- Name test files `test_<script>.bats` or `<script>.bats`.
- Name tests descriptively: `@test "<unit>: <condition> <expected behavior>"`.
- Keep one behavior per `@test` block so failures pinpoint the broken contract.

## Setup, teardown, and temp directories

Prefer `BATS_TEST_TMPDIR` (built into `bats-core` >= 1.5), which isolates each test automatically and is cleaned up after teardown:

```bash
setup() {
  WORKDIR="${BATS_TEST_TMPDIR}/work"
  mkdir -p "${WORKDIR}"
}
```

For older `bats-core` versions, fall back to `mktemp -d` and remove it in `teardown()`:

```bash
setup() {
  WORKDIR="$(mktemp -d)"
}

teardown() {
  rm -rf -- "${WORKDIR}"
}
```

Use `setup_file()` and `teardown_file()` only for expensive read-only fixtures shared across tests in a single `.bats` file; avoid sharing mutable state between tests.

## Using `run`, `$status`, `$output`, and `$lines`

`run` executes a command inside a subshell, suppresses test abort on non-zero exit, and populates:

- `status` — exit code of the command
- `output` — combined stdout and stderr (without trailing newline)
- `lines` — array of output lines

```bash
@test "script exits 0 and prints greeting" {
  run bash "${BATS_TEST_DIRNAME}/../scripts/greet.sh" "Bob"
  [ "${status}" -eq 0 ]
  [ "${output}" = "Hello, Bob" ]
}
```

Note: Do not wrap `run` inside a pipeline (`run cmd | grep foo`); wrap pipelines in `bash -c` if needed, or assert against `"${output}"`.

## Testing stdout and stderr separately

In `bats-core` >= 1.5, use `run --separate-stderr` to inspect `$output` (stdout only) and `$stderr` separately:

```bash
@test "unknown flag writes error to stderr and exits 1" {
  run --separate-stderr bash "${SCRIPT}" --bogus
  [ "${status}" -eq 1 ]
  [ -z "${output}" ]
  [[ "${stderr}" == *"Unknown flag"* ]]
}
```

## Sourcing functions without running `main`

Guard script entrypoints so unit tests can source helper functions directly:

```bash
main() {
  printf '%s\n' "running"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
```

Then in a `.bats` file:

```bash
setup() {
  # shellcheck source=../scripts/lib.sh
  source "${BATS_TEST_DIRNAME}/../scripts/lib.sh"
}

@test "normalize_name lowercases and trims whitespace" {
  run normalize_name "  Hello World  "
  [ "${status}" -eq 0 ]
  [ "${output}" = "hello world" ]
}
```

## Mocking external commands via `PATH`

Prepend a temporary bin directory to `PATH` inside `setup()` to stub external commands (`curl`, `git`, `jq`, `aws`) and optionally record invocations:

```bash
setup() {
  MOCK_BIN="${BATS_TEST_TMPDIR}/bin"
  CALL_LOG="${BATS_TEST_TMPDIR}/calls.log"
  mkdir -p "${MOCK_BIN}"
  export PATH="${MOCK_BIN}:${PATH}"

  cat >"${MOCK_BIN}/git" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$*" >>"${CALL_LOG}"
printf '%s\n' "main"
EOF
  chmod +x "${MOCK_BIN}/git"
}

@test "detect_branch invokes git rev-parse" {
  run bash "${SCRIPT}"
  [ "${status}" -eq 0 ]
  [ "$(cat "${CALL_LOG}")" = "rev-parse --abbrev-ref HEAD" ]
}
```

Never mutate the real filesystem, network, or git repository in unit tests.

## Using `bats-support` and `bats-assert`

When `bats-support` and `bats-assert` are vendored under `tests/test_helper/`, load them in `setup()`:

```bash
setup() {
  load 'test_helper/bats-support/load'
  load 'test_helper/bats-assert/load'
}

@test "prints expected message" {
  run bash "${SCRIPT}" --version
  assert_success
  assert_output --partial "1.0.0"
}
```

Common assertions: `assert_success`, `assert_failure [code]`, `assert_output [expected]`, `assert_output --partial`, `assert_output --regexp`, `refute_output`, `assert_line --index 0`.

## Testing CLI flags, exit codes, and error paths

Every CLI script test suite should cover:

- `--help` / `-h` prints usage and exits `0`
- missing required arguments exits non-zero with a diagnostic message
- unknown flags exit non-zero without side effects
- filenames containing spaces, leading dashes (`-file`), or glob characters (`*`, `?`)
- `--dry-run` prints planned actions and makes zero filesystem mutations
- failing subcommands propagate a non-zero exit code (verifying `set -euo pipefail`)

## Fixtures and golden files

Store static test inputs in `tests/fixtures/` and copy them into `${BATS_TEST_TMPDIR}` before running tests that modify files:

```bash
@test "formatter matches golden output" {
  cp "${BATS_TEST_DIRNAME}/fixtures/input.conf" "${BATS_TEST_TMPDIR}/input.conf"
  run bash "${SCRIPT}" "${BATS_TEST_TMPDIR}/input.conf"
  [ "${status}" -eq 0 ]
  diff -u "${BATS_TEST_DIRNAME}/fixtures/expected.conf" "${BATS_TEST_TMPDIR}/output.conf"
}
```
