#!/usr/bin/env bash
# test_gh_scripts.sh — Offline unit tests for check_gh_auth.sh and pr_status_summary.sh.
#
# Stubs a fake `gh` executable in a temporary directory prepended to PATH so all
# tests run deterministically with zero network dependency.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECK_AUTH="${SCRIPT_DIR}/check_gh_auth.sh"
PR_SUMMARY="${SCRIPT_DIR}/pr_status_summary.sh"

TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "${TMP_ROOT}"' EXIT

FAKE_BIN="${TMP_ROOT}/bin"
EMPTY_BIN="${TMP_ROOT}/empty-bin"
mkdir -p "${FAKE_BIN}" "${EMPTY_BIN}"

PASS=0
FAIL=0

pass() { printf 'PASS: %s\n' "$1"; PASS=$((PASS + 1)); }
fail() { printf 'FAIL: %s\n' "$1"; FAIL=$((FAIL + 1)); }

# Create a configurable fake `gh` executable driven by FAKE_GH_* env vars.
cat > "${FAKE_BIN}/gh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

if [[ -n "${FAKE_GH_LOG:-}" ]]; then
  printf '%s\n' "$*" >> "${FAKE_GH_LOG}"
fi

cmd="${1:-}"
sub="${2:-}"

case "$cmd" in
  --version)
    echo "gh version 2.60.0 (stub)"
    exit 0
    ;;
  auth)
    if [[ "$sub" == "status" ]]; then
      if [[ "${FAKE_GH_AUTH_FAIL:-0}" == "1" ]]; then
        echo "You are not logged into any GitHub hosts. Token ghp_FAKELEAKTEST1234567890" >&2
        exit 1
      fi
      host_note="github.com"
      shift 2
      while (($#)); do
        if [[ "$1" == "--hostname" && $# -ge 2 ]]; then
          host_note="$2"
          shift 2
        else
          shift
        fi
      done
      echo "Logged in to ${host_note} account octocat (keyring)"
      exit 0
    fi
    ;;
  repo)
    if [[ "$sub" == "view" ]]; then
      if [[ "${FAKE_GH_REPO_FAIL:-0}" == "1" ]]; then
        echo "GraphQL: Could not resolve to a Repository" >&2
        exit 1
      fi
      repo_name="${3:-org/repo}"
      printf '{"nameWithOwner":"%s","viewerPermission":"WRITE"}\n' "$repo_name"
      exit 0
    fi
    ;;
  pr)
    if [[ "$sub" == "list" ]]; then
      if [[ "${FAKE_GH_PR_FAIL:-0}" == "1" ]]; then
        echo "HTTP 403: API rate limit exceeded" >&2
        exit 1
      fi
      if [[ "${FAKE_GH_PR_EMPTY:-0}" == "1" ]]; then
        echo "[]"
        exit 0
      fi
      cat <<'JSON'
[
  {
    "number": 42,
    "title": "Add workspace install support",
    "author": {"login": "alice"},
    "headRefName": "feature/workspace",
    "baseRefName": "main",
    "isDraft": false,
    "reviewDecision": "APPROVED",
    "state": "OPEN",
    "statusCheckRollup": [
      {"name": "ci", "status": "COMPLETED", "conclusion": "SUCCESS"},
      {"name": "lint", "status": "COMPLETED", "conclusion": "SUCCESS"}
    ]
  },
  {
    "number": 43,
    "title": "WIP | refactor release script",
    "author": {"login": "bob"},
    "headRefName": "phase/36-rebrand",
    "baseRefName": "main",
    "isDraft": true,
    "reviewDecision": "CHANGES_REQUESTED",
    "state": "OPEN",
    "statusCheckRollup": [
      {"name": "ci", "status": "COMPLETED", "conclusion": "FAILURE"},
      {"name": "docs", "status": "IN_PROGRESS", "conclusion": ""}
    ]
  },
  {
    "number": 44,
    "title": "Docs update",
    "author": {"login": "carol"},
    "headRefName": "docs/readme",
    "baseRefName": "main",
    "isDraft": false,
    "reviewDecision": "",
    "state": "OPEN",
    "statusCheckRollup": [
      {"state": "PENDING"}
    ]
  },
  {
    "number": 45,
    "title": "Initial draft",
    "author": {"login": "dan"},
    "headRefName": "chore/init",
    "baseRefName": "main",
    "isDraft": false,
    "reviewDecision": "",
    "state": "OPEN",
    "statusCheckRollup": []
  }
]
JSON
      exit 0
    fi
    ;;
esac

echo "Unexpected stub gh invocation: $*" >&2
exit 2
EOF
chmod +x "${FAKE_BIN}/gh"

# Build a PATH without any real gh binary for the "missing gh" tests.
ln -s "$(command -v bash)" "${EMPTY_BIN}/bash"
for tool in head sed printf env cat dirname; do
  if command -v "$tool" >/dev/null 2>&1; then
    ln -sf "$(command -v "$tool")" "${EMPTY_BIN}/${tool}"
  fi
done

STUB_PATH="${FAKE_BIN}:${PATH}"

# ---------------------------------------------------------------------------
# check_gh_auth.sh tests
# ---------------------------------------------------------------------------

# 1. check_gh_auth.sh --help
if out="$(PATH="${STUB_PATH}" bash "${CHECK_AUTH}" --help 2>&1)"; then
  if [[ "$out" == *"Usage: check_gh_auth.sh"* ]]; then
    pass "check_gh_auth.sh --help exits 0 with usage"
  else
    fail "check_gh_auth.sh --help missing usage text"
  fi
else
  fail "check_gh_auth.sh --help exited non-zero"
fi

# 2. check_gh_auth.sh unknown option
if PATH="${STUB_PATH}" bash "${CHECK_AUTH}" --bogus >/dev/null 2>&1; then
  fail "check_gh_auth.sh rejects unknown option"
else
  pass "check_gh_auth.sh rejects unknown option"
fi

# 3. check_gh_auth.sh missing --host / --repo values
if ! PATH="${STUB_PATH}" bash "${CHECK_AUTH}" --host >/dev/null 2>&1 && \
   ! PATH="${STUB_PATH}" bash "${CHECK_AUTH}" --repo >/dev/null 2>&1; then
  pass "check_gh_auth.sh rejects missing --host/--repo arguments"
else
  fail "check_gh_auth.sh rejects missing --host/--repo arguments"
fi

# 4. check_gh_auth.sh happy path + token redaction (Rule C-10)
secret_val="SUPER_SECRET_TOKEN_VALUE_DO_NOT_LEAK"
log_file="${TMP_ROOT}/auth.log"
: > "${log_file}"
out="$(PATH="${STUB_PATH}" GH_TOKEN="${secret_val}" GITHUB_TOKEN="" FAKE_GH_LOG="${log_file}" \
  bash "${CHECK_AUTH}" --host github.example.com --repo acme/widget 2>&1)"
rc=$?
if [[ $rc -eq 0 && "$out" == *"auth: OK (host: github.example.com)"* && \
      "$out" == *"GH_TOKEN: set (value redacted)"* && \
      "$out" == *"GITHUB_TOKEN: unset"* && \
      "$out" == *"repo: OK — acme/widget (permission: WRITE)"* && \
      "$out" != *"${secret_val}"* ]] && \
   grep -q "auth status --hostname github.example.com" "${log_file}" && \
   grep -q "repo view acme/widget" "${log_file}"; then
  pass "check_gh_auth.sh happy path forwards --host/--repo and never prints token"
else
  fail "check_gh_auth.sh happy path failed (rc=$rc, out='$out')"
fi

# 5. check_gh_auth.sh auth failure redacts token-shaped output
set +e
out="$(PATH="${STUB_PATH}" FAKE_GH_AUTH_FAIL=1 bash "${CHECK_AUTH}" 2>&1)"
rc=$?
set -e
if [[ $rc -ne 0 && "$out" == *"gh authentication check failed"* && \
      "$out" != *"ghp_FAKELEAKTEST1234567890"* && "$out" == *"[REDACTED]"* ]]; then
  pass "check_gh_auth.sh exits 1 on auth failure and redacts leaked token patterns"
else
  fail "check_gh_auth.sh auth failure handling failed (rc=$rc, out='$out')"
fi

# 6. check_gh_auth.sh repo connectivity failure
set +e
out="$(PATH="${STUB_PATH}" FAKE_GH_REPO_FAIL=1 bash "${CHECK_AUTH}" --repo acme/missing 2>&1)"
rc=$?
set -e
if [[ $rc -ne 0 && "$out" == *"Cannot access repository"* ]]; then
  pass "check_gh_auth.sh exits 1 when repo view fails"
else
  fail "check_gh_auth.sh repo failure handling failed (rc=$rc, out='$out')"
fi

# 7. check_gh_auth.sh missing gh binary
set +e
out="$(PATH="${EMPTY_BIN}" bash "${CHECK_AUTH}" 2>&1)"
rc=$?
set -e
if [[ $rc -ne 0 && "$out" == *"gh CLI is not installed"* ]]; then
  pass "check_gh_auth.sh exits 1 when gh is missing"
else
  fail "check_gh_auth.sh missing gh handling failed (rc=$rc, out='$out')"
fi

# ---------------------------------------------------------------------------
# pr_status_summary.sh tests
# ---------------------------------------------------------------------------

# 8. pr_status_summary.sh --help
if out="$(PATH="${STUB_PATH}" bash "${PR_SUMMARY}" --help 2>&1)"; then
  if [[ "$out" == *"Usage: pr_status_summary.sh"* ]]; then
    pass "pr_status_summary.sh --help exits 0 with usage"
  else
    fail "pr_status_summary.sh --help missing usage text"
  fi
else
  fail "pr_status_summary.sh --help exited non-zero"
fi

# 9. pr_status_summary.sh invalid flags & values
if ! PATH="${STUB_PATH}" bash "${PR_SUMMARY}" --unknown >/dev/null 2>&1 && \
   ! PATH="${STUB_PATH}" bash "${PR_SUMMARY}" --state merged >/dev/null 2>&1 && \
   ! PATH="${STUB_PATH}" bash "${PR_SUMMARY}" --limit 0 >/dev/null 2>&1 && \
   ! PATH="${STUB_PATH}" bash "${PR_SUMMARY}" --limit abc >/dev/null 2>&1 && \
   ! PATH="${STUB_PATH}" bash "${PR_SUMMARY}" --repo >/dev/null 2>&1; then
  pass "pr_status_summary.sh rejects invalid options, --state, and --limit"
else
  fail "pr_status_summary.sh argument validation failed"
fi

# 10. pr_status_summary.sh happy path formatting & flag forwarding
pr_log="${TMP_ROOT}/pr.log"
: > "${pr_log}"
out="$(PATH="${STUB_PATH}" FAKE_GH_LOG="${pr_log}" \
  bash "${PR_SUMMARY}" --repo acme/widget --state all --limit 5 2>&1)"
rc=$?
if [[ $rc -eq 0 && \
      "$out" == *"acme/widget (state: all, count: 4)"* && \
      "$out" == *"| #42 |"* && "$out" == *"pass (2/2)"* && "$out" == *"approved"* && \
      "$out" == *"| #43 |"* && "$out" == *"WIP \\| refactor release script"* && \
      "$out" == *"draft"* && "$out" == *"fail (1/2)"* && \
      "$out" == *"| #44 |"* && "$out" == *"pending (1/1)"* && \
      "$out" == *"| #45 |"* && "$out" == *"| none |"* ]] && \
   grep -q "pr list --state all --limit 5" "${pr_log}" && \
   grep -q -- "--repo acme/widget" "${pr_log}"; then
  pass "pr_status_summary.sh formats PR/CI summary table and forwards flags"
else
  fail "pr_status_summary.sh happy path failed (rc=$rc, out='$out')"
fi

# 11. pr_status_summary.sh empty list
out="$(PATH="${STUB_PATH}" FAKE_GH_PR_EMPTY=1 bash "${PR_SUMMARY}" --state closed 2>&1)"
rc=$?
if [[ $rc -eq 0 && "$out" == *"No closed pull requests found."* ]]; then
  pass "pr_status_summary.sh handles empty PR list cleanly"
else
  fail "pr_status_summary.sh empty list handling failed (rc=$rc, out='$out')"
fi

# 12. pr_status_summary.sh gh pr list failure
set +e
out="$(PATH="${STUB_PATH}" FAKE_GH_PR_FAIL=1 bash "${PR_SUMMARY}" 2>&1)"
rc=$?
set -e
if [[ $rc -ne 0 && "$out" == *"gh pr list failed"* ]]; then
  pass "pr_status_summary.sh exits 1 when gh pr list fails"
else
  fail "pr_status_summary.sh failure handling failed (rc=$rc, out='$out')"
fi

# 13. pr_status_summary.sh missing gh binary
set +e
out="$(PATH="${EMPTY_BIN}" bash "${PR_SUMMARY}" 2>&1)"
rc=$?
set -e
if [[ $rc -ne 0 && "$out" == *"gh CLI is not installed"* ]]; then
  pass "pr_status_summary.sh exits 1 when gh is missing"
else
  fail "pr_status_summary.sh missing gh handling failed (rc=$rc, out='$out')"
fi

printf 'Results: %d passed, %d failed\n' "${PASS}" "${FAIL}"
[[ "${FAIL}" -eq 0 ]]
