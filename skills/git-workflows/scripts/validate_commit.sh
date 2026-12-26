#!/usr/bin/env bash

set -euo pipefail

allow_pattern=""
message_file=""

while (($#)); do
  case "$1" in
    --allow-pattern)
      if (($# < 2)); then
        printf '%s\n' 'ERROR: --allow-pattern requires a regex argument' >&2
        exit 1
      fi
      allow_pattern="$2"
      shift 2
      ;;
    --help|-h)
      printf '%s\n' 'Usage: validate_commit.sh [--allow-pattern <regex>] [<message-file>]'
      exit 0
      ;;
    -* )
      printf 'ERROR: Unknown option: %s\n' "$1" >&2
      exit 1
      ;;
    *)
      if [[ -n "$message_file" ]]; then
        printf '%s\n' 'ERROR: Only one message file may be specified' >&2
        exit 1
      fi
      message_file="$1"
      shift
      ;;
  esac
done

if [[ -n "$message_file" ]]; then
  if ! message=$(cat -- "$message_file"); then
    exit 1
  fi
else
  message=$(cat)
fi

if [[ -z "${message//[[:space:]]/}" ]]; then
  printf '%s\n' 'ERROR: Commit message is empty' >&2
  exit 1
fi

subject=${message%%$'\n'*}
conventional_pattern='^(feat|fix|docs|style|refactor|test|perf|build|ci|chore|revert)(\([a-z0-9][a-z0-9._/-]*\))?!?: .+$'

if [[ "$subject" =~ $conventional_pattern ]] || \
  [[ -n "$allow_pattern" && "$subject" =~ $allow_pattern ]]; then
  exit 0
fi

printf '%s\n' 'ERROR: Commit message does not follow Conventional Commits format.' >&2
printf '  Got:    "%s"\n' "$subject" >&2
printf '%s\n' '  Expect: "<type>(<scope>): <subject>"  e.g. "feat(auth): add login endpoint"' >&2
exit 1
