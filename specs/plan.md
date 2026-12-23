# SDD Workflow Skills — Multi-Phase Roadmap

## Roadmap Overview

| Phase | Title | Status | Version Range |
|-------|-------|--------|---------------|
| Phase 1 | Skill Metadata Audit & Version Automation | ✅ Complete | v1.0.0 → v1.1.0 |
| Phase 2 | CI/CD Integration, Install Scripts & Skill Distribution | ✅ Complete | v1.1.0 → v1.2.0 |
| Phase 3 | Script Modernization & Skill Enhancement | ✅ Complete | v1.2.0 → v1.3.0 |
| Phase 4 | Eval Infrastructure & Skill Quality Validation | ✅ Complete | v1.3.0 → v1.4.0 |
| Phase 5 | New Skills, Subagent Personas & Workflow Completion | ✅ Complete | v1.4.0 → v1.5.0 |
| Phase 6 | Release Skill Enhancement & Script Templates | ✅ Complete | v1.5.0 → v1.6.0 |
| Phase 7 | CHANGELOG Format Enforcement & Release Skill Eval Infrastructure | ✅ Complete | v1.6.0 → v1.7.0 |
| Phase 8 | Subagent Personas for Release Skills & Deferred Skill Candidates | ✅ Complete | v1.7.0 → v1.8.0 |
| Phase 9 | `quick-commit` Skill Enhancement | ✅ Complete | v1.8.0 → v1.9.0 |
| Phase 10 | `go-qa` Skill Enhancement | ✅ Complete | v1.9.0 → v1.10.0 |
| Phase 11 | `rust-qa` Skill Enhancement | ✅ Complete | v1.10.0 → v1.11.0 |
| Phase 12 | `python-qa` Skill Enhancement | ✅ Complete | v1.11.0 → v1.12.0 |
| Phase 13 | `git-workflows` Skill Enhancement | ✅ Complete | v1.12.0 → v1.13.0 |
| Phase 14 | `task-run` Skill Enhancement | ✅ Complete | v1.13.0 → v1.14.0 |
| Phase 15 | `task-merge` Skill Enhancement | ✅ Complete | v1.14.0 → v1.15.0 |
| Phase 16 | `task-commit` Skill Enhancement | ✅ Complete | v1.15.0 → v1.16.0 |
| Phase 17 | `task-implement` Skill Enhancement | ✅ Complete | v1.16.0 → v1.17.0 |
| Phase 18 | `task-verify` Skill Enhancement | ✅ Complete | v1.17.0 → v1.18.0 |
| Phase 19 | `sdd-docs` Skill Enhancement | ✅ Complete | v1.18.0 → v1.18.1 |
| Phase 20 | `sdd-plan-next-phase` Skill Enhancement | ✅ Complete | v1.18.1 → v1.18.2 |
| Phase 21 | `sdd-populate-tasks` Skill Enhancement | ✅ Complete | v1.18.2 → v1.18.3 |
| Phase 22 | `sdd-validate` Skill Enhancement | ✅ Complete | v1.18.3 → v1.18.4 |
| Phase 23 | `status-sdd` → `sdd-status` Rename & Enhancement | ✅ Complete | v1.18.4 → v1.18.5 |
| Phase 24 | `rotate-phase-sdd` → `sdd-rotate-phase` Rename & Enhancement | ✅ Complete | v1.18.5 → v1.18.6 |
| Phase 25 | Repository Restructure, Architecture Documentation & `sdd-workflower` Mode | ✅ Complete | v1.18.6 → v1.19.0 |
| Phase 26 | `sdd-workflower` Agent Alignment, Mode Enhancement & Rule Extraction | ✅ Complete | v1.19.0 → v1.20.0 |
| Phase 27 | Agent Persona Markdown Migration and Skill Subagent Guidance Standardization | ✅ Complete | v1.20.0 → v1.21.0 |
| Phase 28 | Rule File Ordering, Skill Metadata & Companion Skills Normalization, CI Enforcement, Installer Redesign, and AGENT.md Scaffolding | ✅ Complete | v1.21.0 → v1.22.0 |
| Phase 29 | Skill Template Audit, Mandatory Rules Standardization & Template Alignment | 🔵 In Progress | v1.22.2 → v1.23.0 |

> **Post-Phase-28 patch releases:** v1.22.1 (installer and `sdd-populate-tasks` fixes, removal of `external-references/`) and v1.22.2 (corrected numbered rule filenames in `modes/sdd-workflower.yaml`). Neither introduced a new phase.

### Phase Dependencies

- Phase 2 depends on Phase 1: the version-sync script must be proven correct locally before
  being wired into GitHub Actions.
- Phase 3 depends on Phase 2: the CI/CD scripts and install scripts must be complete before
  the script modernization workstream refactors them.
- Phase 4 depends on Phase 3: skill SKILL.md enhancements must be complete before eval sets
  can be written against the stabilized content.
- Phase 5 depends on Phase 4: new skills must pass the eval infrastructure before shipping.
- Phase 6 depends on Phase 5: new skills, agent personas and workflows must pass the eval infrastructure before enhancing the release skills.
- Phase 7 depends on Phase 6: release skill `references/` subdirectories must be complete
  before eval sets can be written and CI validation added.
- Phase 8 depends on Phase 7: Phase 7 eval results are the primary evidence for go/no-go
  decisions on agent personas and deferred skill candidates.
- Phase 9 depends on Phase 8: Phase 8 must be complete (v1.8.0 released) before Phase 9 work
  begins.
- Phase 10 depends on Phase 9: Phase 9 must be complete (v1.9.0 released) before Phase 10 work
  begins.
- Phase 11 depends on Phase 10: Phase 10 must be complete (v1.10.0 released) before Phase 11
  work begins.
- Phase 12 depends on Phase 11: Phase 11 must be complete (v1.11.0 released) before Phase 12
  work begins.
- Phase 13 depends on Phase 12: Phase 12 must be complete (v1.12.0 released) before Phase 13
  work begins.
- Phase 14 depends on Phase 13: Phase 13 must be complete (v1.13.0 released) before Phase 14
  work begins.
- Phase 15 depends on Phase 14: Phase 14 must be complete (v1.14.0 released) before Phase 15
  work begins.
- Phase 16 depends on Phase 15: Phase 15 must be complete (v1.15.0 released) before Phase 16
  work begins.
- Phase 17 depends on Phase 16: Phase 16 must be complete (v1.16.0 released) before Phase 17
  work begins.
- Phase 18 depends on Phase 17: Phase 17 must be complete (v1.17.0 released) before Phase 18
  work begins.
- Phase 19 depends on Phase 18: Phase 18 must be complete (v1.18.0 released) before Phase 19
  work begins.
- Phase 20 depends on Phase 19: Phase 19 must be complete (v1.18.1 released) before Phase 20
  work begins.
- Phase 21 depends on Phase 20: Phase 20 must be complete (v1.18.2 released) before Phase 21
  work begins.
- Phase 22 depends on Phase 21: Phase 21 must be complete (v1.18.3 released) before Phase 22
  work begins.
- Phase 23 depends on Phase 22: Phase 22 must be complete (v1.18.4 released) before Phase 23
  work begins.
- Phase 24 depends on Phase 23: Phase 23 must be complete (v1.18.5 released) before Phase 24
  work begins.
- Phase 25 depends on Phase 24: Phase 24 must be complete (v1.18.6 released) before Phase 25
  work begins. Within Phase 25, Goal 1 (repo rename) and Goal 2 (agent_personas rename) are
  independent of each other but must both complete before Goal 3 (skills consolidation), which
  must complete before Goal 4 (architecture documentation), which must complete before Goal 5
  (`sdd-workflower` mode creation), which must complete before Goal 6 (skill deprecation).
- Phase 26 depends on Phase 25: Phase 25 must be complete (v1.19.0 released) before Phase 26
  work begins. Within Phase 26, the initial repo identity alignment (Goal 1), scope generalization (Goal 2),
  and version reconciliation (Goal 3) are prerequisites for architecture reconciliation (Goal 4) and custom mode comparative analysis (Goal 5).
  These must complete before rule extraction (Goal 6) and tool-group addition (Goal 7), which must complete before the final repository consistency pass (Goal 8).
- Phase 27 depends on Phase 26: Phase 26 must be complete (v1.20.0 released) before Phase 27
  work begins. Within Phase 27, inventory workstreams A (archived validation) and B (persona
  file inventory) are independent entry points. B must complete before C (reference audit) can
  identify which paths to update. D (SKILL.md audit) and E-F-G (documentation normalization)
  share a prerequisite that canonical structures (E1, F2) are derived first. All of A–G must
  complete before H (integrated validation and release preparation) begins.
- Phase 28 depends on Phase 27: Phase 27 must be complete (v1.21.0 released) before Phase 28
  work begins. Within Phase 28, rule-file renaming (WS-A), companion-skills normalization
  (WS-C), missing README authoring (WS-F), agent-persona mode section (WS-G), and AGENT.md
  generation (WS-L) are independent entry points that can proceed in parallel. WS-D
  (`uses_subagents` flag) must complete before WS-E (CI opener enforcement), as the
  `validate-skill.sh` update covers both. WS-A must complete before WS-B (convention
  documentation) so canonical prefixed names are known. WS-H (mode opener docs) can proceed
  alongside WS-G. WS-I (installer redesign) is independent and the longest workstream.
  All of WS-A through WS-I and WS-K and WS-L must complete before WS-J (release rotation)
  begins.
- Phase 29 depends on Phase 28 (v1.22.0 released; post-Phase-28 patches v1.22.1–v1.22.2 and
  the `templates/skills/` and new-skill additions on `main`). Within Phase 29, WS-A (full
  skill-vs-template audit and gap matrix) is the mandatory entry point and confirmation gate:
  it must complete and confirm which skills benefit from template adoption before WS-B
  (mandatory rules & subagent delegation standardization), WS-C (`SKILL.md` structure,
  frontmatter, and line-budget alignment), and WS-D (`references/` and skill directory
  alignment) apply changes. WS-B, WS-C, and WS-D may proceed in coordinated waves per skill
  group once WS-A is confirmed. WS-E (validation & CI alignment) and WS-F (documentation &
  governance refresh) run after WS-B through WS-D complete. WS-G (release rotation for
  `1.23.0`) is terminal and begins only after all prior workstreams pass validation.

---

## Architecture Overview

### System Components

**Current layout (pre-Phase 25):**

```
sdd-workflower-agent/
├── SKILL.md files          # One per skill directory; frontmatter = metadata contract
├── VERSION                 # Single source of version truth ("1.0.0", no v prefix)
├── CHANGELOG.md            # Keep a Changelog format; updated per release
├── agents/                 # Agent persona YAML files for subagent-enhanced skills
│                           # (use persona-creator skill before authoring — see §7.6)
├── scripts/
│   ├── sync-skill-versions.sh   # [Phase 1] Updates metadata.version in all SKILL.md files
│   ├── ci-lint.sh               # [Phase 2] Metadata completeness + YAML validity lint gate
│   └── ci-release.sh            # [Phase 2] Full release pipeline (tag → sync → push → GH release)
├── install.sh              # [Phase 2] macOS/Linux skill + agent installer
├── install.ps1             # [Phase 2] Windows skill + agent installer
├── docs/
│   └── INSTALL.md          # [Phase 2] Installation guide
├── .github/
│   └── workflows/
│       ├── skill-lint.yml  # [Phase 2] PR gate: metadata lint on every PR
│       └── release.yml     # [Phase 2] Release gate: version sync + GH release on tag push
└── specs/                  # SDD specification documents (this folder)
```

**Target layout (post-Phase 25):**

```
sdd-workflower-agent/
├── VERSION                 # Single source of version truth
├── CHANGELOG.md            # Keep a Changelog format; updated per release
├── skills/                 # [Phase 25] All skill directories consolidated here
│   ├── git-workflows/
│   ├── go-qa/
│   ├── python-qa/
│   ├── quick-commit/
│   ├── release-prepare/
│   ├── release-publish/
│   ├── sdd-docs/
│   ├── sdd-plan-next-phase/
│   ├── sdd-populate-tasks/
│   ├── sdd-rotate-phase/
│   ├── sdd-status/
│   ├── sdd-validate/
│   ├── rust-qa/
│   ├── task-commit/
│   ├── task-implement/
│   ├── task-merge/
│   └── task-verify/
│   # NOTE: task-run/ and release-run/ removed in Phase 25 Goal 6
├── agent_personas/         # [Phase 25] Renamed from agents/
│   │                       # [Phase 27] All persona files renamed from .yaml to .md
│   ├── gh-workflows-runner.md      # renamed from .yaml in Phase 27
│   ├── git-workflows-runner.md     # renamed from .yaml in Phase 27
│   ├── go-qa-runner.md             # renamed from .yaml in Phase 27
│   ├── python-qa-runner.md         # renamed from .yaml in Phase 27
│   ├── quick-commit-agent.md       # renamed from .yaml in Phase 27
│   ├── release-changelog-validator.md  # renamed from .yaml in Phase 27
│   ├── release-qa-reviewer.md      # renamed from .yaml in Phase 27
│   ├── rust-qa-runner.md           # renamed from .yaml in Phase 27
│   ├── sdd-snapshot-agent.md       # renamed from .yaml in Phase 27
│   └── sdd-status-analyzer.md      # renamed from .yaml in Phase 27
├── modes/                  # [Phase 25] Bob mode YAML files
│   └── sdd-workflower.yaml
├── scripts/
│   ├── sync-skill-versions.sh
│   ├── ci-lint.sh
│   └── ci-release.sh
├── install.sh              # macOS/Linux skill + agent installer
├── install.ps1             # Windows skill + agent installer
├── docs/
│   ├── INSTALL.md
│   └── ARCHITECTURE.md     # [Phase 25] Complete workflow documentation
├── .github/
│   └── workflows/
│       ├── skill-lint.yml
│       └── release.yml
└── specs/                  # SDD specification documents (this folder)
```

### Component Responsibilities

| Component | Responsibility |
|-----------|----------------|
| `SKILL.md` frontmatter | Declares skill identity, metadata, and trigger patterns |
| `VERSION` file | Single version source of truth for the repository |
| `sync-skill-versions.sh` | Reads VERSION, patches `metadata.version` in every SKILL.md |
| `ci-lint.sh` | Validates metadata completeness + YAML validity; called from CI and locally |
| `ci-release.sh` | Full release pipeline: preflight → sync → tag → push → GitHub release |
| `install.sh` | Installs all skills into `~/.bob/skills/` and agents into `~/.bob/agents/` |
| `install.ps1` | Windows equivalent of `install.sh` |
| `skills/release-prepare` | Analyzes git log, proposes version bump, writes RELEASE_NOTES.md |
| `skills/release-publish` | Tags the repo, runs build/release scripts |
| `modes/sdd-workflower.yaml` | Bob mode that orchestrates the end-to-end SDD task and release pipelines (replaces deprecated `task-run` and `release-run` skills) |
| `agent_personas/` directory | Holds persona Markdown files (`.md`) for skills that use subagents; governed by DEC-008 (migrated to `.md` in Phase 27) |

> **Note:** `skills/task-run` and `skills/release-run` have been deprecated and removed in Phase 25 (DEC-043); their orchestrations are superseded by the `sdd-workflower` mode (`modes/sdd-workflower.yaml`).

### Data Flow

```
git tag vX.Y.Z
     │
     ▼
release-publish / ci-release.sh runs sync-skill-versions.sh
     │
     ▼
VERSION file read  →  version string extracted
     │
     ▼
Each SKILL.md  →  metadata.version: "X.Y.Z"  (patch-in-place)
     │
     ▼
git commit "chore: sync skill versions to vX.Y.Z"
     │
     ▼
GitHub Actions release.yml uploads GitHub Release (tag-triggered)

━━━━ Install flow ━━━━

User: curl -fsSL .../install.sh | bash
     │
     ▼
Script fetches latest GitHub release tag (or uses $VERSION env var)
     │
     ▼
Clones repository at that tag (or downloads source tarball)
     │
     ▼
Copies skill dirs  →  ~/.bob/skills/<skill-name>/
Copies agent_personas/  →  ~/.bob/agents/
     │
     ▼
Prints confirmation + list of installed skills
```

---

## Data Model

### Entities

#### SKILL.md Frontmatter (required fields)

```yaml
---
name: <kebab-case>               # Unique skill identifier
description: >-                  # One+ sentence; trigger phrases included
  ...
metadata:
  author: <string>               # e.g. "Product Excellence Office"
  version: "<semver>"            # e.g. "1.0.0" — synced by release script
  display_name: <string>         # Human-readable title
  short_description: <string>    # One sentence shown in skill list UI
  iconName: <string>             # Icon identifier (e.g. "notebook", "tools")
  example_prompts:               # 3-5 example invocations
    - "..."
---
```

Optional metadata fields (allowed, not required):
- `argument-hint`: Short hint shown in command palette (e.g. `"[version, e.g. v1.9.0]"`)
- `user-invocable`: Boolean (default true)
- `disable-model-invocation`: Boolean (default false)

#### VERSION File

Plain text, single line, no `v` prefix. Example: `1.0.0`

### Invariants

- `metadata.version` in every SKILL.md must always equal the content of the `VERSION` file
  after a release commit.
- The `---` YAML frontmatter delimiters must always appear on their own lines (no trailing
  content on the same line as `---`).
- `name` must be kebab-case and match the containing directory name.

### Data Lifecycle

1. **Initial authoring**: `metadata.version` is set to `"1.0"` (placeholder) by the author.
2. **First release commit**: `sync-skill-versions.sh` overwrites placeholder with
   authoritative version from VERSION file.
3. **Subsequent releases**: Script applies in-place patch; only the version value changes.

---

## Interfaces & API Contracts

### `scripts/sync-skill-versions.sh` Interface

```bash
# Usage
./scripts/sync-skill-versions.sh [--dry-run]

# Exit codes
0   All SKILL.md files updated (or already up-to-date)
1   VERSION file not found
2   At least one SKILL.md produced invalid YAML after patching

# Dry-run output format
[DRY RUN] Would update: git-workflows/SKILL.md  1.0 -> 1.1.0
```

### SKILL.md Metadata Audit Output

The Phase 1 metadata audit (agent-assisted) produces findings in this format for each file:

```
FILE: <skill-dir>/SKILL.md
  MISSING: metadata.iconName
  MISSING: metadata.example_prompts
  MALFORMED: description (too short, no trigger phrases)
  OK: name, author, version, display_name, short_description
```

### Error Responses

| Condition | Script Behavior |
|-----------|-----------------|
| VERSION file missing | Print error, exit 1 |
| SKILL.md has no frontmatter | Print warning, skip file, continue |
| Post-patch YAML invalid | Print error with file path, exit 2 |
| version: line not found | Print warning, append version line after last metadata field |

---

## Failure Modes & Resilience

### Script Idempotency

The `sync-skill-versions.sh` script must be safe to run multiple times. If the version in
SKILL.md already matches VERSION, the file is not written (no git diff). This is verified
by comparing the `version:` value before and after substitution.

### Partial Failure Handling

If patching fails for one SKILL.md (e.g. invalid YAML produced), the script prints an error
and exits with code 2. It does not roll back already-written files — the caller (release
pipeline) is responsible for running `git checkout -- .` if the release should be aborted.

### Dry-Run Safety

The `--dry-run` flag makes the script completely read-only. It prints what would change but
writes nothing. This allows safe preview before a release commit.

---

## Security & Privacy

### Sensitive Data Handling

- No credentials, tokens, or API keys appear in any SKILL.md file or in the version-sync script.
- The VERSION file contains only a semver string.

### Logging Rules

- The script prints one line per modified file to stdout.
- Errors print to stderr.
- No file contents are printed to stdout (only file paths and version values).

---

## Observability

### Script Logging

```
Syncing skill versions to 1.1.0...
  Updated: git-workflows/SKILL.md
  Skipped (already 1.1.0): sdd-docs/SKILL.md
Done. 11 updated, 1 skipped.
```

### Validation

After every release commit, the CI/CD pipeline (Phase 2) or the release engineer manually
verifies that all SKILL.md files have the correct `metadata.version` using:

```bash
grep -r 'version:' */SKILL.md | grep -v '1.1.0'
# Should produce no output
```

> **pyyaml / virtual environment requirement:** `pyyaml` is not installed by default on
> macOS or many Linux distributions. All YAML validation commands that import `yaml` must
> use a virtual environment:
> ```bash
> VENV_DIR=$(mktemp -d)
> python3 -m venv "$VENV_DIR"
> "$VENV_DIR/bin/pip" install --quiet pyyaml
> # Use "$VENV_DIR/bin/python3" for any "import yaml" commands.
> rm -rf "$VENV_DIR"
> ```
> The `sync-skill-versions.sh` script itself does not import `yaml` — it uses pure regex
> patching — so it does **not** require this virtual environment.

---

## Risks & Tradeoffs

### Technical Risks

| ID | Risk | Severity | Probability | Mitigation |
|----|------|----------|-------------|------------|
| R-01 | `sed` behavior differs between macOS and GNU | M | M | Use `sed -i ''` (macOS) with fallback `sed -i` (Linux); or use `python3` for in-place edit |
| R-02 | SKILL.md body accidentally truncated by script | H | L | Script only modifies the `version:` line inside `---` delimiters; validate post-patch with `python3 yaml.safe_load` |
| R-03 | New skills added after Phase 1 audit miss metadata fields | M | M | Add lint check in Phase 2 CI gate |
| R-04 | `version:` appears in SKILL.md body (not just frontmatter) | L | L | Script only operates within first `---...---` block |

### Operational Risks

| ID | Risk | Mitigation |
|----|------|------------|
| R-05 | Release engineer forgets to run sync script | Integrate sync call into `release-publish` skill (Phase 1 exit criteria) |
| R-06 | VERSION file diverges from latest git tag | `release-publish` writes VERSION before tagging; enforced by script |

---

## Phase 29 — Skill Template Audit, Mandatory Rules Standardization & Template Alignment

**Target Release:** v1.23.0
**Status:** 🔵 In Progress
**Depends On:** Phase 28 complete (v1.22.0 released; post-Phase-28 patches v1.22.1–v1.22.2, `templates/skills/` additions, and new skills on `main`)

### Objectives

1. Audit all 20 existing skills in `skills/` against the canonical skill templates in `templates/skills/` (`SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md`, `skill-quality-checklist.md`, and `templates/skills/references/*`).
2. Highlight and confirm which skills would benefit from adopting the format, file structure, and contents of those templates, classifying each skill by recommended template variant and benefit tier before modifying any skill files.
3. Specifically audit every `SKILL.md` for mandatory rules — focusing on the `## ⚠️ Mandatory Rules` table, the mandatory `ask_followup_question` rule, the mandatory `spawn_subagent` offload rule, and the `## Subagent Delegation` section — clearly documenting which skills have these rules today and which do not.
4. Apply the confirmed template changes across `skills/*/SKILL.md` so every qualifying skill carries standardized frontmatter, `## ⚠️ Mandatory Rules`, `## Subagent Delegation` (when `uses_subagents: true`), and template-aligned sections while respecting the 500-line `SKILL.md` budget.
5. Align `skills/*/references/` files (especially `subagent-guide.md`, `companion-skills.md`, `troubleshooting.md`, and `## Contents` tables of contents) and missing skill `README.md` files to meet the standards in `templates/skills/`.
6. Verify all updated skills with `scripts/validate-skill.sh`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-validate-openers.sh`, and extend local/CI validation where appropriate.
7. Refresh repository documentation (`README.md`, `docs/ARCHITECTURE.md`, `skills/AGENT.md`, `specs/constitution.md`, `specs/spec-index.md`) to reflect the 20-skill inventory and template-conformance standards.
8. Complete release rotation for `1.23.0`.

### Current State and Assumptions

**Verified current state (inspected during planning):**

- `templates/skills/` contains 11 canonical template files (plus companion `.doc.md` authoring aids and `README.md`):
  - Root templates: `SKILL.md` (base), `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md`, `skill-quality-checklist.md`, `install-test-report.md.template`.
  - `references/` templates: `companion-skills.md`, `cross-skill-map.md`, `file-output.md`, `subagent-guide.md`, `troubleshooting.md`.
- `skills/` currently contains **20 skill directories** (the 17 Phase 28 skills plus 3 newly added skills on `main`: `github-cli`, `persona-creator`, `skill-creator`):
  - **13 skills declare `uses_subagents: true`:** `go-qa` (416 lines), `python-qa` (434), `quick-commit` (211), `release-prepare` (334), `release-publish` (337), `rust-qa` (475), `sdd-docs` (286), `sdd-plan-next-phase` (281), `sdd-populate-tasks` (284), `sdd-rotate-phase` (329), `sdd-status` (173), `sdd-validate` (275), `task-verify` (115).
  - **7 skills declare `uses_subagents: false`:** `git-workflows` (233 lines), `github-cli` (401), `persona-creator` (498), `skill-creator` (483), `task-commit` (146), `task-implement` (107), `task-merge` (247).
- **Mandatory Rules gap (`## ⚠️ Mandatory Rules`, `ask_followup_question`, and `spawn_subagent`):**
  - **0 of 20** skills currently have the canonical `## ⚠️ Mandatory Rules` two-column table (`Rule | ❌ Never do this`) defined in `templates/skills/SKILL.md`. Only two skills have ad-hoc mandatory/critical sections (`sdd-rotate-phase` has `## ⚠️ Mandatory File Placement Rule`; `skill-creator` has `## CRITICAL: Loop Prevention`).
  - **Only 3 of 20** skills (`persona-creator`, `release-prepare`, `release-publish`) currently mention `ask_followup_question` in `SKILL.md`; **17 of 20** omit it entirely.
  - **0 of 13** `uses_subagents: true` skills currently include the bold mandatory `spawn_subagent` offload row in a `## ⚠️ Mandatory Rules` table or the dedicated `## Subagent Delegation` section (inline-execution prohibition, canonical `spawn_subagent` call block, persona existence check, output verification, and max-2-attempt failure fallback).
  - **Discrepancy in `quick-commit`:** `skills/quick-commit/SKILL.md` declares `uses_subagents: true` and has `references/subagent-guide.md`, yet its `SKILL.md` body does **not** reference `spawn_subagent` at all.
- **Structural & `references/` gaps:**
  - `## Operating Assumptions` is present in only **4 of 20** skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`).
  - `## Companion Skills and Agent Personas` is present in **17 of 20** skills: missing in the 3 newly added skills (`github-cli`, `persona-creator`, `skill-creator`) and misplaced at the top of `task-merge/SKILL.md` instead of the bottom.
  - Skill `README.md` is present in **18 of 20** skills: missing in `persona-creator` and `skill-creator`.
  - Line-budget pressure: `persona-creator` (498 lines), `skill-creator` (483 lines), and `rust-qa` (475 lines) are near the 500-line `SKILL.md` cap; adding template sections will require moving excess prose into `references/`.
  - Almost all `skills/*/references/*.md` files lack the `## Contents` TOC section required by `templates/skills/skill-quality-checklist.md` §8 and `templates/skills/references/*.md`.
  - `references/troubleshooting.md` is absent in 9 skills (`github-cli`, `go-qa`, `persona-creator`, `python-qa`, `quick-commit`, `release-prepare`, `release-publish`, `rust-qa`, `skill-creator`); `references/companion-skills.md` is absent in 3 skills (`github-cli`, `persona-creator`, `skill-creator`).
  - `skills/github-cli/references/` contains a `README.md` rather than standard template reference files (`companion-skills.md`, `troubleshooting.md`).
- **Template provenance note:** `templates/skills/` carries some upstream wording referencing `support-troubleshooter-agent`, tiered paths (`skills/<tier>/<name>/` with `core/` and `specialized/`), and support-domain example personas in `templates/skills/references/subagent-guide.md`. This repository uses a flat `skills/<skill-name>/` directory layout.

**Assumptions (to be confirmed during implementation):**

- ASSUMPTION-P29-01: `sdd-workflower-agent` retains its flat `skills/<skill-name>/` layout (no migration to `skills/core/` or `skills/specialized/` subdirectories). Template variants (`SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md`) are used as structural content blueprints while preserving flat paths.
- ASSUMPTION-P29-02: `templates/skills/` itself is treated as the authoritative standard for this phase and is not rewritten unless a decision task explicitly authorizes adapting upstream `support-troubleshooter-agent` placeholders to `sdd-workflower-agent`.
- ASSUMPTION-P29-03: The three newly added skills (`github-cli`, `persona-creator`, `skill-creator`) are in scope for the audit (WS-A); whether `persona-creator` and `skill-creator` (which bundle external `eval-viewer/`, `scripts/`, and `agents/` assets) receive full template restructuring or targeted mandatory-rules/metadata alignment is decided at the WS-A confirmation gate.
- ASSUMPTION-P29-04: The 500-line cap on `SKILL.md` (frontmatter + body) remains enforced; any skill whose template additions would exceed 500 lines must extract detailed reference material into `references/` and link to it.

### Deliverables

#### Workstream A — Full Skill-vs-Template Audit & Gap Matrix

Perform a complete, evidence-based audit of all 20 skills in `skills/` against `templates/skills/` and `templates/skills/skill-quality-checklist.md`, producing `specs/t29-01-skill-template-audit.md`.

**Required audit dimensions per skill:**

1. **Template Variant Fit** — recommend `SKILL.md` (base), `SKILL.core.md` (workflow-stage skills like SDD/task/release pipelines), `SKILL.specialized.md` (scenario-specific skills like `go-qa`, `python-qa`, `rust-qa`, `github-cli`), or `SKILL.minimal.md` (concise single-purpose skills), adapted for flat `skills/<name>/`.
2. **Mandatory Rules & `spawn_subagent` Audit Matrix** — explicitly classify every skill on:
   - Has `## ⚠️ Mandatory Rules` table (`Yes` / `No` / `Ad-hoc`)
   - Has mandatory `ask_followup_question` rule row (`Yes` / `No`)
   - Declares `uses_subagents` (`true` / `false`)
   - Has bold mandatory `spawn_subagent` offload rule row in `## ⚠️ Mandatory Rules` (`Yes` / `No` / `N/A`)
   - Has dedicated `## Subagent Delegation` section with inline-prohibition + failure-fallback contract (`Yes` / `No` / `N/A`)
   - Body actually invokes/documents `spawn_subagent` consistent with `uses_subagents` (`Yes` / `Mismatch` / `N/A`)
3. **File Structure & `references/` Audit** — check presence and template conformance of `README.md`, `references/subagent-guide.md`, `references/companion-skills.md`, `references/troubleshooting.md`, `references/cross-skill-map.md` (where applicable), `references/file-output.md` (for skills that persist files), `## Contents` TOCs in every `references/*.md`, and current `SKILL.md` line count vs. 500-line cap.
4. **Benefit Classification & Confirmation Gate** — classify each skill as **High Benefit**, **Medium Benefit**, **Low Benefit**, or **Targeted / Exempt (with rationale)** and obtain explicit confirmation before starting WS-B through WS-D.

**Baseline inventory snapshot (to be verified and expanded in `specs/t29-01-skill-template-audit.md`):**

| Skill | Lines | `uses_subagents` | `## ⚠️ Mandatory Rules` | `ask_followup_question` | `spawn_subagent` in body | `## Subagent Delegation` | `README.md` |
|---|---:|---|---|---|---|---|---|
| `git-workflows` | 233 | `false` | No | No | No (N/A) | N/A | Yes |
| `github-cli` | 401 | `false` | No | No | No (N/A) | N/A | Yes |
| `go-qa` | 416 | `true` | No | No | Yes | No | Yes |
| `persona-creator` | 498 | `false` | No | Yes | No (N/A) | N/A | **No** |
| `python-qa` | 434 | `true` | No | No | Yes | No | Yes |
| `quick-commit` | 211 | `true` | No | No | **No (Mismatch)** | No | Yes |
| `release-prepare` | 334 | `true` | No | Yes | Yes | No | Yes |
| `release-publish` | 337 | `true` | No | Yes | Yes | No | Yes |
| `rust-qa` | 475 | `true` | No | No | Yes | No | Yes |
| `sdd-docs` | 286 | `true` | No | No | Yes | No | Yes |
| `sdd-plan-next-phase` | 281 | `true` | No | No | Yes | No | Yes |
| `sdd-populate-tasks` | 284 | `true` | No | No | Yes | No | Yes |
| `sdd-rotate-phase` | 329 | `true` | Ad-hoc | No | Yes | No | Yes |
| `sdd-status` | 173 | `true` | No | No | Yes | No | Yes |
| `sdd-validate` | 275 | `true` | No | No | Yes | No | Yes |
| `skill-creator` | 483 | `false` | Ad-hoc | No | No (N/A) | N/A | **No** |
| `task-commit` | 146 | `false` | No | No | No (N/A) | N/A | Yes |
| `task-implement` | 107 | `false` | No | No | No (N/A) | N/A | Yes |
| `task-merge` | 247 | `false` | No | No | No (N/A) | N/A | Yes |
| `task-verify` | 115 | `true` | No | No | Yes | No | Yes |

Validation:
```bash
test -s specs/t29-01-skill-template-audit.md
for d in skills/*/; do
  name=$(basename "$d")
  grep -q "$name" specs/t29-01-skill-template-audit.md || echo "MISSING FROM AUDIT: $name"
done   # no output = all 20 skills audited
```

#### Workstream B — Mandatory Rules & Subagent Delegation Standardization (`SKILL.md`)

For every skill confirmed in WS-A:

1. **Add canonical `## ⚠️ Mandatory Rules` table (`Rule | ❌ Never do this`):**
   - Row 1 (all confirmed skills): `Always call \`ask_followup_question\` when presenting options to the user or when approval is required before the next step.` | `Do not ask in plain prose or proceed without an explicit answer.`
   - Row 2 (all `uses_subagents: true` skills): bold mandatory delegation row matching `templates/skills/SKILL.md`:
     `**YOU MUST ALWAYS OFFLOAD AND DELEGATE <DELEGATED WORK> TO SUBAGENTS THROUGH THE \`spawn_subagent\` TOOL, using the \`<persona-name>\` agent persona, as a NON-NEGOTIABLE requirement.**` | `**NEVER do the <delegated work> inline on the parent thread when input is valid and the persona is available. Never bypass \`spawn_subagent\`.**`
   - Preserve any existing skill-specific non-negotiable constraints (e.g., `sdd-rotate-phase`'s mandatory file placement rule, `skill-creator`'s loop prevention rule) as additional rows in the table.
2. **Add canonical `## Subagent Delegation` section for all `uses_subagents: true` skills (13 skills):**
   - State that `uses_subagents` is `true` and delegation is a **STRICT, NON-NEGOTIABLE MANDATORY RULE**.
   - Explicitly prohibit inline execution on the parent thread when input is valid and the persona is available.
   - Include the canonical `spawn_subagent` call block with `Act as the <persona-name> agent persona.` and link to `references/subagent-guide.md`.
   - Document persona existence check, output verification, re-delegation once on failure, and the max-2-attempts failure fallback rule.
   - Resolve the `quick-commit` mismatch so its `SKILL.md` body explicitly delegates via `spawn_subagent` (matching `uses_subagents: true` and `skills/quick-commit/references/subagent-guide.md`).
3. **Verify `uses_subagents: false` skills (7 skills):**
   - Ensure no `## Subagent Delegation` section and no `spawn_subagent` calls appear in the `SKILL.md` body.
   - Ensure `### Subagent Usage Patterns` reads `N/A — this skill runs entirely in the main context.`

Validation:
```bash
# All confirmed skills have ## ⚠️ Mandatory Rules and ask_followup_question
grep -L "## ⚠️ Mandatory Rules" skills/*/SKILL.md
grep -L "ask_followup_question" skills/*/SKILL.md

# Every uses_subagents: true skill has ## Subagent Delegation and bold offload row
for f in skills/*/SKILL.md; do
  if awk '/^---$/{n++; next} n==1{print}' "$f" | grep -q "uses_subagents: true"; then
    grep -q "## Subagent Delegation" "$f" || echo "MISSING Subagent Delegation: $f"
    grep -q "YOU MUST ALWAYS OFFLOAD AND DELEGATE" "$f" || echo "MISSING Mandatory Offload Row: $f"
    grep -q "spawn_subagent" "$f" || echo "MISSING spawn_subagent: $f"
  fi
done   # no output = all compliant
```

#### Workstream C — `SKILL.md` Structure, Frontmatter & Line-Budget Alignment

For every skill confirmed in WS-A, align `SKILL.md` with its chosen template variant from `templates/skills/` and `templates/skills/skill-quality-checklist.md`:

1. **Frontmatter completeness & field order:** verify exact order `name` → `description` → `metadata` (`author`, `version`, `display_name`, `short_description`, `iconName`, `example_prompts`, `uses_subagents`), quoted `"Product Excellence Office"` author, quoted semver `version`, and 3–5 `example_prompts`.
2. **Canonical body structure:**
   - Top-level intro paragraph + links to `references/companion-skills.md` and `references/troubleshooting.md` (where present).
   - Tier-appropriate orientation sections (`## Position in the Workflow` / `## Hand-off` for workflow-stage skills; `## Use When` / `## Do Not Use When` / `## Routed From` for specialized skills) where confirmed beneficial by WS-A.
   - `## Operating Assumptions`, `## ⚠️ Mandatory Rules`, `## Workflow`, optional `## Output Location` / `## Output Format`, `## Subagent Delegation` (if `uses_subagents: true`), and bottom-placed `## Companion Skills and Agent Personas` (plain skill names only, no Markdown links or inline-code cells).
   - Fix `skills/task-merge/SKILL.md` so `## Companion Skills and Agent Personas` moves from the top to the bottom.
   - Add `## Companion Skills and Agent Personas` to `github-cli`, `persona-creator`, and `skill-creator` where confirmed in WS-A.
3. **Line-budget enforcement (< 500 lines):**
   - For skills near the cap (`persona-creator` 498, `skill-creator` 483, `rust-qa` 475, `python-qa` 434, `go-qa` 416, `github-cli` 401), extract verbose examples, checklists, or reference tables into `references/` and link them so every `SKILL.md` stays comfortably under 500 lines.
4. **Portability contract:** verify zero absolute paths, zero tier-folder paths (`skills/core/`, `skills/specialized/`), zero links outside the skill's own directory, and language identifiers on all fenced code blocks.

Validation:
```bash
# Line budget check (<= 500 lines)
for f in skills/*/SKILL.md; do
  lines=$(wc -l < "$f")
  [ "$lines" -le 500 ] || echo "OVER 500 LINES ($lines): $f"
done   # no output = all within budget

# Portability check (no tier paths or cross-skill relative links)
grep -rn "skills/core/\|skills/specialized/" skills/*/SKILL.md   # no output
grep -n "\[.*\](.*SKILL\.md)" skills/*/SKILL.md                  # no output
```

#### Workstream D — `references/` & Skill Directory Structure Alignment

Align the directory contents and `references/` files of all confirmed skills with `templates/skills/references/`:

1. **`references/subagent-guide.md` alignment (all 13 `uses_subagents: true` skills):**
   - Ensure `## Contents` TOC, `## Persona inventory` (personas referenced by name only), `## Required opener format`, and `## Validation` sections align with `templates/skills/references/subagent-guide.md`.
   - Ensure every persona section's `### When to Spawn` uses the mandatory delegation wording (`Delegation is mandatory: ALWAYS spawn this persona through \`spawn_subagent\`...`) and documents the max-2-attempts failure fallback.
   - Verify all `spawn_subagent` description blocks retain canonical `**Act as the <persona> agent persona.**` openers and pass `scripts/ci-validate-openers.sh`.
2. **`## Contents` TOCs across `references/*.md`:**
   - Add a valid `## Contents` section with anchor links to every `references/*.md` file in confirmed skills (per `templates/skills/skill-quality-checklist.md` §8).
3. **Missing reference documents & skill `README.md` files:**
   - Add `references/troubleshooting.md` (Symptom / Diagnosis / Remediation format per `templates/skills/references/troubleshooting.md`) and `references/companion-skills.md` (per `templates/skills/references/companion-skills.md`) for confirmed skills that lack them.
   - Add `references/file-output.md` (per `templates/skills/references/file-output.md`) where confirmed beneficial for skills that persist files (e.g., `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `release-prepare`).
   - Add missing `README.md` files for `skills/persona-creator/README.md` and `skills/skill-creator/README.md` conforming to the repository's skill README benchmark.
   - Ensure every skill's `references/` directory exists and every file linked from `SKILL.md` exists on disk.

Validation:
```bash
# Every skill has README.md
for d in skills/*/; do [ -f "${d}README.md" ] || echo "MISSING README: $d"; done

# Check references/*.md for ## Contents
for f in skills/*/references/*.md; do
  grep -q "^## Contents" "$f" || echo "MISSING ## Contents: $f"
done

# Opener validation across all skills
./scripts/ci-validate-openers.sh --self-test && ./scripts/ci-validate-openers.sh
```

#### Workstream E — Validation & CI Alignment

1. Run the full local validation suite across all 20 skills:
   - `scripts/validate-skill.sh` on every `skills/<name>` directory.
   - `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-validate-openers.sh`.
2. Evaluate and (if confirmed) extend `scripts/validate-skill.sh` / `scripts/ci-lint.sh` to check:
   - Presence of `## ⚠️ Mandatory Rules` table with `ask_followup_question`.
   - When `uses_subagents: true`: presence of `## Subagent Delegation` and the mandatory `spawn_subagent` offload instruction in `SKILL.md`.
   - Presence of `## Contents` in `references/*.md` files.
3. Confirm `.github/workflows/skill-lint.yml` covers all updated checks cleanly with zero regressions.

Validation:
```bash
./scripts/ci-lint.sh
./scripts/ci-validate.sh
./scripts/ci-validate-openers.sh --self-test
./scripts/ci-validate-openers.sh
for d in skills/*/; do ./scripts/validate-skill.sh "$d"; done
```

#### Workstream F — Documentation & Governance Refresh

| File | Change |
|---|---|
| `README.md` | Update skill count/inventory to 20 skills; reference `templates/skills/` authoring standard; target version `1.23.0` |
| `docs/ARCHITECTURE.md` | Update `skills/` layout to include `github-cli`, `persona-creator`, `skill-creator`; document template conformance and mandatory rules contract |
| `skills/AGENT.md` | Document `templates/skills/` alignment, `## ⚠️ Mandatory Rules` (`ask_followup_question` + `spawn_subagent`), `## Subagent Delegation`, and `references/` `## Contents` standard |
| `specs/constitution.md` | Codify the mandatory rules table, subagent delegation section requirement for `uses_subagents: true` skills, and `references/` `## Contents` rule |
| `specs/spec-index.md` | Register `specs/t29-01-skill-template-audit.md` and any other Phase 29 spec artifacts |

#### Workstream G — Release Rotation for `1.23.0`

At phase close: update `VERSION` → `1.23.0`; run `scripts/sync-skill-versions.sh`; update `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`; update `specs/plan.md` Phase 29 status → `✅ Complete`; verify all CI and validation scripts exit 0; create phase snapshot `specs/phases/phase-29/`; tag `v1.23.0`; publish GitHub release.

### Cross-Reference and Impact Analysis

**Files to create:**

- `specs/t29-01-skill-template-audit.md` (WS-A audit report and gap matrix)
- `skills/persona-creator/README.md`, `skills/skill-creator/README.md` (WS-D, pending WS-A confirmation)
- Missing `skills/*/references/troubleshooting.md`, `skills/*/references/companion-skills.md`, and `skills/*/references/file-output.md` files for confirmed skills (WS-D)
- `specs/phases/phase-29/` frozen snapshot files at release close (WS-G)

**Files to modify:**

- All confirmed `skills/*/SKILL.md` files (up to 20 skills) (WS-B, WS-C)
- All confirmed `skills/*/references/*.md` files (including all 13 `references/subagent-guide.md` files) (WS-D)
- `scripts/validate-skill.sh`, `scripts/ci-lint.sh` (WS-E, if validation checks are extended)
- `README.md`, `docs/ARCHITECTURE.md`, `skills/AGENT.md`, `specs/constitution.md`, `specs/spec-index.md` (WS-F)
- `VERSION`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`, `specs/plan.md` (WS-G)

**Files inspected and determined unaffected:**

- `agent_personas/*.md` (persona definitions are not redesigned in Phase 29)
- `rules/01-critical.md` through `rules/04-documentation.md` (no rule renames or rule-content changes)
- `modes/sdd-workflower.yaml` (canonical opener and personas already standardized in Phase 28)
- `install.sh` and `install.ps1` (dynamic skill discovery already picks up all `skills/*/SKILL.md` automatically)
- `templates/modes/` (out of scope for Phase 29)
- All `specs/phases/**/` frozen snapshots

**Discrepancies requiring decision tasks during implementation:**

- **DEC-NEEDED-P29-01 (`quick-commit` subagent mismatch):** `skills/quick-commit/SKILL.md` declares `uses_subagents: true` and includes `references/subagent-guide.md`, yet its `SKILL.md` body never references `spawn_subagent`. Decide during WS-A whether to add mandatory `spawn_subagent` delegation to `quick-commit/SKILL.md` (recommended default) or set `uses_subagents: false`.
- **DEC-NEEDED-P29-02 (External-origin skills scope — `persona-creator`, `skill-creator`, `github-cli`):** `persona-creator` (498 lines) and `skill-creator` (483 lines) bundle standalone scripts, eval viewers, and internal `agents/` directories. Decide during WS-A whether to apply full template restructuring (moving prose to `references/` to stay under 500 lines) or targeted alignment (`## ⚠️ Mandatory Rules`, `README.md`, `## Companion Skills and Agent Personas`).
- **DEC-NEEDED-P29-03 (`templates/skills/` upstream references):** `templates/skills/README.md` and `templates/skills/references/subagent-guide.md` still contain `support-troubleshooter-agent` and `skills/<tier>/<name>/` wording. Decide whether to leave `templates/skills/` untouched in Phase 29 (recommended default to keep scope focused on `skills/`) or track a follow-up cleanup task.

### Non-Goals for Phase 29

- Not reorganizing `skills/` from a flat `skills/<name>/` layout into tiered `skills/core/` or `skills/specialized/` subdirectories.
- Not redesigning or authoring new `agent_personas/*.md` files.
- Not modifying `modes/sdd-workflower.yaml` or `templates/modes/`.
- Not modifying `install.sh` or `install.ps1`.
- Not rewriting archived phase history under `specs/phases/`.
- Not creating the `v1.23.0` Git tag during planning.

### Dependencies

**Phase-level prerequisite:** Phase 28 complete (v1.22.0 released; post-Phase-28 patches v1.22.1–v1.22.2 and template/skill additions merged to `main`). ✅ Confirmed.

**Workstream dependency ordering:**

1. WS-A (audit & gap matrix) must complete first and receive confirmation of which skills will be updated.
2. WS-B (mandatory rules & subagent delegation), WS-C (`SKILL.md` structure & line budget), and WS-D (`references/` & directory alignment) depend on WS-A confirmation and may proceed in coordinated per-skill batches (e.g., SDD skills, QA skills, task skills, release/git skills, newly added skills).
3. WS-E (validation & CI alignment) runs after WS-B, WS-C, and WS-D complete.
4. WS-F (documentation & governance refresh) runs after WS-B through WS-E stabilize.
5. WS-G (release rotation for `1.23.0`) is terminal — all prior workstreams must complete first.

### Risks and Migration Considerations

| ID | Risk | Severity | Probability | Mitigation |
|---|---|---|---|---|
| R-P29-01 | Adding `## ⚠️ Mandatory Rules` and `## Subagent Delegation` pushes near-limit skills (`persona-creator`, `skill-creator`, `rust-qa`, `python-qa`, `go-qa`) over the 500-line `SKILL.md` cap | H | H | Audit exact line headroom in WS-A; extract verbose prose/tables into `references/` before or alongside adding mandatory sections in WS-C |
| R-P29-02 | Applying template structure blindly degrades specialized workflows in external-origin skills (`persona-creator`, `skill-creator`, `github-cli`) | M | M | Use WS-A confirmation gate (DEC-NEEDED-P29-02) to choose full vs. targeted adoption per skill |
| R-P29-03 | Template examples referencing `skills/<tier>/<name>/` or `support-troubleshooter-agent` personas leak into `sdd-workflower-agent` skills | H | M | Enforce portability grep checks in WS-C and `ci-validate-openers.sh` in WS-E to guarantee only valid `agent_personas/*.md` names and flat skill references are used |
| R-P29-04 | Editing `references/subagent-guide.md` accidentally breaks canonical opener syntax | M | L | Run `./scripts/ci-validate-openers.sh` after every batch of `subagent-guide.md` edits |
| R-P29-05 | Adding `## Contents` TOCs across ~90+ `references/*.md` files introduces broken anchor links | L | M | Generate TOC anchors mechanically from actual H2 headings and verify against headings |
| R-P29-06 | Stricter `validate-skill.sh` checks fail on skills intentionally exempted in WS-A | M | M | Finalize WS-A exemptions before tightening CI/local validation rules in WS-E |

**Rollback considerations:**
- All changes are scoped to Markdown files in `skills/`, documentation, optional validation script additions, and release metadata; every batch can be reverted cleanly per skill via `git revert`.
- Because `install.sh` and `install.ps1` dynamically discover `skills/*/SKILL.md` and copy `references/`, no installer rollback is required.

### Exit Criteria

- [x] `specs/t29-01-skill-template-audit.md` exists and audits all 20 skills in `skills/` against `templates/skills/`, explicitly detailing mandatory rules (`ask_followup_question`, `spawn_subagent`, `## Subagent Delegation`), file structure, `references/`, and recommended template variants.
- [x] Confirmation gate completed for which skills receive full vs. targeted template alignment (including DEC-NEEDED-P29-01 and DEC-NEEDED-P29-02).
- [x] Every confirmed skill's `SKILL.md` contains the canonical `## ⚠️ Mandatory Rules` table with the mandatory `ask_followup_question` rule row.
- [x] Every confirmed `uses_subagents: true` skill's `SKILL.md` contains the bold mandatory `spawn_subagent` offload row in `## ⚠️ Mandatory Rules` and the canonical `## Subagent Delegation` section.
- [x] `quick-commit` `uses_subagents` / `spawn_subagent` mismatch is resolved cleanly.
- [x] Every `uses_subagents: false` skill contains no `spawn_subagent` calls in its `SKILL.md` body and documents `N/A — this skill runs entirely in the main context.`
- [x] Every `SKILL.md` in `skills/` is ≤ 500 lines and satisfies the portability contract (no absolute paths, no tier-folder paths, no links outside the skill directory).
- [x] All confirmed skills' `references/subagent-guide.md`, `references/companion-skills.md`, `references/troubleshooting.md`, and `## Contents` TOCs meet `templates/skills/` standards.
- [x] All 20 skills have a `README.md` (including `persona-creator` and `skill-creator` if confirmed in WS-A).
- [ ] `scripts/validate-skill.sh` passes for all 20 skills; `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-validate-openers.sh` exit 0.
- [ ] `README.md`, `docs/ARCHITECTURE.md`, `skills/AGENT.md`, `specs/constitution.md`, and `specs/spec-index.md` reflect the post-Phase-29 state.
- [ ] Phase 29 snapshot committed to `specs/phases/phase-29/`.
- [ ] `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` updated with Phase 29 entries.
- [ ] `VERSION` → `1.23.0`; all 20 `SKILL.md` files synced via `scripts/sync-skill-versions.sh`.
- [ ] `v1.23.0` tag published and GitHub release visible.
- [ ] Phase 29 status set to `✅ Complete` only after all above gates pass with evidence.
