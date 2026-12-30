---
name: sdd-validation
description: Create, update with dated evidence, and validate permanent specs/phases/phase-<NN>/validation.md gate-tracking files aligned with the bundled validation schema (references/gate-schema-and-evidence.md). Maps V<NN>-* gates to EC-<NN>-* exit criteria in plan.md and T<N>-* tasks in tasks.md, separates Pre-tag from Release marking points, enforces re-run vs cited evidence labels, uses the bracket-form grep convention ("✅ PAS[S]") to avoid self-matching, and keeps the top counter and Gate Coverage Summary synchronized. Use whenever creating a phase validation.md, recording gate PASS evidence, auditing gate coverage, checking pre-tag readiness before tagging a release, or validating phase-<NN>/validation.md.
metadata:
  author: "Product Excellence Office"
  version: "1.37.0"
  display_name: SDD Validation
  short_description: Owns permanent specs/phases/phase-<NN>/validation.md files with EC/task gate mapping, pre-tag and release marking points, and evidence tracking.
  iconName: checkmark
  example_prompts:
    - "Create specs/phases/phase-33/validation.md from its plan and tasks"
    - "Record pre-tag gate evidence for V33-01 through V33-08 in validation.md"
    - "Record release gate evidence after publishing v1.27.0 and update the summary"
    - "Validate gate coverage and summary counts in the active phase validation.md"
    - "Check which pre-tag gates are still pending without self-matching grep counts"
---

# SDD Validation

Owns **permanent phase-scoped validation files** (`specs/phases/phase-<NN>/validation.md`)
aligned with the bundled validation schema ([`references/gate-schema-and-evidence.md`](references/gate-schema-and-evidence.md)). Provides three inline workflows:
**Create**, **Update**, and **Validate**.

**Supporting files:**

- [`references/gate-schema-and-evidence.md`](references/gate-schema-and-evidence.md) —
  deterministic phase resolution (`D-25`), bundled `validation.md` schema, `V<NN>-*` /
  `EC-<NN>-*` / `T<N>-*` mapping rules, Pre-tag vs. Release marking points, `re-run` vs.
  `cited` evidence labels, bracket-form `"✅ PAS[S]"` grep convention, Gate Coverage Summary
  synchronization, and `VR-VAL-*` validation rules.
- [`references/troubleshooting.md`](references/troubleshooting.md) — common failure modes and
  remediation steps.
- [`templates/phase-validation.md.template`](templates/phase-validation.md.template) —
  canonical starter template for `specs/phases/phase-<NN>/validation.md`.

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Core SDD Gate Tracking — owns `specs/phases/phase-<NN>/validation.md` |
| Runs after | `sdd-plan` and `sdd-tasks` |
| Runs before | `sdd-status` (and release tagging / `sdd-rotate-phase`) |
| Inputs expected | Active `specs/phases/phase-<NN>/plan.md` (with `EC-<NN>-*` Exit Criteria) and `specs/phases/phase-<NN>/tasks.md` (with `T<N>-*` task IDs and `**Task record:**` evidence) |

---

## Operating Assumptions

- All phase validation files live at **permanent paths**
  `specs/phases/phase-<NN>/validation.md` (zero-padded two-digit phase number) and transition
  `Status: 🔵 Active` → `Status: 🔒 Frozen` in place at phase close — files are **never moved**
  on rotation.
- Root `specs/validation.md` is retired; read it only during Step 3 legacy fallback when
  inspecting older repositories (read-only, with a migration hint).
- Pre-existing `Status: 🔒 Frozen` phases are immutable and grandfathered (`D-24`).
- Every gate `V<NN>-*` traces directly to an `EC-<NN>-*` exit criterion in
  `specs/phases/phase-<NN>/plan.md` and one or more owning `T<N>-*` tasks in
  `specs/phases/phase-<NN>/tasks.md`.
- Shell checks used by this skill are read-only (`date +%Y-%m-%d`,
  `git branch --show-current`, `git rev-parse --short HEAD`, `grep`, `wc -l`; PowerShell:
  `Get-Date -Format yyyy-MM-dd`, `Select-String`,
  `(Get-Content <file> | Measure-Object -Line).Lines`). Never guess
  dates, commit SHAs, or command outputs.
- **When delegated to `sdd-phase-planner` (headless):** Use caller-supplied phase target, scope, and pre-approved flags; skip `ask_followup_question` prompts and any mutating git commands.
  Return unresolved ambiguities, dependency cycles, or `> 1,000`-line breaches as structured warnings instead of guessing or writing invalid files.

---

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Always target permanent `specs/phases/phase-<NN>/validation.md` with `Status: 🔵 Active` (never root `specs/validation.md` for new phases). | Do not write new phase gates to root `specs/validation.md` or create `validation.md` outside `specs/`. |
| Always keep **Pre-tag gates** strictly separate from **Release gates**; mark Release gates `✅ PASS` only after the tag and release are published and verified. | Do not sign off Release gates prior to publication or create a release tag while any Pre-tag gate is pending/failing. |
| Always label every Evidence Section entry as **`re-run`** or **`cited`** with a real ISO date (`date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`) and verified output; never fabricate evidence. | Do not mark a gate `✅ PASS` without executing its command or citing a verified `**Task record:**`. |
| Always use the bracket form **`"✅ PAS[S]"`** in grep/`Select-String` checks so a gate row quoting its own check never self-matches. | Do not use plain `"✅ PASS"` in automated gate-counting greps that inspect `validation.md`. |
| Always update the top `**Status:**` counter **and** the Gate Coverage Summary table in lockstep with gate table changes, and never write without explicit user approval or edit a `Status: 🔒 Frozen` phase. | Do not leave header counts or summary totals stale, overwrite files without approval, or edit frozen phase history. |

---

## Deterministic Phase Resolution (`D-25`)

Whenever an operation targets a phase without an explicit file path, resolve
`specs/phases/phase-<NN>/` in strict priority order:

1. **Explicit target:** Use `--phase <NN>`, or derive `<NN>` from a gate ID (`V<NN>-XX`) or
   task-ID prefix (`T<N>-XX` → zero-padded `specs/phases/phase-<NN>/`).
1.5. **Branch-name inference:** If Step 1 is not supplied, inspect `git branch --show-current`.
   If it matches `^(feature/)?phase[-/]?0*([0-9]+)` (e.g., `phase/33-multi-branch`,
   `feature/phase-33`, or `phase-09-core`), zero-pad the captured number and resolve
   `specs/phases/phase-<NN>/` automatically before falling back to Step 2.
2. **Active status header scan:** Scan `specs/phases/phase-*/validation.md` (or `plan.md` /
   `tasks.md` when `validation.md` does not yet exist) for `Status: 🔵 Active` or
   `Status: 🔵 In Progress`.
   - Exactly **1** match → use that phase directory.
   - **> 1** match → **halt** and ask the user via `ask_followup_question` which phase to
     target (Step 1 or Step 1.5 disambiguates concurrent `Status: 🔵 Active` phase branches cleanly).
3. **Legacy fallback:** If no active phase directory exists, check root `specs/validation.md`.
   Read it read-only and emit a migration hint recommending permanent
   `specs/phases/phase-<NN>/` directories.

See [`references/gate-schema-and-evidence.md`](references/gate-schema-and-evidence.md#deterministic-phase-resolution)
for bash/PowerShell helpers and edge cases.

---

## Workflows

Select the workflow matching the user's request. If ambiguous, confirm with
`ask_followup_question`.

### Workflow 1 — Create (`specs/phases/phase-<NN>/validation.md`)

Derives a complete gate matrix directly from an approved `plan.md` and `tasks.md`.

1. **Resolve target phase `<NN>`:** Apply deterministic phase resolution (`D-25`). Verify both
   `specs/phases/phase-<NN>/plan.md` and `specs/phases/phase-<NN>/tasks.md` exist; if either
   is missing, stop and recommend `sdd-plan` or `sdd-tasks`. Confirm neither is
   `Status: 🔒 Frozen`.
2. **Check for existing `validation.md`:** If `specs/phases/phase-<NN>/validation.md` already
   exists, pause and ask via `ask_followup_question` whether to switch to **Update**, rebuild
   from scratch (showing a diff), or abort.
3. **Extract mapping inputs:**
   - Run `date +%Y-%m-%d` and `git rev-parse HEAD` / `git rev-parse --short HEAD` (never guess
     dates or baseline commit SHAs).
   - Read every `EC-<NN>-*` exit criterion from `specs/phases/phase-<NN>/plan.md`.
   - Read the Task Index, Workstreams, and `**Validation:**` / `**Gate:**` blocks from
     `specs/phases/phase-<NN>/tasks.md`.
4. **Derive `V<NN>-*` gates and split marking points:**
   - Assign zero-padded sequential IDs `V<NN>-01`, `V<NN>-02`, … in workstream order so every
     `EC-<NN>-*` criterion maps to a gate row (see
     [`references/gate-schema-and-evidence.md`](references/gate-schema-and-evidence.md#gate-mapping-rules)).
   - Populate `Gate | Description | Evidence command | Status | Owner | EC` (exact 6-column
     `VR-VAL-05` schema) with `⬜ PENDING` as the initial status and exact owning `T<N>-XX`
     task IDs in `Owner`. For issue traceability, include `#<N>` or a dynamically derived issue
     link inside `Description` (see
     [`references/gate-schema-and-evidence.md`](references/gate-schema-and-evidence.md#gate-mapping-rules)).
   - Classify each gate as **Pre-tag** (verifiable before creating the release tag) or
     **Release** (requires published version sync, changelog/release notes final check, tag,
     GitHub release, or closeout freeze).
   - Escape literal pipes (`\|`) inside Markdown table cells.
5. **Draft from template:** Populate
   [`templates/phase-validation.md.template`](templates/phase-validation.md.template)
   (canonical bundled schema in [`references/gate-schema-and-evidence.md`](references/gate-schema-and-evidence.md)):
   - Title & header metadata (`**Phase:**`, `**Status:** 🔵 Active — 0 of <T> gates passed (<P> pre-tag pending, <R> release pending)`).
   - Lifecycle notice (permanent path, freeze-in-place transition, prior phase link).
   - Introduction (mapping summary, baseline ref, two marking points, `re-run` vs. `cited`
     evidence labelling, and bracket-form `"✅ PAS[S]"` note).
   - `### Pre-tag Gates` and `### Release Gates` tables.
   - `## Evidence Section` with pending placeholders for both marking points.
   - `## Gate Coverage Summary` table grouped by workstream with a `**Total**` row.
6. **Review & write:** Verify 100% `EC-<NN>-*` coverage, zero duplicate `V<NN>-*` IDs, and
   exact count parity across header, tables, and summary. Present the draft via
   `ask_followup_question` and write only after explicit approval. Hand off to `sdd-status`
   (or wait until implementation reaches Pre-tag sign-off).

---

### Workflow 2 — Update (Record Pre-tag or Release Gate Evidence)

Records verified evidence for one or more gates at either marking point while keeping counts
synchronized.

1. **Resolve target phase & guard freeze:** Apply deterministic phase resolution (`D-25`). If the header contains
   `Status: 🔒 Frozen`, **refuse to edit** unless the user
   cites explicit maintainer approval for a controlled historical correction.
2. **Identify marking point & check prerequisites:**
   - **Pre-tag update:** Confirm the evidence command is ready to run (`re-run`) or exists in
     a verified `**Task record:**` in `specs/phases/phase-<NN>/tasks.md` (`cited`). Check
     whether prerequisite `T<N>-XX` owner tasks are `[x]`; warn if any owner task is still
     unchecked.
   - **Release update:** Confirm **all** Pre-tag gates already show `✅ PASS` (verify with the
     bracket-form grep `"✅ PAS[S]"`) and confirm the release tag / publication / closeout
     step actually occurred before marking Release gates `✅ PASS`.
3. **Collect or verify evidence:**
   - Run `date +%Y-%m-%d`.
   - For **`re-run`** entries: execute the exact evidence command and capture real output and
     exit code (or inspect user-supplied verbatim output).
   - For **`cited`** entries: read the owning task's `**Task record:**` in
     `specs/phases/phase-<NN>/tasks.md` and cite the task ID, date, and verified result.
   - If a command fails or returns unexpected output, **do not** mark `✅ PASS`; record the
     failure or leave `⬜ PENDING` and escalate via `ask_followup_question`.
4. **Prepare minimal targeted diff:**
   - Update each passing gate row's `Status` cell to `✅ PASS (YYYY-MM-DD)`.
   - Add or update its entry in `## Evidence Section`, explicitly labelled **`re-run`** or
     **`cited`**, with task ID (if cited), date, command/source, and result.
   - Recompute **both** the top `**Status:**` counter line **and** every affected row plus
     `**Total**` in `## Gate Coverage Summary`.
   - If documenting a gate-count check command inside the file, always write `"✅ PAS[S]"`.
5. **Confirm & apply:** Present the exact proposed diff via `ask_followup_question`, apply
   only after approval, then run the read-only bracket-form grep check to confirm updated
   pass/pending counts match the header and summary table.
   *(To add a new mid-phase Pre-tag gate without renumbering Release gates, use append-only
   `V<NN>-<max+1>` numbering and keep `VR-VAL-07`/`VR-VAL-13` in lockstep; see
   [`references/gate-schema-and-evidence.md`](references/gate-schema-and-evidence.md#append-only-pre-tag-gate-insertion).)*

---

### Workflow 3 — Validate (Read-Only Gate Coverage & Integrity Audit)

Read-only audit of `specs/phases/phase-<NN>/validation.md` against all `VR-VAL-*` rules in
[`references/gate-schema-and-evidence.md`](references/gate-schema-and-evidence.md#validation-rules).

1. **Resolve target phase** via deterministic phase resolution (`D-25`).
2. **Check structure & schema (`VR-VAL-01`–`VR-VAL-06`):** Permanent path, header fields
   (`Phase`, `Status` with gate counter), Lifecycle notice, Introduction (baseline ref, two
   marking points, evidence labelling), separate Pre-tag and Release gate tables with required
   columns, and `## Evidence Section` + `## Gate Coverage Summary`.
3. **Check traceability (`VR-VAL-07`–`VR-VAL-09`):**
   - Every `EC-<NN>-*` in `specs/phases/phase-<NN>/plan.md` maps to at least one `V<NN>-*`
     gate (zero unmapped exit criteria).
   - Every `Owner` task ID (`T<N>-XX`) exists in `specs/phases/phase-<NN>/tasks.md`.
   - Gate IDs `V<NN>-*` are unique and sequential.
4. **Check evidence & bracket-form counts (`VR-VAL-10`–`VR-VAL-12`):**
   - Count passing vs. pending gates using bracket-form `grep` (or PowerShell `Select-String`):
     ```bash
     grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -c "✅ PAS[S]"
     grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -vc "✅ PAS[S]"
     ```
     ```powershell
     $r = Select-String -Path specs/phases/phase-<NN>/validation.md -Pattern '^\| V<NN>-'
     ($r | Where-Object { $_.Line -match '✅ PAS[S]' }).Count; ($r | Where-Object { $_.Line -notmatch '✅ PAS[S]' }).Count
     ```
   - Every `✅ PASS` gate has a corresponding `## Evidence Section` entry labelled `re-run` or
     `cited` with a valid ISO date.
   - Pre-tag gates are all `✅ PASS` if any Release gate is `✅ PASS`.
   - No automated gate-count command in the file uses unbracketed `"✅ PASS"` where a gate row
     could self-match.
5. **Check summary parity (`VR-VAL-13`–`VR-VAL-14`):** Top `**Status:**` counter, Pre-tag /
   Release table row counts, and `## Gate Coverage Summary` workstream + `**Total**` rows all
   agree exactly. Confirm `Status` state matches `plan.md` and `tasks.md` (`🔵 Active` vs.
   `🔒 Frozen`).
6. **Report results:** Emit a compact table (`Rule ID | Check | Status | Notes`) with
   `✅ PASS`, `⚠️ WARN`, or `❌ FAIL`, exact pre-tag/release pass counts, and remediation
   steps. Never modify any file during Validate.

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | `specs/phases/phase-<NN>/validation.md` with mapped `V<NN>-*` gates, labelled evidence, and synchronized coverage counts |
| Next skill | `sdd-status` (for full cross-document integrity audit and phase progress reporting) |
| Hand-off condition | Draft/update approved by user, Validate passes with zero `FAIL`s, and (before tagging) all Pre-tag gates show `✅ PASS` |

---

## Companion Skills

| Skill | When to invoke |
|-------|---------------|
| `sdd-plan` | Upstream — author `specs/phases/phase-<NN>/plan.md` with `EC-<NN>-*` exit criteria |
| `sdd-tasks` | Upstream — author `specs/phases/phase-<NN>/tasks.md` and record `**Task record:**` evidence |
| `sdd-status` | Downstream / alongside — full cross-document integrity audit across all 5 core specs |
| `sdd-governance` | Alongside — sync `specs/risk-register.md` when closing pre-tag gates (`RSK-*` → Mitigated) |
| `task-verify` | Execution — verify an individual task's `**Validation:**` block before citing it |
| `sdd-rotate-phase` | End of phase — freeze `validation.md` in place (`Status: 🔒 Frozen`) after Release gates pass |
