# sdd-workflower Agent for Bob — Project Constitution

**Version:** 1.17 (Phase 32 — v1.26.0)
**Applies to:** All contributors, agents, and automated tooling working in this repository.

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
- **Subagent-free contract (uniform across all 22 skills; zero exemptions):**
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
```

No other cross-skill hard dependencies are permitted. Soft references (documentation links
to sibling skills) are allowed.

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

Rule files in `rules/` use a zero-padded two-digit numeric prefix to enforce explicit load order.

#### Format

```
rules/<NN>-<slug>.md
```

- `<NN>` — zero-padded two-digit integer (e.g. `01`, `02`, `10`).
- `<slug>` — lowercase kebab-case descriptive name (e.g. `critical`, `code-style`).

Examples: `01-critical.md`, `02-code-style.md`, `03-testing.md`, `04-documentation.md`.

The `modes/sdd-workflower.yaml` operating rule that tells Bob which rule files to read must
reference these full numbered filenames (corrected in v1.22.2).

#### Load Order

Files are loaded in ascending numeric order. A lower prefix number means higher precedence:
`01-critical.md` is always loaded before `02-code-style.md`, which is loaded before
`03-testing.md`, and so on. Agents and tooling must process rule files in this sorted prefix
order.

#### Inserting New Rule Files

When adding a new rule file, choose the next available unused prefix integer (append to the
sequence). Inserting a file in the middle of an existing range is allowed only if the
surrounding files are also renumbered to maintain a gap-free sequence — see Renumbering below.
New rule files must be registered in `docs/ARCHITECTURE.md` rule files table.

#### Renumbering Compatibility

Renumbering existing rule files (i.e., changing a prefix from `02` to `03`) is a breaking change
because any Bob mode YAML, install script, or external reference that names a rule file by its
full filename will break. Renumbering requires:

1. A dedicated task in `specs/tasks.md` for the rename.
2. A companion task to update all references across the repository (modes, install scripts,
   `docs/ARCHITECTURE.md`, `README.md`, constitution examples).
3. A `MAJOR` version bump if renumbering changes the order of already-published rule files.

#### CI Validation

Every file in `rules/` must match the `^[0-9]{2}-[a-z][a-z0-9-]*\.md$` pattern. Enforcement
via `scripts/ci-validate.sh` is planned; until that gate is implemented, contributors must verify
the pattern manually before committing. Add new rule files only after confirming they match the
pattern above.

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
  canonical conventions in `phase-file-examples/`.
- **Mandatory 1,000-line cap:** Both `specs/phases/phase-<NN>/plan.md` and
  `specs/phases/phase-<NN>/tasks.md` **must not exceed 1,000 lines** (`wc -l <= 1000`) for
  Phase 32 and all subsequent phases. Keep prose dense, tables scannable, and verification
  blocks focused; split overly large phases into two sequential phases rather than exceeding
  the 1,000-line ceiling.
- **Deterministic phase resolution:** Phase-aware skills resolve the target phase directory
  in priority order: (1) explicit `--phase <NN>` or task-ID prefix (`T<N>-XX` → `phase-<NN>`),
  (2) scanning `specs/phases/phase-*/tasks.md` (or `plan.md`) for `Status: 🔵 Active` /
  `🔵 In Progress`, (3) legacy fallback to root `specs/tasks.md` when no active phase directory
  exists.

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
- Copy agent persona files from `agents/` into `AGENTS_DIR` (default: `~/.bob/agents/`).
- Be idempotent: safe to run multiple times without leaving stale files.
- Support `VERSION`, `SKILLS_DIR`, and `AGENTS_DIR` environment variable overrides.
- Warn (not fail) if `~/.bob/` does not exist (see DEC-009).
- Use `git clone --depth 1` as the primary source strategy; fall back to `curl` tarball
  (see DEC-010).
- Never modify shell rc files (`~/.bashrc`, `~/.zshrc`, `~/.profile`).
- Never write outside of `SKILLS_DIR` and `AGENTS_DIR`.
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

- Merge strategy: **rebase** (no merge commits).
- All gates in `specs/validation.md` for the current phase must be `✅ PASS` before the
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

When any file inside the following 22 managed skill directories is **created, modified, or
enhanced**, the agent **must** activate the `skill-creator` skill before applying changes:

```
skills/github-cli/        skills/git-workflows/     skills/qa-go/
skills/qa-python/         skills/qa-rust/           skills/quick-commit/
skills/release-prepare/   skills/release-publish/   skills/sdd-constitution/
skills/sdd-governance/    skills/sdd-plan/          skills/sdd-requirements/
skills/sdd-rotate-phase/  skills/sdd-status/        skills/sdd-tasks/
skills/sdd-validation/    skills/skill-creator/     skills/subagent-creator/
skills/task-commit/       skills/task-implement/    skills/task-merge/
skills/task-verify/
```

> **Note:** `gh-workflows/`, `task-run/`, `release-run/`, `release-notes/`, `sdd-docs/`,
> `sdd-plan-next-phase/`, `sdd-populate-tasks/`, and `sdd-validate/` are not active skill
> directories in `skills/` and are no longer listed as managed directories (the 4 legacy
> SDD skills were retired in Phase 32, `DEC-P32-01`).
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

**Scope:** All `.md` files in `agent_personas/` (excluding `AGENTS.md`). This directory is the
canonical location for custom-agent persona Markdown files (with YAML frontmatter) used by
skills in this repository that leverage subagents.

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
