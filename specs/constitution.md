# sdd-assistant Agent for Bob — Project Constitution

**Version:** 1.27 (Phase 45 — v1.39.0)
**Applies to:** All contributors, agents, and automated tooling working in this repository (`sdd-assistant-agent`).

---

## 1. Coding Standards

### 1.1 Skill Frontmatter (SKILL.md)

#### Required Fields

Every SKILL.md frontmatter block must contain all of the following fields, in this order:

```yaml
---
name: <kebab-case-identifier>
description: <single-line inline description with trigger phrases>
metadata:
  author: "Product Excellence Office"
  version: "<semver>"
  display_name: <Human-Readable Title>
  short_description: <One sentence shown in skill list UI.>
  iconName: <icon-identifier>
  example_prompts:
    - "<prompt 1>"
    - "<prompt 2>"
    - "<prompt 3>"
---
```

#### Field Rules

| Field | Rule |
|-------|------|
| `name` | kebab-case; must match the containing directory name exactly |
| `description` | Single-line inline string (no `>-` / `>` / `\|` block scalars, per `DEC-047`); must include trigger phrases |
| `metadata.author` | Always `"Product Excellence Office"` |
| `metadata.version` | Quoted semver string; must match repository VERSION file at release time |
| `metadata.display_name` | Title Case; human-readable; no internal code names |
| `metadata.short_description` | Single sentence; ends with a period; no markdown |
| `metadata.iconName` | Non-empty string; use existing icon names from the platform |
| `metadata.example_prompts` | List of 3–5 realistic invocations |

#### Allowed Optional Fields

Optional fields may appear strictly after `example_prompts`. Permitted optional fields:

- `argument-hint` — Short hint for command palette (e.g. `"[version, e.g. v1.9.0]"`)
- `user-invocable` — Boolean (defaults to `true`)
- `disable-model-invocation` — Boolean (defaults to `false`)

No other custom metadata fields are permitted without an update to this constitution.

#### Forbidden Patterns

- Do not use plain (unquoted) strings for `version:` in new skills; always quote.
- Do not use tabs in YAML frontmatter; indent with two spaces.
- Do not place content on the same line as a `---` delimiter.
- Do not nest `example_prompts` items (flat list only).

### 1.2 Shell Scripts

All scripts in `scripts/` must:

- Use `#!/usr/bin/env bash` shebang (not `/bin/sh`).
- Include `set -euo pipefail` at the top.
- **Aggregator exception (`S-15`, `DEC-P40-01`, `#91`):** Multi-check and test-aggregating
  runners (`qa-{go,python,rust}/scripts/run_checks.sh`, `test_clean_branches.sh`,
  `test_validate_commit.sh`) may use `set -uo pipefail` so they collect multiple failures and
  exit non-zero after reporting all results. Single-operation utility scripts (including
  `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh`) use
  `set -euo pipefail`.
- **PowerShell parity:** Windows `.ps1` scripts must enable strict mode via
  `$ErrorActionPreference = 'Stop'` and `Set-StrictMode -Version Latest`.
- Be executable (`chmod +x`).
- Support `--dry-run` flag for all write operations.
- Print errors to stderr (`>&2`), progress to stdout.
- Exit with documented codes (0 = success, 1 = config error, 2 = validation error).

### 1.3 Markdown Style & Structural Standards (Skill Bodies)

#### Formatting & Size

- Use `##` sections for top-level headings within a skill body.
- Use `###` for sub-sections; avoid deeper nesting where possible.
- Code blocks must include a language identifier (` ```bash`, ` ```yaml`, ` ```python`).
- Lines in skill bodies should be kept under 100 characters where practical.
- **Line limit:** SKILL.md files must not exceed **500 lines** total (frontmatter + body).
  If a skill body grows beyond this limit, move excess prose to `references/` documents
  within the skill directory and link to them from the body. See DEC-013.

#### Canonical Templates & Flat-Layout Adaptation

- `templates/skills/` is the canonical authoring scaffold and review checklist set for skills
  in this repository:
  - `SKILL.md` — base template with frontmatter and full section layout.
  - `SKILL.core.md` — core pipeline variant (`## Position in the Workflow`, `## Hand-off`).
  - `SKILL.specialized.md` — specialist variant (`## Use When`, `## Do Not Use When`,
    `## Routed From`).
  - `SKILL.minimal.md` — concise variant for short, self-contained skills.
  - `skill-quality-checklist.md` — review gate used before opening a PR (do not copy into a
    skill directory).
- Companion `*.doc.md` files under `templates/skills/` are authoring aids only and must never
  be copied into a skill directory or referenced from a `SKILL.md` body.
- **Flat-layout adaptation (`DEC-P29-03`):** Although upstream `templates/skills/` docs mention
  tiered `skills/core/` and `skills/specialized/` paths, this repository strictly preserves the
  flat `skills/<skill-name>/` directory layout. Never introduce `skills/core/` or
  `skills/specialized/` subdirectories.

#### Required Body Sections & Subagent-Free Skill Invariant

Every skill under `skills/<skill-name>/` must satisfy these structural invariants (with zero
per-skill exemptions per `DEC-P31-01` and `DEC-P31-03`; enforced by
`scripts/validate-skill.sh` Checks 1–10):

- **Frontmatter order & values (§1.1):** `author: "Product Excellence Office"`, 3–5
  `example_prompts`, and allowed optional fields strictly after `example_prompts`.
- **`## Operating Assumptions`:** Documents preconditions, required directories/files, and
  tooling assumptions before execution begins.
- **`## ⚠️ Mandatory Rules`:** Two-column Markdown table (`Rule | ❌ Never do this`) mandating
  calling `ask_followup_question` when presenting options or requiring approval before the next
  step (never ask in plain prose or proceed without an explicit answer).
- **Skill `README.md`:** Every skill directory must include a human-facing `README.md`.
- **`references/` `## Contents` TOC:** Every non-stub `references/*.md` file must include a
  valid `## Contents` heading (standalone `Not applicable` stub files are excluded).
- **Subagent-free contract (uniform across all 23 skills; zero exemptions):**
  - The following are **forbidden** in every skill directory:
    1. `metadata.uses_subagents` in `SKILL.md` frontmatter.
    2. `references/subagent-guide.md` and `references/companion-skills.md`.
    3. `## Subagent Delegation`, `## Companion Skills and Agent Personas`,
       `YOU MUST ALWAYS OFFLOAD AND DELEGATE`, and `spawn_subagent` in `SKILL.md` bodies.
  - `skills/subagent-creator/references/tooling-and-evals.md` retains Bob's built-in tool
    catalogue (including `spawn_subagent`) per `DEC-P31-03`.
  - Brief inline cross-references to sibling skills are permitted at the relevant workflow step,
    provided no subagent/persona delegation is introduced (`DEC-P31-01`). Custom agents remain
    independently invocable assets under `agent_personas/` (see §7.6).

---

## 2. Architecture Rules

### 2.1 Layering

This repository is a flat collection of skills. There is no runtime code beyond scripts.

```
skills/
├── <skill-dir>/SKILL.md    # Declarative skill definition
└── scripts/                 # Automation utilities (version sync, release)
```

Rules:
- Skills do not import or depend on each other at runtime.
- Scripts depend only on: the `VERSION` file, SKILL.md files, and standard Unix tools.
- No skill body may reference absolute file paths (use relative paths and `~` conventions only).

### 2.2 Dependency Direction

```
release-publish/SKILL.md  →  scripts/sync-skill-versions.sh  →  VERSION
8-skill SDD lifecycle     →  specs/phases/phase-<NN>/ layout (§2.6)
  (sdd-constitution, sdd-requirements, sdd-plan, sdd-tasks, sdd-validation,
   sdd-governance, sdd-status, sdd-rotate-phase — docs/workflow conventions only)
git-workflows/SKILL.md    →  unified Git commit, PR, branch-per-phase, sync & worktree
                             workflows (absorbed quick-commit and task-commit in
                             Phase 33, DEC-P33-05)
```

Across all **23 active skills**, no other cross-skill hard dependencies are permitted. Soft
references (documentation links to sibling skills) are allowed.

### 2.3 Module Boundaries

| Boundary | Rule |
|----------|------|
| `specs/` | SDD documents only. No skill bodies here. |
| `scripts/` | Automation scripts only. No skill bodies or specs. |
| `*/SKILL.md` | Each SKILL.md is self-contained. |
| `*/README.md` | Human-facing documentation for the skill directory. |
| `release-notes/` | Release notes only (`RELEASE_NOTES.md`). Not committed permanently. |
| `agent_personas/` | Custom-agent persona Markdown (`.md`) files with YAML frontmatter. One `.md` file per agent. See §7.6. |
| `install.sh` | Repository-root installer for macOS/Linux. See §1.4. |
| `install.ps1` | Repository-root installer for Windows. See §1.4. |
| `docs/` | User-facing documentation (e.g. `INSTALL.md`). No SDD specs here. |
| `.github/workflows/` | GitHub Actions workflow YAML files only. |

### 2.5 Rule File Naming Convention

All normative repository rules live in a **single consolidated file**: `rules/sdd-rules.md`
(`DEC-P33-04`). The four legacy numbered rule files (`01-critical.md`, `02-code-style.md`,
`03-testing.md`, and `04-documentation.md`) were retired in v1.27.0 and removed from `rules/`.

#### File & Section Layout

`rules/` contains exactly two files: `sdd-rules.md` and `AGENTS.md`. Inside `rules/sdd-rules.md`,
all **95 normative rules** are organized into four core ordered sections plus a conditional
fifth section, with all existing ID prefixes preserved (`DEC-P34-06`, `DEC-P37-03`):

1. **Critical Rules (Highest Precedence)** — `C-00`–`C-20` (21 rules)
2. **Code Style Rules** — `S-01`–`S-33` (33 rules)
3. **Testing Rules** — `T-01`–`T-15` (15 rules)
4. **Documentation & Process Rules** — `D-01`–`D-26` (26 rules)
5. **Skills-Repository Rules (Conditional)** (`## Skills-Repository Rules (Conditional)`)
   *(conditional section, active only when the target repository owns `SKILL.md` files outside
   installed tool directories `.bob/`, `~/.bob/`, `$HOME\.bob\` — e.g. `skills/*/SKILL.md` — or
   when `specs/constitution.md` declares a skills repository; `DEC-P37-03`, `DEC-P39-02`, `#81`,
   `DEC-P40-01`, `#91`, `DEC-P41-04`, `#109`)* — groups **45 conditional rules** without adding,
   removing, or renumbering any of the **95** rule IDs (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`,
   `D-01`–`D-26`). In Phase 40 (`#91`), **18 source-repository rules** (`S-14`–`S-19`,
   `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20`) were relocated out of
   the always-on sections into `## Skills-Repository Rules (Conditional)`; in Phase 41 (`#109`),
   **5 skill-authoring rules** (`S-20`–`S-24`, keeping `S-22` advisory `"where practical"`) were
   likewise relocated into `## Skills-Repository Rules (Conditional)`, leaving **50 always-on
   rules** and **45 conditional rules** (`95` total; zero renumbering). `S-25`, `S-26`, `S-27`,
   `S-30`, and `D-08` (alongside `D-09`) remain in always-on sections so general branch/commit,
   verification, and installed-skill `skill-creator` guidance continue to apply. Consumer
   repositories without owned `SKILL.md` files skip the conditional section while retaining all
   50 general rules.

#### Canonical Rule Bullet Format & Mode-Rule Separation

- **Canonical prefix bullet format (`DEC-P34-06`):** Every rule bullet in `rules/sdd-rules.md`
  must use the leading prefix format **`- (<PREFIX>-<NN>) <Rule-definition>`** (for example,
  `- (C-00) Intra-file section precedence: ...`), replacing the legacy trailing suffix format
  `- <Rule-definition> (<PREFIX>-<NN>)`. All 95 rule bullets must match
  `^- \([CSTD]-[0-9]{2}\) ` with zero trailing suffix IDs.
- **Mode-to-rules separation (`DEC-P34-06`):** `modes/sdd-assistant.yaml` retains only the most
  critical orchestrator rules inline (mandatory confirmation gates, mandatory subagent delegation
  and opener, mandatory rule-file loading referencing `rules-sdd-assistant/` — workspace-first
  `.bob/rules-sdd-assistant/sdd-rules.md`, global fallback
  `~/.bob/rules-sdd-assistant/sdd-rules.md` — and mandatory timestamp & no-fabrication guard)
  and defers all other normative rules to `rules/sdd-rules.md`.

#### Intra-File Precedence

Rule `C-00` encodes intra-file section precedence: **Critical Rules (`C-*`) always override
Code Style (`S-*`), Testing (`T-*`), and Documentation & Process (`D-*`) rules** when a conflict
arises. Agents and tooling must honor this section order when evaluating rules.

#### Rule-ID Maintenance Policy

- **Preserve existing IDs:** Do not renumber existing rule IDs (`C-*`, `S-*`, `T-*`, `D-*`);
  historical specs, frozen phases, and skill references cite them directly.
- **Adding new rules:** Append the next unused integer within the matching section prefix using
  the canonical prefix bullet format `- (<PREFIX>-<NN>) <Rule-definition>` and register
  structural changes in `rules/AGENTS.md` and `docs/ARCHITECTURE.md` (when applicable).
- **Breaking edits / renumbering:** Removing or renumbering an already-published rule ID is a
  breaking change and requires:
  1. A dedicated task in `specs/phases/phase-<NN>/tasks.md` for the change.
  2. A companion task to update all references across the repository (`modes/`, install scripts,
     `docs/ARCHITECTURE.md`, `README.md`, skills, and constitution examples).
  3. A `MAJOR` version bump if the change alters the precedence or meaning of published rules.

#### Post-Install Portability Invariant (`DEC-P38-05`, `DEC-P39-03`)

All four installed runtime asset classes — `modes/`, `rules/`, `agent_personas/`, and `skills/`
(including installed skill support files `README.md`, `references/*.md`, `templates/*.md`, and
`evals/*.json`) — are copied by `install.sh` / `install.ps1` into consumer repositories or
`~/.bob/` (`$HOME\.bob\`) and must remain self-contained after installation. Installed runtime
assets **must not** cite:

- Source-repository-only files (`specs/root-files-conventions.md`, `phase-file-examples/`,
  `docs/INSTALL.md`, or hard-coded `scripts/release.sh` dependencies).
- Internal decision-register identifiers (`DEC-P*` or repo-specific `DEC-0*`, preserving
  `sdd-governance`'s illustrative `DEC-0*` exemption).
- Constitution section numbers (`specs/constitution.md §*`, or bare `§2.6`, `§7.5`, `§7.6`).
- Repository-history phrasing such as `"Phase 32+"` (use universal active/new-phase wording per
  `D-24`, with legacy frozen phases exempt; `#76`).
- Unguarded source-repository path leaks such as `agent_personas/`, `rules/sdd-rules.md`
  (excluding installed `.bob/rules-sdd-assistant/sdd-rules.md`; `#92`), or `"this repository's
  root"` (explicitly guarded `"source repository"` origin notes are permitted; `#82`).

Reference generic rule IDs (`D-08`, `D-09`, `D-24`, `D-25`) and bundled skill `templates/` or
`references/` instead. `scripts/ci-lint.sh` Pass 5 enforces this invariant across all four
asset classes and installed skill support files in CI (**227 scanned files**: `42` primary
runtime + `185` skill support, incl. `skills/gh-cli-workflows/templates/issue-remediation-plan.md`).

#### DRY Cross-Platform OS-Awareness Invariant (`DEC-P39-04`)

Across all four installed runtime asset classes (`rules/`, `modes/`, `agent_personas/`, and
`skills/`), every Unix/macOS shell command and `~/.bob/` path must pair its Windows/PowerShell
equivalent so macOS/Linux and Windows users receive accurate, runnable guidance without
duplicating Bash CI/helper scripts in `scripts/`:

- Date (`C-05`): `date +%Y-%m-%d` ↔ `Get-Date -Format yyyy-MM-dd`
- Line count (`D-24`): `wc -l <= 1000` ↔ `(Get-Content <file> | Measure-Object -Line).Lines -le 1000`
- Search / read / list: `grep` ↔ `Select-String`, `cat` ↔ `Get-Content`, `find` ↔ `Get-ChildItem`
- Temp files / permissions: `mktemp`/`rm -rf` ↔ `New-TemporaryFile`/`Remove-Item -Recurse -Force`;
  note `chmod +x` is macOS/Linux only
- Python venv (`S-30`): `python3 -m venv` ↔ `py -3 -m venv` / `.venv\Scripts\python.exe`
- Scripts / paths: `pwsh -File` or Git Bash / WSL fallback for `.sh` helpers;
  `~/.bob/...` ↔ `$HOME\.bob\...`

Keep OS-aware additions DRY (canonical pairs in `rules/sdd-rules.md` and
`modes/sdd-assistant.yaml`, concise inline pairs in `agent_personas/*.md` and
`skills/*/SKILL.md`), enforce `SKILL.md <= 500` lines per `S-23`, and introduce zero repo-only
leaks.

#### Validation & Upgrade Cleanup

`scripts/ci-lint.sh` enforces in CI that `rules/` contains `sdd-rules.md` (with no stray numbered
`[0-9]{2}-*.md` files), that every rule bullet conforms to the `- (<PREFIX>-<NN>) ` prefix
formatting with zero trailing suffix IDs (Pass 4), and that all four installed asset classes —
including installed skill support files (`README.md`, `references/*.md`, `templates/*.md`,
`evals/*.json`) — satisfy the post-install portability invariant above, blocking `"Phase 32+"`
and unguarded source-repo path leaks (Pass 5). `install.sh --clean` and `install.ps1 -Clean`
remove the four retired numbered rule files from pre-v1.27.0 user installs to prevent duplicate rule
loading, as well as the legacy `rules-sdd-workflower/` directory, retired `github-cli` skill
directory, and legacy `sdd-workflower` mode entries (`DEC-P36-01`, `DEC-P36-04`).

### 2.4 Architecture Documentation Maintenance

The user-facing system architecture document `docs/ARCHITECTURE.md` is a critical resource for both developers and orchestrator agents. To prevent documentation from becoming stale as the repository evolves, the following rules apply:

- `docs/ARCHITECTURE.md` must be kept fully synchronized with the actual skills, personas, modes, and folder layouts present in the active repository.
- Whenever skills are added, removed, renamed, moved, consolidated, or replaced, or when their architectural responsibilities change, `docs/ARCHITECTURE.md` must be reviewed and updated.
- References to absent skills must be removed or updated only after verifying whether those skills were renamed, moved, consolidated, generated, aliased, or replaced.

### 2.6 Phase Specification Layout & Line-Count Limits

All active and completed phase-scoped SDD artifacts live at permanent paths under
`specs/phases/phase-<NN>/` (zero-padded two-digit phase number) and are frozen in place at
phase close via status metadata (`Status: 🔵 Active` → `Status: 🔒 Frozen`) rather than moved
across directories:

- **Repo-wide living documents (`specs/` root):** `constitution.md`, `requirements.md`,
  `plan.md` (Architecture, Roadmap Overview table, and Phase Dependencies only),
  `decisions.md`, `risk-register.md`, and `spec-index.md`.
- **Phase-scoped documents (`specs/phases/phase-<NN>/`):** `plan.md`, `tasks.md`,
  `validation.md`, and `notes.md` (added at phase close). Their structure follows the
  canonical templates and references bundled in the owning `sdd-*` skills.
- **Mandatory 1,000-line cap (`DEC-P38-04`, `#63` Option 1):** Both
  `specs/phases/phase-<NN>/plan.md` and `specs/phases/phase-<NN>/tasks.md` **must not exceed
  1,000 lines** (`wc -l <= 1000`) for all **active and new phases**. In this repository,
  pre-existing `Status: 🔒 Frozen` phases (`phase-01`–`phase-31`) are grandfathered/exempt.
  `scripts/ci-lint.sh` Pass 3 enforces the ceiling on `NN >= 32` and any non-`🔒 Frozen` phase.
  Keep prose dense, tables scannable, and verification blocks focused; split overly large phases
  into two sequential phases rather than exceeding the 1,000-line ceiling.
- **Deterministic phase resolution:** Phase-aware skills resolve the target phase directory
  in priority order:
  1. **Step 1 (Explicit argument):** explicit `--phase <NN>`, task-ID prefix (`T<N>-XX`), or
     gate-ID prefix (`V<N>-XX`) → `specs/phases/phase-<NN>/`.
  2. **Step 1.5 (Branch-name phase inference, `DEC-P33-02`):** when no explicit `--phase <NN>`,
     task-ID, or gate-ID is supplied, inspect `git branch --show-current`; if it matches
     `^(feature/)?phase[-/]?0*([0-9]+)`, zero-pad the captured number and resolve
     `specs/phases/phase-<NN>/` automatically before falling back to Step 2.
  3. **Step 2 (Active status header scan):** scan `specs/phases/phase-*/tasks.md` (or
     `plan.md`) for `Status: 🔵 Active` / `🔵 In Progress`. Multiple concurrent `Status: 🔵 Active`
     phase branches are permitted when disambiguated by Step 1 or Step 1.5; if Step 2 itself
     finds multiple ambiguous matches, halt and ask via `ask_followup_question`.
  4. **Step 3 (Legacy fallback):** fall back to root `specs/tasks.md` only when no active phase
     directory exists.
  5. **Step 4 (Missing-`specs/` fallback — 4-state model, `DEC-P37-04`, `DEC-P38-01`):** evaluate
     repository spec state deterministically before offering setup or halting:
     1. **Uninitialized** (neither `specs/constitution.md` nor a phase dir / legacy
        `specs/tasks.md`): stop, report the missing paths, and offer the **SDD Setup & Bootstrap**
        workflow.
     2. **Constitution-only** (`specs/constitution.md` present, no phase dir / legacy
        `specs/tasks.md`): allow Planning (`phase-01/`) and root spec edits; halt Task Execution /
        Phase Rotation and offer Phase 01 Planning.
     3. **Phase-only** (phase dir or legacy `specs/tasks.md` present, no `specs/constitution.md`):
        halt spec-compliance / governance audits and offer `sdd-constitution` only (do not offer
        full Bootstrap over existing phase files).
     4. **Both present:** proceed normally via Steps 1 → 1.5 → 2 → 3.
     Four standalone/read-only workflows are exempt without `specs/`: Code & Configuration Review
     without spec audit, Documentation Search against non-spec docs, ad-hoc Git/GitHub/QA, and
     standalone `release-prepare`.
- **Concurrent phases, shared-root deferral & two-stage closeout (`DEC-P33-02`, `DEC-P33-03`, `DEC-P38-03`):**
  When running concurrent phase branches, follow the six conflict-avoidance guardrails:
  (1) disjoint file/module ownership planning, (2) pre-allocated phase-scoped IDs
  (`T<NN>-XX`, `V<NN>-XX`, `DEC-P<NN>-<XX>`, `RSK-P<NN>-<XX>`), (3) **shared-root-file deferral**
  (`CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md`,
  `specs/risk-register.md`, `specs/spec-index.md`, `VERSION`) until post-merge integration,
  (4) periodic sync from `--base <branch>`, (5) `merge` or `squash` for divergent multi-commit
  phase PRs, and (6) `git worktree` recipes for isolated local multi-phase work.
  - **`sdd-rotate-phase --stage phase-branch` (pre-PR):** Run on the phase branch to validate
    completion, freeze `specs/phases/phase-<NN>/{plan,tasks,validation}.md` (`Status: 🔒 Frozen`),
    and write `specs/phases/phase-<NN>/notes.md` — touching **zero** shared root living files.
  - **`sdd-rotate-phase --stage post-merge` (post-PR):** Run on short-lived branch
    `chore/phase-<NN>-closeout` cut from `<base-branch>` after merge to update shared root living
    files (`specs/plan.md`, `specs/phases/README.md`, `CHANGELOG.md` entry notes as applicable)
    and verify clean integration, landing via `GATE-COMMIT` / `GATE-PUSH` / `GATE-PR` / `GATE-MERGE` (or direct `<base-branch>` commit
    only with explicit `C-01` approval).
  - Running `sdd-rotate-phase` with no `--stage` flag retains single-stage closeout on
    `chore/phase-<NN>-closeout` (or direct `<base-branch>` commit only with explicit `C-01`
    approval).

---

## 3. Dependency Policy

### 3.1 Allowed Dependencies

| Dependency | Allowed |
|------------|---------|
| `git` | ✅ Required |
| `python3` | ✅ Required (for YAML patching and validation) |
| `bash` (3.2+) | ✅ Required |
| Standard Unix tools (`sed`, `awk`, `grep`, `find`) | ✅ Allowed |
| `gh` (GitHub CLI) | ✅ Allowed (for release scripts) |

### 3.2 Forbidden Dependencies

- No `npm`, `node`, `brew`, `pip`, or `gem` packages as script dependencies.
- No external HTTP calls from `scripts/` (no `curl` to third-party APIs).
- No Python packages beyond the standard library **in `scripts/`** (the sync script uses
  only `re`, `sys`, and `os`).

### 3.3 pyyaml — Virtual Environment Requirement

`pyyaml` is **not** part of the Python standard library and is not installed by default on
macOS or most Linux distributions. Any command (in tasks, validation gates, or agent
procedures) that runs `import yaml` must use a virtual environment:

```bash
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR"
"$VENV_DIR/bin/pip" install --quiet pyyaml
# … run commands with "$VENV_DIR/bin/python3" …
rm -rf "$VENV_DIR"
```

Rules:
- **`scripts/sync-skill-versions.sh`** must never `import yaml`; use pure-regex frontmatter
  patching only (this is already the design per DEC-003).
- **Validation and verification scripts** (run manually or by agents) that parse YAML
  frontmatter must always use the venv pattern above.
- **Agent-run inline `python3 -c` commands** that import `yaml` must use the venv pattern.
- The temporary venv directory must be cleaned up (`rm -rf`) after each use.

### 3.4 New Dependency Approval

Any new dependency must be documented in `specs/decisions.md` with:
- Why the dependency is needed.
- Why existing allowed dependencies cannot fulfill the need.
- How to install it on a fresh macOS developer machine.

---

## 4. Security & Privacy Rules

### 4.1 Secrets

- **Never** commit API tokens, passwords, or personal access tokens to any file.
- **Never** log or print values from environment variables that could contain credentials.
- The `scripts/sync-skill-versions.sh` script must never read or print environment variables
  other than `VERSION` (derived from the VERSION file, not an env var).

### 4.2 Logging Redaction

- Scripts print only: file paths, version strings, and exit codes.
- No script may print the full contents of a SKILL.md body to stdout.

### 4.3 PII Handling

- No PII appears in skill bodies, example prompts, or scripts.
- Example prompts in SKILL.md must use fictional names and generic scenarios.

---

## 1.4 Install Scripts (`install.sh`, `install.ps1`)

Install scripts at the repository root must:

- Copy only the directories listed in §7.5 (managed skill directories) into the target
  `SKILLS_DIR` (default: `~/.bob/skills/`).
- Copy agent persona files from `agent_personas/` into `AGENTS_DIR` (default: `~/.bob/agents/`).
- Copy `rules/sdd-rules.md` into `RULES_DIR` (default: `~/.bob/rules-sdd-assistant/`) and merge
  `modes/sdd-assistant.yaml` into `custom_modes.yaml` (default:
  `~/.bob/settings/custom_modes.yaml`).
- Support workspace-scoped installation via `--workspace <path>` / `-w <path>` (`install.sh`)
  and `-Workspace <path>` (`install.ps1`), targeting
  `<ws>/.bob/custom_modes.yaml`, `<ws>/.bob/skills/`, `<ws>/.bob/agents/`, and
  `<ws>/.bob/rules-sdd-assistant/` (mode-scoped rules, not workspace-wide `.bob/rules/`),
  per `DEC-P36-01`. Workspace-scoped installs **also** install `rules/sdd-rules.md` to the
  global fallback (`~/.bob/rules-sdd-assistant/sdd-rules.md` on macOS/Linux;
  `$HOME\.bob\rules-sdd-assistant\sdd-rules.md` on Windows) unless `RULES_DIR` overrides it
  (respecting `--dry-run` / `-DryRun`), per `DEC-P39-01` (`#75` Option 1).
- Support `--clean` (`install.sh`) / `-Clean` (`install.ps1`) migration removing retired
  artifacts: pre-v1.27.0 numbered rule files, retired personas, the legacy `github-cli` skill
  directory, `rules-sdd-workflower/`, and legacy `sdd-workflower` mode entries from
  `custom_modes.yaml` (`DEC-P36-04`).
- Support surgical uninstall via `-u` / `--uninstall` (`install.sh`) and
  `[Alias("u")] [switch] $Uninstall` (`install.ps1`) per `DEC-P37-05`:
  - Remove **only** `sdd-assistant-agent`-owned items (the 23 bundled skills, 17 bundled custom
    personas, `rules-sdd-assistant/`, and the `slug: sdd-assistant` entry in
    `custom_modes.yaml`), leaving all unrelated user skills, personas, and custom modes intact.
  - Work across both global (`~/.bob/`) and workspace (`--workspace <path>` / `-w <path>` or
    `-Workspace <path>`) scopes, honoring `SKILLS_DIR`, `AGENTS_DIR`, and `RULES_DIR` env-var
    overrides. Workspace uninstall (`--workspace --uninstall` / `-Workspace -Uninstall`) removes
    **only** the workspace copy so the global rules fallback stays intact for sibling workspaces
    (`DEC-P39-01`, `#75` Option 1).
  - Support `--dry-run` / `-DryRun` preview mode, offline and piped execution (no network calls
    or repo clone required), and idempotent re-runs (exiting `0` cleanly when already uninstalled).
  - Create a backup and perform round-trip YAML validation when surgically removing only the
    `slug: sdd-assistant` entry from `custom_modes.yaml`.
  - Pair optionally with `--clean` / `-Clean` to also remove legacy `sdd-workflower`,
    `rules-sdd-workflower/`, and retired `github-cli` leftovers.
- Be idempotent: safe to run multiple times without leaving stale files.
- Support `VERSION`, `SKILLS_DIR`, `AGENTS_DIR`, and `RULES_DIR` environment variable overrides.
- Warn (not fail) if `~/.bob/` does not exist (see DEC-009).
- Use `git clone --depth 1` as the primary source strategy; fall back to `curl` tarball
  (see DEC-010).
- Never modify shell rc files (`~/.bashrc`, `~/.zshrc`, `~/.profile`).
- Never write outside of the selected target scope (`SKILLS_DIR`, `AGENTS_DIR`, `RULES_DIR`,
  and `custom_modes.yaml` under `~/.bob/` or `<ws>/.bob/`), except that `--workspace` / `-w` /
  `-Workspace` also populates the global rules fallback
  (`~/.bob/rules-sdd-assistant/sdd-rules.md` / `$HOME\.bob\rules-sdd-assistant\sdd-rules.md`)
  unless `RULES_DIR` overrides it (`#75` Option 1).
- Print a summary of installed skills and their paths on completion.
- Exit with documented exit codes (0 = success, 1 = version/network error, 2 = clone failed,
  3 = copy operation failed).

### 1.5 GitHub Actions Workflows (`.github/workflows/`)

Workflow files must:

- Be valid YAML (parseable by `yaml.safe_load`).
- Declare explicit `permissions:` blocks (least privilege).
- Use `actions/checkout@v4` and `actions/setup-python@v5` for all Python-based steps.
- Use `ubuntu-latest` as the default runner (see DEC-011).
- Use only `GITHUB_TOKEN` for authentication (no PATs committed or referenced as secrets).
- Not include any hardcoded credentials, tokens, or repo-specific values that would
  prevent the workflow from working in a fork.

---

## 5. Testing Rules

### 5.1 Script Testing

Every script in `scripts/` must be manually validated before merging:

1. `--dry-run` mode must be verified to make no file changes (see Gate V-02).
2. Live mode must produce correct output (see Gate V-02).
3. Idempotency: running twice produces no second change.
4. Edge cases: script must be tested against a SKILL.md with an unquoted `version:` value.

### 5.2 YAML Validity

Every SKILL.md change must pass the YAML validity check in Gate V-03 before committing.

### 5.3 No Regressions

After any Workstream A or B commit, the following must hold:

- `find . -name 'SKILL.md' -not -path './.git/*' | xargs grep -L 'iconName'` produces no output.
- `find . -name 'SKILL.md' -not -path './.git/*' | xargs grep -L 'example_prompts'` produces no output.

---

## 6. Pull Request & Review Gates

### 6.1 PR Requirements

Every PR to `main` must:

- Reference the task ID (e.g. `T2-01`) in the PR description.
- Include the output of the relevant validation commands as evidence.
- Not introduce new missing metadata fields.
- Pass all YAML validity checks.

### 6.2 Review Checklist

Before approving a PR:

- [ ] SKILL.md changes only touch metadata fields or legitimate body content.
- [ ] No secrets or tokens introduced.
- [ ] Script changes include `--dry-run` test evidence.
- [ ] `specs/` documents are consistent with each other.
- [ ] If any managed skill directory (§7.5) was modified, `skill-creator` was consulted and
      the metadata completeness check passed.
- [ ] If `install.sh` or `install.ps1` was modified, the skills list is consistent with §7.5.
- [ ] If a workflow file in `.github/workflows/` was modified, YAML validity was verified.

### 6.3 Merge Requirements

- Both **per-task PRs** (`feature/<task-id-lowercase>`) and **branch-per-phase PRs**
  (`phase/<NN>-<slug>` or `feature/phase-<NN>`) are supported (`DEC-P33-01`).
- **Base branch (`D-22`, `DEC-P40-01`, `#89`):** Resolve `<base-branch>` via the canonical
  5-step order:
  1. Explicit `--base <branch>` / caller-supplied `base_branch` / user instruction.
  2. Existing PR target (`gh pr view [<pr>] --json baseRefName --jq '.baseRefName'`, when
     PR-scoped).
  3. `specs/constitution.md` (when declared).
  4. `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`), falling back to
     `origin/main` → `origin/master` → local `main` / `master`.
  5. Halt and ask via `ask_followup_question` (or return `verdict: "comment"` /
     `status: "blocked"` in read-only subagents) when unresolved.
- **Merge strategy:** Default is **`rebase`** (linear history) for short-lived per-task PRs.
  Explicit `--strategy rebase|squash|merge` overrides are supported; `squash` or `merge` is
  recommended for divergent multi-commit phase PRs.
- **Phase completion gate:** Before merging a phase-branch PR, verify all tasks in
  `specs/phases/phase-<NN>/tasks.md` are marked `[x]` and all pre-tag validation gates in
  `specs/phases/phase-<NN>/validation.md` are passing (`✅ PASS`). All gates in
  `specs/phases/phase-<NN>/validation.md` for the current phase must be `✅ PASS` before the
  phase is closed (not just individual PRs).

---

## 7. Agent Rules

### 7.1 Allowed Operations

Agents working in this repository may:

- Read any file in the repository.
- Apply targeted `apply_diff` patches to SKILL.md frontmatter fields.
- Write new files in `specs/` or `scripts/`.
- Add or modify `example_prompts`, `short_description`, `iconName`, `display_name` fields.
- Run `git status`, `git diff`, `grep`, and `find` commands.

### 7.2 Forbidden Operations

- **Never** rewrite a SKILL.md body in full without explicit user instruction.
- **Never** rename skill directories.
- **Never** change the `name` field in a SKILL.md without changing the directory name
  to match, or vice versa.
- **Never** add dependencies not listed in §3.1.
- **Never** commit directly to `main` without a PR unless the user explicitly approves
  a direct push (e.g. for SDD doc-only commits with no code impact).

### 7.5 Skill-Creator Consultation (Managed Skill Directories)

When any file inside the following 23 managed skill directories is **created, modified, or
enhanced**, the agent **must** activate the `skill-creator` skill before applying changes:

```
skills/gh-cli-workflows/  skills/git-workflows/       skills/qa-bash/
skills/qa-go/             skills/qa-powershell/       skills/qa-python/
skills/qa-rust/           skills/release-prepare/     skills/release-publish/
skills/sdd-constitution/  skills/sdd-governance/      skills/sdd-plan/
skills/sdd-requirements/  skills/sdd-rotate-phase/    skills/sdd-status/
skills/sdd-tasks/         skills/sdd-validation/      skills/skill-creator/
skills/subagent-creator/  skills/task-implement/      skills/task-merge/
skills/task-review/       skills/task-verify/
```

> **Note:** `gh-workflows/`, `task-run/`, `release-run/`, `release-notes/`, `sdd-docs/`,
> `sdd-plan-next-phase/`, `sdd-populate-tasks/`, `sdd-validate/`, `quick-commit/`, and
> `task-commit/` are not active skill directories in `skills/` and are no longer listed as
> managed directories (the 4 legacy SDD skills were retired in Phase 32, `DEC-P32-01`;
> `quick-commit/` and `task-commit/` were retired in Phase 33 and consolidated into
> `skills/git-workflows/`, `DEC-P33-05`; `github-cli` was renamed to
> `skills/gh-cli-workflows/` in Phase 36, `DEC-P36-03`).
>
> **Self-referential loop-prevention exception (`skills/skill-creator/`):** Do **not** invoke
> `use_skill("skill-creator")` when modifying files inside `skills/skill-creator/` itself.
> Apply direct manual edits instead, then validate the result with
> `scripts/validate-skill.sh skills/skill-creator` and the `skill-quality-checklist.md` review
> gate.

**Why:** The `skill-creator` skill enforces the frontmatter schema, description quality,
`example_prompts` standards, and `iconName` conventions defined in §1.1, plus the structural
invariants defined in §1.3. Activating it prevents regressions introduced by edits that do not
go through those checks.

**Consultation procedure:**

1. Use `use_skill("skill-creator")` to load the skill-creator instructions into context
   (skipped **only** when editing `skills/skill-creator/` itself per the exception above).
2. Follow its guidance for the specific operation (create / modify / enhance).
3. After the edit, confirm that the skill passes `scripts/validate-skill.sh skills/<skill-name>`
   (Checks 1–10) and the V-01 metadata completeness check (see `validation.md` Gate V-01).

**This rule applies to ALL agents and humans editing files in those directories.**

### 7.6 Subagent-Creator Consultation (Agent Personas Directory)

When any custom-agent persona Markdown (`.md`) file inside `agent_personas/` is **created or
modified**, the agent **must** activate the `subagent-creator` skill before applying changes.

**Why:** The `subagent-creator` skill enforces correct identity design, system prompt
structure, Bob custom-agent schema compliance, least-privilege tool-group selection, output
constraints, and behavior constraint conventions for agent persona Markdown files. Activating
it ensures that any subagent persona added to support enhanced skills is well-defined,
purposeful, and consistent with the official IBM Bob custom-agent schema.

**Scope & Updated 17-Persona Roster:** All `.md` files in `agent_personas/` (excluding
`AGENTS.md`). This directory contains **17 active custom-agent persona Markdown files**
(net total unchanged in Phase 34: 4 retired, 4 added; `DEC-P34-01`–`DEC-P34-04`; Phase 35 added
`qa-runner-bash.md` and `qa-runner-powershell.md`) and is the
canonical location for custom-agent personas (with YAML frontmatter) maintained as independently
invocable assets per §1.3 / `DEC-P31-01`:

```
gh-workflows-runner.md          git-workflows-runner.md         qa-runner-bash.md
qa-runner-go.md                 qa-runner-powershell.md         qa-runner-python.md
qa-runner-rust.md               release-changelog-validator.md  release-preflight-checker.md
release-qa-reviewer.md          sdd-phase-planner.md            sdd-snapshot-agent.md
sdd-spec-author.md              sdd-spec-validator.md           task-implementer.md
task-reviewer.md                task-verifier.md
```

- **Added in Phase 35 (2 personas):**
  - `qa-runner-bash.md` — Bash QA runner persona.
  - `qa-runner-powershell.md` — PowerShell QA runner persona.
- **Retired in Phase 34 (4 personas; removed by `install.sh --clean` / `install.ps1 -Clean`):**
  `sdd-status-analyzer.md` (merged into `sdd-spec-validator.md`, `DEC-P34-02`),
  `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and
  `release-preflight-test-suite.md` (consolidated into `release-preflight-checker.md`,
  `DEC-P34-03`). (`quick-commit-agent.md` was previously retired in Phase 33, `DEC-P33-05`.)
- **Added in Phase 34 (4 personas):**
  - `release-preflight-checker.md` — consolidated, language-agnostic release preflight checker
    (`clean-tree`, `tag-check`, `test-suite` via dynamic discovery per `D-22`; `DEC-P34-03`).
  - `task-reviewer.md` — strictly read-only 5-dimension PR/diff reviewer (`read`, `execute`,
    `skill`; `DEC-P34-04`).
  - `task-verifier.md` — language-agnostic task verification runner (`read`, `execute`, `skill`;
    `DEC-P34-04`).
  - `task-implementer.md` — full single-task implementation specialist (`read`, `edit`,
    `execute`, `mcp`, `skill`, `todo`; excludes `mode`, `subagent`, `subtask`, `workflow` and
    enforces confirmation-gate safety; `DEC-P34-04`).
- **Narrowed & unified SDD personas (`DEC-P34-01`, `DEC-P34-02`):**
  - `sdd-phase-planner.md` is narrowed strictly to `create | update` for `plan.md`, `tasks.md`,
    and `validation.md`; `sdd-snapshot-agent.md` is the sole owner of phase closeout,
    freeze-in-place rotation, and `notes.md`.
  - `sdd-spec-validator.md` unifies read-only spec validation and status reporting via
    `scope: "status-only"` (preserving per-task workstream output) and Step 1.5 branch-name
    phase inference (`^(feature/)?phase[-/]?0*([0-9]+)`). Per `D-21` (with explicit owner
    approval recorded on `#90`; `DEC-P40-02` Option 1), it uses `groups: [read, execute, skill]`
    with an explicit OS-aware read-only allow-list:
    - macOS/Linux: `wc -l`, `grep` (incl. `grep -c "✅ PAS[S]"`), `find`, `date +%Y-%m-%d`,
      `git branch --show-current`, `git status --short`.
    - Windows PowerShell: `(Get-Content <file> | Measure-Object -Line).Lines`, `Select-String`,
      `Get-ChildItem`, `Get-Date -Format yyyy-MM-dd`, `git branch --show-current`,
      `git status --short`.
    File edits and mutating git commands remain strictly prohibited. Caller-supplied
    `line_counts` remains optional as a cross-check.
  - `release-changelog-validator.md` (`DEC-P40-03`, `#88`) validates both
    `release-notes/RELEASE_NOTES.md` and `CHANGELOG.md` (when present: `# Changelog` header
    without requiring a repo-specific project name, valid head-entry formatting or no duplicate
    version), resolving `changelog-format.md` via `use_skill` → `.bob/skills/...` →
    `~/.bob/skills/...` / `$HOME\.bob\skills\...` and falling back strictly to explicit inline
    rules — with no `"training knowledge"` fallback.
- **Phase 41 persona contracts (`DEC-P41-01`–`DEC-P41-06`, per `D-21`):**
  - `task-reviewer.md` (`#102`, `#103`) expands required-at-least-one inputs to a **5-input
    scope** (`task_id`, `phase`, `pr_number`, `paths`, `diff_range`; `scope.review_type`:
    `"task | phase | pr | diff | files"`, full-file `read_file` fallback when no diff exists,
    and standalone no-`specs/` fallback per `D-25` Step 4) and enforces a **lossless verdict
    contract**: `"approve"` strictly requires all 5 dimensions `"pass"` and
    `blocking_findings: []`; `"comment"` covers warnings-only (`blocking_findings: []` →
    `NEEDS CHANGES`) or incomplete/unresolved inputs (non-empty `blocking_findings` → halt);
    `"request-changes"` covers any `"block"` finding (`BLOCKED`).
  - `sdd-spec-author.md` (`#98`, `#107`) retains least-privilege `[read, edit, skill]` (no
    `execute`), requires caller-supplied `date` (`YYYY-MM-DD`, halting without writing dated
    entries when `date` is omitted), and accepts optional `defer_root_edits: true | false`
    as a defense-in-depth `D-06` guard leaving shared root files untouched during concurrent
    phases.
  - `sdd-snapshot-agent.md` (`#98`, `#99`) retains least-privilege `[read, edit, skill]` (no
    `execute`), removes `CHANGELOG.md` edits (`release-prepare` is the sole `CHANGELOG.md`
    writer), and strictly halts **before** writing `notes.md` (`files_written: []`) when
    `date` is omitted in Mode A (`full` or `phase-branch`).
  - `gh-workflows-runner.md` (`DEC-P41-05`) accepts optional `issue_numbers` under
    `scope: "issue-audit"`, fetching full issue JSON including body and comments (`gh issue
    view` / `gh issue list --json`) to feed codebase-grounded ambiguity triage and remediation
    planning.

**Mode `allowedSubagents` & Per-Workflow Delegation (`DEC-P34-05`, `DEC-P37-01`):**

- `modes/sdd-assistant.yaml` **must** declare `allowedSubagents:` at the mode entry level
  (alongside `groups:`) using flat multi-line YAML block-list syntax (`- <persona-name>` per
  line; inline arrays `[...]` are forbidden) requiring exact 1:1 parity with all **17** custom
  personas in `agent_personas/` **plus** IBM Bob's two built-in agents (`explore`, `general`)
  for ad-hoc/exploration delegation (`19` entries total, zero duplicates or unknown names;
  `DEC-P37-01`), replacing the retired prose persona inventory in `roleDefinition`.
- `explore` and `general` remain **reserved/forbidden** as custom persona filenames under
  `agent_personas/` (enforced by `scripts/validate_agent.py` and the frontmatter rules below).
- `modes/sdd-assistant.yaml` **must** specify explicit per-workflow subagent assignments inside
  `customInstructions` (covering all 17 custom personas across the defined named workflows,
  reserving built-in `explore` and `general` for ad-hoc/non-persona delegation) and enforce
  mandatory subagent delegation (`C-20`), while keeping all `skills/` strictly subagent-free per
  §1.3 / `DEC-P31-01` (personas invoke skills via `use_skill(...)`, never the reverse).
- `scripts/ci-validate-personas.sh` Check 4 enforces `allowedSubagents:` exact parity with
  `set(persona_stems) | {"explore", "general"}` (`19` entries) and `customInstructions`
  coverage of all 17 custom persona stems in CI.

**Official IBM Bob Custom-Agent Schema:**

- **Frontmatter fields (all 7 optional):**
  - `name` — kebab-case identifier matching the filename stem; reserved built-in names
    `explore` and `general` are forbidden.
  - `description` — concise summary shown in delegation / `@` menu; single-line inline string
    (no `>-` / `>` / `|` block scalars, per `DEC-047`); wrap in double quotes when containing colons.
  - `groups` — tool groups granted to the agent; valid values (10 total): `read`, `edit`,
    `execute`, `mcp`, `skill`, `workflow`, `todo`, `subtask`, `subagent`, `mode`. `browser`
    and legacy `tools:` are rejected.
  - `modelTier` — `fast` | `premium` | `ultra` (Bob rejects `model:`).
  - `maxTurns` — positive integer (`int > 0`).
  - `allowTools` — optional allow-list of tools within declared `groups`.
  - `denyTools` — optional deny-list of individual tools.
- **YAML list format:** `groups`, `allowTools`, and `denyTools` **must** use multi-line YAML
  block-list syntax (`- item`); inline arrays (e.g. `groups: [read]`) are ignored by Bob at
  runtime.
- **Skill-leveraging personas:** Any persona whose body instructs calling
  `use_skill("<skill-name>")` **must** declare `skill` in its `groups:` block list.
- **Prompt structure (`DEC-P30-01`):** Place `## Output Constraints` as the final section of
  the persona Markdown body (replacing the deprecated `## Canonical output schema` heading).
- **Post-install portability (`DEC-P38-05`, `DEC-P39-03`):** Custom agent persona files in
  `agent_personas/` are installed into consumer repositories and `~/.bob/agents/` (`$HOME\.bob\agents\`)
  and **must not** cite repo-only artifacts such as `specs/constitution.md §*` (or bare `§2.6`,
  `§7.5`, `§7.6`), `DEC-P*` / repo-specific `DEC-0*` IDs, `phase-file-examples/`,
  `specs/root-files-conventions.md`, `docs/INSTALL.md`, hard-coded `scripts/release.sh`
  dependencies, `"Phase 32+"`, or unguarded source-repo paths. Cite generic rule IDs (`D-08`,
  `D-09`, `D-24`, `D-25`) and bundled skill templates/references instead (enforced by
  `scripts/ci-lint.sh` Pass 5).
- **Cross-platform OS-awareness (`DEC-P39-04`):** Persona instructions that reference shell
  commands or `~/.bob/` paths must pair Windows/PowerShell equivalents (see §2.5), including
  unified 5-runner QA script discovery with `.ps1` execution where applicable for
  `qa-runner-powershell.md` (`#78`).

**Consultation procedure:**

1. Use `use_skill("subagent-creator")` to load the subagent-creator instructions into context.
2. Follow its guided workflow: identity design → system prompt → tool-group selection →
   output constraints → behavior constraints.
3. After authoring, validate the `.md` file with `scripts/validate_agent.py` (or
   `scripts/ci-validate-personas.sh` for full parity, schema, and `use_skill()` checks) and
   confirm the agent persona is coherent.

**Versioning:** New or modified agent personas are a `MINOR` version bump (see §8.1).

**This rule applies to ALL agents and humans adding or editing files in `agent_personas/`.**

### 7.3 Diff Size Limits

- A single Workstream A commit should touch only SKILL.md files (no scripts, no specs).
- A single Workstream B commit should touch only the sync script and SKILL.md `version:` fields.
- Avoid mixing workstream concerns in a single commit.

### 7.4 Agent Code Changes

For every SKILL.md change:

1. Read the file before patching.
2. Apply only the minimum necessary `apply_diff` — do not reorder fields.
3. Run the YAML validity check after patching.
4. Confirm the `name` field still matches the directory name.

### 7.7 Runtime Git & Commit Rules Alignment (`C-02`, `S-26` — `D-21` Amendment)

With explicit maintainer approval recorded on issue `#77` (per §9.1 / `D-21`), the following
runtime rule alignments govern `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`,
`agent_personas/`, and `skills/`:

- **Safe rebase force-push (`C-02`, `DEC-P39-01`, `#77` Option 1):** `--force` / `-f` remain
  strictly forbidden. `--force-with-lease` is permitted **only** on personal task or phase
  branches after explicit `GATE-PUSH` (`C-19`) approval naming the branch, and **never** on
  `<base-branch>`.
- **Conventional Commits types (`S-26`, `DEC-P39-02`, `#80` Option 1):** Accept all **11**
  standard Conventional Commits types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`,
  `test`, `build`, `ci`, `chore`, and `revert`. Commit-validation unit tests covering allowed
  and rejected types run in CI via `scripts/ci-test.sh`.

---

## 8. Versioning & Release

### 8.1 Semantic Versioning

This repository follows [Semantic Versioning 2.0.0](https://semver.org/):

| Change type | Version bump |
|-------------|-------------|
| New skill added | `MINOR` |
| Existing skill body significantly revised | `MINOR` |
| Metadata-only patch (frontmatter fields) | `PATCH` |
| Breaking change to skill interface (name or trigger pattern change) | `MAJOR` |
| SDD doc-only changes (no skill changes) | `PATCH` |

### 8.2 Release Process

1. Run `release-prepare` to draft `release-notes/RELEASE_NOTES.md` and propose a version bump.
2. Review and approve the release notes.
3. Run `release-publish <version>` which:
   a. Updates the `VERSION` file.
   b. Runs `scripts/sync-skill-versions.sh` to sync `metadata.version` in all SKILL.md files.
   c. Commits the version change.
   d. Pushes the git tag.
   e. Creates the GitHub release.

### 8.3 VERSION File Format

- Plain semver, no `v` prefix: e.g. `1.1.0`
- `metadata.version` in SKILL.md must match exactly, quoted: `"1.1.0"`

---

## 9. Constitution Updates

### 9.1 Update Process

1. Propose changes via a `docs(specs):` PR.
2. Changes to §7 (Agent Rules) or §8 (Versioning) require explicit maintainer approval.
3. Record the change in the Version History below.

### 9.3 AGENTS.md Update Policy

Scoped `AGENTS.md` files exist at the following directory roots:

- `./AGENTS.md` — repository root
- `./LICENSE` — canonical Apache License 2.0 file (governed top-level entry point; `DEC-P36-02`)
- `skills/AGENTS.md` — skills collection
- `agent_personas/AGENTS.md` — agent personas
- `rules/AGENTS.md` — rule files
- `specs/AGENTS.md` — SDD specification documents
- `scripts/AGENTS.md` — automation scripts

**Governance rule:** Whenever a structural change is made to a scoped directory — adding,
removing, or renaming a skill, persona, rule file, script, or spec document — the
corresponding `AGENTS.md` file **must** be updated in the **same PR** as the structural
change. Agents and contributors must not merge a structural change without a paired
`AGENTS.md` update.

This rule applies to all contributors, agents, and automated tooling.

### 9.2 Version History

| Version | Date | Change |
|---------|------|--------|
| 1.0 | Phase 1 baseline | Initial constitution |
| 1.1 | Phase 1 amendment | Added §7.5 (skill-creator consultation for managed skill directories) and updated §6.2 review checklist |
| 1.2 | Phase 1 amendment | Added §7.6 (persona-creator consultation for `agent_personas/`) and updated §2.3 module boundaries |
| 1.3 | Post-Phase 1 | Removed `gh-workflows/` from the §7.5 managed directories list following deletion of the directory |
| 1.4 | Phase 3 baseline | Added §1.3 SKILL.md 500-line limit rule (DEC-013) |
| 1.5 | Phase 25 | Removed `task-run/` and `release-run/` from §2.2 dependency diagram and §7.5 managed directories list (T25-50) |
| 1.6 | Phase 26 | Added §2.4 (Architecture Documentation Maintenance) rule requiring `docs/ARCHITECTURE.md` to remain synchronized with current skills |
| 1.7 | Phase 28 | Added §2.5 (Rule File Naming Convention) documenting zero-padded two-digit prefix format, load order, insertion procedure, renumbering implications, and CI validation (T28-03) |
| 1.8 | Phase 28 | Added `uses_subagents` as a required frontmatter field in §1.1 (T28-15); updated optional fields note to reference `uses_subagents` ordering |
| 1.9 | Phase 28 | Added §9.3 (AGENT.md Update Policy) requiring scoped `AGENT.md` updates in the same PR as structural changes (T28-16) |
| 1.10 | Patch v1.22.2 | §2.5: added note that Bob mode YAML must reference the full numbered rule filenames, and that references were corrected in `modes/sdd-workflower.yaml` |
| 1.11 | Phase 29 — v1.23.0 | Codified Phase 29 skill standards: §1.1 quoted `author` / native boolean `uses_subagents` / optional fields strictly after `uses_subagents`; §1.3 `templates/skills/` flat-layout adaptation (`DEC-P29-03`), `## ⚠️ Mandatory Rules`, `## Subagent Delegation` vs. `uses_subagents: false` prohibition (`DEC-P29-01`, `DEC-P29-02`), `## Operating Assumptions`, `## Companion Skills and Agent Personas`, skill `README.md`, and `references/*.md` `## Contents` TOCs; §7.5 updated managed directories to all 20 active skills with `skill-creator` loop-prevention exception (T29-13) |
| 1.12 | Post-Phase 29 | Renamed scoped `AGENT.md` files to `AGENTS.md` in §9.3 |
| 1.13 | Phase 30 — v1.24.0 | Codified official IBM Bob custom-agent schema and Markdown (`.md`) persona format in §2.3 and §7.6: all 7 optional frontmatter fields (`name`, `description`, `groups`, `modelTier`, `maxTurns`, `allowTools`, `denyTools`), 10 valid `groups` values (no `browser`, no legacy `tools:`), multi-line block-list requirement, reserved names (`explore`, `general`), `skill` group + `use_skill("<skill-name>")` pairing, `## Output Constraints` final section (`DEC-P30-01`), and `subagent-creator` / `scripts/ci-validate-personas.sh` gate (T30-12) |
| 1.14 | Post-Phase 30 | §1.1 and §2.3/§7.6 persona schema: `description` (and other frontmatter string values) must be single-line inline strings, aligned with IBM Bob docs; `>-` / `>` / `\|` block scalars no longer used (`DEC-047`) |
| 1.15 | Phase 31 — v1.25.0 | Adopted subagent-free skill architecture (`DEC-P31-01`, `DEC-P31-03`): removed `metadata.uses_subagents` from §1.1 and ordered allowed optional fields strictly after `example_prompts`; replaced §1.3 delegation/companion mandates with uniform zero-exemption subagent-free invariant (forbidding `uses_subagents`, `references/subagent-guide.md`, `references/companion-skills.md`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `YOU MUST ALWAYS OFFLOAD AND DELEGATE`, and `spawn_subagent` in `SKILL.md` bodies while retaining Bob's tool catalogue in `skills/subagent-creator/references/tooling-and-evals.md`); updated §1.3 and §7.5 validator references to `scripts/validate-skill.sh` Checks 1–10 (T31-10) |
| 1.16 | 2026-12-23 (Phase 32 planning) | Added §2.6 (Phase Specification Layout & Line-Count Limits): codified permanent `specs/phases/phase-<NN>/` layout with freeze-in-place rotation, `phase-file-examples/` format alignment, deterministic 3-step phase resolution, and the mandatory `≤ 1,000`-line limit for `specs/phases/phase-<NN>/plan.md` and `specs/phases/phase-<NN>/tasks.md` (Phase 32+) |
| 1.17 | 2026-12-23 (Phase 32 — v1.26.0) | Synchronized constitution with Phase 32 8-skill SDD lifecycle (`DEC-P32-01`): updated §1.3 subagent-free contract to 22 skills, replaced `sdd-docs` in §2.2 dependency diagram with the 8-skill SDD lifecycle note, and updated §7.5 managed directories list from 20 to 22 active skills (added `sdd-constitution`, `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance`; removed `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`) (T32-14) |
| 1.18 | 2026-12-24 (Phase 33 — v1.27.0) | Phase 33 amendments (`DEC-P33-01`–`DEC-P33-05`, T33-03): updated §1.3 subagent-free contract to 20 skills; fixed §1.4 legacy `agents/` → `agent_personas/`; updated §2.2 to reflect 20 active skills and unified `git-workflows`; amended §2.5 to single consolidated `rules/sdd-rules.md` (`C-00`–`C-19`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-23`, intra-file precedence `C-00`, rule-ID maintenance policy, retiring numbered files and legacy `specs/tasks.md` mention); updated §2.6 with Step 1.5 branch-name phase inference, concurrent active phase allowance, six conflict-avoidance guardrails / shared-root-file deferral, and two-stage `sdd-rotate-phase` closeout (`--stage phase-branch` / `--stage post-merge`); amended §6.3 for per-task and branch-per-phase PRs (`--base`, `--strategy rebase|squash|merge`, phase completion gate, `specs/phases/phase-<NN>/validation.md`); updated §7.5 managed directories from 22 to 20 active skills (retiring `quick-commit/` and `task-commit/`); updated §7.6 to note 15 active personas (retiring `quick-commit-agent.md`) |
| 1.19 | 2026-12-24 (Phase 34 — v1.28.0) | Phase 34 amendments (`DEC-P34-01`–`DEC-P34-06`, T34-02): amended §2.5 with consolidated 95-rule ID ranges (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`), canonical prefix bullet format `- (<PREFIX>-<NN>) <Rule-definition>` (replacing trailing suffix IDs), and critical-only inline mode rules deferring remaining rules to `rules/sdd-rules.md`; amended §7.6 with the updated 15-persona roster (4 retired: `sdd-status-analyzer.md`, `release-preflight-{clean-tree,tag-check,test-suite}.md`; 4 added: `release-preflight-checker.md`, `task-reviewer.md`, `task-verifier.md`, `task-implementer.md`), narrowed `sdd-phase-planner` & unified `sdd-spec-validator` (`scope: "status-only"` + Step 1.5), flat multi-line YAML block-list `allowedSubagents:` requirement, and explicit per-workflow subagent assignments in `modes/sdd-workflower.yaml` `customInstructions` (keeping `skills/` subagent-free per `DEC-P31-01`) |
| 1.20 | 2026-12-24 (Phase 35 — v1.29.0) | Phase 35 amendments (T35-02): updated §1.3, §2.2, and §7.5 from 20 to 23 managed skills (added `skills/task-review/`, `skills/qa-bash/`, `skills/qa-powershell/`); updated §7.6 from 15 to 17 active personas (added `qa-runner-bash.md`, `qa-runner-powershell.md`) and noted CI enforcement of `allowedSubagents:` parity and `customInstructions` coverage in `scripts/ci-validate-personas.sh`; updated §2.5 to note CI enforcement of `- (<PREFIX>-<NN>) ` prefix formatting and zero trailing suffix IDs in `scripts/ci-lint.sh` |
| 1.21 | 2026-12-24 (Phase 36 — v1.30.0) | Phase 36 amendments (`DEC-P36-01`–`DEC-P36-06`, T36-03): rebranded title/repository to `sdd-assistant Agent for Bob` (`sdd-assistant-agent`); replaced legacy `github-cli` with `skills/gh-cli-workflows/` in §7.5 (23 active skills); amended §1.4 to codify `--workspace`/`-w`/`-Workspace` workspace-scoped installation (`<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}`) and `--clean`/`-Clean` retirement of `github-cli`, `rules-sdd-workflower/`, and legacy `sdd-workflower` mode entries; updated §2.5 install target to `rules-sdd-assistant/` (workspace-first `.bob/rules-sdd-assistant/sdd-rules.md`, global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`); updated §7.6 mode references to `modes/sdd-assistant.yaml`; added root `LICENSE` (Apache License 2.0) as a governed top-level entry point in §9.3 |
| 1.22 | 2026-12-25 (Phase 37 — v1.31.0) | Phase 37 amendments (`DEC-P37-01`, `DEC-P37-03`–`DEC-P37-05`, T37-02): amended §1.4 to codify surgical `-u` / `--uninstall` (`install.sh`) and `[Alias("u")] [switch] $Uninstall` (`install.ps1`) across global and workspace scopes with `--dry-run`/`-DryRun`, env-var overrides, offline/piped execution, backup & round-trip YAML validation removing only `slug: sdd-assistant` from `custom_modes.yaml`, optional `--clean`/`-Clean` pairing, and idempotency; amended §2.5 to document the conditional 5th section (**Skills-Repository Rules**, active only when `SKILL.md` files exist per `D-22`) inside single-file `rules/sdd-rules.md`, preserving all 95 rule IDs (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`); amended §2.6 to add Step 4 missing-`specs/` fallback (stop, report missing paths, offer Setup & Bootstrap); amended §7.6 `allowedSubagents:` parity rule to require 17 custom personas plus IBM Bob's two built-in agents (`explore`, `general`; `19` entries total), enforced by `scripts/ci-validate-personas.sh` Check 4 while keeping `explore` and `general` reserved/forbidden as custom persona filenames under `agent_personas/` |
| 1.23 | 2026-12-25 (Phase 38 — v1.32.0) | Phase 38 amendments (`DEC-P38-01`–`DEC-P38-05`, T38-02): amended §2.5 to codify the post-install portability invariant across all four installed asset classes (`modes/`, `rules/`, `agent_personas/`, `skills/`), prohibiting repo-only file citations (`specs/root-files-conventions.md`, `phase-file-examples/`, `docs/INSTALL.md`, `scripts/release.sh`), `DEC-P*`/`DEC-0*` IDs, and `specs/constitution.md §*` section numbers (enforced by `scripts/ci-lint.sh` Pass 5); amended §2.6 to remove stale `phase-file-examples/` normative reference, generalize the mandatory `<= 1,000`-line ceiling to all active and new phases with pre-existing `Status: 🔒 Frozen` phases (`phase-01`–`phase-31`) grandfathered/exempt (`DEC-P38-04`, `#63` Option 1; enforced by `scripts/ci-lint.sh` Pass 3 on `NN >= 32` and non-`🔒 Frozen` phases), expand Step 4 missing-`specs/` fallback to the canonical 4-state model + 4 standalone/read-only exceptions (`DEC-P38-01`), and move `--stage post-merge` (and single-stage closeout) onto short-lived branch `chore/phase-<NN>-closeout` cut from `<base-branch>` (landing via Gates 1/5/2/3, or direct `<base-branch>` commit only with explicit `C-01` approval; `DEC-P38-03`); amended §7.6 to require post-install portability for custom agent personas in `agent_personas/` |
| 1.24 | 2026-12-25 (Phase 39 — v1.33.0) | Phase 39 amendments (`DEC-P39-01`–`DEC-P39-06`, T39-02): amended §1.4 to codify that `--workspace`/`-w`/`-Workspace` also installs `sdd-rules.md` to global fallback (`~/.bob/rules-sdd-assistant/sdd-rules.md` / `$HOME\.bob\rules-sdd-assistant\sdd-rules.md`) unless `RULES_DIR` overrides it while `--workspace --uninstall`/`-Workspace -Uninstall` removes only the workspace copy (`#75` Option 1); amended §2.5 to expand Pass 5 portability scanning to installed skill support files (`README.md`, `references/*.md`, `templates/*.md`, `evals/*.json`) and block `"Phase 32+"` and unguarded source-repo path leaks (`#76`, `#82`), add the DRY cross-platform OS-awareness invariant pairing Unix/macOS commands and `~/.bob/` paths with Windows/PowerShell equivalents (`DEC-P39-04`), restrict the Skills-Repository trigger to `SKILL.md` files owned outside `.bob/`/`~/.bob/`/`$HOME\.bob\` (or declared in `specs/constitution.md`), and place `D-08` alongside `D-09` in always-on rules preserving all 95 rule IDs (`#81`); added §7.7 per `D-21` (maintainer approval on `#77`) aligning `C-02` (`--force-with-lease` on personal task/phase branches only after Gate 5 `C-19` naming the branch; never `--force`/`-f` or `<base-branch>`) and `S-26` (all 11 standard Conventional Commits types, `#80`); amended §7.6 to keep `sdd-spec-validator` strictly read-only `[read, skill]` with caller-supplied `line_counts` handoff (`wc -l` / Windows PowerShell `(Get-Content <file> | Measure-Object -Line).Lines`, `#79`) and OS-aware persona instructions |
| 1.25 | 2026-12-25 (Phase 40 — v1.34.0) | Phase 40 amendments (`DEC-P40-01`–`DEC-P40-06`, T40-02): amended §1.2 to document the `set -uo pipefail` aggregator exception (`qa-{go,python,rust}/scripts/run_checks.sh`, `test_clean_branches.sh`, `test_validate_commit.sh`) alongside PowerShell `.ps1` strict mode (`$ErrorActionPreference = 'Stop'`, `Set-StrictMode -Version Latest`) (`#91`); amended §2.5 to record relocation of 18 source-repository rules (`S-14`–`S-19`, `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20`) under `## Skills-Repository Rules (Conditional)` (55 always-on + 40 conditional = `95` rule IDs preserved; `#91`) and add unguarded `rules/sdd-rules.md` to the Post-Install Portability Invariant enforced by Pass 5 (`#92`); amended §6.3 to align `<base-branch>` resolution with canonical 5-step `D-22` incl. PR `baseRefName` and halt/ask or block terminal behavior (`#89`); amended §7.6 per `D-21` (owner approval on `#90`) updating `sdd-spec-validator.md` to `[read, execute, skill]` with explicit OS-aware read-only allow-list (`line_counts` optional cross-check) and recording `release-changelog-validator.md` dual-file validation scope (`RELEASE_NOTES.md` + `CHANGELOG.md`) without `"training knowledge"` fallback (`#88`) |
| 1.26 | 2026-12-29 (Phase 41 — v1.35.0) | Phase 41 amendments (`DEC-P41-01`–`DEC-P41-07`, T41-02): amended §2.5 to record relocation of `S-20`–`S-24` (keeping `S-22` advisory `"where practical"`) into `## Skills-Repository Rules (Conditional)` (**50 always-on** + **45 conditional** = **95 unchanged rule IDs**; zero renumbering; `S-25`, `S-26`, `S-27`, `S-30`, and `D-08` remain always-on; `#109`) and update Pass 5 portability scan coverage to `227` files (`42` primary runtime + `185` skill support, incl. `skills/gh-cli-workflows/templates/issue-remediation-plan.md`); amended §7.6 per `D-21` to document Phase 41 persona contracts: `task-reviewer.md` 5-input scope (`task_id`, `phase`, `pr_number`, `paths`, `diff_range`; `scope.review_type`: `"task | phase | pr | diff | files"`, full-file & no-`specs/` fallback per `D-25` Step 4) & lossless verdict contract (`approve`/`comment`/`request-changes`; `#102`, `#103`), `sdd-spec-author.md` least-privilege `[read, edit, skill]`, caller-supplied `date` halt & optional `defer_root_edits` guard (`#98`, `#107`), `sdd-snapshot-agent.md` least-privilege `[read, edit, skill]`, `CHANGELOG.md` removal & strict date halt before writing `notes.md` (`#98`, `#99`), and `gh-workflows-runner.md` optional `issue_numbers` issue-audit full JSON body/comments retrieval (`DEC-P41-05`) |
| 1.27 | 2026-12-31 (Phase 45 — v1.39.0) | Phase 45 amendment (`DEC-P45-01`, `D-21`-approved, T45-02): aligned confirmation gates in §2.6 and §7.7 to action-named gates (`GATE-COMMIT` / `C-15`, `GATE-PUSH` / `C-19`, `GATE-PR` / `C-16`, `GATE-MERGE` / `C-17`, `GATE-RELEASE` / `C-18`; `#162`), synchronized `rules/sdd-rules.md` (`C-02`, `C-14`, `C-15`–`C-19`, `D-15`) preserving all `95` rule IDs, and recorded the permanent `scripts/ci-lint.sh` Pass 5 `\bgates?\s*[1-5]\b` regression guard |
