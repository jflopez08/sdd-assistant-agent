#!/usr/bin/env bash
# clean_branches.sh — identify and optionally delete merged/stale local branches.
# Interface: git-workflows/scripts/clean_branches.sh [--base <branch>] [--stale-days <n>] [--dry-run] [--delete]
# Base branch resolution (script-level D-22 fallback when --base is omitted):
#   origin/HEAD -> origin/main -> origin/master -> main -> master (else exit 1).
#
# Exit codes:
#   0  No candidates found, or all operations completed successfully
#   1  <base> branch does not exist, or git is not available

set -euo pipefail

base_branch=""
stale_days=""
dry_run=false
do_delete=false

while (($#)); do
  case "$1" in
    --base)
      if (($# < 2)); then
        printf '%s\n' 'ERROR: --base requires a branch name argument' >&2
        exit 1
      fi
      base_branch="$2"
      shift 2
      ;;
    --stale-days)
      if (($# < 2)); then
        printf '%s\n' 'ERROR: --stale-days requires a numeric argument' >&2
        exit 1
      fi
      stale_days="$2"
      shift 2
      ;;
    --dry-run)
      dry_run=true
      shift
      ;;
    --delete)
      do_delete=true
      shift
      ;;
    --help|-h)
      printf '%s\n' 'Usage: clean_branches.sh [--base <branch>] [--stale-days <n>] [--dry-run] [--delete]'
      printf '%s\n' 'When --base is omitted, resolves origin/HEAD -> origin/main -> origin/master -> main -> master (D-22 fallback).'
      exit 0
      ;;
    -*)
      printf 'ERROR: Unknown option: %s\n' "$1" >&2
      exit 1
      ;;
    *)
      printf 'ERROR: Unexpected argument: %s\n' "$1" >&2
      exit 1
      ;;
  esac
done

# Require git.
if ! command -v git &>/dev/null; then
  printf '%s\n' 'ERROR: git is not available' >&2
  exit 1
fi

# Resolve base branch using script-level D-22 fallback:
# 1. origin/HEAD (prefer local refs/heads/<name>, else origin/<name>)
# 2. origin/main (prefer local refs/heads/main, else origin/main)
# 3. origin/master (prefer local refs/heads/master, else origin/master)
# 4. local refs/heads/main
# 5. local refs/heads/master
# 6. exit 1 with --base hint
if [[ -z "$base_branch" ]]; then
  if origin_head=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null); then
    origin_head="${origin_head#origin/}"
    if [[ -n "$origin_head" ]]; then
      if git rev-parse --verify --quiet "refs/heads/${origin_head}" &>/dev/null; then
        base_branch="$origin_head"
      elif git rev-parse --verify --quiet "refs/remotes/origin/${origin_head}" &>/dev/null; then
        base_branch="origin/${origin_head}"
      fi
    fi
  fi
  if [[ -z "$base_branch" ]]; then
    if git rev-parse --verify --quiet refs/remotes/origin/main &>/dev/null; then
      if git rev-parse --verify --quiet refs/heads/main &>/dev/null; then
        base_branch="main"
      else
        base_branch="origin/main"
      fi
    elif git rev-parse --verify --quiet refs/remotes/origin/master &>/dev/null; then
      if git rev-parse --verify --quiet refs/heads/master &>/dev/null; then
        base_branch="master"
      else
        base_branch="origin/master"
      fi
    elif git rev-parse --verify --quiet refs/heads/main &>/dev/null; then
      base_branch="main"
    elif git rev-parse --verify --quiet refs/heads/master &>/dev/null; then
      base_branch="master"
    else
      printf '%s\n' 'ERROR: No base branch found (tried origin/HEAD, origin/main, origin/master, main, master). Pass --base <branch>.' >&2
      exit 1
    fi
  fi
else
  if ! git rev-parse --verify "$base_branch" &>/dev/null; then
    printf 'ERROR: Base branch "%s" does not exist\n' "$base_branch" >&2
    exit 1
  fi
fi

base_short="${base_branch#origin/}"

# Determine the currently checked-out branch (HEAD).
current_branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || true)

# --- Merged branches ---
merged_candidates=()
while IFS= read -r raw; do
  # strip the '* ' current-branch marker and any surrounding whitespace
  branch="${raw#\* }"      # remove leading '* ' (current branch marker)
  branch="${branch#  }"    # remove leading '  ' (two spaces for non-current branches)
  branch="${branch%% *}"   # safety: strip anything after first space (shouldn't occur)
  if [[ -z "$branch" ]]; then
    continue
  fi
  # Never include the base branch itself.
  if [[ "$branch" == "$base_branch" || "$branch" == "$base_short" ]]; then
    continue
  fi
  merged_candidates+=("$branch")
done < <(git branch --merged "$base_branch" 2>/dev/null)

merged_deleted=0
for branch in "${merged_candidates[@]+"${merged_candidates[@]}"}"; do
  if [[ "$branch" == "$current_branch" ]]; then
    printf '[PROTECTED] Skipping currently checked-out branch: %s\n' "$branch"
    continue
  fi
  if $dry_run; then
    printf '[DRY RUN] Would delete merged branch: %s\n' "$branch"
  elif $do_delete; then
    git branch -d "$branch"
    merged_deleted=$((merged_deleted + 1))
  else
    printf 'Merged branch (use --delete to remove): %s\n' "$branch"
  fi
done

merged_count=${#merged_candidates[@]}
if $do_delete && ! $dry_run && [[ $merged_count -eq 0 || $merged_deleted -eq 0 ]]; then
  printf '%s\n' 'No merged branches to delete'
fi

# --- Stale branches (by last-commit date) ---
if [[ -n "$stale_days" ]]; then
  now_epoch=$(date +%s)
  cutoff=$((now_epoch - stale_days * 86400))

  while IFS= read -r raw; do
    branch="${raw#\* }"
    branch="${branch#  }"
    if [[ -z "$branch" || "$branch" == "$base_branch" || "$branch" == "$base_short" ]]; then
      continue
    fi

    last_commit_epoch=$(git log -1 --format="%ct" "$branch" 2>/dev/null || true)
    if [[ -z "$last_commit_epoch" ]]; then
      continue
    fi

    if (( last_commit_epoch < cutoff )); then
      age_days=$(( (now_epoch - last_commit_epoch) / 86400 ))
      printf '[STALE]   Branch %s not updated in %d days\n' "$branch" "$age_days"
    fi
  done < <(git branch 2>/dev/null)
fi

exit 0
