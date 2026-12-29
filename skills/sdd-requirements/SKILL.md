---
name: sdd-requirements
description: Create, update, and validate specs/requirements.md defining a project's problem statement, users and personas, measurable goals, non-goals, constraints, and success criteria. Use whenever a user asks to draft or initialize requirements.md, clarify project scope or non-goals, update requirements after a scope change, validate requirements against VR-REQ rules, or prepare project requirements before planning phases with sdd-plan.
metadata:
  author: "Product Excellence Office"
  version: "1.35.0"
  display_name: SDD Requirements
  short_description: Creates, updates, and validates specs/requirements.md with problem, users, measurable goals, non-goals, constraints, and success criteria.
  iconName: document
  example_prompts:
    - "Create specs/requirements.md for my new Python CLI project"
    - "Update specs/requirements.md to add offline mode and adjust our non-goals"
    - "Validate my requirements.md against all VR-REQ rules"
    - "Check if my project goals and success criteria are measurable before planning"
    - "Move my stray root requirements.md into specs/ and verify its structure"
---

# SDD Requirements

Create, update, and validate the living repo-wide `specs/requirements.md` specification — the
"Why" document in the 8-skill SDD lifecycle. This skill ensures every project has a clear problem
statement, concrete user personas, measurable goals, explicit non-goals, constraints, and
verifiable success criteria before phase planning begins.

For the full `VR-REQ-*` rule table, section schema, and report format, see
[`references/schema-and-validation.md`](references/schema-and-validation.md).
For common failure modes and fixes, see
[`references/troubleshooting.md`](references/troubleshooting.md).

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Core SDD Spec Skill (2 of 5) — owns `specs/requirements.md` |
| Runs after | `sdd-constitution` (recommended when establishing governance rules first) |
| Runs before | `sdd-plan` (consumes goals, constraints, and success criteria for roadmap phases) |
| Inputs expected | Project idea or problem summary, target users, scope boundaries, or an existing `specs/requirements.md` |

---

## Operating Assumptions

- `specs/requirements.md` is a **living repo-wide document** — it is never rotated into
  `specs/phases/phase-<NN>/` at phase close.
- All SDD specification files live under `specs/`, never at the repository root or inside `docs/`.
- Read `specs/constitution.md` (when present) before drafting or updating so constraints, security
  rules, and policy limits stay consistent.
- Never modify frozen historical snapshots under `specs/phases/phase-*/`.
- When updating an existing file, apply targeted edits rather than rewriting unrelated sections.
- Use fictional names and generic scenarios in examples; never introduce secrets or PII.
- **When delegated to `sdd-spec-author` (headless):** Use caller-supplied `date` (`date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`) and pre-approved `D-21`/scope/overwrite flags; skip shell commands and `ask_followup_question` prompts.
  If required inputs, `date`, or approvals are missing, return them as blocking JSON warnings with `fail` status instead of guessing or writing files.

---

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Always write requirements exclusively to `specs/requirements.md`. | Do not create or update `requirements.md` at the project root, in `docs/`, or inside `specs/phases/`. |
| Gate all **scope changes** (adding/removing goals, reversing non-goals, weakening constraints, or changing success targets) behind explicit `ask_followup_question` confirmation before editing. | Do not silently expand, narrow, or alter project scope during an Update. |
| Preserve existing resolved history and phase notes when updating `specs/requirements.md`. | Do not delete resolved-phase annotations or rewrite the whole file unnecessarily. |
| Run the `VR-REQ-*` checks after creating or updating `specs/requirements.md`, and flag any missing required sections or unmeasurable targets. | Do not claim `specs/requirements.md` is valid with unresolved `VR-REQ-01`–`VR-REQ-05` failures. |
| Keep examples free of secrets, credentials, real PII, and absolute machine paths. | Do not embed API tokens, personal data, or machine-specific absolute paths. |

---

## Workflow

Determine which mode the user requested: **Create**, **Update**, or **Validate**. If intent is
ambiguous (for example, `specs/requirements.md` already exists and the user asks to "set up
requirements"), ask the user via `ask_followup_question` whether to update, validate, or replace
the file.

### Mode 1 — Create `specs/requirements.md`

1. **Check workspace state:**
   - Verify whether `specs/` and `specs/requirements.md` exist.
   - Scan outside `specs/` (project root, `docs/`, excluding `.git/` and `specs/phases/`) for any
     stray `requirements.md` (`VR-REQ-05`). If found, present options via `ask_followup_question`
     (move/merge into `specs/requirements.md` or leave aside).
   - If `specs/requirements.md` already exists, stop and ask via `ask_followup_question` whether
     to switch to **Update** or **Validate** instead of overwriting.
   - Read `specs/constitution.md` (when present) to inherit platform, dependency, and security
     constraints.

2. **Gather missing essentials:**
   - Extract as much as possible from the user's prompt and repository context (`README.md`,
     `specs/constitution.md`, existing docs).
   - For gaps in problem scope, primary users, key goals, non-goals, hard constraints, or target
     metrics, ask concise grouped questions using `ask_followup_question`.

3. **Draft from the canonical template:**
   - Read [`templates/requirements.md.template`](templates/requirements.md.template).
   - Populate all sections in order:
     - `## Problem Statement` — numbered problems (2–3 sentences each; why it matters).
     - `## Users & Personas` (`### Primary Users`) — specific roles or systems and needs.
     - `## Goals` (`### Functional Goals` and `### Non-Functional Goals`) — measurable, verifiable
       outcomes rather than vague adjectives.
     - `## Non-Goals` — explicit exclusions with brief rationale to prevent scope creep.
     - `## Assumptions & Constraints` (`### Constraints` and `### Assumptions`) — hard limits
       separated from unverified assumptions.
     - `## Success Criteria` — table pairing each criterion with a numeric/binary target and a
       concrete verification method.
     - `## Open Questions` — unresolved decisions tagged with owner or target phase (checkbox list).
   - Include `## Primary User Flows` when the project has multi-step core user journeys.
   - Remove template HTML comments and replace every `<placeholder>` token.

4. **Confirm and write:**
   - If `specs/` does not exist yet, confirm creation of `specs/requirements.md` with the user via
     `ask_followup_question` (and note if `sdd-constitution` has not been run yet).
   - Write the completed document to `specs/requirements.md`.

5. **Post-write validation:**
   - Run **Mode 3 — Validate** immediately on the new file and report the result table.

---

### Mode 2 — Update `specs/requirements.md`

1. **Read current state:**
   - Read `specs/requirements.md` in full. If it does not exist, offer to run **Mode 1 — Create**
     via `ask_followup_question`.
   - Read `specs/constitution.md` (when present) to verify the change does not conflict with
     repository constraints.

2. **Classify the requested change:**
   - **Clarification / editorial fix** (typos, formatting, resolved open question, inline status
     annotation like "Resolved in Phase N"): does not alter project scope.
   - **Scope change** (adding/removing/rewording a functional or non-functional goal, reversing or
     adding a non-goal, altering a hard constraint, or changing a success-criterion target):
     **requires explicit approval**.

3. **Gate scope changes via `ask_followup_question`:**
   - Present a concise summary of what changes (before vs. after) and potential downstream impacts
     on roadmap phases in `specs/plan.md` or active `specs/phases/phase-<NN>/` files.
   - Offer clear options via `ask_followup_question`: approve the scope change, revise the
     proposal, or cancel. Wait for an explicit answer before editing.

4. **Apply targeted edits:**
   - Patch only the affected sections; preserve untouched sections and prior phase-resolution notes.
   - Move settled architectural/scope decisions to `## Open Questions` cleanup, and recommend
     logging major scope decisions in `specs/decisions.md` using `sdd-governance`.
   - For major scope changes, note that an optional point-in-time copy may be recorded only if the
     user explicitly requests it — never alter frozen `specs/phases/phase-*/` directories.

5. **Re-validate:**
   - Run **Mode 3 — Validate** on the updated `specs/requirements.md` and report any `FAIL` or
     `WARN` findings.

---

### Mode 3 — Validate `specs/requirements.md`

Follow the normative rules and report format in
[`references/schema-and-validation.md`](references/schema-and-validation.md).

1. **Presence & placement (`VR-REQ-04`, `VR-REQ-05`):**
   - Confirm `specs/requirements.md` exists (`VR-REQ-04`). If missing, report `FAIL` and skip
     section checks as `N/A`.
   - Scan outside `specs/` (project root, `docs/`, excluding `.git/` and `specs/phases/`) for
     misplaced `requirements.md` files (`VR-REQ-05`).

2. **Required sections (`VR-REQ-01`–`VR-REQ-03`):**
   - `VR-REQ-01`: `## Problem Statement` exists with non-empty body text.
   - `VR-REQ-02`: `## Goals` or `## Functional Goals` exists with non-empty body text.
   - `VR-REQ-03`: `## Users`, `## Users & Personas`, `## Personas`, or `## Primary Users` exists
     with non-empty body text.

3. **Advisory sections (`VR-REQ-A01`–`VR-REQ-A04`):**
   - `VR-REQ-A01`: `## Non-Goals` present.
   - `VR-REQ-A02`: `## Success Criteria` or `## Acceptance Criteria` present with measurable targets
     and verification methods.
   - `VR-REQ-A03`: `## Assumptions & Constraints` or `## Constraints` present (extended advisory).
   - `VR-REQ-A04`: `## Open Questions` reviewed for blocking items before planning (extended
     advisory).

4. **Quality & hygiene check:**
   - Flag unreplaced `<placeholder>` tokens, comment-only sections, vague/unmeasurable goals (e.g.
     "fast", "easy", "reliable" with no target), secrets/PII, or absolute machine paths.
   - If `specs/constitution.md` exists, note any obvious contradiction with hard constraints.

5. **Output validation report:**
   - Return the Markdown report table (`Rule ID | Check | Status | Notes`), overall verdict
     (`PASS`, `PASS WITH WARNINGS`, or `FAIL`), and concrete remediation steps.
   - Read-only in Validate mode: do not modify `specs/requirements.md` until the user approves
     fixes via `ask_followup_question`.

---

## Templates

| Template | Purpose |
|----------|---------|
| [`templates/requirements.md.template`](templates/requirements.md.template) | Canonical starter template for `specs/requirements.md` |

---

## Hand-off

Present next-step options with `ask_followup_question` before advancing to another skill.

| Aspect | Description |
|--------|-------------|
| Produces | Validated living `specs/requirements.md` (or a `VR-REQ-*` validation report with remediation steps) |
| Next skill | `sdd-plan` |
| Optional parallel follow-up | `sdd-governance` (record approved scope-change decisions in `specs/decisions.md`), or `sdd-status` (full cross-document audit across `specs/`) |
| Hand-off condition | `VR-REQ-01` through `VR-REQ-05` all `PASS`; any remaining `## Open Questions` acknowledged before phase planning |
