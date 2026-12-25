# sdd-assistant — Specs Directory

This file describes the `specs/` directory to agents working with SDD specification
documents. Read this before creating, modifying, or interpreting any file here.

## Directory Purpose

`specs/` contains the **normative SDD documents** governing the sdd-assistant project.
No skill bodies live here — only specification, planning, and governance files.

## Document Types

### Core SDD Documents (Repo-Wide Living Files at `specs/` Root)

| File | Status | Description |
|------|--------|-------------|
| `constitution.md` | **Frozen between updates** | Overarching policy, coding standards, agent rules. Normative authority. |
| `requirements.md` | **Frozen between updates** | Functional and non-functional requirements |
| `plan.md` | **Active (roadmap)** | Multi-phase roadmap overview, dependencies, and shared architecture |

### Optional Governance Documents (present in this repo)

| File | Description |
|------|-------------|
| `decisions.md` | Architectural decisions (ADRs) with rationale and alternatives |
| `risk-register.md` | Identified risks, likelihood, impact, and mitigations |
| `spec-index.md` | Quick-reference index of all spec documents |

### Permanent Phase Directories (`specs/phases/phase-<NN>/`)

| Path | Description |
|------|-------------|
| `specs/phases/` | Permanent home for both active and frozen phase artifacts |
| `specs/phases/README.md` | Phase history index |
| `specs/phases/phase-<NN>/` | One directory per phase (`plan.md`, `tasks.md`, `validation.md`, and `notes.md` at close) |

Starting with Phase 32 (`specs/constitution.md` §2.6), phase-scoped artifacts are created
directly inside `specs/phases/phase-<NN>/` and **frozen in place** on phase rotation
(`Status: 🔵 Active` → `Status: 🔒 Frozen`) rather than moved across folders. Legacy root
`specs/tasks.md` and `specs/validation.md` have been removed.

**Mandatory line-count limit (`specs/constitution.md` §2.6):**
- `specs/phases/phase-<NN>/plan.md` **must not exceed 1,000 lines** (`wc -l <= 1000`).
- `specs/phases/phase-<NN>/tasks.md` **must not exceed 1,000 lines** (`wc -l <= 1000`).
- Phase file formats follow `phase-file-examples/` (`plan.md`, `tasks.md`, `validation.md`, `notes.md`).

## Frozen vs. Active Distinction

| State | Meaning | Who may modify |
|-------|---------|---------------|
| **Frozen** | Content represents a completed, signed-off state | Only via explicit task in `tasks.md` with maintainer approval |
| **Active** | Content is expected to change during the current phase | Agents during normal task execution |

`specs/phases/phase-<NN>/` files are always frozen once written.

## Phase Rotation Policy

At the end of each phase (Phase 32+ freeze-in-place policy):

1. The **sdd-rotate-phase** skill verifies all tasks and gates pass in
   `specs/phases/phase-<NN>/`.
2. `specs/phases/phase-<NN>/{plan,tasks,validation}.md` are marked `Status: 🔒 Frozen` in place
   (no files moved), and `specs/phases/phase-<NN>/notes.md` is written.
3. Root `specs/plan.md` roadmap status, `specs/phases/README.md`, and `CHANGELOG.md` are
   updated, and `specs/phases/phase-<NN+1>/` may be scaffolded with `Status: 🔵 Active`.

Never manually archive or edit frozen phase files — always use `sdd-rotate-phase`.

## Constitution Authority

`specs/constitution.md` is the normative authority for this repository. When any rule,
instruction, or AGENTS.md file conflicts with `constitution.md`, `constitution.md` wins.
Agents must read `constitution.md` before making changes to managed directories.

## Key Constraints

- No skill bodies in `specs/`; only SDD documents.
- Phase snapshot files (`specs/phases/`) are frozen; never overwrite silently.
- When a target workspace lacks both `specs/phases/` and legacy `specs/tasks.md`, `D-25` Step 4
  stops, reports the missing paths, and offers the SDD Setup & Bootstrap workflow (except for
  the 4 standalone/read-only workflows: Code & Configuration Review without spec audit,
  Documentation Search against non-spec docs, ad-hoc Git/GitHub/QA, and standalone
  `release-prepare`).
- `constitution.md` changes require a `docs(specs):` PR and explicit maintainer approval for
  changes to §7 (Agent Rules) or §8 (Versioning).
- Record new architectural decisions in `decisions.md`, not in `constitution.md` directly.

## AGENTS.md Update Policy

When a new document type is introduced or an existing document is renamed or removed, update
this file in the **same PR** as the structural change.
