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

**Mandatory line-count limit (`specs/constitution.md` §2.6 v1.27, `D-24`):**
- `specs/phases/phase-<NN>/plan.md` **must not exceed 1,000 lines** (`wc -l <= 1000` / PowerShell
  `(Get-Content <file> | Measure-Object -Line).Lines <= 1000`) for all active and new phases
  (enforced by `scripts/ci-lint.sh` Pass 3 for `NN >= 32` and any non-`🔒 Frozen` phase;
  pre-existing frozen `phase-01`–`phase-31` snapshots are grandfathered).
- `specs/phases/phase-<NN>/tasks.md` **must not exceed 1,000 lines** under the same universal
  active/new-phase rule.
- Phase file formats follow the owning `sdd-*` skill's bundled `templates/` and `references/`
  (e.g. `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-rotate-phase`).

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
3. Root `specs/plan.md` roadmap status and `specs/phases/README.md` are updated (note:
   `CHANGELOG.md` is owned exclusively by `release-prepare`, never written by
   `sdd-rotate-phase`/`sdd-snapshot-agent`/`sdd-status --sync`), and
   `specs/phases/phase-<NN+1>/` may be scaffolded with `Status: 🔵 Active`.
   Post-merge closeout (`--stage post-merge` / `--stage full`) runs on short-lived branch
   `chore/phase-<NN>-closeout` cut from `<base-branch>` (landing via `GATE-COMMIT`/`GATE-PUSH`/`GATE-PR`/`GATE-MERGE`; direct
   `<base-branch>` commit only with explicit `C-01` approval).

Never manually archive or edit frozen phase files — always use `sdd-rotate-phase`.

## Constitution Authority

`specs/constitution.md` (currently **v1.27**) is the normative authority for this repository.
When any rule, instruction, or AGENTS.md file conflicts with `constitution.md`, `constitution.md`
wins. Agents must read `constitution.md` before making changes to managed directories.

## Key Constraints

- No skill bodies in `specs/`; only SDD documents.
- Phase snapshot files (`specs/phases/`) are frozen; never overwrite silently.
- Missing-`specs/` 4-state precondition (`D-25` Step 4): (1) **Uninitialized** (no
  `specs/constitution.md` and no phase dir / legacy `specs/tasks.md`) — stop, report missing
  paths, offer **SDD Setup & Bootstrap**; (2) **Constitution-only** — allow Planning
  (`phase-01/`) and root spec editing, halt Task Execution / Phase Rotation, offer Phase 01
  Planning; (3) **Phase-only** — halt spec-compliance/governance audits, offer
  `sdd-constitution` only; (4) **Both present** — proceed normally. The 4 standalone/read-only
  exceptions are Code & Configuration Review without spec audit, Documentation Search against
  non-spec docs, ad-hoc Git/GitHub/QA, and standalone `release-prepare`.
- Post-install portability (`specs/constitution.md` §2.5 & §7.6 v1.27): repo-only governance
  citations (`DEC-P*`, `specs/constitution.md §*`, `"Phase 32+"`, unguarded
  `agent_personas/` / `rules/sdd-rules.md` / `"this repository('s)? root"`, etc.) stay inside
  `specs/` and repo docs — never in installed runtime assets or skill support files
  (`scripts/ci-lint.sh` Pass 5, 227 files across 3 asset classes). `rules/sdd-rules.md` holds
  50 always-on + 45 conditional rules (`95` unchanged rule IDs; `S-20`–`S-24` conditional
  with `S-22` advisory; `T-10` uses `Validation block`; `D-03` references `(resolved per
  D-22)`), and `D-22` defines the canonical 5-step `<base-branch>` resolution ladder.
- `C-02` force-push policy (`specs/constitution.md` §7.7 per `D-21`): `--force`/`-f` is
  forbidden; `--force-with-lease` is permitted only on personal task/phase branches after
  explicit `GATE-PUSH` (`C-19`) approval naming the branch (never on `<base-branch>`).
- `constitution.md` changes require a `docs(specs):` PR and explicit maintainer approval for
  changes to §7 (Agent Rules) or §8 (Versioning).
- Record new architectural decisions in `decisions.md`, not in `constitution.md` directly.

## AGENTS.md Update Policy

When a new document type is introduced or an existing document is renamed or removed, update
this file in the **same PR** as the structural change.
