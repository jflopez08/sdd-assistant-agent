---
name: sdd-validate
description: Validate all SDD documents in a specs/ folder against the structural rules in specs/constitution.md. Reports gaps, missing required sections, and policy violations in a structured checklist. Use whenever you want to check your SDD project for compliance, validate document structure, or detect drift after manual edits. Trigger phrases include "sdd-validate", "validate my SDD docs", "check specs/ folder structure", "lint my spec files", "is my specs/ folder correct", "check for missing sections in requirements.md", "validate against constitution", "spec compliance check", "are my SDD documents correct", "check my specs folder", "validate specs/", or any request to confirm that SDD documents are structurally sound.
metadata:
  author: "Product Excellence Office"
  version: "1.25.0"
  display_name: SDD Validate
  short_description: Validates all SDD documents in specs/ against constitution.md and reports gaps, missing sections, and policy violations.
  iconName: checkmark
  example_prompts:
    - "Validate my SDD docs against the constitution"
    - "Check my specs/ folder for missing sections"
    - "sdd-validate — are my spec documents correct?"
    - "Lint my spec files for compliance"
    - "Is my specs/ folder structure correct?"
---

# SDD Validate

Structural validator for spec-driven development document sets. Checks each document in
`specs/` against the required sections defined in `specs/constitution.md` and the normative
rules in [`references/validation-rules.md`](references/validation-rules.md), then produces a
pass/fail report with actionable remediation steps.

---

## When to Use This Skill

Run `sdd-validate` any time you want to confirm that a `specs/` folder is structurally
sound — after initial creation, after manual edits, before a phase rotation, or as part of
a PR review.

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | SDD Structural Gate — validates `specs/` compliance against `specs/constitution.md` |
| Runs after | sdd-docs, sdd-plan-next-phase, or manual edits to `specs/` |
| Runs before | sdd-populate-tasks or sdd-rotate-phase |
| Inputs expected | `specs/` folder containing `constitution.md` and core SDD documents |

## Operating Assumptions

- SDD spec documents live in `specs/` (not `docs/`, not the project root).
- The five core documents are `requirements.md`, `plan.md`, `tasks.md`, `validation.md`,
  and `constitution.md`.
- Optional documents (`decisions.md`, `risk-register.md`, `spec-index.md`) are checked
  only if they exist.
- Phase snapshots in `specs/phases/phase-XX/` are checked if they exist.
- The skill reads actual file content — it does not execute shell scripts or Python.
- If `specs/constitution.md` is absent, stop immediately and report a fatal error; no
  further checks can proceed.

---

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Never ignore a missing `specs/constitution.md` or proceed past a fatal structure error. | Do not report PASS when required files or sections are absent. |

---

## Validation Workflow

### Step 1 — Locate the specs/ folder

Confirm `specs/` exists at the project root. If not:

```text
❌ FAIL — specs/ directory not found at <project-root>/specs/
   Remediation: Run sdd-docs to initialize the specs/ folder.
```

Stop — all remaining checks depend on files inside `specs/`.

### Step 2 — Inventory present documents

List all `.md` files in `specs/` (non-recursive) and in `specs/phases/` (recursive).
Build two lists:

- **Core documents present / absent** — the five mandatory files.
- **Optional documents present** — checked in Step 4.

### Step 3 — Validate each core document

For each core document found, read its content and verify the required sections using the
rule table in [`references/validation-rules.md`](references/validation-rules.md).

Record for each missing required section:

```text
❌ <filename> — missing section: "<section heading>"  [rule: VR-<DOC>-NN]
```

For each document that passes all section checks:

```text
✅ <filename> — all required sections present
```

If a core document is entirely absent:

```text
❌ <filename> — FILE MISSING
   Remediation: Run sdd-docs to create this document.
```

### Step 4 — Validate optional documents (if present)

Apply the same section-presence check to any optional documents found in Step 2.
See [`references/validation-rules.md`](references/validation-rules.md) for optional-document rules.

### Step 5 — Validate constitution.md policy rules

Read `specs/constitution.md` and check these structural invariants:

| Check | Rule ID |
|-------|---------|
| `## 1` or coding-standards section present | VR-CONST-01 |
| `## 2` or architecture-rules section present | VR-CONST-02 |
| `## 7` or "Agent Rules" section present | VR-CONST-03 |
| `## 8` or "Versioning" section present | VR-CONST-04 |
| Forbidden-patterns table or list present | VR-CONST-07 |
| Required-fields table for skill frontmatter present | VR-CONST-08 |

### Step 6 — Check phase snapshots (if present)

If `specs/phases/` exists, for each `phase-XX/` subdirectory confirm that these four
files are present: `plan.md`, `tasks.md`, `validation.md`, `notes.md`.

Missing snapshot files are reported as **warnings** (⚠️), not failures — snapshot
completeness is enforced at rotation time rather than continuously.

### Step 7 — Check placement policy

Verify that none of these filenames appear outside `specs/`:

- `requirements.md`, `plan.md`, `tasks.md`, `validation.md`, `constitution.md`

If found outside `specs/`:

```text
❌ PLACEMENT VIOLATION — <filename> found at <path> (must be in specs/)
   Remediation: Move the file to specs/<filename>.
```

### Step 8 — Produce the validation report

Output the structured report using the template in
[`templates/validation-report.md`](templates/validation-report.md):

```markdown
## SDD Validation Report
**Project root:** <path>
**Checked at:** <timestamp or "now">

### Core Documents

| File | Status | Notes |
|------|--------|-------|
| specs/requirements.md | ✅ PASS | All required sections present |
| specs/plan.md         | ❌ FAIL | Missing section: "## Architecture Overview" |
| ...                   | ...    | ...                                         |

### Optional Documents
...

### Phase Snapshots
...

### Placement Policy
✅ No core SDD files found outside specs/

### Summary
**Result: ❌ FAIL — 1 error, 1 warning**

### Remediation Steps
1. **specs/plan.md** — Add a `## Architecture Overview` section.
```

---

## Output Conventions

| Symbol | Meaning |
|--------|---------|
| ✅ PASS | Check passed; no action required. |
| ❌ FAIL | Required condition not met; must be fixed before phase rotation. |
| ⚠️ WARN | Advisory; does not block rotation. |

After the report, state the overall result:

- `✅ All checks passed — specs/ folder is compliant.`
- `❌ Validation failed — N error(s) found. See remediation steps above.`
- `⚠️ Validation passed with warnings — N warning(s). See notes above.`

---

## Section Requirements (Summary)

Full rule listings with rule IDs and constitution references are in
[`references/validation-rules.md`](references/validation-rules.md).

### requirements.md

| Required Section |
|-----------------|
| `## Problem Statement` (or equivalent h1 + body) |
| `## Goals` or `## Functional Goals` |
| `## Users`, `## Personas`, or `## Primary Users` |

### plan.md

| Required Section |
|-----------------|
| Roadmap table with `Phase` column |
| At least one `## Phase N` heading |
| `## Architecture Overview` or equivalent |

### tasks.md

| Required Section |
|-----------------|
| Task index table with task IDs |
| At least one `### T` task-block heading |

### validation.md

| Required Section |
|-----------------|
| At least one `## Gate` / `### Gate` heading or a gates table |
| Pass/fail status per gate |

### constitution.md

| Required Section |
|-----------------|
| `## 1` — Coding Standards section |
| `## 2` — Architecture Rules section |
| `## 7` — Agent Rules section |
| `## 8` — Versioning section |

---

## Limitations

- This skill reads Markdown structure (heading presence) — it does not verify prose quality
  or semantic correctness.
- It does not run shell commands or validators; it analyses file content directly.
- `specs/constitution.md` rules can vary per project; checks use structural patterns, not
  exact strings. Adjust interpretation to the project's actual constitution.

For common failure modes and diagnostic steps, see
[`references/troubleshooting.md`](references/troubleshooting.md).

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Structured SDD Validation Report with pass/fail status and remediation steps |
| Next skill | sdd-docs (to repair gaps), sdd-populate-tasks, or sdd-rotate-phase |
| Hand-off condition | Report delivered; any blocking errors resolved before phase rotation |
