---
name: sdd-governance
description: Create, update, and validate the three optional repo-wide SDD governance documents under specs/ — decisions.md (append-only ADR log), risk-register.md (status-tracked risks with mitigating tasks and validation gates), and spec-index.md (capability traceability map). Use when recording architectural decisions, superseding an ADR without deleting history, adding or updating project risks, mapping capabilities to specs and phases, or auditing governance document integrity, IDs, statuses, and cross-references.
metadata:
  author: "Product Excellence Office"
  version: "1.39.0"
  display_name: SDD Governance
  short_description: Creates, updates, and validates repo-wide SDD governance logs for decisions, risks, and capability indexing.
  iconName: notebook
  example_prompts:
    - "Create the SDD governance documents (decisions.md, risk-register.md, and spec-index.md)"
    - "Append a new accepted ADR to specs/decisions.md and supersede DEC-012"
    - "Add a new risk for phase 33 to specs/risk-register.md with mitigating tasks and a gate"
    - "Register SPEC-176 in specs/spec-index.md as Planned for phase 33"
    - "Validate specs/decisions.md, specs/risk-register.md, and specs/spec-index.md"
---

# SDD Governance

Create, update, and validate the three optional repo-wide governance documents inside `specs/`:

- `specs/decisions.md` — append-only architectural decision record (ADR) register
- `specs/risk-register.md` — risk tracking register with status emoji, mitigating tasks, and gates
- `specs/spec-index.md` — top-level capability index and cross-document traceability map

These documents live permanently at the `specs/` root, complement the five core SDD specs, and
are never moved or frozen during phase rotation. Detailed schemas and check definitions live in
[`references/governance-schemas.md`](references/governance-schemas.md). For common failure modes
and remediation, see [`references/troubleshooting.md`](references/troubleshooting.md).

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Optional repo-wide governance alongside the 5 core SDD spec skills |
| Runs after | `sdd-constitution` (recommended baseline) and alongside `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation` |
| Runs before | `sdd-status` (full cross-document audit) and `sdd-rotate-phase` (risk/spec closeout) |
| Inputs expected | Target document(s), operation (`create`, `update`, or `validate`), and entry content or IDs |

---

## Operating Assumptions

- Repository root contains (or is ready to initialize) a `specs/` directory; `specs/constitution.md`
  is read first when present to respect project-specific ID and governance rules.
- Phase-scoped task and gate artifacts live at permanent paths under `specs/phases/phase-<NN>/`
  (`plan.md`, `tasks.md`, `validation.md`). For legacy repositories without active phase
  directories, root `specs/tasks.md` and `specs/validation.md` may exist and should be linked
  accurately with a non-blocking migration note.
- Shell access is available when checking the current date (`date +%Y-%m-%d`; PowerShell:
  `Get-Date -Format yyyy-MM-dd`), current branch
  (`git branch --show-current`), or running read-only file inspection checks; this skill
  performs no git mutations.
- When concurrent phase branches exist, use **phase-scoped IDs** (`DEC-P<NN>-<XX>`,
  `RSK-P<NN>-<XX>`) to avoid cross-branch ID collisions and defer edits to shared root living
  files until post-merge integration on the base branch.
- All three governance documents are optional — create only the document(s) the user requests.
- **When delegated to `sdd-spec-author` (headless):** Use caller-supplied `date` (`date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`) and pre-approved `D-21`/scope/overwrite flags; skip shell commands and `ask_followup_question` prompts.
  If required inputs, `date`, or approvals are missing, return them as blocking JSON warnings with `fail` status instead of guessing or writing files.

---

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step (e.g., ambiguous target doc, creating missing files, ID prefix choice, or superseding an existing ADR). | Do not ask in plain prose or proceed without an explicit answer. |
| Enforce strict **append-only** history on `specs/decisions.md`: only append new entries and transition existing `Status:` lines (e.g., `Accepted` → `Superseded (by DEC-P<NN>-01)`). | Never delete, renumber, truncate, or rewrite the `Context`, `Decision`, `Alternatives`, or `Consequences` of any prior ADR. |
| Keep all three governance files directly under `specs/` (`specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`). | Never create governance logs at the repository root, in `docs/`, or inside `specs/phases/phase-*/`. |
| Never modify frozen phase directories (`specs/phases/phase-<NN>/` with `Status: 🔒 Frozen`) when repairing or updating cross-references. | Never edit historical phase snapshots to fix a link or ID mismatch. |
| Always run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) before writing dates into new ADRs, risk reviews, or `spec-index.md` version history. | Never guess, reuse, or fabricate dates, IDs, task IDs, or gate IDs. |
| Never overwrite an existing governance file with a template when updating or validating. | Never replace populated registers during an update or run destructive edits during validation. |
| Never run git commands (`git add`, `git commit`, `git push`) as part of this skill. | Do not commit governance edits automatically; let the user or commit skill handle git. |
| Always use **phase-scoped IDs** (`DEC-P<NN>-<XX>`, `RSK-P<NN>-<XX>`) whenever concurrent phase branches exist, and defer shared living-file edits until post-merge integration when parallel branches are active. | Do not allocate sequential `DEC-NNN` / `R-NNN` IDs across concurrent phase branches where they can collide on merge. |

---

## Document Ownership

| Document | Template | Mutability Rule | Primary Purpose |
|----------|----------|-----------------|-----------------|
| `specs/decisions.md` | [`templates/decisions.md.template`](templates/decisions.md.template) | Strictly append-only (status transitions only on prior entries) | Durable ADRs capturing context, choice, alternatives, consequences, and gates |
| `specs/risk-register.md` | [`templates/risk-register.md.template`](templates/risk-register.md.template) | Index + detail updates; preserve prior mitigated/closed risks | Active and historical risks with severity, probability, emoji status, tasks, and gates |
| `specs/spec-index.md` | [`templates/spec-index.md.template`](templates/spec-index.md.template) | Append new `SPEC-*` rows/entries; update status and version history | High-level capability map linking requirements, roadmap, phase tasks, and validation |

---

## Workflow

### Step 1 — Pre-flight and Operation Selection

1. Check which governance files already exist under `specs/` (`decisions.md`, `risk-register.md`,
   `spec-index.md`), and read `specs/constitution.md` if present.
2. Identify the requested operation (`create`, `update`, or `validate`) and target document(s).
   If either is ambiguous — or if an update targets a file that does not exist yet — use
   `ask_followup_question` to confirm before writing.
3. For `create` or `update` operations that record dates, run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) first.
4. When validating or linking phase artifacts, inspect `specs/phases/` (zero-padded `phase-<NN>/`)
   to resolve active/referenced paths; fall back to root `specs/tasks.md` / `specs/validation.md`
   only when no active `specs/phases/phase-*/` directory exists, noting the legacy layout.

### Step 2 — Create Workflow

Run only for requested document(s) that do not yet exist (confirm via `ask_followup_question`
before overwriting if a file already exists):

1. **`specs/decisions.md`**:
   - Scaffold from [`templates/decisions.md.template`](templates/decisions.md.template).
   - Fill project name, repository slug, and baseline date (`date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`).
   - Confirm ID style with the user if unspecified: sequential (`DEC-001`) or phase-scoped
     (`DEC-P<NN>-01`). **Whenever concurrent phase branches exist, enforce phase-scoped IDs
     (`DEC-P<NN>-<XX>`)** to prevent collisions. See
     [`references/governance-schemas.md`](references/governance-schemas.md#id-conventions).
   - Populate the first ADR or leave the template ready with a clear placeholder only if requested.
2. **`specs/risk-register.md`**:
   - Scaffold from [`templates/risk-register.md.template`](templates/risk-register.md.template).
   - Fill project name, version/baseline, scope, severity/probability scale, and status legend.
   - Add initial risk rows to **Risk Index** with matching **Risk Details** and **Validation Gate**
     tables (`⬜ PENDING`), linking mitigating tasks and gate IDs.
3. **`specs/spec-index.md`**:
   - Scaffold from [`templates/spec-index.md.template`](templates/spec-index.md.template).
   - Fill project name, status legend, **Capability Index** rows, matching `SPEC-NNN` detail
     sections, **Traceability Map**, **Maintenance Rules**, and initial **Version History** bullet.

### Step 3 — Update Workflow

Read the full target file (or tail + index sections for large registers) before making targeted
edits. Preserve existing formatting, ID style, and ordering conventions.

#### Updating `specs/decisions.md` (Strict Append-Only)

1. Scan existing `## DEC-` headings to determine the next unused ID (`DEC-NNN` or `DEC-P<NN>-<XX>`).
   When concurrent phase branches exist, **require `DEC-P<NN>-<XX>`** (zero-padded `<NN>`) and
   prefer deferring edits to shared `specs/decisions.md` until post-merge integration. Never
   reuse or renumber an ID.
2. Append the new ADR block to the **end** of `specs/decisions.md` with:
   - `Date` (from `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`), `Status` (`Proposed`, `Accepted`, or `Deferred`), `Scope`,
     `Related Docs` (relative links inside `specs/` or repo-relative links).
   - `### Context`, `### Decision`, `### Alternatives Considered`, `### Consequences`, and
     `### Verification & Exit Gates` (or `### Follow-up`).
3. If the new ADR replaces an earlier decision:
   - Ask for confirmation via `ask_followup_question` if the user did not explicitly name the
     superseded ID.
   - On the prior ADR, update **only** the `- **Status:**` line to
     `Superseded (by [DEC-XXX](#anchor))` (preserving the original text verbatim).
4. Verify prior headings and body text remain intact (zero deleted ADRs).
5. **Seeding from confirmed issue decisions:** When persisting ambiguous decisions resolved
   during issue triage or remediation planning, append a new `DEC-P<NN>-<XX>` (or `DEC-<NNN>`
   when single-branch) entry strictly append-only with the caller-supplied ISO `date`
   (`C-05`). When concurrent phase branches are active (`D-06`), defer editing shared
   `specs/decisions.md` and record the decision in the active
   `specs/phases/phase-<NN>/plan.md` `Maintainer Decisions Resolved (Planning)` table for
   post-merge seeding.

#### Updating `specs/risk-register.md`

1. Scan the **Risk Index** and **Risk Details** sections to derive the next unused ID (`R-NNN` or
   `RSK-P<NN>-<XX>`) or locate an existing risk being updated. When concurrent phase branches
   exist, **require `RSK-P<NN>-<XX>`** (zero-padded `<NN>`) and defer edits to shared
   `specs/risk-register.md` until post-merge integration where possible.
2. When adding a risk:
   - Append a row to **Risk Index** with valid status emoji (`🟢 Mitigated`, `🟡 Monitored`,
     `🔵 Accepted`, `🔴 Open`, or `⏸ Deferred`), Severity/Probability (`H`/`M`/`L`), mitigating
     task ID(s), and Validation Gate link.
   - Append a matching `### <ID>: <Title>` block under **Risk Details** including Description,
     Mitigation, Residual risk, Introduced phase, and `#### Validation Gate <gate-id>`.
3. When updating a risk's status (e.g., `🔴 Open` / `🟡 Monitored` → `🟢 Mitigated`):
   - Update both the **Risk Index** row and the **Risk Details** header line together so they
     never diverge.
   - Record concrete verification evidence in the gate table (`✅ PASS`) when marking mitigated.
   - Bump the `**Version:**` / `**Scope:**` header when adding a new phase's risks.
   - Retain closed/mitigated/superseded entries for auditability — never silently delete rows.

#### Updating `specs/spec-index.md`

1. Scan **Capability Index** to derive the next unused `SPEC-NNN` ID (never renumber). When
   concurrent phase branches exist, defer `specs/spec-index.md` updates until post-merge
   integration (`sdd-rotate-phase --stage post-merge`) so parallel branches never allocate
   colliding sequential `SPEC-NNN` IDs.
2. Add or update the index row (`ID`, `Capability Area`, `Status`, `Introduced In`, `Primary Docs`)
   using allowed statuses (`Planned`, `In Progress`, `Implemented`, `Maintained`, `Deferred`,
   `Superseded`, `Removed`, or `Deprecated`).
3. Add or update the matching `## SPEC-NNN:` detail section (`Summary`, `Requirements`,
   `Plan Reference`, `Tasks`, `Validation`, `Notes`), preferring permanent
   `phases/phase-<NN>/` links for phase-scoped artifacts.
4. Append a new bullet to **Version History** summarizing the change and phase/task ID.

### Step 4 — Validate Workflow (Read-Only)

Run read-only validation against whichever of the three files exist under `specs/` (or the
subset requested). Do not modify files during validation unless the user confirms fixes via
`ask_followup_question`.

Apply the full checklist in
[`references/governance-schemas.md`](references/governance-schemas.md#validation-checks):

1. **Placement & required sections** — files live directly under `specs/` with required legends,
   tables, and headers.
2. **Unique IDs** — zero duplicate `DEC-*`, `R-*` / `RSK-*`, or `SPEC-*` IDs; index rows match
   detail headings 1-to-1.
3. **Valid statuses** — every entry uses an allowed status value (and valid status emoji in
   `risk-register.md`); index and detail statuses match.
4. **Append-only integrity (`decisions.md`)** — confirm no prior `## DEC-` entries were dropped
   or rewritten (compare with VCS baseline when available via read-only inspection, or verify
   structural completeness when uncommitted).
5. **Cross-references** — verify relative links resolve on disk (accounting for permanent
   `specs/phases/phase-<NN>/` paths and flagging legacy root `specs/tasks.md` refs as advisory),
   referenced task IDs exist, and risk validation gates map cleanly to detail blocks.
6. **Closeout readiness (advisory)** — report any `🔴 Open` risks, `⬜ PENDING` gates linked to
   completed tasks, or `Planned` `SPEC-*` rows whose target phase is already closed.

Present findings in a compact summary table:

```markdown
| Document | Status | Checks Passed | Issues (ID / Line / Fix) |
|----------|--------|---------------|--------------------------|
| `specs/decisions.md` | PASS / WARN / FAIL | <n>/<total> | <none or summary> |
| `specs/risk-register.md` | PASS / WARN / FAIL | <n>/<total> | <none or summary> |
| `specs/spec-index.md` | PASS / WARN / FAIL | <n>/<total> | <none or summary> |
```

If issues are found, present repair options (e.g., fix automatically vs. report only) via
`ask_followup_question`.

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Created, updated, or validated `specs/decisions.md`, `specs/risk-register.md`, and/or `specs/spec-index.md` plus a concise validation summary table |
| Next skill | `sdd-status` (full cross-document audit and phase progress report) |
| Hand-off condition | Target governance document(s) pass ID uniqueness, status validity, append-only preservation, and cross-reference checks with zero unresolved errors |

When handing off to the next step (e.g., run `sdd-status`, update a core spec, or stop), offer
the choice with `ask_followup_question`.

---

## Companion Skills

Invoke these sibling skills by name when working outside governance logs:

| Skill | When to invoke |
|-------|---------------|
| `sdd-constitution` | Create, update, or validate `specs/constitution.md` rules referenced by ADRs |
| `sdd-requirements` | Create, update, or validate `specs/requirements.md` goals linked by `spec-index.md` |
| `sdd-plan` | Update root `specs/plan.md` roadmap or `specs/phases/phase-<NN>/plan.md` |
| `sdd-tasks` | Maintain mitigating tasks referenced in `risk-register.md` and `spec-index.md` |
| `sdd-validation` | Maintain gate evidence in `specs/phases/phase-<NN>/validation.md` |
| `sdd-status` | Run full read-only cross-doc integrity and progress audit across all SDD docs |
| `sdd-rotate-phase` | Freeze a completed phase in place after risk and spec-index closeout |
