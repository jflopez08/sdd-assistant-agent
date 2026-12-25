#!/usr/bin/env bats
# Starter bats-core test suite
# Run with: bats tests/test_example.bats
#
# Optional helper libraries (install separately if desired):
#   bats-support: https://github.com/bats-core/bats-support
#   bats-assert:  https://github.com/bats-core/bats-assert

setup() {
  # Isolate temporary files per test (automatically cleaned up by bats-core >= 1.5)
  TEST_TMPDIR="${BATS_TEST_TMPDIR:-$(mktemp -d)}"
  MOCK_BIN="${TEST_TMPDIR}/bin"
  mkdir -p "${MOCK_BIN}"
  export PATH="${MOCK_BIN}:${PATH}"

  # Resolve the script under test relative to this .bats file
  SCRIPT_UNDER_TEST="${BATS_TEST_DIRNAME}/../scripts/example.sh"
}

teardown() {
  # Clean up fallback temp dir if running on older bats-core
  if [[ -z "${BATS_TEST_TMPDIR:-}" && -d "${TEST_TMPDIR:-}" ]]; then
    rm -rf -- "${TEST_TMPDIR}"
  fi
}

@test "example: shows usage when invoked with --help" {
  skip "Replace SCRIPT_UNDER_TEST with your real script before enabling"
  run bash "${SCRIPT_UNDER_TEST}" --help
  [ "${status}" -eq 0 ]
  [[ "${output}" == *"Usage:"* ]]
}

@test "example: fails cleanly on unknown flag" {
  skip "Replace SCRIPT_UNDER_TEST with your real script before enabling"
  run bash "${SCRIPT_UNDER_TEST}" --unknown-flag
  [ "${status}" -ne 0 ]
  [[ "${output}" == *"Unknown"* || "${output}" == *"ERROR"* ]]
}

@test "example: handles external command via PATH mock" {
  cat >"${MOCK_BIN}/curl" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' '{"ok":true}'
EOF
  chmod +x "${MOCK_BIN}/curl"

  run curl -s "https://example.invalid/health"
  [ "${status}" -eq 0 ]
  [ "${output}" = '{"ok":true}' ]
}
