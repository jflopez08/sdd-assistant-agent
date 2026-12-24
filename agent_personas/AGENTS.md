# sdd-workflower — Agent Personas Directory

This file describes the `agent_personas/` directory to agents working on persona development
or maintenance. Read this before creating or modifying any persona file here.

## Directory Purpose

`agent_personas/` is the canonical location for **declarative custom-agent persona Markdown
files** (`.md` with YAML frontmatter) used by skills that spawn subagents via `spawn_subagent`.
Each file describes one subagent's identity, tool groups, behaviour constraints, and output
constraints using the official IBM Bob custom-agent schema.

## File Format

Each persona file uses the `.md` extension and must have a YAML frontmatter block followed
by a freeform Markdown body:

```yaml
---
name: <kebab-case-identifier>
description: <single-line description of what this persona does and when it is invoked>
groups:
  - read          # Bob tool group: read_file, glob, grep, etc.
  - edit          # Bob tool group: write_file, apply_diff, etc.
  - execute       # Bob tool group: execute_command
  - skill         # Required when the body instructs calling use_skill("<skill-name>")
# modelTier: fast         # optional: fast | premium | ultra (Bob rejects `model:`)
# maxTurns: 25            # optional: positive integer (> 0)
# allowTools:             # optional: allow-list within declared groups (block list)
#   - read_file
# denyTools:              # optional: deny-list of individual tools (block list)
#   - use_skill
---
```

**Official frontmatter fields (all 7 optional):** `name`, `description`, `groups`,
`modelTier`, `maxTurns`, `allowTools`, `denyTools`.

**Valid `groups` values (10 total):** `read`, `edit`, `execute`, `mcp`, `skill`, `workflow`,
`todo`, `subtask`, `subagent`, `mode`.

**Rejected by Bob / validator:**
- Inline YAML lists (e.g. `groups: [read]`) — ignored by Bob at runtime; always use
  multi-line block lists (`- item`).
- Legacy `tools:` key — migrate to multi-line `groups:`.
- `model:` key — use `modelTier` (`fast` | `premium` | `ultra`).
- `browser` group value — not a valid Bob tool group.
- Reserved built-in names: `explore`, `general`.

The Markdown body must include:
- A short identity statement (`You are the [Name] — [description].`).
- A **Your task** section (including invocation mode and explicit
  `use_skill("<skill-name>")` instructions when the persona leverages a skill).
- A **Behaviour rules** section listing hard constraints.
- **`## Output Constraints`** as the **final section heading** of the prompt (`DEC-P30-01`),
  defining the exact output structure/JSON schema the persona must return.

## Current Persona Inventory (15 files)

| File | Purpose |
|------|---------|
| `gh-workflows-runner.md` | GitHub CLI operations subagent |
| `git-workflows-runner.md` | Local Git operations subagent aligned with unified `git-workflows` (commit lint, branch/phase/worktree audit, hooks) |
| `qa-runner-go.md` | Go `go test`, `go vet`, and lint subagent |
| `qa-runner-python.md` | Python `pytest`, `ruff`, and type-check subagent |
| `qa-runner-rust.md` | Rust `cargo test`, `clippy`, and `rustfmt` subagent |
| `release-changelog-validator.md` | CHANGELOG format validation subagent |
| `release-preflight-clean-tree.md` | Pre-release clean working tree check |
| `release-preflight-tag-check.md` | Pre-release tag existence check |
| `release-preflight-test-suite.md` | Pre-release test suite run |
| `release-qa-reviewer.md` | Release QA review subagent |
| `sdd-phase-planner.md` | Permanent `specs/phases/phase-NN/` artifact author (enforces ≤ 1,000-line limit) |
| `sdd-snapshot-agent.md` | Freeze-in-place phase rotation and 7-section `notes.md` writer subagent |
| `sdd-spec-author.md` | Repo-wide living SDD specification author (`specs/*.md`) |
| `sdd-spec-validator.md` | Strictly read-only SDD schema, cross-doc, and line-limit validator |
| `sdd-status-analyzer.md` | Phase `tasks.md` progress analysis subagent (3-step resolution + legacy fallback) |

> **Retired in Phase 33 (`DEC-P33-05`):** `quick-commit-agent.md` was retired when `quick-commit`, `task-commit`, and `git-workflows` were consolidated into the unified `skills/git-workflows/` skill (subagent-free per `DEC-P31-01`). Local Git checks run through `git-workflows-runner.md`.

## Subagent-Creator Consultation (Mandatory)

**Any creation or modification** of a file in this directory requires activating the
`subagent-creator` skill before applying changes. See `specs/constitution.md §7.6`.

Procedure:
1. `use_skill("subagent-creator")` — load subagent-creator into context.
2. Follow its guided workflow: identity → system prompt → tool-group selection →
   output constraints → behaviour constraints.
3. Validate with `scripts/validate_agent.py` (or `scripts/ci-validate-personas.sh`) and
   confirm the persona is coherent.

## Key Constraints

- File extension: always `.md` (never `.yaml` or `.yml`).
- `name` in frontmatter must match the filename (without extension), kebab-case, and must not
  be a reserved Bob name (`explore` or `general`).
- Skill-leveraging personas whose body contains `use_skill("<skill-name>")` must include
  `skill` in their frontmatter `groups:` block list.
- Each persona must end with **`## Output Constraints`** as its final section heading
  (`DEC-P30-01`) specifying the exact output contract / JSON schema the parent skill parses.
- Never reference skills or personas by absolute path; use `spawn_subagent` description
  conventions only.
- Adding or modifying a persona is a `MINOR` version bump (see `specs/constitution.md §8.1`).

## AGENTS.md Update Policy

When a persona file is added, removed, or renamed, update this file in the **same PR** as the
structural change.
