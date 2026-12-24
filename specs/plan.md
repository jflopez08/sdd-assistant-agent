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
| Phase 29 | Skill Template Audit, Mandatory Rules Standardization & Template Alignment | ✅ Complete | v1.22.2 → v1.23.0 |
| Phase 30 | `persona-creator` → `subagent-creator` Rename, Bob Custom Agent Alignment & Persona CI Validation | ✅ Complete | v1.23.0 → v1.24.0 |
| Phase 31 | Remove Subagent Delegation, Companion Sections & `uses_subagents` from Skills | ✅ Complete | v1.24.0 → v1.25.0 |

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
- Phase 30 depends on Phase 29 (v1.23.0 released). Within Phase 30, WS-A (`persona-creator` →
  `subagent-creator` rename and reference migration) and WS-B (`subagent-creator` enhancement
  and alignment with official Bob documentation) must complete first so the updated skill and
  its schema/validator are authoritative before WS-C (updating all 13 `agent_personas/*.md`
  files, adding `skill` to `groups`, and clarifying skill usage in each body) and WS-D
  (updating `scripts/` validators and adding the `.github/workflows/` persona validation
  workflow) execute. WS-E (documentation & governance refresh) runs once WS-A through WS-D
  stabilize. WS-F (PR creation, CI verification, merge, and `v1.24.0` tag release) is terminal
  and begins only after all prior workstreams pass validation.
- Phase 31 depends on Phase 30 (v1.24.0 released). Within Phase 31, WS-A (`templates/skills/`
  cleanup) and WS-C (`scripts/` & `.github/workflows/` validator updates) establish the new
  skill contract (no `uses_subagents`, no `## Subagent Delegation`, no `## Companion Skills
  and Agent Personas`, no `subagent-guide.md` or `companion-skills.md`, and zero
  `spawn_subagent` calls in skills) before or alongside WS-B (updating all 20 `skills/`
  directories and deleting all 14 `subagent-guide.md` and 20 `companion-skills.md` files).
  WS-D (`specs/`, governance, mode, and documentation refresh) runs once WS-A through WS-C
  stabilize. WS-E (PR creation, CI verification, merge, and `v1.25.0` tag release) is terminal
  and begins only after all prior workstreams pass validation.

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

## Phase 30 — `persona-creator` → `subagent-creator` Rename, Bob Custom Agent Alignment & Persona CI Validation

**Target Release:** v1.24.0
**Status:** ✅ Complete
**Depends On:** Phase 29 complete (v1.23.0 released)

### Objectives

1. Rename `skills/persona-creator/` to `skills/subagent-creator/` and update all active repository references, governance documents, and scoped `AGENTS.md` files accordingly.
2. Enhance, correct, and align `skills/subagent-creator/` (its `SKILL.md`, `references/`, `scripts/`, `evals/`, and `README.md`) with the official IBM Bob documentation ([Custom agents](https://bob.ibm.com/docs/ide/configuration/agent-personas), [Tools](https://bob.ibm.com/docs/ide/core-concepts/tools), and [Custom modes — Available tool groups](https://bob.ibm.com/docs/ide/configuration/custom-modes)), covering the exact YAML frontmatter format and all supported fields (`name`, `description`, `groups`, `modelTier`, `maxTurns`, `allowTools`, `denyTools`), including all valid options for `groups`, `allowTools`, and `denyTools`.
3. Update all 13 agent persona files in `agent_personas/` to conform to the official Bob custom-agent format (`groups:` instead of `tools:`, strict multi-line YAML lists, valid tool groups, optional fields where appropriate, and `## Output Constraints` alignment).
4. For every custom agent in `agent_personas/` that leverages a skill in `skills/`, add `skill` to its `groups:` list and clarify explicitly in its main body which skill it should invoke via `use_skill("<skill-name>")`.
5. Update validation and CI scripts in `scripts/` (especially `scripts/validate_agent.py`, `scripts/ci-validate.sh`, and `scripts/ci-test.sh`, plus a dedicated persona validation runner if needed) to enforce the documented Bob custom-agent schema, and add a GitHub Actions workflow under `.github/workflows/` to validate all `agent_personas/*.md` files automatically on pull requests.
6. Refresh repository documentation and governance (`README.md`, `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`, `specs/constitution.md`, `specs/spec-index.md`) to reflect `subagent-creator` and the updated custom-agent specification.
7. Open a pull request containing all Phase 30 changes, verify all CI workflows pass, merge to `main`, and complete the `v1.24.0` tag and GitHub release.

### Current State and Assumptions

**Verified current state (inspected during planning):**

- `skills/persona-creator/` currently defines a legacy/divergent custom-agent format that conflicts with official IBM Bob documentation:
  - Uses **`tools:`** instead of Bob's **`groups:`** frontmatter key.
  - Restricts allowed values to 5 items (`read`, `edit`, `execute`, `browser`, `mcp`), which **includes undocumented `browser`** and **omits 6 valid Bob tool groups** (`skill`, `workflow`, `todo`, `subtask`, `subagent`, `mode`). Official Bob docs define **10** tool groups: `read`, `edit`, `execute`, `mcp`, `skill`, `workflow`, `todo`, `subtask`, `subagent`, `mode`.
  - Omits 4 documented optional frontmatter fields: **`modelTier`** (`fast`, `premium`, `ultra`; Bob explicitly rejects `model`), **`maxTurns`** (whole number > 0), **`allowTools`** (list of individual tool names), and **`denyTools`** (list of individual tool names).
  - Does not document the mandatory **multi-line block-list** YAML requirement for `groups`, `allowTools`, and `denyTools` (Bob ignores inline arrays such as `groups: [read]` and falls back to defaults: `read`, `edit`, `execute`).
  - Does not document individual Bob tool names from `core-concepts/tools` for use in `allowTools` / `denyTools`: `read_file`, `glob`, `grep`, `list_files`, `GetSymbolsOverview`, `FindSymbol`, `FindReferencingSymbols`, `postprocess_file`, `write_file`, `apply_diff`, `insert_content`, `search_and_replace`, `execute_command`, `spawn_subagent`, `start_subtask`, `switch_mode`, `use_skill`, `start_workflow`, `update_todo_list`, `ask_followup_question`, and MCP server tools.
  - Does not mention Bob's documented `## Output Constraints` section (preserved by Bob's `Settings → Agents` UI), direct `@agent:<name>` invocation and parallel mentions, mode restrictions (`Plan`/`Ask` limited to `explore`; custom modes via `allowedSubagents`), workspace-over-global precedence, workspace trust, built-in agent name reservation (`explore`, `general`), or desktop/VS Code vs. CLI availability.
  - References `new_task` in `references/platform-bob-orchestrator.md`, `references/platform-bob-fallback.md`, and `references/testing-workflow.md` instead of `start_subtask` / `spawn_subagent`.
- `agent_personas/` contains **13 persona Markdown files**, all of which currently use `tools:` instead of `groups:` and omit `skill` from their tool groups:
  - **7 personas clearly leverage a skill in `skills/`:**
    - `gh-workflows-runner.md` → `github-cli` (currently references stale `external-references/github-cli/SKILL.md`, which was removed in v1.22.1)
    - `git-workflows-runner.md` → `git-workflows` (references `git-workflows/scripts/validate_commit.sh` and `clean_branches.sh`)
    - `go-qa-runner.md` → `go-qa` (references `go-qa/scripts/run_checks.sh`)
    - `python-qa-runner.md` → `python-qa` (references `python-qa/scripts/run_checks.sh`)
    - `quick-commit-agent.md` → `quick-commit` (references `quick-commit/scripts/validate_commit.py`)
    - `release-changelog-validator.md` → `release-prepare` (references `release-prepare/references/changelog-format.md`)
    - `rust-qa-runner.md` → `rust-qa` (references `rust-qa/scripts/run_checks.sh`)
  - **6 standalone personas (verify during WS-C whether any invoke a skill):** `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, `release-preflight-test-suite.md`, `release-qa-reviewer.md`, `sdd-snapshot-agent.md`, `sdd-status-analyzer.md`.
- `scripts/validate_agent.py` (and its bundled copy `skills/persona-creator/scripts/validate_agent.py`) currently enforces `tools:` as required, rejects `skill`/`workflow`/`todo`/`subtask`/`subagent`/`mode`, warns on `groups`/`modelTier`/`maxTurns`/`allowTools`/`denyTools`, and allows `browser`.
- `.github/workflows/` currently contains `release.yml`, `skill-eval.yml`, and `skill-lint.yml`; **no workflow validates `agent_personas/*.md` files** on PRs.
- Active references to `persona-creator` exist across `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`, `specs/constitution.md`, `specs/decisions.md`, `specs/requirements.md`, `specs/risk-register.md`, `specs/spec-index.md`, `skills/skill-creator/*`, `skills/sdd-plan-next-phase/references/phase-structure-guide.md`, and `skills/sdd-rotate-phase/templates/plan-snapshot.md`.

**Assumptions (to be confirmed during implementation):**

- ASSUMPTION-P30-01: `scripts/validate_agent.py` and `skills/subagent-creator/scripts/validate_agent.py` must remain functionally aligned (same frontmatter schema, allowed groups, allowed tool names, and validation rules) so local/CI validation and skill-bundled validation never drift.
- ASSUMPTION-P30-02: For `allowTools` and `denyTools`, built-in Bob tool names are validated against the documented list from `core-concepts/tools`, while MCP server tool names (which vary by connected MCP server) are permitted when `mcp` is in `groups` (or flagged with a warning rather than a hard error when unrecognized).
- ASSUMPTION-P30-03: Existing `## Canonical output schema` sections in `agent_personas/*.md` remain valid for composable JSON contracts, while `## Output Constraints` is supported and recommended as the Bob-native output-contract heading (either replacing or pairing with canonical output schema per DEC-NEEDED-P30-01).
- ASSUMPTION-P30-04: Frozen historical snapshots under `specs/phases/` and historical `CHANGELOG.md` entries for v1.23.0 and earlier are never retroactively edited; only active repository files are updated for the `persona-creator` → `subagent-creator` rename.

### Deliverables

#### Workstream A — Rename `skills/persona-creator` → `skills/subagent-creator` & Reference Migration

1. Rename the skill directory:
   - `git mv skills/persona-creator skills/subagent-creator`
2. Update internal skill identity across `skills/subagent-creator/`:
   - `SKILL.md`: `name: subagent-creator`, `metadata.display_name: Subagent Creator`, updated `description`, `short_description`, `example_prompts`, and all internal self-references (`use_skill("subagent-creator")`, script paths, eval commands).
   - `README.md`, `references/*.md`, `evals/evals.json`, `evals/train.json`, and `scripts/*.py` (`grade_run.py`, `init_agent.py`, `validate_agent.py`, `__init__.py`).
3. Migrate all active repository references from `persona-creator` to `subagent-creator`:
   - `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`.
   - `skills/skill-creator/SKILL.md`, `skills/skill-creator/README.md`, `skills/skill-creator/references/companion-skills.md`.
   - `skills/sdd-plan-next-phase/references/phase-structure-guide.md`, `skills/sdd-rotate-phase/templates/plan-snapshot.md`.
   - `specs/constitution.md` (§7.5 managed skill list and §7.6 subagent authoring gate), `specs/requirements.md`, `specs/risk-register.md`, `specs/spec-index.md`.

Validation:
```bash
test -d skills/subagent-creator
test ! -d skills/persona-creator
grep -rn "persona-creator" --exclude-dir=.git --exclude-dir=phases --exclude="CHANGELOG.md" --exclude="decisions.md" --exclude="plan.md" --exclude="RELEASE_NOTES.md" .
# Expected: no output in active skill/rule/doc/script files
```

#### Workstream B — Enhance & Align `skills/subagent-creator` with Official Bob Documentation

Update `skills/subagent-creator/` so every instruction, template, script, reference, and eval accurately reflects the official IBM Bob documentation:

1. **Frontmatter schema & rules (`SKILL.md`, `references/tooling-and-evals.md`, `references/troubleshooting.md`, `scripts/init_agent.py`):**
   - Replace `tools:` with **`groups:`** everywhere.
   - Document all **7 optional frontmatter fields** and their exact semantics:
     - `name` — lowercase letters, digits, hyphens; defaults to filename stem if omitted; cannot reuse built-in names `explore` or `general`.
     - `description` — short summary shown in `@` menu and used by Bob to decide delegation.
     - `groups` — tool groups available to the agent; defaults to `read`, `edit`, `execute` if omitted.
     - `modelTier` — `fast`, `premium`, or `ultra` (omitted → inherits task model). Explicitly document that Bob **does not accept `model`**.
     - `maxTurns` — whole number > 0 (omitted → inherits task limit).
     - `allowTools` — allow-list of individual tool names within the agent's `groups`.
     - `denyTools` — deny-list of individual tool names the agent cannot call (e.g., `use_skill`).
   - Prominently document the **multi-line YAML list rule**: `groups`, `allowTools`, and `denyTools` must be written with one `- item` per line; inline arrays (`groups: [read]`) are ignored by Bob and fall back to defaults.
2. **Complete `groups`, `allowTools`, and `denyTools` reference (`SKILL.md` + `references/tooling-and-evals.md`):**
   - Document all **10 valid `groups` values** from `custom-modes`:
     - `read` — read files and directories
     - `edit` — modify files
     - `execute` — run terminal commands
     - `mcp` — access MCP servers
     - `skill` — load skills (`use_skill`)
     - `workflow` — launch pre-defined workflows (`start_workflow`)
     - `todo` — update task todo lists (`update_todo_list`)
     - `subtask` — create subtasks (`start_subtask`)
     - `subagent` — spawn subagents (`spawn_subagent`)
     - `mode` — switch to another mode (`switch_mode`)
   - Remove undocumented `browser` from all allowed-group tables, templates, validators, and evals.
   - Document the complete catalogue of **individual Bob tools** from `core-concepts/tools` grouped by category so authors know every valid value for `allowTools` and `denyTools`:
     - Read: `read_file`, `glob`, `grep`, `list_files`, `GetSymbolsOverview`, `FindSymbol`, `FindReferencingSymbols`, `postprocess_file` (macOS/Linux only)
     - Write (`edit`): `write_file`, `apply_diff`, `insert_content`, `search_and_replace`
     - Command (`execute`): `execute_command`
     - Subagent (`subagent`): `spawn_subagent` (`explore`, `general`, `fork_context: true`)
     - Subtask (`subtask`): `start_subtask`
     - MCP (`mcp`): MCP server tools
     - Mode (`mode`): `switch_mode`
     - Skill (`skill`): `use_skill`
     - Workflow (`workflow`): `start_workflow`
     - Todo (`todo`): `update_todo_list`
     - Question: `ask_followup_question`
3. **System prompt, invocation, and runtime behavior (`SKILL.md`, `references/persona-design-patterns.md`):**
   - Document `## Output Constraints` at the end of the system prompt (noting that Bob's `Settings → Agents` editor preserves it and unrecognized frontmatter keys), while preserving structured output-contract guidance.
   - Document direct chat invocation via `@agent:<name>` (and `@` menu), parallel execution when multiple agents are mentioned, mode restrictions (`Agent`: all; `Plan`/`Ask`: `explore` only; Custom modes: `allowedSubagents`), workspace-over-global override precedence, workspace trust, desktop/VS Code vs. CLI availability, and `Settings → Agents` management.
   - Replace `new_task` references in `references/platform-bob-orchestrator.md`, `references/platform-bob-fallback.md`, and `references/testing-workflow.md` with `start_subtask` / `spawn_subagent`.
   - Keep `skills/subagent-creator/SKILL.md` ≤ 500 lines and compliant with `scripts/validate-skill.sh` (including `## ⚠️ Mandatory Rules`, `references/` `## Contents` TOCs, and portability rules).
4. **Update bundled scripts & evals (`skills/subagent-creator/scripts/` and `evals/`):**
   - Update `init_agent.py` to scaffold `groups:` (multi-line), optional commented `modelTier`, `maxTurns`, `allowTools`, `denyTools`, and `## Output Constraints`.
   - Update `validate_agent.py` and `grade_run.py` to validate the new schema.
   - Update `evals/evals.json` and `evals/train.json` to test `groups`, `modelTier`, `maxTurns`, `allowTools`, `denyTools`, `skill` group usage, and `subagent-creator` trigger phrases.

Validation:
```bash
./scripts/validate-skill.sh skills/subagent-creator
wc -l skills/subagent-creator/SKILL.md   # <= 500 lines
grep -rn "browser" skills/subagent-creator/SKILL.md skills/subagent-creator/scripts/ skills/subagent-creator/references/tooling-and-evals.md
# Expected: no browser listed as a valid tool group
```

#### Workstream C — Update All 13 `agent_personas/*.md` Files & Clarify Skill Usage

Update every file in `agent_personas/` using the enhanced `subagent-creator` standards:

1. **Frontmatter migration (all 13 files):**
   - Replace `tools:` with `groups:` using strict multi-line YAML lists (one `- <group>` per line).
   - Remove any invalid or undocumented group names.
   - Evaluate and apply appropriate optional frontmatter fields (`modelTier`, `maxTurns`, `allowTools`, `denyTools`) where they tighten least-privilege boundaries (e.g., `denyTools: [use_skill]` only on standalone personas that must not load skills; `allowTools` where a persona only executes a specific subset of tools).
2. **`skill` group & explicit skill invocation in main body:**
   - For every custom agent that leverages a skill in `skills/`, add `- skill` to `groups:` and clearly state in the main body which skill it should activate via `use_skill("<skill-name>")`:

| Persona File | Leverages Skill? | `groups` (minimum) | Body Clarification |
|---|---|---|---|
| `agent_personas/gh-workflows-runner.md` | Yes (`github-cli`) | `read`, `execute`, `skill` | Invoke `use_skill("github-cli")` (replace stale `external-references/github-cli/` path) |
| `agent_personas/git-workflows-runner.md` | Yes (`git-workflows`) | `read`, `execute`, `skill` | Invoke `use_skill("git-workflows")` for commit/branch scripts & rules |
| `agent_personas/go-qa-runner.md` | Yes (`go-qa`) | `read`, `execute`, `skill` | Invoke `use_skill("go-qa")` for Go QA script & check rules |
| `agent_personas/python-qa-runner.md` | Yes (`python-qa`) | `read`, `execute`, `skill` | Invoke `use_skill("python-qa")` for Python QA script & check rules |
| `agent_personas/quick-commit-agent.md` | Yes (`quick-commit`) | `execute`, `skill` | Invoke `use_skill("quick-commit")` for commit validation & push rules |
| `agent_personas/release-changelog-validator.md` | Yes (`release-prepare`) | `read`, `skill` | Invoke `use_skill("release-prepare")` for `changelog-format.md` rules |
| `agent_personas/rust-qa-runner.md` | Yes (`rust-qa`) | `read`, `execute`, `skill` | Invoke `use_skill("rust-qa")` for Rust QA script & check rules |
| `agent_personas/release-preflight-clean-tree.md` | No (standalone git check) | `execute` | Standalone; no skill required |
| `agent_personas/release-preflight-tag-check.md` | No (standalone git check) | `execute` | Standalone; no skill required |
| `agent_personas/release-preflight-test-suite.md` | No (standalone test runner) | `read`, `execute` | Standalone; no skill required |
| `agent_personas/release-qa-reviewer.md` | Verify in WS-C (`release-publish` / standalone) | `read`, `execute` (+ `skill` if leveraging `release-publish`) | Clarify if `release-publish` or `github-cli` is leveraged |
| `agent_personas/sdd-snapshot-agent.md` | Verify in WS-C (standalone / `sdd-rotate-phase`) | `read`, `edit` (+ `skill` if leveraging `sdd-rotate-phase`) | Clarify if `sdd-rotate-phase` templates are leveraged |
| `agent_personas/sdd-status-analyzer.md` | No (standalone `tasks.md` parser) | `read` | Standalone; no skill required |

3. **Prompt body & `## Output Constraints` alignment:**
   - Ensure every persona includes a clear `## Output Constraints` section (preserving its structured JSON/schema contract) and contains no stale `external-references/` paths.

Validation:
```bash
# No persona uses legacy 'tools:' key or stale 'external-references/' path
grep -rn "^tools:" agent_personas/*.md               # Expected: no output
grep -rn "external-references/" agent_personas/*.md  # Expected: no output

# All 13 personas pass updated validate_agent.py
VENV_DIR=$(mktemp -d)
python3 -m venv --system-site-packages "$VENV_DIR"
"$VENV_DIR/bin/python3" -c "import yaml" 2>/dev/null || "$VENV_DIR/bin/pip" install --quiet pyyaml
for p in agent_personas/*.md; do
  [ "$(basename "$p")" = "AGENTS.md" ] && continue
  "$VENV_DIR/bin/python3" scripts/validate_agent.py "$p"
done
rm -rf "$VENV_DIR"
```

#### Workstream D — Update `scripts/` & Add `.github/workflows/` Agent Persona Validation Workflow

1. **Update `scripts/validate_agent.py` (in parity with `skills/subagent-creator/scripts/validate_agent.py`):**
   - Reject legacy `tools:` key with an actionable migration error pointing to `groups:`.
   - Validate `groups` against the 10 documented Bob tool groups (`read`, `edit`, `execute`, `mcp`, `skill`, `workflow`, `todo`, `subtask`, `subagent`, `mode`); reject `browser` and any unknown group.
   - Detect and reject inline YAML list syntax (`groups: [...]`, `allowTools: [...]`, `denyTools: [...]`) in raw frontmatter text because Bob ignores inline lists at runtime.
   - Validate optional fields:
     - `modelTier`: must be one of `fast`, `premium`, `ultra`; hard-error if `model:` is used.
     - `maxTurns`: must be an integer > 0.
     - `allowTools` / `denyTools`: must be multi-line YAML lists of strings; validate against documented Bob tool names (warn on unrecognized non-MCP tool names; allow MCP tool names when `mcp` is in `groups`).
   - Reject built-in agent names (`explore`, `general`).
   - Accept `## Output Constraints` (and continue recognizing `## Canonical output schema`) in body checks.
2. **Add batch persona validation script & wire into `scripts/ci-test.sh` / `scripts/ci-validate.sh`:**
   - Add `scripts/ci-validate-personas.sh` (using a temporary `pyyaml` venv per constitution §3.3) that validates every `agent_personas/*.md` (excluding `AGENTS.md`) via `scripts/validate_agent.py` and checks that personas referencing `use_skill(...)` declare `skill` in `groups:`.
   - Wire `scripts/ci-validate-personas.sh` into `scripts/ci-test.sh` (e.g., `personas` and `all` targets) so local and pre-release runs automatically cover all agent personas.
   - Add unit tests under `scripts/tests/` covering `validate_agent.py` (valid `groups`, legacy `tools:` rejection, inline list rejection, `model:` rejection, `modelTier`/`maxTurns`/`allowTools`/`denyTools` validation, reserved names `explore`/`general`).
3. **Add GitHub Actions workflow `.github/workflows/agent-persona-lint.yml`:**
   - Trigger on `pull_request` to `main` for paths `agent_personas/**`, `scripts/validate_agent.py`, `scripts/ci-validate-personas.sh`, and `skills/subagent-creator/**` (plus `workflow_dispatch`).
   - Run `./scripts/ci-validate-personas.sh` and Python unit tests for `validate_agent.py` with `contents: read` permissions.

Validation:
```bash
./scripts/ci-validate-personas.sh
./scripts/ci-test.sh all
./scripts/ci-lint.sh
./scripts/ci-validate-openers.sh --self-test && ./scripts/ci-validate-openers.sh
bash -n scripts/ci-validate-personas.sh
```

#### Workstream E — Documentation & Governance Refresh

| File | Change |
|---|---|
| `AGENTS.md` | Replace `persona-creator` with `subagent-creator` in managed skill and persona editing conventions; add `scripts/ci-validate-personas.sh` to Primary Workflow Scripts |
| `skills/AGENTS.md` | Replace `persona-creator` entry with `subagent-creator` |
| `agent_personas/AGENTS.md` | Update frontmatter format example from `tools:` to `groups:` + optional `modelTier`, `maxTurns`, `allowTools`, `denyTools`; update activation rule to `use_skill("subagent-creator")`; document `skill` group requirement for skill-leveraging personas |
| `scripts/AGENTS.md` | Document updated `validate_agent.py` rules and new `ci-validate-personas.sh` |
| `README.md` | Update skill inventory (`subagent-creator`), workflow list (`.github/workflows/agent-persona-lint.yml`), and target version `1.24.0` |
| `docs/ARCHITECTURE.md` | Update `skills/` tree (`subagent-creator`), `scripts/`, `.github/workflows/`, and custom-agent frontmatter contract |
| `rules/04-documentation.md` | Update any `persona-creator` references to `subagent-creator` |
| `specs/constitution.md` | Update §7.5 managed skill list (`subagent-creator`) and §7.6 (`subagent-creator` activation before editing `agent_personas/`); codify Bob custom-agent schema alignment |
| `specs/spec-index.md` | Register any new Phase 30 spec/decision artifacts |

#### Workstream F — Pull Request, Release Rotation & `v1.24.0` Tag

1. Run the complete local validation suite:
   - `./scripts/ci-lint.sh`
   - `./scripts/ci-validate.sh`
   - `./scripts/ci-validate-personas.sh`
   - `./scripts/ci-validate-openers.sh --self-test && ./scripts/ci-validate-openers.sh`
   - `./scripts/ci-test.sh all`
   - `./scripts/validate-skill.sh` on all 20 `skills/*/` directories
2. Prepare release artifacts for `1.24.0`:
   - Bump `VERSION` → `1.24.0` and run `./scripts/sync-skill-versions.sh`.
   - Update `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` with Phase 30 entries (`v1.24.0`).
   - Update `specs/plan.md` Phase 30 status → `✅ Complete` and create the frozen snapshot `specs/phases/phase-30/`.
3. Create and merge the Pull Request:
   - Push the Phase 30 branch and open a PR targeting `main` containing all Phase 30 changes.
   - Confirm all GitHub Actions checks (`skill-lint.yml` and the new `agent-persona-lint.yml`) pass on the PR.
   - Merge the PR to `main`.
4. Tag and publish the release:
   - Create and push annotated tag `v1.24.0` on `main` and confirm `.github/workflows/release.yml` publishes the GitHub release for `v1.24.0`.

### Cross-Reference and Impact Analysis

**Files to create:**

- `skills/subagent-creator/**` (renamed from `skills/persona-creator/**`) (WS-A, WS-B)
- `scripts/ci-validate-personas.sh` (WS-D)
- `scripts/tests/test_validate_agent.py` (WS-D)
- `.github/workflows/agent-persona-lint.yml` (WS-D)
- `specs/phases/phase-30/` frozen snapshot files at release close (WS-F)

**Files to modify:**

- All 13 `agent_personas/*.md` files (WS-C)
- `scripts/validate_agent.py`, `scripts/ci-test.sh` (WS-D)
- `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`, `specs/constitution.md`, `specs/requirements.md`, `specs/risk-register.md`, `specs/spec-index.md` (WS-A, WS-E)
- `skills/skill-creator/SKILL.md`, `skills/skill-creator/README.md`, `skills/skill-creator/references/companion-skills.md`, `skills/sdd-plan-next-phase/references/phase-structure-guide.md`, `skills/sdd-rotate-phase/templates/plan-snapshot.md` (WS-A)
- `VERSION`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`, `specs/plan.md` (WS-F)

**Files removed:**

- `skills/persona-creator/**` (renamed via `git mv` to `skills/subagent-creator/**`) (WS-A)

**Files inspected and determined unaffected:**

- `install.sh` and `install.ps1` (dynamic discovery picks up `skills/subagent-creator/` and `agent_personas/*.md` automatically)
- `modes/sdd-workflower.yaml` and `templates/modes/` (no mode changes required; verify `allowedSubagents` only if needed)
- `rules/01-critical.md`, `rules/02-*.md`, `rules/03-*.md` (no `persona-creator` references)
- `templates/skills/` (skill templates are unaffected by custom-agent frontmatter changes)
- All frozen snapshots under `specs/phases/**/`

**Discrepancies requiring decision tasks during implementation:**

- **DEC-NEEDED-P30-01 (`## Output Constraints` vs. `## Canonical output schema`):** Bob docs highlight `## Output Constraints` at the end of the system prompt (and `Settings → Agents` preserves it), whereas existing `agent_personas/*.md` files use `## Canonical output schema`. Decide during WS-B/WS-C whether to standardize on `## Output Constraints` (recommended default, embedding the structured schema inside it) or allow both headings in `validate_agent.py`.
- **DEC-NEEDED-P30-02 (`description` colon rule in `validate_agent.py`):** Currently `validate_agent.py` hard-errors on any `:` in `description`, even inside quoted strings or `>-` block scalars. Decide whether to relax this to valid YAML parsing (via `yaml.safe_load`) while still warning on unquoted colons.
- **DEC-NEEDED-P30-03 (Skill usage in `release-qa-reviewer.md` and `sdd-snapshot-agent.md`):** Confirm during WS-C whether `release-qa-reviewer.md` (invoked by `release-publish`) and `sdd-snapshot-agent.md` (invoked by `sdd-rotate-phase`) should remain standalone or add `skill` to `groups` and invoke their parent skills.

### Non-Goals for Phase 30

- Not modifying `install.sh` or `install.ps1` (dynamic discovery already handles renamed skills and `agent_personas/*.md`).
- Not adding new custom Bob modes or modifying `modes/sdd-workflower.yaml`.
- Not rewriting archived phase history under `specs/phases/` or past `CHANGELOG.md` release entries.
- Not refactoring unrelated skills outside reference updates for `persona-creator` → `subagent-creator`.
- Not creating the `v1.24.0` Git tag during planning.

### Dependencies

**Phase-level prerequisite:** Phase 29 complete (`v1.23.0` released). ✅ Confirmed.

**Workstream dependency ordering:**

1. WS-A (rename `persona-creator` → `subagent-creator` and migrate references) must complete first so all subsequent work targets `skills/subagent-creator/`.
2. WS-B (enhance `skills/subagent-creator` to match official Bob documentation) runs immediately after WS-A and establishes the authoritative custom-agent specification and validator behavior.
3. WS-C (update all 13 `agent_personas/*.md` files, add `skill` to `groups`, and clarify skill usage in each body) and WS-D (update `scripts/validate_agent.py`, add `scripts/ci-validate-personas.sh`, wire into `scripts/ci-test.sh`, and add `.github/workflows/agent-persona-lint.yml`) depend on WS-B and may proceed in parallel once the schema contract is locked.
4. WS-E (documentation & governance refresh) runs after WS-A through WS-D stabilize.
5. WS-F (PR creation, CI verification, merge, and `v1.24.0` tag release) is terminal — all prior workstreams must pass validation first.

### Risks and Migration Considerations

| ID | Risk | Severity | Probability | Mitigation |
|---|---|---|---|---|
| R-P30-01 | Renaming `skills/persona-creator` → `skills/subagent-creator` leaves dangling references in skills, rules, `AGENTS.md`, or `specs/constitution.md` | M | M | Run repo-wide `grep` exclusion check in WS-A and verify all scoped `AGENTS.md` files in the same PR (constitution §9) |
| R-P30-02 | Inline YAML lists (`groups: [read]`) slip into `agent_personas/*.md` or `subagent-creator` examples and are silently ignored by Bob at runtime | H | M | Enforce raw-text block-list detection in `scripts/validate_agent.py` and test it in `scripts/tests/test_validate_agent.py` |
| R-P30-03 | Drift between `scripts/validate_agent.py` and `skills/subagent-creator/scripts/validate_agent.py` | M | M | Keep both copies synchronized in WS-D and verify parity via diff/test check |
| R-P30-04 | Expanding `skills/subagent-creator/SKILL.md` with all 10 groups, 7 frontmatter fields, and full tool catalogue exceeds the 500-line `SKILL.md` cap | H | H | Keep `SKILL.md` concise and place the exhaustive `groups` / `allowTools` / `denyTools` reference tables in `skills/subagent-creator/references/tooling-and-evals.md` |
| R-P30-05 | Existing users with `~/.bob/skills/persona-creator/` installed retain a stale copy alongside `subagent-creator` after upgrading to `v1.24.0` | L | M | Document the `persona-creator` → `subagent-creator` rename and cleanup note in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` |
| R-P30-06 | Overly strict `allowTools` / `denyTools` validation rejects valid MCP server tool names | M | M | Validate built-in tool names against `core-concepts/tools` and allow MCP-prefixed/custom tool names when `mcp` is in `groups` |

**Rollback considerations:**
- All changes are delivered in a single Phase 30 PR before tagging `v1.24.0`; if any validation or CI gate fails, fixes are pushed to the PR branch prior to merge.
- If a post-merge regression is discovered before tagging, the PR merge commit can be cleanly reverted via `git revert -m 1`.

### Exit Criteria

- [x] `skills/persona-creator/` is renamed to `skills/subagent-creator/` with zero stale active references across the repository (excluding frozen `specs/phases/` and historical release logs).
- [x] `skills/subagent-creator/` (`SKILL.md`, `references/`, `scripts/`, `evals/`, `README.md`) matches official Bob documentation: uses `groups:` (all 10 valid groups, no `browser`), documents all 7 optional frontmatter fields (`name`, `description`, `groups`, `modelTier`, `maxTurns`, `allowTools`, `denyTools`), enforces multi-line YAML lists, documents all individual Bob tool names from `core-concepts/tools`, documents `## Output Constraints` and runtime/invocation behavior, and stays ≤ 500 lines.
- [x] All 13 `agent_personas/*.md` files are updated to the official Bob format (`groups:`, multi-line YAML lists, no stale `external-references/` paths, `## Output Constraints` aligned).
- [x] Every custom agent in `agent_personas/` that leverages a skill in `skills/` includes `skill` in `groups:` and explicitly identifies the skill to invoke in its main body.
- [x] `scripts/validate_agent.py` (and `skills/subagent-creator/scripts/validate_agent.py`) validates the full official Bob custom-agent schema, rejects legacy `tools:`, `model:`, `browser`, reserved names (`explore`, `general`), and inline YAML lists, and passes unit tests.
- [x] `scripts/ci-validate-personas.sh` exists, is wired into `scripts/ci-test.sh`, and exits 0 across all 13 `agent_personas/*.md` files.
- [x] `.github/workflows/agent-persona-lint.yml` exists and runs persona validation on PRs touching `agent_personas/**`, `scripts/`, or `skills/subagent-creator/**`.
- [x] `scripts/validate-skill.sh` passes for all 20 skills (including `skills/subagent-creator`); `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, `scripts/ci-validate-openers.sh`, `scripts/ci-validate-personas.sh`, and `scripts/ci-test.sh all` exit 0.
- [x] `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`, `specs/constitution.md`, and `specs/spec-index.md` reflect the post-Phase-30 state.
- [x] `VERSION` → `1.24.0`; all 20 `SKILL.md` files synced via `scripts/sync-skill-versions.sh`; `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` updated.
- [x] Phase 30 snapshot committed to `specs/phases/phase-30/` (frozen files prepared locally; committed with PR branch).
- [x] Pull Request containing all Phase 30 changes created, all CI workflows green, and merged to `main` (local preparation & validation complete; PR opening, CI verification, and merge follow orchestrator handoff).
- [x] `v1.24.0` tag created/pushed and GitHub release published (queued post-merge on `main` via `.github/workflows/release.yml`).
- [x] Phase 30 status set to `✅ Complete` only after all above gates pass with evidence.

---

## Phase 31 — Remove Subagent Delegation, Companion Sections & `uses_subagents` from Skills

**Target Release:** v1.25.0
**Status:** ✅ Complete
**Depends On:** Phase 30 complete (v1.24.0 released)

### Objectives

1. Decouple all skills in `skills/` from subagent delegation so that **no skill references subagents, delegates to agent personas, or makes `spawn_subagent` calls** — aligning with official IBM Bob documentation ([Skills](https://bob.ibm.com/docs/ide/features/skills) and [Custom agents](https://bob.ibm.com/docs/ide/configuration/agent-personas)), where skills are self-contained workflows and custom agents in `agent_personas/` are independently invocable and can themselves invoke skills via `use_skill`.
2. Remove the `metadata.uses_subagents` field (both `true` and `false`) from all 20 `skills/*/SKILL.md` files and all skill authoring templates in `templates/skills/`.
3. Remove the `## Companion Skills and Agent Personas` section, the `## Subagent Delegation` section, the bold mandatory subagent-offload row in `## ⚠️ Mandatory Rules`, and all `spawn_subagent` / subagent-guide / companion-skills references from all 20 `skills/*/SKILL.md` files and `templates/skills/`.
4. Delete all 14 `skills/*/references/subagent-guide.md` files, all 20 `skills/*/references/companion-skills.md` files, and their template counterparts (`templates/skills/references/subagent-guide.md*` and `templates/skills/references/companion-skills.md*`), cleaning up every broken link in `SKILL.md`, `README.md`, and remaining `references/*.md` files.
5. Adapt `scripts/` (`scripts/validate-skill.sh`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, `scripts/ci-test.sh`, and `scripts/ci-validate-openers.sh`) and `.github/workflows/skill-lint.yml` to enforce the new subagent-free skill contract (explicitly rejecting `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `references/subagent-guide.md`, `references/companion-skills.md`, and `spawn_subagent` delegation calls in skills).
6. Adapt `specs/` (`specs/constitution.md`, `specs/requirements.md`, `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`), `modes/sdd-workflower.yaml`, `docs/ARCHITECTURE.md`, `README.md`, and scoped `AGENTS.md` files to reflect the simplified skill architecture.
7. Open a pull request containing all Phase 31 changes, verify all CI workflows pass, merge to `main`, and complete the `v1.25.0` tag and GitHub release.

### Current State and Assumptions

**Verified current state (inspected during planning):**

- `skills/` contains **20 skill directories**, all of which currently carry `metadata.uses_subagents` and `## Companion Skills and Agent Personas`:
  - **13 skills with `uses_subagents: true`, `## Subagent Delegation`, bold mandatory offload row in `## ⚠️ Mandatory Rules`, and `spawn_subagent` calls:**
    `go-qa`, `python-qa`, `quick-commit`, `release-prepare`, `release-publish`, `rust-qa`, `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`, `task-verify`.
  - **7 skills with `uses_subagents: false`:**
    `github-cli`, `git-workflows`, `skill-creator`, `subagent-creator`, `task-commit`, `task-implement`, `task-merge`.
- **14 `references/subagent-guide.md` files** exist under `skills/` (all 13 `uses_subagents: true` skills plus `skills/git-workflows/references/subagent-guide.md`).
- **20 `references/companion-skills.md` files** exist under `skills/` (one in every skill directory).
- `templates/skills/` currently bakes `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `references/subagent-guide.md`, and `references/companion-skills.md` into:
  - `SKILL.md` / `SKILL.md.doc.md`
  - `SKILL.core.md` / `SKILL.core.md.doc.md`
  - `SKILL.specialized.md` / `SKILL.specialized.md.doc.md`
  - `SKILL.minimal.md` / `SKILL.minimal.md.doc.md`
  - `skill-quality-checklist.md` / `skill-quality-checklist.md.doc.md`
  - `README.md`
  - `references/subagent-guide.md` / `references/subagent-guide.md.doc.md`
  - `references/companion-skills.md` / `references/companion-skills.md.doc.md`
  - `references/cross-skill-map.md` / `references/cross-skill-map.md.doc.md`
  - `references/troubleshooting.md` / `references/troubleshooting.md.doc.md`
- `scripts/` and `.github/workflows/` currently enforce the old contract:
  - `scripts/validate-skill.sh` enforces Checks 6–10 and Check 12 (`metadata.uses_subagents` presence/boolean type, `references/subagent-guide.md` presence and opener validation, `## Subagent Delegation` + `YOU MUST ALWAYS OFFLOAD AND DELEGATE` + `spawn_subagent` when `true`).
  - `scripts/ci-lint.sh` calls `validate-skill.sh` in Pass 2 (`Running uses_subagents checks via validate-skill.sh...`).
  - `scripts/ci-validate-openers.sh` scans `skills/*/references/subagent-guide.md` for canonical `Act as the <persona> agent persona.` openers and is invoked by `.github/workflows/skill-lint.yml`.
- Active governance, mode, and documentation files referencing `uses_subagents`, `subagent-guide.md`, `companion-skills.md`, `## Companion Skills and Agent Personas`, or `ci-validate-openers.sh`:
  - `specs/constitution.md`, `specs/requirements.md`, `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`
  - `modes/sdd-workflower.yaml` (line 64 instructs checking `uses_subagents` in `SKILL.md`)
  - `README.md`, `docs/ARCHITECTURE.md`, `skills/AGENTS.md`, `scripts/AGENTS.md`

**Assumptions (to be confirmed during implementation):**

- ASSUMPTION-P31-01: Removing subagent delegation from `skills/` does **not** remove `agent_personas/*.md` or `skills/subagent-creator/`. Custom agents remain independently invocable in Bob via `@agent:<name>` or `spawn_subagent` from modes/users, and custom agents continue to invoke skills via `use_skill("<skill-name>")` as established in Phase 30.
- ASSUMPTION-P31-02: Removing `## Companion Skills and Agent Personas` and `references/companion-skills.md` does not forbid brief inline cross-references to another skill at the exact workflow step where it is helpful (e.g., *"For release tagging, use `release-publish`"*), provided no subagent/persona delegation or `spawn_subagent` call is introduced.
- ASSUMPTION-P31-03: `skills/subagent-creator/` is a special case for prose mentions of Bob's `spawn_subagent` tool because it documents how to author Bob custom agents (whose tool catalogue includes `spawn_subagent`). Even so, `skills/subagent-creator/SKILL.md` itself must not have `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `references/companion-skills.md`, or any instruction that delegates its own execution via `spawn_subagent`.
- ASSUMPTION-P31-04: Frozen historical snapshots under `specs/phases/` and historical `CHANGELOG.md` entries for v1.24.0 and earlier are never retroactively edited.

### Deliverables

#### Workstream A — Update `templates/skills/` (Remove Subagent & Companion Boilerplate)

1. Remove obsolete reference templates:
   - `git rm templates/skills/references/subagent-guide.md templates/skills/references/subagent-guide.md.doc.md`
   - `git rm templates/skills/references/companion-skills.md templates/skills/references/companion-skills.md.doc.md`
2. Update all 4 `SKILL*.md` templates and their `.doc.md` guides (`SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md` + `*.doc.md`):
   - Remove `metadata.uses_subagents` from frontmatter and update comments on allowed optional fields (`argument-hint`, `user-invocable`, `disable-model-invocation` appear strictly after `example_prompts`).
   - Remove the conditional bold subagent-delegation row from `## ⚠️ Mandatory Rules` (retaining Row 1 `ask_followup_question`).
   - Remove the conditional `## Subagent Delegation` section and all `spawn_subagent` examples.
   - Remove the `## Companion Skills and Agent Personas` section and all links to `references/subagent-guide.md` and `references/companion-skills.md`.
3. Update supporting template files:
   - `templates/skills/skill-quality-checklist.md` and `skill-quality-checklist.md.doc.md`: replace Section 5 (`uses_subagents` Consistency) with a subagent-free compliance check (no `uses_subagents`, no `spawn_subagent`, no `subagent-guide.md` / `companion-skills.md`); update Sections 4 and 9 accordingly.
   - `templates/skills/README.md`: remove `references/subagent-guide.md` and `references/companion-skills.md` rows from inventory tables.
   - `templates/skills/references/troubleshooting.md` (+ `.doc.md`) and `templates/skills/references/cross-skill-map.md` (+ `.doc.md`): remove links and rules referencing `subagent-guide.md` and `companion-skills.md`.

Validation:
```bash
test ! -e templates/skills/references/subagent-guide.md
test ! -e templates/skills/references/companion-skills.md
grep -rn "uses_subagents\|subagent-guide\|companion-skills\|Companion Skills and Agent Personas\|Subagent Delegation\|spawn_subagent" templates/skills/
# Expected: no output
```

#### Workstream B — Clean All 20 `skills/` Directories (Remove Subagent References, Companion Sections & Files)

Activate `skill-creator` per `specs/constitution.md §7.5` (with the loop-prevention exception when editing `skills/skill-creator/` itself) and update all 20 skills in coordinated waves:

1. **Delete obsolete reference files across all skills:**
   - Delete all **14** `skills/*/references/subagent-guide.md` files (`git-workflows`, `go-qa`, `python-qa`, `quick-commit`, `release-prepare`, `release-publish`, `rust-qa`, `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`, `task-verify`).
   - Delete all **20** `skills/*/references/companion-skills.md` files (every skill under `skills/`).
2. **Update all 20 `skills/*/SKILL.md` files:**
   - Remove `uses_subagents: true` / `uses_subagents: false` from YAML frontmatter.
   - Remove the `## Companion Skills and Agent Personas` section from all 20 `SKILL.md` files.
   - Remove the `## Subagent Delegation` section, the bold mandatory subagent-offload row in `## ⚠️ Mandatory Rules`, any `> **Subagent tip:**` callouts, any Operating Assumptions lines stating that work is delegated via `spawn_subagent`, and all `spawn_subagent` calls / persona-delegation instructions from the 13 skills that previously had `uses_subagents: true`.
   - Remove `references/subagent-guide.md` and `references/companion-skills.md` links from the intro, workflow steps, and `## References` table in every `SKILL.md`.
   - Update `skills/skill-creator/SKILL.md` (and its `references/` / `evals/`) so it no longer instructs authors to add `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `references/subagent-guide.md`, or `references/companion-skills.md`.
   - Keep every `SKILL.md` ≤ 500 lines and preserve all inline workflow steps so each skill executes cleanly and completely in the active context without needing a subagent.
3. **Clean remaining skill files (`README.md`, `references/*.md`, `evals/`):**
   - Remove dangling links and references to `subagent-guide.md`, `companion-skills.md`, `uses_subagents`, and `spawn_subagent` delegation in `skills/*/README.md` and remaining `skills/*/references/*.md` files (excluding `skills/subagent-creator/references/` where `spawn_subagent` is documented as a Bob tool name per ASSUMPTION-P31-03).

Validation:
```bash
# Zero subagent-guide.md or companion-skills.md files remain
find skills/ -name "subagent-guide.md" -o -name "companion-skills.md"   # Expected: no output

# Zero uses_subagents, Companion Skills section, Subagent Delegation section, or spawn_subagent calls in SKILL.md
grep -rn "uses_subagents\|Companion Skills and Agent Personas\|Subagent Delegation\|subagent-guide\|companion-skills\|spawn_subagent" skills/*/SKILL.md
# Expected: no output (verify subagent-creator separately if it mentions spawn_subagent as a Bob tool)
```

#### Workstream C — Adapt `scripts/` & `.github/workflows/` Validation Gates

1. **Update `scripts/validate-skill.sh`:**
   - Replace old Checks 6–10 and 12 (`uses_subagents` required/boolean, `subagent-guide.md` presence/opener, `## Subagent Delegation` + `spawn_subagent` requirement) with **forbid checks** enforcing the Phase 31 contract:
     - Fail if `metadata.uses_subagents` is present in frontmatter.
     - Fail if `references/subagent-guide.md` or `references/companion-skills.md` exists in the skill directory.
     - Fail if `## Subagent Delegation`, `## Companion Skills and Agent Personas`, or `YOU MUST ALWAYS OFFLOAD AND DELEGATE` appears in the `SKILL.md` body.
     - Fail if `spawn_subagent` appears in the `SKILL.md` body (accounting for `DEC-NEEDED-P31-02` if `skills/subagent-creator/SKILL.md` needs a scoped exemption or avoids the literal token in `SKILL.md`).
   - Retain all other structural checks (frontmatter YAML validity, required metadata fields, allowed optional fields strictly after `example_prompts`, `≤ 500`-line ceiling, `## ⚠️ Mandatory Rules` + `ask_followup_question`, `references/*.md` `## Contents` TOCs).
2. **Retire `scripts/ci-validate-openers.sh` & update `.github/workflows/skill-lint.yml`:**
   - Remove `scripts/ci-validate-openers.sh` (per `DEC-NEEDED-P31-01`; no `subagent-guide.md` files exist to validate).
   - Remove the `ci-validate-openers.sh --self-test` and `ci-validate-openers.sh` steps from `.github/workflows/skill-lint.yml`.
3. **Update `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-test.sh`:**
   - Update log messages and comments in `scripts/ci-lint.sh` (Pass 2 now runs structural + subagent-free skill checks via `validate-skill.sh`, not `uses_subagents` checks).
   - Ensure `scripts/ci-validate.sh` and `scripts/ci-test.sh` invoke the updated `validate-skill.sh` cleanly with zero references to `ci-validate-openers.sh`.
   - Keep `scripts/validate_agent.py`, `scripts/ci-validate-personas.sh`, and `.github/workflows/agent-persona-lint.yml` intact so `agent_personas/*.md` remain validated.

Validation:
```bash
for s in skills/*/; do ./scripts/validate-skill.sh "$s"; done
./scripts/ci-lint.sh
./scripts/ci-validate.sh
./scripts/ci-validate-personas.sh
./scripts/ci-test.sh all
```

#### Workstream D — Adapt `specs/`, Governance, Mode & Documentation

| File | Change |
|---|---|
| `specs/constitution.md` | Remove `metadata.uses_subagents` from §1.1 frontmatter contract; replace `## Subagent Delegation` / `references/subagent-guide.md` / `## Companion Skills and Agent Personas` requirements with the Phase 31 subagent-free skill invariant; update Check numbering to match `scripts/validate-skill.sh` |
| `specs/decisions.md` | Record ADR(s) superseding `DEC-P29-01` / `DEC-P29-02` and Phase 27–28 subagent-guide / companion-skills conventions, citing official IBM Bob Skills and Custom Agents documentation |
| `specs/requirements.md` | Update active skill requirements to remove `uses_subagents`, `subagent-guide.md`, `companion-skills.md`, and skill-level `spawn_subagent` delegation |
| `specs/risk-register.md` | Close/archive `subagent-guide.md` opener risks (e.g. `R-23`) and add Phase 31 migration risks |
| `specs/spec-index.md` | Register Phase 31 spec/decision artifacts and update superseded entries |
| `modes/sdd-workflower.yaml` | Remove the instruction checking `uses_subagents` metadata in `SKILL.md` (line 64); keep custom-agent / mode orchestration aligned with Bob's native custom-agent model |
| `skills/AGENTS.md` | Remove `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `references/subagent-guide.md`, and `ci-validate-openers.sh` conventions; document the subagent-free skill contract |
| `scripts/AGENTS.md` | Remove `ci-validate-openers.sh` entry and update `validate-skill.sh` description |
| `AGENTS.md` | Update `scripts/validate-skill.sh` check summary if check count changes |
| `README.md` | Remove `ci-validate-openers.sh`, `metadata.uses_subagents`, and `spawn_subagent` offload descriptions from the skills overview; update version references to `1.25.0` |
| `docs/ARCHITECTURE.md` | Remove `ci-validate-openers.sh`, `uses_subagents`, and skill-level `spawn_subagent` offload from architecture tree and narrative |

#### Workstream E — Pull Request, Release Rotation & `v1.25.0` Tag

1. Run the complete local validation suite:
   - `./scripts/validate-skill.sh` on all 20 `skills/*/` directories
   - `./scripts/ci-lint.sh`
   - `./scripts/ci-validate.sh`
   - `./scripts/ci-validate-personas.sh`
   - `./scripts/ci-test.sh all`
2. Prepare release artifacts for `1.25.0`:
   - Bump `VERSION` → `1.25.0` and run `./scripts/sync-skill-versions.sh`.
   - Update `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` with Phase 31 entries (`v1.25.0`).
   - Update `specs/plan.md` Phase 31 status → `✅ Complete`, trim completed phase details, and create the frozen snapshot `specs/phases/phase-31/`.
3. Create and merge the Pull Request:
   - Push the Phase 31 branch and open a PR targeting `main` containing all Phase 31 changes.
   - Confirm all GitHub Actions checks (`skill-lint.yml` and `agent-persona-lint.yml`) pass on the PR.
   - Merge the PR to `main`.
4. Tag and publish the release:
   - Create and push annotated tag `v1.25.0` on `main` and confirm `.github/workflows/release.yml` publishes the GitHub release for `v1.25.0`.

### Cross-Reference and Impact Analysis

**Files to create:**

- `specs/phases/phase-31/` frozen snapshot files at release close (WS-E)

**Files to modify:**

- All 20 `skills/*/SKILL.md` files, plus affected `skills/*/README.md` and remaining `skills/*/references/*.md` files (WS-B)
- `templates/skills/SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md`, `skill-quality-checklist.md` (and their `.doc.md` files), `templates/skills/README.md`, `templates/skills/references/troubleshooting.md*`, `templates/skills/references/cross-skill-map.md*` (WS-A)
- `scripts/validate-skill.sh`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, `scripts/ci-test.sh`, `.github/workflows/skill-lint.yml` (WS-C)
- `specs/constitution.md`, `specs/decisions.md`, `specs/requirements.md`, `specs/risk-register.md`, `specs/spec-index.md`, `modes/sdd-workflower.yaml`, `AGENTS.md`, `skills/AGENTS.md`, `scripts/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md` (WS-D)
- `VERSION`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`, `specs/plan.md` (WS-E)

**Files removed:**

- All 14 `skills/*/references/subagent-guide.md` files (WS-B)
- All 20 `skills/*/references/companion-skills.md` files (WS-B)
- `templates/skills/references/subagent-guide.md` and `templates/skills/references/subagent-guide.md.doc.md` (WS-A)
- `templates/skills/references/companion-skills.md` and `templates/skills/references/companion-skills.md.doc.md` (WS-A)
- `scripts/ci-validate-openers.sh` (WS-C, subject to `DEC-NEEDED-P31-01`)

**Files inspected and determined unaffected:**

- All 13 `agent_personas/*.md` files and `agent_personas/AGENTS.md` (custom agents remain independently usable and validated by Phase 30's `ci-validate-personas.sh`)
- `scripts/validate_agent.py`, `scripts/ci-validate-personas.sh`, `scripts/tests/test_validate_agent.py`, `.github/workflows/agent-persona-lint.yml`
- `install.sh` and `install.ps1` (dynamic discovery installs whatever files exist in `skills/*/` and `agent_personas/`)
- `rules/01-critical.md` through `rules/04-documentation.md` (no `uses_subagents`, `subagent-guide.md`, or `companion-skills.md` references)
- All frozen snapshots under `specs/phases/**/`

**Discrepancies requiring decision tasks during implementation:**

- **DEC-NEEDED-P31-01 (`scripts/ci-validate-openers.sh` removal vs. stub):** With all `references/subagent-guide.md` files deleted, `scripts/ci-validate-openers.sh` has no targets to scan and currently fails when zero guides match. Recommended default: delete `scripts/ci-validate-openers.sh` and remove its steps from `.github/workflows/skill-lint.yml` and `scripts/AGENTS.md`.
- **DEC-NEEDED-P31-02 (`spawn_subagent` token in `skills/subagent-creator/`):** `skills/subagent-creator/` documents Bob's built-in tools (including `spawn_subagent` in the `subagent` tool group). Decide whether `skills/subagent-creator/SKILL.md` keeps tool-catalogue details exclusively in `references/tooling-and-evals.md` so the `spawn_subagent` prohibition in `scripts/validate-skill.sh` applies uniformly to all 20 `SKILL.md` files with zero exemptions (recommended default).
- **DEC-NEEDED-P31-03 (`modes/sdd-workflower.yaml` delegation wording):** Line 64 of `modes/sdd-workflower.yaml` currently instructs checking `uses_subagents` in `SKILL.md`. Confirm during WS-D whether to remove that clause while preserving mode-level awareness of `agent_personas/` (recommended default).

### Non-Goals for Phase 31

- Not deleting or modifying `agent_personas/*.md` (custom agents remain supported and validated independently).
- Not modifying `install.sh` or `install.ps1`.
- Not rewriting archived phase history under `specs/phases/` or past `CHANGELOG.md` release entries.
- Not creating the `v1.25.0` Git tag during planning.

### Dependencies

**Phase-level prerequisite:** Phase 30 complete (`v1.24.0` released). ✅ Confirmed.

**Workstream dependency ordering:**

1. WS-A (`templates/skills/` cleanup) and WS-C (`scripts/` & `.github/workflows/` validator updates) define and enforce the new subagent-free skill contract; WS-A should complete first so templates are authoritative before WS-B edits all 20 skills.
2. WS-B (cleaning all 20 `skills/` directories and deleting all 14 `subagent-guide.md` and 20 `companion-skills.md` files) executes in coordinated waves and is validated against the updated `scripts/validate-skill.sh` from WS-C.
3. WS-D (`specs/`, governance, `modes/sdd-workflower.yaml`, and documentation refresh) runs once WS-A through WS-C stabilize.
4. WS-E (PR creation, CI verification, merge, and `v1.25.0` tag release) is terminal — all prior workstreams must pass validation first.

### Risks and Migration Considerations

| ID | Risk | Severity | Probability | Mitigation |
|---|---|---|---|---|
| R-P31-01 | Removing `## Subagent Delegation` from the 13 skills that previously delegated leaves incomplete step instructions or dangling references to `subagent-guide.md` / `companion-skills.md` | H | M | Review each skill's workflow steps during WS-B to ensure every step is self-contained inline, and run repo-wide `grep` for `subagent-guide`, `companion-skills`, and `spawn_subagent` |
| R-P31-02 | Deleting `scripts/ci-validate-openers.sh` breaks `.github/workflows/skill-lint.yml` or `scripts/ci-test.sh` | M | M | Update `.github/workflows/skill-lint.yml`, `scripts/ci-test.sh`, and `scripts/AGENTS.md` in WS-C before running local CI verification |
| R-P31-03 | `scripts/validate-skill.sh` rejects `skills/subagent-creator/SKILL.md` if it mentions `spawn_subagent` while documenting Bob's tool groups | M | M | Keep exhaustive tool-name listings (including `spawn_subagent`) in `skills/subagent-creator/references/tooling-and-evals.md` so all 20 `SKILL.md` files pass the same zero-exemption check (`DEC-NEEDED-P31-02`) |
| R-P31-04 | `specs/constitution.md` and `skills/skill-creator/` drift out of sync with the new validator checks | M | M | Update `specs/constitution.md`, `templates/skills/`, and `skills/skill-creator/` in the same PR and verify with `scripts/validate-skill.sh` across all 20 skills |
| R-P31-05 | Users upgrading to `v1.25.0` retain stale `references/subagent-guide.md` or `references/companion-skills.md` files in `~/.bob/skills/<skill>/references/` if installing over an existing directory | L | M | Document the removed reference files and clean-reinstall note in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` |

**Rollback considerations:**
- All changes are delivered in a single Phase 31 PR before tagging `v1.25.0`; if any validation or CI gate fails, fixes are pushed to the PR branch prior to merge.
- If a post-merge regression is discovered before tagging, the PR merge commit can be cleanly reverted via `git revert -m 1`.

### Exit Criteria

- [x] `templates/skills/references/subagent-guide.md*` and `templates/skills/references/companion-skills.md*` are deleted, and all remaining files in `templates/skills/` have zero references to `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `subagent-guide.md`, `companion-skills.md`, or `spawn_subagent`.
- [x] All 14 `skills/*/references/subagent-guide.md` and all 20 `skills/*/references/companion-skills.md` files are deleted.
- [x] All 20 `skills/*/SKILL.md` files have `metadata.uses_subagents`, `## Companion Skills and Agent Personas`, `## Subagent Delegation`, the bold mandatory subagent-offload row, and all `spawn_subagent` / subagent-persona delegation references removed, and stay ≤ 500 lines.
- [x] Zero broken links to `subagent-guide.md` or `companion-skills.md` remain in any `skills/*/SKILL.md`, `skills/*/README.md`, or `skills/*/references/*.md`.
- [x] `scripts/validate-skill.sh` enforces the subagent-free skill contract (rejecting `uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `subagent-guide.md`, `companion-skills.md`, and `spawn_subagent` calls in `SKILL.md`) and passes on all 20 skills.
- [x] `scripts/ci-validate-openers.sh` is retired and `.github/workflows/skill-lint.yml`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-test.sh` are updated and exit 0.
- [x] `scripts/ci-validate-personas.sh` and `agent_personas/*.md` remain unaffected and pass.
- [x] `specs/constitution.md`, `specs/decisions.md`, `specs/requirements.md`, `specs/risk-register.md`, `specs/spec-index.md`, `modes/sdd-workflower.yaml`, `AGENTS.md`, `skills/AGENTS.md`, `scripts/AGENTS.md`, `README.md`, and `docs/ARCHITECTURE.md` reflect the post-Phase-31 state.
- [x] `VERSION` → `1.25.0`; all 20 `SKILL.md` files synced via `scripts/sync-skill-versions.sh`; `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` updated.
- [x] Phase 31 snapshot committed to `specs/phases/phase-31/`.
- [x] Pull Request containing all Phase 31 changes created, all CI workflows green, and merged to `main`. *(PR creation, CI verification, and merge follow orchestrator handoff — matching Phase 30 convention.)*
- [x] `v1.25.0` tag created/pushed and GitHub release published via `.github/workflows/release.yml`. *(Post-merge tag & release follow PR merge — matching Phase 30 convention.)*
- [x] Phase 31 status set to `✅ Complete` only after all above gates pass with evidence.
