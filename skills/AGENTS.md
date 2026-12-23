# sdd-workflower — Skills Directory

Companion orientation for agents working in `skills/`. Read this before creating, modifying,
or reviewing any skill. Normative rules live in
[`specs/constitution.md`](../specs/constitution.md) (§1.1, §1.3, §7.5) and Phase 29 decisions
(`DEC-P29-01`, `DEC-P29-02`, `DEC-P29-03` in [`specs/decisions.md`](../specs/decisions.md)).

## Directory Purpose

Each subdirectory in `skills/` holds a self-contained Bob skill (`SKILL.md`, `README.md`, and
`references/`). Skills live in a flat `skills/<skill-name>/` layout and never import or depend
on one another at runtime.

## Current Skill Inventory (20 skills)

| Directory | Skill Name | Category |
|-----------|-----------|----------|
| `github-cli/` | github-cli | Version Control |
| `git-workflows/` | git-workflows | Version Control |
| `go-qa/` | go-qa | Language QA |
| `persona-creator/` | persona-creator | Authoring |
| `python-qa/` | python-qa | Language QA |
| `quick-commit/` | quick-commit | Version Control |
| `release-prepare/` | release-prepare | Release |
| `release-publish/` | release-publish | Release |
| `rust-qa/` | rust-qa | Language QA |
| `sdd-docs/` | sdd-docs | SDD Lifecycle |
| `sdd-plan-next-phase/` | sdd-plan-next-phase | SDD Lifecycle |
| `sdd-populate-tasks/` | sdd-populate-tasks | SDD Lifecycle |
| `sdd-rotate-phase/` | sdd-rotate-phase | SDD Lifecycle |
| `sdd-status/` | sdd-status | SDD Lifecycle |
| `sdd-validate/` | sdd-validate | SDD Lifecycle |
| `skill-creator/` | skill-creator | Authoring |
| `task-commit/` | task-commit | Task Execution |
| `task-implement/` | task-implement | Task Execution |
| `task-merge/` | task-merge | Task Execution |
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
  `author: "Product Excellence Office"`, quoted semver `version`, 3–5 `example_prompts`, and
  native YAML boolean `uses_subagents`. Optional fields (`argument-hint`, `user-invocable`,
  `disable-model-invocation`) appear strictly after `uses_subagents`.
- **`## ⚠️ Mandatory Rules`:** Two-column table (`Rule | ❌ Never do this`) with
  `ask_followup_question` in Row 1 for every skill; skills with `uses_subagents: true` add a
  bold Row 2 mandating `spawn_subagent` offloading.
- **Delegation vs. main-context posture:**
  - `uses_subagents: true`: include `## Subagent Delegation` (inline-execution prohibition,
    `Act as the <persona> agent persona.` call block, persona check, output verification,
    single retry, max-2-attempts fallback) and `references/subagent-guide.md`.
  - `uses_subagents: false`: run purely in the main context; omit `## Subagent Delegation` and
    do not mention `spawn_subagent` in the `SKILL.md` body.
- **Required sections & files:** `## Operating Assumptions`, bottom-placed
  `## Companion Skills and Agent Personas` (plain skill names only), a skill `README.md`, and
  a `## Contents` TOC heading in every non-stub `references/*.md` file (standalone
  `Not applicable` stubs excluded).

## Validation

Validate a single skill directory with `scripts/validate-skill.sh` (`--dry-run` is supported):

```bash
./scripts/validate-skill.sh skills/<skill-name>
./scripts/validate-skill.sh --dry-run skills/<skill-name>
```

`scripts/validate-skill.sh` runs **Checks 1–13**: `SKILL.md` existence, YAML parsing, required
metadata fields, `≤ 500`-line limit, `references/` existence, `uses_subagents` presence and
native boolean type, `references/subagent-guide.md` requirement (`true`), delegation/
`spawn_subagent` prohibition (`false`), canonical persona opener check, `## ⚠️ Mandatory Rules`
+ `ask_followup_question`, `## Subagent Delegation` contract (`true`), and `## Contents` TOC
headings in `references/*.md`.

Repo-wide CI scripts:

- `scripts/ci-validate.sh` — validates all skills across the repository.
- `scripts/ci-validate-openers.sh` — verifies `spawn_subagent` persona openers against
  `agent_personas/`.
- `scripts/ci-lint.sh` — lints shell scripts and repository checks.

## Managed Skill Directories

All 20 directories in `skills/` are **managed** — activate `skill-creator` before modifying
them (see `specs/constitution.md` §7.5):

```
github-cli/        git-workflows/     go-qa/              persona-creator/
python-qa/         quick-commit/      release-prepare/    release-publish/
rust-qa/           sdd-docs/          sdd-plan-next-phase/ sdd-populate-tasks/
sdd-rotate-phase/  sdd-status/        sdd-validate/       skill-creator/
task-commit/       task-implement/    task-merge/         task-verify/
```

**Loop-prevention exception:** Do not invoke `skill-creator` when editing
`skills/skill-creator/` itself — apply direct manual edits, then run
`./scripts/validate-skill.sh skills/skill-creator`.

## Key Constraints

- Keep each `SKILL.md` at **≤ 500 lines**; move excess prose to `references/`.
- Match `name` to the containing directory name (kebab-case) and avoid directory renames
  without an explicit task and companion reference updates.
- Use relative paths or `~` conventions only (no absolute paths in skill bodies).
- No cross-skill runtime imports; soft documentation references by skill name are allowed.

## AGENTS.md Update Policy

When a skill directory is added, removed, or renamed, update this file in the **same PR** as
the structural change (see `specs/constitution.md` §9.3).
