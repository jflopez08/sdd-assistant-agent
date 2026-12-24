#!/usr/bin/env python3
"""Conventional commit message validator.

Usage:
    validate_commit.py <subject>
    validate_commit.py --file <path>

Exit codes:
    0 — valid (warnings may be emitted for advisory issues)
    1 — invalid commit message (bad type or subject too long)
    2 — --file path not found or unreadable
"""

import argparse
import re
import sys

# Allowed conventional commit types
VALID_TYPES = {
    "feat", "fix", "docs", "style", "refactor",
    "perf", "test", "build", "ci", "chore", "revert",
}

# Scope pattern — must match the shell validator's scope rule:
# first char lowercase-alphanumeric, remaining chars lowercase-alphanumeric plus . _ / -
_SCOPE_KNOWN_RE = re.compile(r"^[a-z0-9][a-z0-9._/-]*$")

# Full conventional commit subject pattern
_SUBJECT_RE = re.compile(
    r"^(?P<type>[a-z]+)"
    r"(?:\((?P<scope>[^)]*)\))?"
    r"(?P<breaking>!)?"
    r": "
    r"(?P<description>.{1,72})$"
)

# Max description length (after "type(scope)!: ")
_MAX_DESC_LEN = 72


def validate(subject: str) -> int:
    """Validate a conventional commit subject line.

    Returns an exit code (0, 1, or 2).
    Writes ERROR / WARNING messages to stderr as needed.
    """
    m = _SUBJECT_RE.match(subject)

    if not m:
        # Could be an oversized description — try to give a specific message
        colon_pos = subject.find(": ")
        if colon_pos != -1:
            desc = subject[colon_pos + 2:]
            if len(desc) > _MAX_DESC_LEN:
                print(
                    f"ERROR: description is {len(desc)} chars; max is {_MAX_DESC_LEN}",
                    file=sys.stderr,
                )
                return 1
        print(
            "ERROR: subject does not match conventional commit format "
            "'<type>(<scope>)?: <description>'",
            file=sys.stderr,
        )
        return 1

    commit_type = m.group("type")
    scope = m.group("scope")
    description = m.group("description")

    # Validate type
    if commit_type not in VALID_TYPES:
        print(
            f"ERROR: '{commit_type}' is not a valid conventional commit type. "
            f"Allowed: {', '.join(sorted(VALID_TYPES))}",
            file=sys.stderr,
        )
        return 1

    # Validate description length (pattern already caps at 72 but be explicit)
    if len(description) > _MAX_DESC_LEN:
        print(
            f"ERROR: description is {len(description)} chars; max is {_MAX_DESC_LEN}",
            file=sys.stderr,
        )
        return 1

    # Advisory: warn on non-standard scopes (exit 0 — R-08 mitigation)
    if scope is not None and not _SCOPE_KNOWN_RE.match(scope):
        print(
            f"WARNING: scope '{scope}' contains non-standard characters; "
            "consider using only word chars, hyphens, dots, or slashes",
            file=sys.stderr,
        )

    return 0


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Validate a conventional commit subject line.",
        add_help=True,
    )
    parser.add_argument(
        "subject",
        nargs="?",
        help="Commit subject line to validate",
    )
    parser.add_argument(
        "--file",
        metavar="PATH",
        help="Read commit subject from this file (first non-empty line is used)",
    )
    args = parser.parse_args()

    if args.file:
        try:
            with open(args.file, encoding="utf-8") as fh:
                subject = next(
                    (line.rstrip("\n") for line in fh if line.strip()),
                    "",
                )
        except (FileNotFoundError, PermissionError) as exc:
            print(f"ERROR: cannot read file '{args.file}': {exc.strerror}", file=sys.stderr)
            sys.exit(2)
    elif args.subject:
        subject = args.subject
    else:
        parser.print_help(sys.stderr)
        sys.exit(1)

    sys.exit(validate(subject))


if __name__ == "__main__":
    main()
