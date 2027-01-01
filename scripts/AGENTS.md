# sdd-assistant — Scripts Directory

This file describes the `scripts/` directory to agents executing, modifying, or authoring
automation scripts. Read this before running or editing any script here.

## Directory Purpose

`scripts/` contains **automation scripts** for release management, CI validation, and
skill/persona verification. No skill bodies or SDD specification files live here.

## Script Inventory

### Release Automation

| Script | Purpose |
|--------|---------|
| `release.sh` | End-to-end release automation (version bump → sync → tag → push; supports `--dry-run` with `run_sync --dry-run` propagation when `DRY_RUN=true`, defaults to `GH_HOST=github.com`) |
| `sync-skill-versions.sh` | Propagates `VERSION` file value into all SKILL.md `metadata.version` fields |
| `ci-release.sh` | CI-side release validation (runs in GitHub Actions) |
| `cleanup.sh` | Idempotent post-release cleanup (`[vX.Y.Z]` skip; removes ephemeral `release-notes/RELEASE_NOTES.md`) |

### Validation & CI

| Script | Purpose |
|--------|---------|
| `ci-validate.sh` | Full CI validation suite — runs all checks |
| `ci-validate-personas.sh` | Validates all `agent_personas/*.md` files (Check 1: validator parity, Check 2: Bob schema, Check 3: `use_skill(` ↔ `skill` group consistency, Check 4: `modes/sdd-assistant.yaml` `allowedSubagents:` parity with `agent_personas/*.md` stems plus allow-listed built-ins `explore` and `general`, no duplicates, and custom persona `customInstructions` wiring) |
| `ci-lint.sh` | Runs 5 passes: **Pass 1** (`SKILL.md` metadata/YAML), **Pass 2** (skill structure/subagent-free checks via `validate-skill.sh`), **Pass 3** (`specs/phases/phase-<NN>/{plan,tasks}.md` ≤ 1,000-line cap on `NN >= 32` **and** any non-`🔒 Frozen` phase; pre-Phase-32 `🔒 Frozen` / `✅ Complete` legacy snapshots exempt), **Pass 4** (`rules/sdd-rules.md` prefix format / ≥ 95 rules / zero trailing suffixes / zero stray `rules/[0-9][0-9]-*.md` files), and **Pass 5** (3-class post-install portability & `\bgates?\s*[1-5]\b` numbered-gate guard scan across **227 files**: **42 primary runtime assets** — `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, 17 `agent_personas/*.md` excl. `AGENTS.md`, 23 `skills/*/SKILL.md` — plus **185 skill support files**: `skills/*/README.md`, `references/*.md`, `templates/*.md` incl. `skills/gh-cli-workflows/templates/issue-remediation-plan.md`, `evals/*.json`; blocks `specs/root-files-conventions.md`, `phase-file-examples`, `DEC-P*`, `DEC-0*` [exempt in `skills/sdd-governance/SKILL.md`], `specs/constitution.md.*§[0-9]`, bare `§2.6`/`§7.[56]`, `"Phase 32+"`, unguarded `agent_personas/`, unguarded `rules/sdd-rules.md`, unguarded `"this repository('s)? root"`, numbered legacy confirmation gates, and `docs/INSTALL.md`/`scripts/release.sh` in non-skill assets) |
| `ci-test.sh` | Test runner — modes: `validate` (`ci-validate.sh`, automated `37`-file `skills/*/evals/*.json` JSON/schema validation supporting list & dict `evals.json` and `trigger`/`should_trigger` `train.json`, `skills/gh-cli-workflows/scripts/test_gh_scripts.sh` `21/21`, `skills/git-workflows/scripts/test_validate_commit.sh` `24/24`, `skills/git-workflows/scripts/test_clean_branches.sh` `14/14`, and `scripts/tests/test_install_uninstall.sh` `76/76`), `personas` (`ci-validate-personas.sh` + `test_validate_agent.py`), `syntax` (`bash -n` on `scripts/*.sh`, `scripts/tests/test_install_uninstall.sh`, `skills/gh-cli-workflows/scripts/*.sh`, `skills/git-workflows/scripts/*.sh`, and `install.sh`, `python3 -m py_compile` on `skills/gh-cli-workflows/scripts/issue_triage_summary.py`, plus conditional `pwsh` AST check on `install.ps1` — always enforced in `.github/workflows/skill-lint.yml`), `all` |
| `validate-skill.sh` | Validates a single skill directory (Checks 1–10: frontmatter, `≤ 500` lines, `README.md`/`references/`, Phase 31 subagent-free contract, `## ⚠️ Mandatory Rules` + `ask_followup_question`, and `## Contents` TOCs in `references/*.md`) |
| `validate-changelog.sh` | Validates `CHANGELOG.md` format (Keep a Changelog) |
| `validate_agent.py` | Validates an agent persona `.md` file against the official IBM Bob custom-agent schema (7 optional fields, 10 valid `groups`, multi-line block lists, no `tools:`/`model:`/`browser`, no reserved names `explore`/`general`, `## Output Constraints`); kept in exact parity with `skills/subagent-creator/scripts/validate_agent.py` |

### Test Support

| Script | Purpose |
|--------|---------|
| `test-sync-skill-versions.sh` | Test suite for `sync-skill-versions.sh` |
| `tests/test_install_uninstall.sh` | Offline integration tests for `install.sh` surgical `--uninstall`/`-u`, workspace+global `sdd-rules.md` fallback isolation, and multi-line `custom_modes.yaml` round-trip assertions (6 scenarios, 76 assertions; wired into `ci-test.sh` `validate` + `syntax`) |
| `tests/test_validate_agent.py` | Unit test suite for `validate_agent.py` (invoked by `ci-test.sh personas`) |
| `tests/` | Additional test scripts for CI validation |

### Utilities

| Script | Purpose |
|--------|---------|
| `grade-skill-evals.py` | Grades skill evaluation results |
| `eval-viewer/` | Viewer utilities for skill eval output |

## Mandatory Script Conventions

Every script in `scripts/` **must** follow these rules (see `specs/constitution.md §1.2`):

- **Shebang:** `#!/usr/bin/env bash` (not `/bin/sh` or `/usr/bin/bash`).
- **Safety flags (`S-15`):** `set -euo pipefail` immediately after the shebang (explicit
  `set -uo pipefail` exception for multi-check/test-aggregating runners); PowerShell `.ps1`
  scripts enforce `$ErrorActionPreference = 'Stop'` and `Set-StrictMode -Version Latest`.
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

# Validate all agent personas (parity, Bob schema, skill-group consistency)
bash scripts/ci-validate-personas.sh

# Run persona validation + validate_agent.py unit tests
bash scripts/ci-test.sh personas

# Validate a single skill
bash scripts/validate-skill.sh skills/task-implement

# Sync versions after a VERSION bump
bash scripts/sync-skill-versions.sh --dry-run    # preview
bash scripts/sync-skill-versions.sh               # apply
```

## AGENTS.md Update Policy

When a script is added, removed, or renamed, update this file in the **same PR** as the
structural change.
