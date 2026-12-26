# sdd-assistant — Skills Directory

Companion orientation for agents working in `skills/`. Read this before creating, modifying,
or reviewing any skill. Normative rules live in
[`specs/constitution.md`](../specs/constitution.md) (§1.1, §1.3, §7.5), Phase 29 layout
decisions (`DEC-P29-02` universal invariants, `DEC-P29-03`), and Phase 31 subagent-free
decisions (`DEC-P31-01`, `DEC-P31-03` in [`specs/decisions.md`](../specs/decisions.md)).

## Directory Purpose

Each subdirectory in `skills/` holds a self-contained Bob skill (`SKILL.md`, `README.md`, and
`references/`). Skills live in a flat `skills/<skill-name>/` layout and never import or depend
on one another at runtime.

## Current Skill Inventory (23 skills)

| Directory | Skill Name | Category |
|-----------|-----------|----------|
| `gh-cli-workflows/` | gh-cli-workflows | Version Control (references `.bob/rules-sdd-assistant/sdd-rules.md`) |
| `git-workflows/` | git-workflows | Version Control (count-free `D-25`, `C-14` via `git-workflows` / `gh pr create` after Gate 2, `.bob/rules-sdd-assistant/sdd-rules.md`, Step 2 `[x]` confirmation, `branching.md` `Scope` column + `release/v<X.Y.Z>`/`chore/phase-<NN>-closeout`, 11-type `S-26`, `set -euo pipefail` scripts + `test_validate_commit.sh` & `test_clean_branches.sh`) |
| `qa-bash/` | qa-bash | Language QA |
| `qa-go/` | qa-go | Language QA |
| `qa-powershell/` | qa-powershell | Language QA |
| `qa-python/` | qa-python | Language QA |
| `qa-rust/` | qa-rust | Language QA |
| `release-prepare/` | release-prepare | Release (owns Stage 1 `CHANGELOG.md` + `release-notes/RELEASE_NOTES.md`, DRY Optional Scripts & Fallbacks table, `S-04` 3-part quoted semver) |
| `release-publish/` | release-publish | Release (post-publish verification & OS-aware artifact cleanup via `rm -rf` / `Remove-Item`) |
| `sdd-constitution/` | sdd-constitution | SDD Lifecycle |
| `sdd-governance/` | sdd-governance | SDD Lifecycle |
| `sdd-plan/` | sdd-plan | SDD Lifecycle |
| `sdd-requirements/` | sdd-requirements | SDD Lifecycle |
| `sdd-rotate-phase/` | sdd-rotate-phase | SDD Lifecycle (`chore/phase-<NN>-closeout` post-merge, universal `D-24` line cap) |
| `sdd-status/` | sdd-status | SDD Lifecycle (aligned with `sdd-spec-validator` allow-listed OS-aware checks) |
| `sdd-tasks/` | sdd-tasks | SDD Lifecycle (aligned with Stage 3 parent `[x]` ownership) |
| `sdd-validation/` | sdd-validation | SDD Lifecycle |
| `skill-creator/` | skill-creator | Authoring |
| `subagent-creator/` | subagent-creator | Authoring |
| `task-implement/` | task-implement | Task Execution |
| `task-merge/` | task-merge | Task Execution (merge-only with lightweight pre-merge guardrails; canonical `C-02`/Gate 5 `C-19` policy in `references/merge-strategies.md` + uniform guards & Evals 1 & 7) |
| `task-review/` | task-review | Task Execution (read-only 5-dimension PR/diff review & phase-PR gate against `.bob/rules-sdd-assistant/sdd-rules.md` / `~/.bob/rules-sdd-assistant/sdd-rules.md`; DRY 5-step `D-22`) |
| `task-verify/` | task-verify | Task Execution |

## Authoring Templates (`templates/skills/`)

Start new skills or structural updates from `templates/skills/`, adapted to this repo's flat
`skills/<skill-name>/` layout (do not create `skills/core/` or `skills/specialized/` folders;
do not copy `*.doc.md` authoring aids into skill directories):

- `SKILL.md` — base scaffold with frontmatter and full section layout.
- `SKILL.core.md` — pipeline variant adding `## Position in the Workflow` and `## Hand-off`.
- `SKILL.specialized.md` — specialist variant adding `## Use When`, `## Do Not Use When`, and
  `## Routed From`.
- `SKILL.minimal.md` — concise variant for short, self-contained skills.
- `skill-quality-checklist.md` — PR review gate run in-place (never committed inside a skill).

## Structural Summary

See `specs/constitution.md` §1.1 and §1.3 for full requirements. Key checkpoints:

- **Frontmatter:** Exact required key order (`name`, `description`, `metadata.*`),
  single-line inline `description` and `short_description` values (`DEC-047`),
  `author: "Product Excellence Office"`, quoted semver `version`, and 3–5 `example_prompts`.
  Optional fields (`argument-hint`, `user-invocable`, `disable-model-invocation`) appear
  strictly after `example_prompts`.
- **`## ⚠️ Mandatory Rules`:** Two-column table (`Rule | ❌ Never do this`) with
  `ask_followup_question` required for every skill.
- **Subagent-free contract (zero exemptions across all 23 skills — `DEC-P31-01`, `DEC-P31-03`):**
  - Every skill executes inline as a self-contained procedural workflow; brief inline
    cross-references to sibling skills are allowed where helpful, and standalone custom agents
    remain under `agent_personas/`.
  - **Forbidden:** `metadata.uses_subagents`, `references/subagent-guide.md`,
    `references/companion-skills.md`, `## Subagent Delegation`,
    `## Companion Skills and Agent Personas`, `YOU MUST ALWAYS OFFLOAD AND DELEGATE`, and
    `spawn_subagent` in `SKILL.md` bodies.
  - `skills/subagent-creator/references/tooling-and-evals.md` retains Bob's built-in tool
    catalogue (including `spawn_subagent`).
- **Required sections & files:** `## Operating Assumptions`, `## ⚠️ Mandatory Rules`, a
  skill `README.md`, a `references/` subdirectory, and a `## Contents` TOC heading in every
  non-stub `references/*.md` file (standalone `Not applicable` stubs excluded).

## Validation

Validate a single skill directory with `scripts/validate-skill.sh` (`--dry-run` is supported):

```bash
./scripts/validate-skill.sh skills/<skill-name>
./scripts/validate-skill.sh --dry-run skills/<skill-name>
```

`scripts/validate-skill.sh` runs **Checks 1–10**: (1) `SKILL.md` existence, (2) YAML parsing,
(3) required metadata fields and optional-field ordering after `example_prompts`,
(4) `≤ 500`-line limit, (5) `references/` subdirectory and `README.md` existence, (6) absence
of `metadata.uses_subagents`, (7) absence of `references/subagent-guide.md` and
`references/companion-skills.md`, (8) absence of legacy delegation/companion phrases
(`## Subagent Delegation`, `## Companion Skills and Agent Personas`,
`YOU MUST ALWAYS OFFLOAD AND DELEGATE`, `spawn_subagent`) in `SKILL.md` bodies,
(9) `## ⚠️ Mandatory Rules` and `ask_followup_question`, and (10) `## Contents` TOC headings
in non-stub `references/*.md` files.

Repo-wide CI scripts:

- `scripts/ci-validate.sh` — validates all skills across the repository.
- `scripts/ci-lint.sh` — lints `SKILL.md` metadata/structure (Passes 1–2), enforces the universal ≤ 1,000-line cap on `NN >= 32` and non-frozen `specs/phases/phase-<NN>/{plan,tasks}.md` (Pass 3), checks `rules/sdd-rules.md` prefix format with zero stray numbered rule files (Pass 4), and enforces 3-class post-install portability across **226 files** (Pass 5: `42` primary runtime assets + `184` skill support files `README.md`, `references/*.md`, `templates/*.md`, `evals/*.json`).

## Managed Skill Directories

All 23 directories in `skills/` are **managed** — activate `skill-creator` before modifying
them (see `specs/constitution.md` §7.5):

```
gh-cli-workflows/  git-workflows/     qa-bash/            qa-go/
qa-powershell/     qa-python/         qa-rust/            release-prepare/
release-publish/   sdd-constitution/  sdd-governance/     sdd-plan/
sdd-requirements/  sdd-rotate-phase/  sdd-status/         sdd-tasks/
sdd-validation/    skill-creator/     subagent-creator/   task-implement/
task-merge/        task-review/       task-verify/
```

**Loop-prevention exception:** Do not invoke `skill-creator` when editing
`skills/skill-creator/` itself — apply direct manual edits, then run
`./scripts/validate-skill.sh skills/skill-creator`.

## Key Constraints

- Keep each `SKILL.md` at **≤ 500 lines**; move excess prose to `references/`.
- Match `name` to the containing directory name (kebab-case) and avoid directory renames
  without an explicit task and companion reference updates.
- Use relative paths or `~` conventions only (no absolute paths in skill bodies).
- **Post-install portability (`ci-lint.sh` Pass 5):** Keep every `SKILL.md` and skill
  support file (`README.md`, `references/*.md`, `templates/*.md`, `evals/*.json`)
  self-contained for consumer repos — do not cite repo-only files or IDs
  (`specs/root-files-conventions.md`, `phase-file-examples/`, `DEC-P*`, `DEC-0*` [exempt only
  for illustrative ADR examples in `sdd-governance/SKILL.md`], `specs/constitution.md §*`, bare
  `§2.6`/`§7.5`/`§7.6`, `"Phase 32+"`, unguarded `agent_personas/`, unguarded
  `rules/sdd-rules.md`, or unguarded `"this repository('s)? root"` — label source-repo context
  explicitly when needed). Use count-free `deterministic phase resolution (D-25)`, universal
  `D-24` `<= 1,000`-line wording, `C-02` (`--force-with-lease` only after Gate 5 `C-19`),
  `C-14` (`git-workflows` / `gh pr create` after Gate 2), and DRY Linux/macOS +
  Windows/PowerShell command/path parity.
- No cross-skill runtime imports; soft documentation references by skill name are allowed.
- **Licensing:** The repository is licensed under Apache License 2.0 (root [`LICENSE`](../LICENSE)).
  `skills/skill-creator/LICENSE.txt` is retained for Apache 2.0 §4(a) standalone packaging;
  `skills/subagent-creator/LICENSE.txt` was removed. Do not add duplicate per-skill license
  files without a governance decision.
- **`gh-cli-workflows` companion layout:** Mirrors `skills/git-workflows/` with `SKILL.md`,
  `README.md`, TOC-compliant `references/` (incl. `references/releases.md`), `templates/`,
  `scripts/` (plus offline unit tests run by `scripts/ci-test.sh`), `evals/`, and `eval-viewer/`.

## AGENTS.md Update Policy

When a skill directory is added, removed, or renamed, update this file in the **same PR** as
the structural change (see `specs/constitution.md` §9.3).
