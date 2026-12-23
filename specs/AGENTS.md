# sdd-workflower — Specs Directory

This file describes the `specs/` directory to agents working with SDD specification
documents. Read this before creating, modifying, or interpreting any file here.

## Directory Purpose

`specs/` contains the **normative SDD documents** governing the sdd-workflower project.
No skill bodies live here — only specification, planning, and governance files.

## Document Types

### Core SDD Documents (always present)

| File | Status | Description |
|------|--------|-------------|
| `constitution.md` | **Frozen between updates** | Overarching policy, coding standards, agent rules. Normative authority. |
| `requirements.md` | **Frozen between updates** | Functional and non-functional requirements |
| `plan.md` | **Active** | Multi-phase roadmap; the current phase section is updated frequently |
| `tasks.md` | **Active** | Current-phase task list with step-by-step instructions |
| `validation.md` | **Active** | Per-phase acceptance gates and verification commands |

### Optional Governance Documents (present in this repo)

| File | Description |
|------|-------------|
| `decisions.md` | Architectural decisions (ADRs) with rationale and alternatives |
| `risk-register.md` | Identified risks, likelihood, impact, and mitigations |
| `spec-index.md` | Quick-reference index of all spec documents |

### Phase Snapshot Archive

| Path | Description |
|------|-------------|
| `specs/phases/` | Frozen snapshots of completed phases |
| `specs/phases/phase-<NN>/` | One directory per completed phase |

Each phase snapshot contains frozen copies of `plan.md`, `tasks.md`, `validation.md`, and
a `notes.md` summary. Snapshot files are **never modified** after creation.

## Frozen vs. Active Distinction

| State | Meaning | Who may modify |
|-------|---------|---------------|
| **Frozen** | Content represents a completed, signed-off state | Only via explicit task in `tasks.md` with maintainer approval |
| **Active** | Content is expected to change during the current phase | Agents during normal task execution |

`specs/phases/phase-<NN>/` files are always frozen once written.

## Phase Rotation Policy

At the end of each phase:

1. The **sdd-rotate-phase** skill snapshots `tasks.md` and `validation.md` into
   `specs/phases/phase-<NN>/`.
2. Root `tasks.md` and `validation.md` are cleared for the new phase.
3. `plan.md` is updated with the new phase section.
4. `CHANGELOG.md` is updated.

Never manually archive phase files — always use `sdd-rotate-phase` or the equivalent
`sdd-snapshot-agent` persona to ensure consistency.

## Constitution Authority

`specs/constitution.md` is the normative authority for this repository. When any rule,
instruction, or AGENTS.md file conflicts with `constitution.md`, `constitution.md` wins.
Agents must read `constitution.md` before making changes to managed directories.

## Key Constraints

- No skill bodies in `specs/`; only SDD documents.
- Phase snapshot files (`specs/phases/`) are frozen; never overwrite silently.
- `constitution.md` changes require a `docs(specs):` PR and explicit maintainer approval for
  changes to §7 (Agent Rules) or §8 (Versioning).
- Record new architectural decisions in `decisions.md`, not in `constitution.md` directly.

## AGENTS.md Update Policy

When a new document type is introduced or an existing document is renamed or removed, update
this file in the **same PR** as the structural change.
