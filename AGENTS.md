# sdd-workflower Agent for Bob — Repository Root

This file describes the **sdd-workflower** repository to any agent (Bob, subagents, or CI
orchestrators) working here. Read this before touching any file.

## Repository Identity

**Name:** sdd-workflower-agent  
**Purpose:** A coherent bundle of a custom Bob mode, a skills collection, and agent personas
delivering a complete spec-driven development (SDD) workflow — from project initialisation and
phase management through task execution, QA, and release automation.  
**Version source:** [`VERSION`](VERSION) (plain semver, no `v` prefix, e.g. `1.23.0`).

## Top-Level Entry Points

| Path | What it is |
|------|-----------|
| `README.md` | Human-readable overview; skill inventory and quick-reference table |
| `CONTRIBUTING.md` | Version policy and release checklist |
| `CHANGELOG.md` | Keep a Changelog format; updated on every release |
| `VERSION` | Single source of truth for the current version |
| `install.sh` | End-user installer for macOS/Linux |
| `install.ps1` | End-user installer for Windows |
| `modes/sdd-workflower.yaml` | Custom Bob mode definition |

## Key Directories

| Directory | Contents |
|-----------|---------|
| `skills/` | 20 skill directories, each with a `SKILL.md` |
| `templates/` | Canonical authoring templates (`templates/skills/`, `templates/modes/`) |
| `agent_personas/` | 13 agent persona Markdown files |
| `rules/` | 4 reusable rule files (`01-critical.md` … `04-documentation.md`) |
| `specs/` | SDD specification documents (constitution, plan, tasks, validation, decisions …) |
| `scripts/` | Release automation and CI helpers |
| `docs/` | User-facing reference docs (`INSTALL.md`, `ARCHITECTURE.md`) |
| `modes/` | Custom Bob mode YAML |
| `release-notes/` | Ephemeral release notes (`RELEASE_NOTES.md`); not kept long-term |
| `.github/workflows/` | GitHub Actions CI/CD workflows |

## Conventions an Agent Must Know

- **Version management:** All `SKILL.md` `metadata.version` fields must match `VERSION`
  exactly. Use `scripts/sync-skill-versions.sh` to propagate a version bump.
- **Commit style:** Conventional Commits (`feat`, `fix`, `chore`, `docs`, `refactor`).
  Branch naming: `feature/<task-id-lowercase>`.
- **No direct pushes to `main`:** All changes go through a PR unless the user explicitly
  approves a direct push (SDD doc-only commits only).
- **Spec authority:** `specs/constitution.md` is the normative policy document. When any rule
  here conflicts with `constitution.md`, `constitution.md` wins.
- **Critical rules:** `rules/01-critical.md` has highest precedence among rule files.
- **SKILL.md edits:** Read the file first; use `apply_diff` for targeted patches; never
  rewrite the full body without explicit user instruction.
- **Managed skill directories:** Modifications to the 20 managed skill directories listed in
  `specs/constitution.md §7.5` require activating the `skill-creator` skill first (except when
  editing `skills/skill-creator/` itself — loop-prevention exception; validate directly with
  `scripts/validate-skill.sh skills/skill-creator`).
- **Agent persona edits:** Modifications to `agent_personas/` (custom-agent Markdown `.md`
  files with YAML frontmatter) require activating the `subagent-creator` skill first (see
  `specs/constitution.md §7.6`) and passing `scripts/ci-validate-personas.sh`.

## Primary Workflow Scripts

| Script | Purpose |
|--------|---------|
| `scripts/sync-skill-versions.sh` | Patch `metadata.version` in all SKILL.md files |
| `scripts/validate-skill.sh` | Validate a single skill directory (Checks 1–10) |
| `scripts/validate_agent.py` | Validate an agent persona Markdown file (official Bob schema) |
| `scripts/ci-validate-personas.sh` | Validate all agent personas (parity, Bob schema, `skill` group) |
| `scripts/ci-validate.sh` | Full CI validation suite |
| `scripts/release.sh` | End-to-end release automation |

## AGENTS.md Update Policy

Whenever a structural change to this repository is merged — adding, removing, or renaming a
skill directory, agent persona, rule file, or top-level entry point — the relevant scoped
`AGENTS.md` file(s) must be updated in the **same PR** as the structural change. See
`specs/constitution.md §9` for the governance rule.
