#!/usr/bin/env bash
# check_gh_auth.sh — Read-only preflight check for GitHub CLI (gh) presence,
# authentication status, and optional host/repository connectivity.
#
# Never prints GH_TOKEN, GITHUB_TOKEN, or any credential value (Rule C-10).
#
# Usage:
#   check_gh_auth.sh [--host <hostname>] [--repo <owner/repo>] [--help]
#
# Exit codes:
#   0  gh is installed, authenticated, and optional repo check succeeded
#   1  Invalid arguments, missing gh, auth failure, or repo check failure

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: check_gh_auth.sh [--host <hostname>] [--repo <owner/repo>] [--help]

Read-only preflight check for GitHub CLI (gh):
  --host <hostname>     Check auth against a specific host (e.g. github.com or GHES host)
  --repo <owner/repo>   Verify read connectivity to the specified repository
  --help, -h            Show this help message and exit

Credential safety (Rule C-10): reports only whether GH_TOKEN/GITHUB_TOKEN are
set or unset; never prints token values.
EOF
}

host=""
repo=""

while (($#)); do
  case "$1" in
    --host)
      if (($# < 2)) || [[ -z "$2" ]]; then
        printf 'ERROR: --host requires a hostname argument\n' >&2
        exit 1
      fi
      host="$2"
      shift 2
      ;;
    --repo)
      if (($# < 2)) || [[ -z "$2" ]]; then
        printf 'ERROR: --repo requires an owner/repo argument\n' >&2
        exit 1
      fi
      repo="$2"
      shift 2
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    -*)
      printf 'ERROR: Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 1
      ;;
    *)
      printf 'ERROR: Unexpected argument: %s\n' "$1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

# 1. Verify gh binary is installed.
if ! command -v gh >/dev/null 2>&1; then
  printf 'ERROR: gh CLI is not installed or not found in PATH\n' >&2
  exit 1
fi

gh_version="$(gh --version 2>/dev/null | head -n 1 || true)"
printf 'gh: %s\n' "${gh_version:-present}"

# 2. Report token env-var presence only — NEVER print values (Rule C-10).
if [[ -n "${GH_TOKEN:-}" ]]; then
  printf 'GH_TOKEN: set (value redacted)\n'
else
  printf 'GH_TOKEN: unset\n'
fi

if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  printf 'GITHUB_TOKEN: set (value redacted)\n'
else
  printf 'GITHUB_TOKEN: unset\n'
fi

# 3. Verify authentication status without showing tokens.
auth_args=(auth status)
if [[ -n "$host" ]]; then
  auth_args+=(--hostname "$host")
fi

# Redact any accidental token-shaped strings from gh output as defense-in-depth.
auth_output=""
if ! auth_output="$(gh "${auth_args[@]}" 2>&1)"; then
  safe_output="$(printf '%s\n' "$auth_output" | sed -E 's/(gh[pousr]_[A-Za-z0-9_]+|github_pat_[A-Za-z0-9_]+)/[REDACTED]/g')"
  if [[ -n "${GH_TOKEN:-}" ]]; then
    safe_output="${safe_output//${GH_TOKEN}/[REDACTED]}"
  fi
  if [[ -n "${GITHUB_TOKEN:-}" ]]; then
    safe_output="${safe_output//${GITHUB_TOKEN}/[REDACTED]}"
  fi
  printf 'ERROR: gh authentication check failed%s\n' "${host:+ for host ${host}}" >&2
  printf '%s\n' "$safe_output" >&2
  exit 1
fi

if [[ -n "$host" ]]; then
  printf 'auth: OK (host: %s)\n' "$host"
else
  printf 'auth: OK\n'
fi

# 4. Optional read-only repository connectivity check.
if [[ -n "$repo" ]]; then
  repo_output=""
  if [[ -n "$host" ]]; then
    repo_output="$(GH_HOST="$host" gh repo view "$repo" --json nameWithOwner,viewerPermission 2>&1)" || {
      printf 'ERROR: Cannot access repository "%s" on host "%s"\n' "$repo" "$host" >&2
      exit 1
    }
  else
    repo_output="$(gh repo view "$repo" --json nameWithOwner,viewerPermission 2>&1)" || {
      printf 'ERROR: Cannot access repository "%s"\n' "$repo" >&2
      exit 1
    }
  fi
  if command -v python3 >/dev/null 2>&1; then
    repo_summary="$(python3 -c '
import json, sys
try:
    data = json.loads(sys.argv[1])
    name = data.get("nameWithOwner", "")
    perm = data.get("viewerPermission", "UNKNOWN")
    print(f"{name} (permission: {perm})")
except Exception:
    print(sys.argv[2])
' "$repo_output" "$repo")"
    printf 'repo: OK — %s\n' "$repo_summary"
  else
    printf 'repo: OK — %s\n' "$repo"
  fi
fi

printf 'Preflight check passed.\n'
