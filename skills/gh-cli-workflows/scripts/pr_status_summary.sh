#!/usr/bin/env bash
# pr_status_summary.sh — Read-only formatted PR and CI status summary using gh pr list --json.
#
# Usage:
#   pr_status_summary.sh [--repo <owner/repo>] [--state open|closed|all] [--limit <n>] [--help]
#
# Exit codes:
#   0  Summary printed successfully (including when zero PRs match)
#   1  Invalid arguments, missing dependency, or gh command failure

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: pr_status_summary.sh [--repo <owner/repo>] [--state open|closed|all] [--limit <n>] [--help]

Format a read-only Markdown summary table of pull requests and CI check statuses:
  --repo <owner/repo>           Target repository (defaults to current git remote)
  --state open|closed|all       PR state filter (default: open)
  --limit <n>                   Maximum number of PRs to fetch (positive integer, default: 20)
  --help, -h                    Show this help message and exit
EOF
}

repo=""
state="open"
limit="20"

while (($#)); do
  case "$1" in
    --repo)
      if (($# < 2)) || [[ -z "$2" ]]; then
        printf 'ERROR: --repo requires an owner/repo argument\n' >&2
        exit 1
      fi
      repo="$2"
      shift 2
      ;;
    --state)
      if (($# < 2)) || [[ -z "$2" ]]; then
        printf 'ERROR: --state requires one of: open, closed, all\n' >&2
        exit 1
      fi
      state="$2"
      shift 2
      ;;
    --limit)
      if (($# < 2)) || [[ -z "$2" ]]; then
        printf 'ERROR: --limit requires a positive integer\n' >&2
        exit 1
      fi
      limit="$2"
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

case "$state" in
  open|closed|all) ;;
  *)
    printf 'ERROR: Invalid --state "%s" (expected: open, closed, or all)\n' "$state" >&2
    exit 1
    ;;
esac

if ! [[ "$limit" =~ ^[1-9][0-9]*$ ]]; then
  printf 'ERROR: Invalid --limit "%s" (expected a positive integer)\n' "$limit" >&2
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  printf 'ERROR: gh CLI is not installed or not found in PATH\n' >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  printf 'ERROR: python3 is required to format PR JSON output\n' >&2
  exit 1
fi

gh_args=(
  pr list
  --state "$state"
  --limit "$limit"
  --json "number,title,author,headRefName,baseRefName,isDraft,reviewDecision,statusCheckRollup,state"
)
if [[ -n "$repo" ]]; then
  gh_args+=(--repo "$repo")
fi

raw_json=""
if ! raw_json="$(gh "${gh_args[@]}" 2>&1)"; then
  printf 'ERROR: gh pr list failed\n%s\n' "$raw_json" >&2
  exit 1
fi

printf '%s' "$raw_json" | python3 -c '
import json
import sys

state_filter = sys.argv[1]
repo_label = sys.argv[2] or "current repo"

try:
    prs = json.loads(sys.stdin.read())
except json.JSONDecodeError as exc:
    print(f"ERROR: Failed to parse gh pr list JSON output: {exc}", file=sys.stderr)
    sys.exit(1)

if not isinstance(prs, list):
    print("ERROR: Unexpected JSON payload (expected list)", file=sys.stderr)
    sys.exit(1)


def summarize_checks(rollup) -> str:
    if not rollup:
        return "none"
    passed = failed = pending = 0
    for item in rollup:
        if not isinstance(item, dict):
            continue
        # CheckRun uses status + conclusion; StatusContext uses state.
        if "conclusion" in item or "status" in item:
            status = (item.get("status") or "").upper()
            conclusion = (item.get("conclusion") or "").upper()
            if status and status != "COMPLETED":
                pending += 1
            elif conclusion in {"SUCCESS", "NEUTRAL", "SKIPPED"}:
                passed += 1
            elif conclusion:
                failed += 1
            else:
                pending += 1
        else:
            st = (item.get("state") or "").upper()
            if st == "SUCCESS":
                passed += 1
            elif st in {"FAILURE", "ERROR"}:
                failed += 1
            else:
                pending += 1
    total = passed + failed + pending
    if total == 0:
        return "none"
    if failed:
        return f"fail ({failed}/{total})"
    if pending:
        return f"pending ({pending}/{total})"
    return f"pass ({passed}/{total})"


def esc(val: str) -> str:
    return str(val).replace("|", "\\|").replace("\n", " ").strip()


print(f"Pull Requests — {repo_label} (state: {state_filter}, count: {len(prs)})")
if not prs:
    print(f"No {state_filter} pull requests found.")
    sys.exit(0)

print("")
print("| # | Title | Branch | State | Review | Checks | Author |")
print("|---|-------|--------|-------|--------|--------|--------|")

for pr in prs:
    num = f"#{pr.get('\''number'\'', '\''?'\'')}"
    title = esc(pr.get("title", ""))
    head = esc(pr.get("headRefName", ""))
    base = esc(pr.get("baseRefName", ""))
    branch = f"{head} -> {base}" if head or base else "-"
    pr_state = (pr.get("state") or "").lower() or state_filter
    if pr.get("isDraft"):
        pr_state = "draft"
    review = (pr.get("reviewDecision") or "NONE").lower()
    checks = summarize_checks(pr.get("statusCheckRollup"))
    author_obj = pr.get("author") or {}
    author = esc(author_obj.get("login", "unknown") if isinstance(author_obj, dict) else str(author_obj))
    print(f"| {num} | {title} | `{branch}` | {pr_state} | {review} | {checks} | @{author} |")
' "$state" "$repo"
