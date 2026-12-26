#!/usr/bin/env bash
# Managed-by: git-workflows/scripts/setup_hooks.sh
#
# Idempotent installer for a commit-msg hook that validates Conventional Commits.
# The installed hook calls validate_commit.sh for the actual validation.
#
# Usage: setup_hooks.sh [--repo-dir <path>] [--dry-run] [--force]
#
# Exit codes:
#   0  Hook installed (or already up-to-date / dry-run)
#   1  Not inside a Git repository at <repo-dir>
#   2  Write to hooks directory failed (permissions)

set -euo pipefail

MANAGED_MARKER="Managed-by: git-workflows/scripts/setup_hooks.sh"

repo_dir="."
dry_run=false
force=false

while (($#)); do
  case "$1" in
    --repo-dir)
      if (($# < 2)); then
        printf '%s\n' 'ERROR: --repo-dir requires a path argument' >&2
        exit 1
      fi
      repo_dir="$2"
      shift 2
      ;;
    --dry-run)
      dry_run=true
      shift
      ;;
    --force)
      force=true
      shift
      ;;
    --help|-h)
      printf '%s\n' 'Usage: setup_hooks.sh [--repo-dir <path>] [--dry-run] [--force]'
      exit 0
      ;;
    *)
      printf 'ERROR: Unknown option: %s\n' "$1" >&2
      exit 1
      ;;
  esac
done

# Resolve the git directory for repo_dir
git_dir=$(git -C "$repo_dir" rev-parse --git-dir 2>/dev/null || true)
if [[ -z "$git_dir" ]]; then
  printf 'ERROR: No Git repository found at %s\n' "$(cd "$repo_dir" 2>/dev/null && pwd || printf '%s' "$repo_dir")" >&2
  exit 1
fi

# Resolve absolute path of git_dir (it may be relative to repo_dir)
if [[ "$git_dir" != /* ]]; then
  git_dir="$(cd "$repo_dir" && cd "$git_dir" && pwd)"
fi

# Honour core.hooksPath if configured
hooks_path=$(git -C "$repo_dir" config core.hooksPath 2>/dev/null || true)
if [[ -n "$hooks_path" ]]; then
  # Resolve relative hooksPath against the working tree root
  worktree_root=$(git -C "$repo_dir" rev-parse --show-toplevel 2>/dev/null || true)
  if [[ "$hooks_path" != /* ]]; then
    hooks_dir="${worktree_root}/${hooks_path}"
  else
    hooks_dir="$hooks_path"
  fi
else
  hooks_dir="${git_dir}/hooks"
fi

hook_path="${hooks_dir}/commit-msg"

# Determine where validate_commit.sh lives (resolve relative to this script)
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
validator="${script_dir}/validate_commit.sh"

# --dry-run: print intent and exit without making changes
if $dry_run; then
  printf '[DRY RUN] Would install commit-msg hook at: %s\n' "$hook_path"
  exit 0
fi

# Check for existing hook not managed by this script
if [[ -f "$hook_path" ]]; then
  first_line=$(head -n 2 "$hook_path" | grep -F "$MANAGED_MARKER" || true)
  if [[ -z "$first_line" ]]; then
    if ! $force; then
      printf '[SKIP] commit-msg hook already exists — use --force to overwrite\n'
      exit 0
    fi
  else
    # Already managed by us — idempotent; nothing to do
    printf 'commit-msg hook is already up-to-date at: %s\n' "$hook_path"
    exit 0
  fi
fi

# Ensure hooks directory exists
if ! mkdir -p "$hooks_dir" 2>/dev/null; then
  printf 'ERROR: Cannot create hooks directory: %s\n' "$hooks_dir" >&2
  exit 2
fi

# Write the hook
hook_content="#!/usr/bin/env bash
# ${MANAGED_MARKER}
exec \"${validator}\" \"\$1\""

if ! printf '%s\n' "$hook_content" > "$hook_path" 2>/dev/null; then
  printf 'ERROR: Failed to write hook at: %s (check permissions)\n' "$hook_path" >&2
  exit 2
fi

chmod +x "$hook_path"
printf 'commit-msg hook installed at: %s\n' "$hook_path"
exit 0
