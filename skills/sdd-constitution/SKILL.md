---
name: sdd-constitution
description: Create, update, and structurally validate specs/constitution.md for a spec-driven development (SDD) project. Use this skill whenever initializing a project constitution, defining coding, architecture, testing, security, agent, or versioning rules, codifying the permanent specs/phases/phase-<NN>/ layout and 1,000-line phase-spec cap, amending constitution sections with version-history tracking and maintainer approval guards for Agent Rules and Versioning, or validating specs/constitution.md structure. Trigger phrases include "create constitution.md", "initialize project constitution", "update specs/constitution.md", "amend the constitution", "validate constitution.md", "sdd-constitution", "add rule to constitution", or "check constitution compliance".
metadata:
  author: "Product Excellence Office"
  version: "1.36.0"
  display_name: SDD Constitution
  short_description: Creates, updates, and structurally validates specs/constitution.md with version history and protected-section approval guards.
  iconName: notebook
  example_prompts:
    - "Create specs/constitution.md for my new project"
    - "Update specs/constitution.md to add a Python linting rule"
    - "Amend §7 Agent Rules in specs/constitution.md to forbid force pushes"
    - "Validate specs/constitution.md for missing sections and permanent phase layout rules"
    - "Check if our project constitution matches the permanent phase layout"
---

# SDD Constitution

Owns the lifecycle of `specs/constitution.md` — the single normative governance document for a
spec-driven development (SDD) project. Supports **Create**, **Update** (with explicit maintainer
approval guards for §7/§8 and dated version history), and read-only **Validate** workflows.

For rule IDs and structural checks, see
[`references/schema-and-validation.md`](references/schema-and-validation.md).
For common failure modes and fixes, see
[`references/troubleshooting.md`](references/troubleshooting.md).
Starter template: [`templates/constitution.md.template`](templates/constitution.md.template).

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Stage 1 of the 8-skill SDD lifecycle — foundational governance rules |
| Runs after | — (entry point for new SDD workspaces) |
| Runs before | `sdd-requirements` (and downstream `sdd-plan`, `sdd-tasks`, `sdd-validation`) |
| Inputs expected | Project name, primary artefact/language, tooling, architecture, and governance preferences |

---

## Operating Assumptions

- All SDD specification documents live inside **`specs/`** — never at the project root or in `docs/`.
- `specs/constitution.md` is a **repo-wide living document**; it is never rotated or moved into
  `specs/phases/phase-<NN>/`.
- Phase-scoped execution artifacts live permanently at `specs/phases/phase-<NN>/` (`plan.md`,
  `tasks.md`, `validation.md`, and `notes.md` added at phase close) and freeze in place via
  status metadata (`Status: 🔵 Active` → `Status: 🔒 Frozen`).
- For dated Version History entries, run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) first rather than guessing dates.
- Existing `specs/constitution.md` files are always read in full before applying targeted edits.
- **When delegated to `sdd-spec-author` (headless):** Use caller-supplied `date` (`date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`) and pre-approved `D-21`/scope/overwrite flags; skip shell commands and `ask_followup_question` prompts.
  If required inputs, `date`, or approvals are missing, return them as blocking JSON warnings with `fail` status instead of guessing or writing files.

---

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Write the constitution only at `specs/constitution.md`. | Do not create `constitution.md` at the project root, inside `docs/`, or inside `specs/phases/`. |
| Require explicit maintainer approval via `ask_followup_question` before modifying **§7 (Agent Rules)** or **§8 (Versioning & Release)**. | Do not edit §7 or §8 silently, even when the user implies a broad update. |
| Bump the `**Version:**` header and append a dated row (from `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`) to Version History on every approved amendment. | Do not alter normative rules without recording the version bump and date. |
| Preserve permanent phase layout rules (`D-24`, `D-25`) covering permanent `specs/phases/phase-<NN>/` paths, freeze-in-place rotation, deterministic phase resolution, and the universal hard `≤ 1,000`-line cap on non-frozen `plan.md`/`tasks.md`. | Do not reintroduce legacy copy-and-wipe root `specs/tasks.md` rotation rules or waive the 1,000-line ceiling. |
| Never overwrite an existing `specs/constitution.md` without explicit confirmation via `ask_followup_question`. | Do not silently clobber an existing constitution during the Create workflow. |
| Treat the Validate workflow as strictly read-only. | Do not mutate `specs/constitution.md` while reporting validation findings. |

---

## Workflows

Select the workflow matching the user's request. If ambiguous, confirm the mode with
`ask_followup_question`:

- **Create** — Initialize a new `specs/constitution.md` from the canonical template.
- **Update** — Amend an existing `specs/constitution.md` with approval guards and version bump.
- **Validate** — Run a read-only structural and permanent phase layout compliance check on `specs/constitution.md`.

### Workflow 1 — Create `specs/constitution.md`

1. **Check workspace state:** Verify whether `specs/` exists (create it if missing) and check if
   `specs/constitution.md` already exists.
   - If `specs/constitution.md` already exists, call `ask_followup_question` offering:
     (a) switch to **Update**, (b) run **Validate** first, or (c) overwrite with a fresh baseline
     (explicit confirmation required). Stop until answered.
2. **Gather project governance inputs:** Collect from conversation context or ask concise
   clarifying options via `ask_followup_question`:
   - Project name and short scope statement.
   - Primary code artefact(s), language/runtime conventions, and Markdown/script standards (§1).
   - Key architecture constraints and repository boundaries (§2).
   - Allowed dependencies, forbidden packages, and minimum tool versions (§3).
   - Security, secret-handling, and privacy rules (§4).
   - Testing, PR review, and merge strategy expectations (§5–§6).
   - Agent permissions/restrictions (§7) and versioning/release model (§8).
3. **Render from template:** Copy the structure of
   [`templates/constitution.md.template`](templates/constitution.md.template) to
   `specs/constitution.md`. Replace every placeholder (`<Project Name>`, `<artefact>`, etc.) with
   project-specific rules.
   - Keep the **permanent phase layout & line-count limits** section intact (permanent
     `specs/phases/phase-<NN>/` layout, freeze-in-place rotation, deterministic phase
     resolution per `D-25`, and hard `≤ 1,000`-line limit on non-frozen `plan.md` and
     `tasks.md` per `D-24`).
   - Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) and record the baseline `1.0` row in **§9 Version History**.
4. **Validate before hand-off:** Run **Workflow 3 — Validate** against the newly written file
   and fix any structural failure or leftover placeholder.
5. **Follow-up suggestion:** Note that foundational architectural choices can be logged in
   `specs/decisions.md` using `sdd-governance`, and offer to proceed to `sdd-requirements` via
   `ask_followup_question`.

### Workflow 2 — Update `specs/constitution.md`

1. **Read full file:** Read `specs/constitution.md` completely so edits respect existing numbering,
   cross-references, and terminology. If missing, inform the user and offer **Workflow 1 — Create**
   via `ask_followup_question`.
2. **Classify impacted sections:** List every section affected by the requested change (e.g.,
   coding standards, permanent phase layout, dependencies, or §7/§8 approval-guarded sections).
3. **Enforce §7 / §8 Approval Guard:**
   - If the proposed edit adds, removes, or modifies anything in **§7 (Agent Rules)** or
     **§8 (Versioning & Release)**, **stop before editing** and call `ask_followup_question`
     summarizing:
     - Exact section(s) affected (§7 and/or §8)
     - Summary of the rule change and rationale
     - Proposed version bump (e.g., `1.1` → `1.2`)
     - Options: approve and apply edit, revise proposal, or cancel.
   - Wait for explicit maintainer approval before making any file change.
4. **Check retroactive compliance & ADR needs:**
   - Flag any existing artefacts that would violate the new rule so a tracking task can be added
     to the active `specs/phases/phase-<NN>/tasks.md` (via `sdd-tasks`).
   - Recommend recording significant architectural or policy amendments as a `DEC-NNN` entry in
     `specs/decisions.md` (via `sdd-governance`).
5. **Apply minimal targeted edit:** Patch only the affected section(s) — never rewrite unrelated
   sections or renumber historical Version History entries.
6. **Bump Version & History:**
   - Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`; never guess dates).
   - Increment the `**Version:**` header (minor increment for rule additions/amendments, e.g.,
     `1.2` → `1.3`).
   - Append a new row to the Version History table with the matching version, date, and concise
     summary of the change (including phase or decision ID if applicable).
7. **Validate after edit:** Run **Workflow 3 — Validate** and confirm header version matches the
   latest Version History row and all required sections remain intact.

### Workflow 3 — Validate `specs/constitution.md`

1. **Check placement & existence:**
   - Confirm `specs/constitution.md` exists (`VR-CONST-05`).
   - Check that no stray `constitution.md` exists at the project root, in `docs/`, or inside
     `specs/phases/` (`VR-CONST-06`).
2. **Verify required sections and tables:** Read `specs/constitution.md` and evaluate every
   `VR-CONST-*` and `VR-CONST-A*` check defined in
   [`references/schema-and-validation.md`](references/schema-and-validation.md), including:
   - `§1` Coding Standards (with required-fields & forbidden-patterns rules)
   - `§2` Architecture Rules
   - Permanent phase layout & line-count limits section (permanent `specs/phases/phase-<NN>/`,
     freeze-in-place, deterministic phase resolution per `D-25`, `≤ 1,000`-line cap per `D-24`)
   - `§7` Agent Rules
   - `§8` Versioning & Release
   - `§9` Constitution Updates & Version History (header version matches latest table row)
3. **Check cleanliness:** Scan for unresolved placeholders (`<Project Name>`, `<YYYY-MM-DD>`,
   `TODO`, `TBD`) and broken references to legacy root `specs/tasks.md` / `specs/validation.md`
   rotation workflows (note Step 3 fallback references are valid).
4. **Emit structured report:** Use the pass/fail/warn format in
   [`references/schema-and-validation.md`](references/schema-and-validation.md#validation-report-format).
   List exact rule IDs (`VR-CONST-*`) and concrete remediation steps without editing the file.

---

## Permanent Phase Layout Summary (`D-24` / `D-25`)

Every newly created or updated constitution should preserve these four permanent phase layout invariants:

| Invariant | Standard |
|-----------|----------|
| Living root docs (`specs/`) | `constitution.md`, `requirements.md`, `plan.md`, `decisions.md`, `risk-register.md`, `spec-index.md` |
| Permanent phase docs (`specs/phases/phase-<NN>/`) | `plan.md`, `tasks.md`, `validation.md`, `notes.md` (added at phase close) |
| Rotation model | Freeze in place (`Status: 🔵 Active` → `Status: 🔒 Frozen`); never move or wipe frozen dirs |
| Line cap & resolution | `wc -l <= 1000` (PowerShell: `(Get-Content <file> | Measure-Object -Line).Lines <= 1000`) on non-frozen `phase-<NN>/{plan,tasks}.md` (`D-24`); deterministic phase resolution (`D-25`: ID/`--phase` → branch inference → active header scan → legacy root fallback) |

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Created, amended, or validated `specs/constitution.md` (or read-only validation report) |
| Next skill | `sdd-requirements` (for new projects), `sdd-governance` (to record ADRs), or `sdd-status` (full cross-doc audit) |
| Hand-off condition | `specs/constitution.md` exists at `specs/constitution.md`, includes permanent phase layout rules (`D-24`/`D-25`) and consistent Version History, and passes Workflow 3 with zero `❌ FAIL` findings |

---

## Resources

- [`templates/constitution.md.template`](templates/constitution.md.template) — Canonical starter template with §1–§10 and permanent phase layout section pre-populated
- [`references/schema-and-validation.md`](references/schema-and-validation.md) — `VR-CONST-*` rule table, permanent phase layout checks, approval-guard criteria, and report format
- [`references/troubleshooting.md`](references/troubleshooting.md) — Diagnosis and remediation for common failure modes
