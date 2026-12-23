# Phase Structure Guide — `plan.md`

Authoritative guide to the required phase section structure inside `specs/plan.md` for spec-driven development (SDD) projects.

---

## Contents

- [Overview](#overview)
- [Mandatory Headings & Content Requirements](#mandatory-headings--content-requirements)
- [Quality Checklist for Finalizing a Phase Section](#quality-checklist-for-finalizing-a-phase-section)
- [Example: Well-Formed Phase Section Excerpt](#example-well-formed-phase-section-excerpt)

---

## Overview

Every phase section added to `specs/plan.md` must follow a standardized, predictable format. This structure ensures that engineers, reviewers, and automated agents understand the exact goals, scope, boundaries, dependencies, and completion gates for the phase before implementation begins.

A phase section begins with a level-2 heading and metadata block, followed by five mandatory top-level subsections:

```markdown
## Phase N — <Phase Title>

**Target Release:** vX.Y.Z
**Status:** 🔲 Planned
**Depends On:** Phase N-1 complete (vX.Y.Z-1 released)

### Objectives
### Deliverables
### Non-Goals
### Dependencies
### Exit Criteria
```

---

## Mandatory Headings & Content Requirements

### 1. Header & Metadata

- **Format:** `## Phase N — <Descriptive Title>`
- **Metadata Fields:**
  - `**Target Release:**` Semantic version string (e.g. `v1.18.2`).
  - `**Status:**` Current lifecycle status (`🔲 Planned`, `🔄 In Progress`, `✅ Complete`).
  - `**Depends On:**` Explicit predecessor phase reference and release gate.

---

### 2. Objectives (`### Objectives`)

#### What to include:
- High-level narrative statements defining *why* this phase exists and what problem it solves.
- Core capabilities, architectural enhancements, or workflow improvements introduced in this phase.
- Clear alignment with repository or project milestones.

#### Common omissions:
- Vague statements (e.g., "Improve performance") without clear intent or scope.
- Confusing objectives with granular implementation deliverables.

#### Quality checklist:
- [ ] Are objectives stated in outcome-oriented terms?
- [ ] Is the primary user or developer problem being solved clearly articulated?
- [ ] Does it link to overarching project goals?

---

### 3. Deliverables (`### Deliverables`)

#### What to include:
- Detailed breakdown of all tangible artifacts produced in this phase.
- Organized by workstream (e.g., `#### Workstream A — SKILL.md Rewrite`, `#### Workstream B — Reference Files`, `#### Workstream C — Templates`, `#### Workstream D — Agent Personas`, `#### Workstream E — Eval Infrastructure`, `#### Workstream F — SDD Docs`).
- Specific file paths, function names, script names, or schema additions.
- Concrete requirements per deliverable item (e.g., A1, B1, B2).
- Target directory structure tree illustrating expected additions or modifications.

#### Common omissions:
- Missing file paths for newly created reference documents or templates.
- Omitting doc updates or release snapshot tasks.
- Forgetting eval sets or validation wrappers required by CI.

#### Quality checklist:
- [ ] Is every new or modified file identified by exact relative path?
- [ ] Are deliverables grouped by distinct workstreams?
- [ ] Is a target directory tree diagram included?
- [ ] Are test/eval assets and documentation updates explicitly listed?

---

### 4. Non-Goals (`### Non-Goals` or `### Non-Goals for Phase N`)

#### What to include:
- Explicit boundaries detailing what is intentionally out of scope for this phase.
- Deferred features, speculative optimizations, or architecture changes reserved for future phases.
- Constraints preventing scope creep during task implementation.

#### Common omissions:
- Omitting Non-Goals entirely, leading to ambiguity during code review.
- Vague negative statements rather than specific technical exclusions.

#### Quality checklist:
- [ ] Are adjacent but out-of-scope features explicitly called out?
- [ ] Are potential areas of scope creep bounded?
- [ ] Are reasons for deferral clear or mapped to future phases?

---

### 5. Dependencies (`### Dependencies`)

#### What to include:
- Mandatory predecessor phases that must be complete and released.
- Upstream tools, skills, or agent personas required prior to editing (e.g., requirement to activate `skill-creator` before modifying `SKILL.md` or `subagent-creator` before authoring agent YAML).
- Architectural or data prerequisites (e.g., reference files must be authored before rewriting SKILL.md to allow proper cross-referencing).
- Formal decision records (e.g., DEC records) that must be documented before proceeding.

#### Common omissions:
- Assuming implicit execution order without documenting prerequisite skills or decisions.
- Omitting inter-workstream sequencing rules (e.g., Workstream B before Workstream A).

#### Quality checklist:
- [ ] Are prerequisite phases and releases explicitly declared?
- [ ] Are tool/skill activation prerequisites noted?
- [ ] Are inter-workstream dependency constraints documented?

---

### 6. Exit Criteria (`### Exit Criteria`)

#### What to include:
- Markdown checklist (`- [ ]`) containing objective, verifiable completion gates.
- Exact commands or script invocations required to pass (e.g., `./scripts/ci-validate.sh`, `./scripts/ci-lint.sh`).
- Deliverable existence checks (e.g., reference files exist, templates exist, personas authored).
- Release and snapshot milestones (e.g., Phase N snapshotted to `specs/phases/phase-N/`, tag pushed).

#### Common omissions:
- Subjective criteria (e.g., "code looks clean") instead of deterministic gates.
- Missing CI or test suite pass criteria.
- Omitting documentation index and release cut verification.

#### Quality checklist:
- [ ] Is every exit criterion formatted as a checklist item (`- [ ]`)?
- [ ] Can every criterion be objectively verified as pass or fail?
- [ ] Are CI validation scripts and command gates included?
- [ ] Are release and snapshot steps captured in the final items?

---

## Quality Checklist for Finalizing a Phase Section

Use this checklist before committing or approving any new phase section in `specs/plan.md`:

| Item | Validation Check | Status |
|------|------------------|--------|
| **1. Header** | Phase number, title, target release version, and predecessor match the roadmap. | `[ ]` |
| **2. Objectives** | High-level goals are clearly defined with technical context and scope. | `[ ]` |
| **3. Deliverables** | Workstreams are structured with explicit file paths, deliverable IDs, and directory tree. | `[ ]` |
| **4. Non-Goals** | Boundaries and excluded items are explicitly listed to prevent scope creep. | `[ ]` |
| **5. Dependencies** | Prerequisite phases, skill activation requirements, and decision records are cited. | `[ ]` |
| **6. Exit Criteria** | Objective checklist items covering test passes, file existence, snapshots, and releases. | `[ ]` |
| **7. Roadmap Sync** | Phase entry is correctly recorded in the top-level Roadmap Overview table in `specs/plan.md`. | `[ ]` |

---

## Example: Well-Formed Phase Section Excerpt

Below is an excerpt illustrating a complete, well-formed phase section:

````markdown
## Phase 20 — `sdd-plan-next-phase` Skill Enhancement

**Target Release:** v1.18.2  
**Status:** 🔲 Planned  
**Depends On:** Phase 19 complete (v1.18.1 released)

### Objectives

- Enrich `sdd-plan-next-phase/SKILL.md` with supporting files and directories following the
  standard skill enrichment pattern (references, templates, evals, scripts, eval-viewer).
- Add a **Companion Skills** section to `sdd-plan-next-phase/SKILL.md` listing `git-workflows`
  and `github-cli` as companion skills, plus agent personas `git-workflows-runner` and
  `gh-workflows-runner` as delegatable subagents.
- Add eval infrastructure so `sdd-plan-next-phase` participates in the CI eval gate.

### Deliverables

#### Workstream A — SKILL.md Rewrite
- **A1** — Update `sdd-plan-next-phase/SKILL.md` to reference companion skills, supporting documents,
  and bump version to `"1.18.2"`.

#### Workstream B — Reference Files
- **B1** — `sdd-plan-next-phase/references/companion-skills.md` — catalogue of companion skills.
- **B2** — `sdd-plan-next-phase/references/phase-structure-guide.md` — guide to required phase section structure.
- **B3** — `sdd-plan-next-phase/references/troubleshooting.md` — common failure modes and remediation.

#### Target Directory Structure

```text
sdd-plan-next-phase/
├── SKILL.md
├── references/
│   ├── companion-skills.md
│   ├── phase-structure-guide.md
│   └── troubleshooting.md
├── templates/
│   ├── phase-section.md
│   └── exit-criteria-checklist.md
├── evals/
│   ├── evals.json
│   └── train.json
├── eval-viewer/
└── scripts/
    └── validate_skill.py
```

### Non-Goals for Phase 20

- Do **not** change the required `plan.md` phase section structure.
- Do **not** add automated version-bump logic inside the skill.
- Do **not** change the skill's frontmatter `name` field.

### Dependencies

- Phase 19 must be complete and released.
- `skill-creator` must be activated before modifying `sdd-plan-next-phase/SKILL.md`.
- Workstream B must be complete before Workstream A so references can be properly verified.

### Exit Criteria

- [ ] `sdd-plan-next-phase/SKILL.md` passes `./scripts/ci-validate.sh`.
- [ ] `sdd-plan-next-phase/references/phase-structure-guide.md` exists and covers all required headings.
- [ ] `sdd-plan-next-phase/evals/train.json` contains ≥ 20 entries.
- [ ] `scripts/ci-validate.sh` includes `sdd-plan-next-phase` in the eval pass.
- [ ] Phase 20 snapshot complete and `v1.18.2` tag published.
````
