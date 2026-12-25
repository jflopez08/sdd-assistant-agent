# sdd-assistant Agent for Bob — Repository Root

This file describes the **sdd-assistant** repository to any agent (Bob, subagents, or CI
orchestrators) working here. Read this before touching any file.

## Repository Identity

**Name:** sdd-assistant-agent (`jflopez08/sdd-assistant-agent`)  
**Purpose:** A coherent bundle of a custom Bob mode, a skills collection, and agent personas
delivering a complete spec-driven development (SDD) workflow — from project initialisation and
phase management through task execution, QA, and release automation.  
**License:** Apache License 2.0 (see [`LICENSE`](LICENSE); `skills/skill-creator/LICENSE.txt`
is retained for Apache 2.0 §4(a) standalone packaging, and `skills/subagent-creator/LICENSE.txt`
was removed).  
**Version source:** [`VERSION`](VERSION) (plain semver, no `v` prefix, e.g. `1.29.0`).

## Top-Level Entry Points

| Path | What it is |
|------|-----------|
| `README.md` | Human-readable overview; skill inventory, installation quick start, and license |
| `CONTRIBUTING.md` | Version policy, licensing guidance, and release checklist |
| `CHANGELOG.md` | Keep a Changelog format; updated on every release |
| `LICENSE` | Canonical Apache License 2.0 full text covering the repository |
| `VERSION` | Single source of truth for the current version |
| `install.sh` | End-user installer for macOS/Linux (global or `--workspace` / `-w`, `--clean` migration, surgical `--uninstall` / `-u`) |
| `install.ps1` | End-user installer for Windows (global or `-Workspace`, `-Clean` migration, surgical `-Uninstall` / `-u`) |
| `modes/sdd-assistant.yaml` | Custom Bob mode definition (`allowedSubagents:` 19 entries = 17 custom + `explore`/`general`, `use_skill(skill_name: ...)` contract, mandatory per-workflow subagent delegation, workspace-first rule/agent resolution) |

## Key Directories

| Directory | Contents |
|-----------|---------|
| `skills/` | 23 skill directories, each with a `SKILL.md` |
| `templates/` | Canonical authoring templates (`templates/skills/`, `templates/modes/`) |
| `agent_personas/` | 17 agent persona Markdown files |
| `rules/` | 1 consolidated rule file (`sdd-rules.md` — 95 rules in `- (Letter-##)` prefix format across 4 general SDD sections + conditional 5th `Skills-Repository Rules` section) |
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
  Branch naming: `feature/<task-id-lowercase>` for per-task PRs, or `phase/<NN>-<slug>` /
  `feature/phase-<NN>` for branch-per-phase PRs (supports `--no-pr` intermediate commits,
  configurable `--base <branch>`, `--strategy rebase|squash|merge`, and Step 1.5 branch-name
  inference via `^(feature/)?phase[-/]?0*([0-9]+)`). On concurrent phase branches, follow the
  conflict-avoidance guardrails (disjoint ownership, phase-scoped IDs, shared-root-file deferral,
  periodic base sync, `merge`/`squash` for divergent phase PRs, `git worktree` isolation) and
  use two-stage `sdd-rotate-phase --stage phase-branch|post-merge`.
- **No direct pushes to `main` (or `<base-branch>`):** All changes go through a PR unless the
  user explicitly approves a direct push (SDD doc-only commits only).
- **Spec authority:** `specs/constitution.md` is the normative policy document. When any rule
  here conflicts with `constitution.md`, `constitution.md` wins.
- **Critical rules & prefix format:** `rules/sdd-rules.md` consolidates all **95 normative
  rules** in canonical leading-prefix bullet format (`- (Letter-##) <Rule-definition>`, zero
  trailing suffix IDs) across 4 general SDD sections — **Critical Rules (Highest Precedence)**
  (`C-00`–`C-20`), Code Style, Testing, and Documentation & Process — plus a conditional 5th
  **`## Skills-Repository Rules`** section (active only when `SKILL.md` files exist per `D-22`).
  Critical Rules override all other sections on conflict (`C-00`). `D-22` defines 3-step
  `<base-branch>` resolution (default `main`), `D-15` requires `none (<reason>)` when no commit
  SHA or PR URL exists, and `D-25` Step 4 defines the missing-`specs/` offer-bootstrap fallback
  with 4 standalone/read-only exceptions.
- **Custom mode & `allowedSubagents:` delegation:** `modes/sdd-assistant.yaml` keeps only
  critical orchestrator rules inline (loading `.bob/rules-sdd-assistant/sdd-rules.md`
  workspace-first with global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`, failing with
  an install instruction if neither exists), resolves agents workspace-first from `.bob/agents/`
  with global fallback `~/.bob/agents/`, declares **19 entries** in IBM Bob's native
  `allowedSubagents:` flat multi-line YAML block-list (`17` custom personas from
  `agent_personas/` + `2` built-in Bob agents `explore` and `general` for ad-hoc/exploration
  delegation only; enforced by `ci-validate-personas.sh` Check 4), uses
  `use_skill(skill_name: "<skill>")` with prose parameters, and enforces mandatory
  per-workflow subagent delegation (`C-20`) passing `name: "<persona>"` with the required opener
  (`Act as the <agent_persona_name> agent persona.`) and precedence over generic inline defaults.
- **SKILL.md edits:** Read the file first; use `apply_diff` for targeted patches; never
  rewrite the full body without explicit user instruction.
- **Managed skill directories:** Modifications to the 23 managed skill directories listed in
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
| `scripts/ci-validate-personas.sh` | Validate all agent personas (parity, Bob schema, `skill` group, `modes/sdd-assistant.yaml` `allowedSubagents:` parity Check 4 allow-listing built-in `explore` and `general`) |
| `scripts/ci-lint.sh` | Lint `SKILL.md` (Passes 1–2), Phase 32+ line cap (Pass 3), and `rules/sdd-rules.md` prefix format (Pass 4) |
| `scripts/ci-test.sh` | CI test runner (`validate` incl. `gh-cli-workflows` offline unit tests + `scripts/tests/test_install_uninstall.sh`, `personas`, `syntax` incl. `install.sh`, `test_install_uninstall.sh`, and conditional `pwsh` AST check on `install.ps1`) |
| `scripts/ci-validate.sh` | Full CI validation suite |
| `scripts/release.sh` | End-to-end release automation (supports `--dry-run` with `run_sync --dry-run` propagation; defaults to `GH_HOST=github.com`) |

## AGENTS.md Update Policy

Whenever a structural change to this repository is merged — adding, removing, or renaming a
skill directory, agent persona, rule file, or top-level entry point — the relevant scoped
`AGENTS.md` file(s) must be updated in the **same PR** as the structural change. See
`specs/constitution.md §9` for the governance rule.
