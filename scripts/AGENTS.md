# sdd-workflower — Scripts Directory

This file describes the `scripts/` directory to agents executing, modifying, or authoring
automation scripts. Read this before running or editing any script here.

## Directory Purpose

`scripts/` contains **automation scripts** for release management, CI validation, and
skill/persona verification. No skill bodies or SDD specification files live here.

## Script Inventory

### Release Automation

| Script | Purpose |
|--------|---------|
| `release.sh` | End-to-end release automation (version bump → sync → tag → push) |
| `sync-skill-versions.sh` | Propagates `VERSION` file value into all SKILL.md `metadata.version` fields |
| `ci-release.sh` | CI-side release validation (runs in GitHub Actions) |
| `cleanup.sh` | Post-release cleanup (removes ephemeral `release-notes/RELEASE_NOTES.md`) |

### Validation & CI

| Script | Purpose |
|--------|---------|
| `ci-validate.sh` | Full CI validation suite — runs all checks |
| `ci-validate-openers.sh` | Validates that PR opener lines conform to convention |
| `ci-lint.sh` | Linting checks for skill and script files |
| `ci-test.sh` | Test runner — invokes `tests/` suites |
| `validate-skill.sh` | Validates a single SKILL.md frontmatter against the schema |
| `validate-changelog.sh` | Validates `CHANGELOG.md` format (Keep a Changelog) |
| `validate_agent.py` | Validates an agent persona Markdown file |

### Test Support

| Script | Purpose |
|--------|---------|
| `test-sync-skill-versions.sh` | Test suite for `sync-skill-versions.sh` |
| `tests/` | Additional test scripts for CI validation |

### Utilities

| Script | Purpose |
|--------|---------|
| `grade-skill-evals.py` | Grades skill evaluation results |
| `eval-viewer/` | Viewer utilities for skill eval output |

## Mandatory Script Conventions

Every script in `scripts/` **must** follow these rules (see `specs/constitution.md §1.2`):

- **Shebang:** `#!/usr/bin/env bash` (not `/bin/sh` or `/usr/bin/bash`).
- **Safety flags:** `set -euo pipefail` immediately after the shebang.
- **Executable bit:** `chmod +x` (verify with `ls -l`).
- **`--dry-run` flag:** All write operations must be gated behind `--dry-run`.
- **Output routing:** Errors to `stderr` (`>&2`); progress to `stdout`.
- **Exit codes:** `0` = success, `1` = config error, `2` = validation error.

## Forbidden Patterns in Scripts

- No `npm`, `node`, `brew`, `pip`, or `gem` as script dependencies.
- No external HTTP calls (`curl` to third-party APIs).
- No Python `import yaml` — the `sync-skill-versions.sh` script uses pure-regex frontmatter
  patching only.
- No printing of environment variables that could contain credentials.

## Python Scripts and `pyyaml`

`pyyaml` is **not** in the Python standard library. Any script or agent command that runs
`import yaml` must use a temporary virtual environment:

```bash
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR"
"$VENV_DIR/bin/pip" install --quiet pyyaml
# … run with "$VENV_DIR/bin/python3" …
rm -rf "$VENV_DIR"
```

Clean up the venv after every use.

## Running Scripts

```bash
# Validate all SKILL.md files
bash scripts/ci-validate.sh

# Validate a single skill
bash scripts/validate-skill.sh skills/task-implement/SKILL.md

# Sync versions after a VERSION bump
bash scripts/sync-skill-versions.sh --dry-run    # preview
bash scripts/sync-skill-versions.sh               # apply
```

## AGENTS.md Update Policy

When a script is added, removed, or renamed, update this file in the **same PR** as the
structural change.
