# sdd-workflower — Agent Personas Directory

This file describes the `agent_personas/` directory to agents working on persona development
or maintenance. Read this before creating or modifying any persona file here.

## Directory Purpose

`agent_personas/` is the canonical location for **declarative agent persona Markdown files**
used by skills that spawn subagents via `spawn_subagent`. Each file describes one subagent's
identity, tools, canonical output schema, and behaviour constraints.

## File Format

Each persona file uses the `.md` extension and must have a YAML frontmatter block followed
by a freeform Markdown body:

```yaml
---
name: <kebab-case-identifier>
description: >
  <multi-line description of what this persona does and when it is invoked>
tools:
  - read          # Bob tool group: read_file, grep, glob, etc.
  - edit          # Bob tool group: write_file, apply_diff, etc.
  - execute       # Bob tool group: execute_command
  - browser       # Bob tool group: web tools (if needed)
---
```

**Required frontmatter fields:** `name`, `description`, `tools`.

The Markdown body must include:
- A short identity statement (who you are and your primary task).
- An invocation mode section (how the parent skill calls this persona).
- A **Canonical Output Schema** section with the exact JSON the persona must return.
- A **Behaviour rules** section listing hard constraints.

## Current Persona Inventory (13 files)

| File | Purpose |
|------|---------|
| `gh-workflows-runner.md` | GitHub CLI operations subagent |
| `git-workflows-runner.md` | Git operations subagent |
| `go-qa-runner.md` | Go `go test`, `go vet`, and lint subagent |
| `python-qa-runner.md` | Python `pytest`, `ruff`, and type-check subagent |
| `rust-qa-runner.md` | Rust `cargo test`, `clippy`, and `rustfmt` subagent |
| `quick-commit-agent.md` | Miscellaneous quick-commit subagent |
| `release-changelog-validator.md` | CHANGELOG format validation subagent |
| `release-preflight-clean-tree.md` | Pre-release clean working tree check |
| `release-preflight-tag-check.md` | Pre-release tag existence check |
| `release-preflight-test-suite.md` | Pre-release test suite run |
| `release-qa-reviewer.md` | Release QA review subagent |
| `sdd-snapshot-agent.md` | Phase snapshot writer subagent |
| `sdd-status-analyzer.md` | Project status analysis subagent |

## Subagent-Creator Consultation (Mandatory)

**Any creation or modification** of a file in this directory requires activating the
`subagent-creator` skill before applying changes. See `specs/constitution.md §7.6`.

Procedure:
1. `use_skill("subagent-creator")` — load subagent-creator into context.
2. Follow its guided workflow: identity → system prompt → tool selection →
   output schema → behaviour constraints.
3. Confirm the resulting YAML is valid and the persona is coherent.

## Key Constraints

- File extension: always `.md` (never `.yaml` or `.yml`).
- `name` in frontmatter must match the filename (without extension), kebab-case.
- Each persona must declare a **Canonical Output Schema** — a JSON object the parent skill
  can parse deterministically.
- Never reference skills or personas by absolute path; use `spawn_subagent` description
  conventions only.
- Adding or modifying a persona is a `MINOR` version bump (see `specs/constitution.md §8.1`).

## AGENTS.md Update Policy

When a persona file is added, removed, or renamed, update this file in the **same PR** as the
structural change.
