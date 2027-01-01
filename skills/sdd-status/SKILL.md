---
name: sdd-status
description: Audit SDD project health, validate cross-document integrity against specs/constitution.md, enforce the 1000-line phase spec limit, and report task and gate progress read-only by default. Use for "/sdd-status", checking phase progress, validating specs/ compliance and EC/V/T traceability, auditing line limits, or falling back to legacy specs/tasks.md. Also supports an opt-in gated --sync checkpoint mode to update confirmed task markers and commit progress.
metadata:
  author: "Product Excellence Office"
  version: "1.39.0"
  display_name: Status (SDD)
  short_description: Read-only cross-document integrity auditor and progress reporter for spec-driven development with an opt-in gated --sync checkpoint mode.
  iconName: status
  example_prompts:
    - "/sdd-status"
    - "Audit the active phase specs for cross-doc traceability and progress"
    - "/sdd-status --phase 32"
    - "Check if the active phase plan and tasks stay within the 1,000-line limit"
    - "/sdd-status --sync \"docs(skills): checkpoint phase 32 progress\""
  argument-hint: "[--phase <NN> | --with-issues | --sync [\"<commit-msg>\"]]"
  user-invocable: true
  disable-model-invocation: false
---

# SDD Status

Read-only-by-default **cross-document integrity auditor and phase-progress reporter** for
spec-driven development (`specs/`). Verifies presence, placement, structural compliance,
cross-document traceability, the mandatory **<= 1,000-line** phase-spec ceiling, and task/gate
progress across the five core SDD specs and optional governance docs.

Mid-phase syncing (confirmed task markers and optional commit/push) is preserved strictly as
an **opt-in gated `--sync` mode** (`CHANGELOG.md` is owned solely by `release-prepare`).

**Supporting files:**

- [`references/cross-doc-validation.md`](references/cross-doc-validation.md) — deterministic phase
  resolution (`D-25`), `VR-*` structural rules, governance doc checks, traceability matrix, 1,000-line
  ceiling (`D-24`), `"✅ PAS[S]"` counting conventions, and opt-in `--with-issues` 3-class drift
  reconciliation.
- [`references/commit-patterns.md`](references/commit-patterns.md) — Conventional Commits
  format and scope examples (opt-in `--sync` mode only).
- [`references/status-commit-guide.md`](references/status-commit-guide.md) — staging, commit,
  push, and upstream rules (opt-in `--sync` mode only).
- [`references/troubleshooting.md`](references/troubleshooting.md) — diagnostics for audit and
  `--sync` failure modes.
- [`templates/status-validation-report.md`](templates/status-validation-report.md) — canonical
  read-only audit report template.
- [`templates/status-report.md`](templates/status-report.md) — checkpoint report template
  (`--sync` mode).
- [`templates/status-commit-message.md`](templates/status-commit-message.md) — annotated commit
  message template (`--sync` mode).

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Cross-Document Audit & Progress Gate — default read-only check; opt-in `--sync` checkpoint |
| Runs after | `sdd-constitution`, `sdd-requirements`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance`, or `task-implement` |
| Runs before | `git-workflows`, release preparation, or `sdd-rotate-phase` |
| Inputs expected | `specs/` root with `constitution.md`, living specs, active `specs/phases/phase-<NN>/` (or legacy root `specs/tasks.md`) |

---

## Operating Assumptions

- Commands run from the repository root containing `specs/`.
- All five core SDD specs live inside `specs/`: living `specs/constitution.md`,
  `specs/requirements.md`, and `specs/plan.md`, plus permanent phase-scoped
  `specs/phases/phase-<NN>/{plan,tasks,validation}.md`.
- Optional repo-wide governance docs (`specs/decisions.md`, `specs/risk-register.md`,
  `specs/spec-index.md`) are audited when present.
- Pre-existing `Status: 🔒 Frozen` phases are immutable and grandfathered from the
  `<= 1,000`-line ceiling (`D-24`).
- Default execution is **strictly read-only and 100% local/offline**: it runs only local
  read-only checks (`date +%Y-%m-%d`, `git branch --show-current`, `git status --short`, `wc -l`,
  `grep`, `find`; PowerShell: `Get-Date -Format yyyy-MM-dd`,
  `(Get-Content <file> | Measure-Object -Line).Lines`, `Select-String`, `Get-ChildItem`) and
  never edits files, stages, commits, pushes, or calls `gh`.
- Opt-in `--with-issues` adds read-only `gh` issue/milestone drift checks alongside local
  validation (gracefully reporting `N/A — offline` when `gh` is unavailable or unauthenticated).
- When delegated to `sdd-spec-validator`, the validator runs the explicit OS-aware read-only
  allow-list directly (macOS/Linux + Windows PowerShell) and never runs `--sync` or `gh`; with
  `--with-issues`, the orchestrator pairs read-only `gh-workflows-runner` in parallel.
- `CHANGELOG.md` is owned solely by `release-prepare`; neither default audits nor `--sync`
  checkpoints modify it.
- Never guess dates, commit SHAs, line counts, task totals, or gate statuses.

---

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Default to **strictly read-only** execution; enter write/commit actions **only** on explicit `--sync` (or explicit user request) after approval via `ask_followup_question`. | Do not edit files, run `git add`, commit, or push during a default `/sdd-status` run. |
| Halt immediately with `❌ FATAL` if `specs/constitution.md` is missing or if multiple phases report `Status: 🔵 Active` (ask via `ask_followup_question`). | Do not skip past a missing constitution or guess which active phase to audit. |
| Enforce `wc -l <= 1000` (PowerShell: `(Get-Content <file> | Measure-Object -Line).Lines <= 1000`) on non-frozen `specs/phases/phase-<NN>/{plan,tasks}.md` (`D-24`); exempt pre-existing `Status: 🔒 Frozen` phases. | Do not waive, omit, or silently pass a non-frozen plan or tasks file exceeding 1,000 lines. |
| Always use the bracket form **`"✅ PAS[S]"`** in automated gate-counting `grep`/`Select-String` checks against `validation.md` so self-quoting gate rows never skew totals. | Do not use plain `"✅ PASS"` in automated gate-counting grep commands. |
| Never mark a task `[x]` complete in `--sync` mode without explicit user confirmation and verified evidence, and never modify a `Status: 🔒 Frozen` phase. | Do not infer task completion from git log/prose alone or mutate frozen phase history. |
| **`CHANGELOG.md` ownership:** Never edit `CHANGELOG.md` in `sdd-status` or `--sync`; `CHANGELOG.md` is owned solely by `release-prepare`. | Do not add `[Unreleased]` or in-progress notes to `CHANGELOG.md` during checkpoints. |

---

## Modes of Operation

| Mode | Trigger | Behavior |
|------|---------|----------|
| **Default (Read-Only Audit)** | `/sdd-status`, `/sdd-status --phase <NN>`, audit/progress/validation requests | Strictly read-only and 100% local/offline. Resolves phase, checks presence/placement, validates `VR-*` rules, audits cross-doc traceability, enforces `<= 1,000`-line cap, counts tasks & gates, emits report. |
| **Opt-in Issue Drift (`--with-issues`)** | `/sdd-status --with-issues`, `/sdd-status --phase <NN> --with-issues` | Runs the default local audit plus read-only `gh` 3-class drift reconciliation (`local-ahead`, `remote-ahead`, `unplanned-milestone`); falls back to `N/A — offline` if `gh` is unavailable/unauthenticated. |
| **Opt-in Checkpoint (`--sync`)** | `/sdd-status --sync`, `/sdd-status --sync "<msg>"`, explicit request to sync/checkpoint/commit progress | Runs the read-only audit first, then gates every write/commit/push step behind explicit `ask_followup_question` approval. |

---

## Deterministic Phase Resolution (`D-25`)

Resolve the target `specs/phases/phase-<NN>/` directory in strict priority order:

1. **Explicit target:** Use `--phase <NN>`, or derive zero-padded `<NN>` from a task-ID prefix
   (`T<N>-XX`) or gate-ID prefix (`V<NN>-XX`).
1.5. **Branch-name inference:** If Step 1 is not supplied, inspect `git branch --show-current`.
   If it matches `^(feature/)?phase[-/]?0*([0-9]+)` (e.g., `phase/33-multi-branch`,
   `feature/phase-33`, or `phase-09-core`), zero-pad the captured number and resolve
   `specs/phases/phase-<NN>/` automatically before falling back to Step 2.
2. **Active status header scan:** Scan `specs/phases/phase-*/tasks.md` and
   `specs/phases/phase-*/plan.md` for `Status: 🔵 Active` or `Status: 🔵 In Progress`.
   - Exactly **1** match → select that phase directory.
   - **> 1** matches → **halt** and ask the user via `ask_followup_question` which phase to
     target (Step 1 or Step 1.5 disambiguates concurrent `Status: 🔵 Active` phase branches cleanly).
3. **Legacy fallback:** When no active phase directory exists, check root `specs/tasks.md`
   (and root `specs/validation.md` if present). Audit read-only and emit a **migration hint**
   recommending permanent `specs/phases/phase-<NN>/` directories.

Record both the resolved path and the step (`Step 1`, `Step 1.5`, `Step 2`, or `Step 3 legacy fallback`) in
the report header. Full bash helpers are in
[`references/cross-doc-validation.md`](references/cross-doc-validation.md#deterministic-phase-resolution).

---

## Default Workflow (Strictly Read-Only)

### Step 1 — Verify `specs/` Root & Resolve Target Phase

1. Confirm `specs/` exists at the repository root and `specs/constitution.md` is present.
   If either is missing, emit `❌ FATAL` and stop immediately (remediation: run
   `sdd-constitution`).
2. Resolve the target phase using **Deterministic Phase Resolution (`D-25`)** above.
3. Run `date +%Y-%m-%d` and `git status --short` (read-only) for report context.

### Step 2 — Inventory & Check Placement Policy

1. Check presence of all **5 core specs** (living root + resolved phase directory):
   - `specs/constitution.md`
   - `specs/requirements.md`
   - `specs/plan.md`
   - `specs/phases/phase-<NN>/plan.md`
   - `specs/phases/phase-<NN>/tasks.md`
   - `specs/phases/phase-<NN>/validation.md`
   (In Step 3 legacy fallback, check root `specs/tasks.md` and `specs/validation.md` read-only
   and attach a `⚠️ WARN` migration hint.)
2. Check optional repo-wide governance docs when present: `specs/decisions.md`,
   `specs/risk-register.md`, `specs/spec-index.md`.
3. Verify **placement policy**: none of `constitution.md`, `requirements.md`, `plan.md`,
   `tasks.md`, or `validation.md` may appear outside `specs/` (e.g., repo root or `docs/`).
   Flag any match as `❌ PLACEMENT VIOLATION`.
4. Check sibling phase snapshots under `specs/phases/phase-*/`: flag missing `notes.md` on
   `Status: 🔒 Frozen` phases as `⚠️ WARN`.

### Step 3 — Validate Structural Sections & Policy Invariants

Apply the `VR-*` rules in
[`references/cross-doc-validation.md`](references/cross-doc-validation.md):

- **`specs/constitution.md` (`VR-CONST-*`):** Coding Standards (required fields + forbidden
  patterns), Architecture Rules (permanent phase layout & 1,000-line cap, `D-24`), Agent Rules, and
  Versioning.
- **`specs/requirements.md` (`VR-REQ-*`):** Problem Statement, Goals, Users/Personas (advisory:
  Non-Goals, Success Criteria).
- **`specs/plan.md` (`VR-PLAN-*`):** Architecture Overview, Roadmap Overview table with `Phase`
  status, Phase Dependencies.
- **`specs/phases/phase-<NN>/plan.md` (`VR-PPLAN-*`):** Status header, Objectives,
  Deliverables, Workstreams, Dependencies, `EC-<NN>-*` Exit Criteria.
- **`specs/phases/phase-<NN>/tasks.md` (`VR-TASKS-*`):** Status header, dependency-tiered Task
  Index, `### T<N>-XX` task blocks with Objective/Validation/Dependencies/Gate fields.
- **`specs/phases/phase-<NN>/validation.md` (`VR-VAL-*`):** Status header with counter,
  Pre-tag vs. Release gate sections, Gate Coverage Summary, dated `re-run`/`cited` evidence.
- **Optional governance docs:** `DEC-*` uniqueness (`decisions.md`), status + mitigating
  tasks/gates (`risk-register.md`), capability table (`spec-index.md`).

### Step 4 — Audit Cross-Document Traceability

Verify bidirectional consistency across the active phase and living specs:

1. **`requirements.md` ↔ `plan.md`:** Active phase objectives align with documented goals and
   `constitution.md` constraints; root `specs/plan.md` roadmap status matches the active
   phase's `Status:` header.
2. **`plan.md` ↔ `tasks.md`:** Every `EC-<NN>-*` exit criterion is referenced by at least one
   task **Gate**; every Task Index row maps 1:1 to a `### T<N>-XX` block with matching
   completion status (`[x]` ↔ `- [x] **Complete**`); no dependency points to a task below it.
3. **`plan.md` ↔ `validation.md`:** Every `EC-<NN>-*` criterion maps to at least one `V<NN>-*`
   gate.
4. **`tasks.md` ↔ `validation.md`:** Every `V<NN>-*` gate references valid `T<N>-*` task IDs;
   every `**Task record:**` cited in evidence matches an existing task.
5. **Governance links (if present):** `RSK-P<NN>-*` risks reference valid task IDs and gates.
6. **Summary lockstep:** Top `**Status:**` counter in `validation.md` matches the Gate
   Coverage Summary totals and actual gate table row counts.

### Step 5 — Enforce Phase Spec Line Ceiling (`<= 1,000` Lines)

For every non-frozen phase directory (`D-24`, always including the resolved target phase when
not `Status: 🔒 Frozen`), check:

```bash
wc -l specs/phases/phase-<NN>/plan.md specs/phases/phase-<NN>/tasks.md
```
```powershell
'plan.md','tasks.md' | ForEach-Object { (Get-Content "specs/phases/phase-<NN>/$_" | Measure-Object -Line).Lines }
```

- `<= 1,000` lines → `✅ PASS`.
- `> 1,000` lines → `❌ FAIL` (remediation: tighten prose or split into two sequential phases
  via `sdd-plan` / `sdd-tasks`).
- Pre-existing `Status: 🔒 Frozen` phases → `⏭️ Exempt (grandfathered)`.

### Step 6 — Compute Task & Gate Progress Counts

1. **Tasks** (from resolved `tasks.md` Task Index checkboxes only): count `[x]` complete,
   `[-]` in progress, `[ ]` pending, total, and completion percentage; list active/next task ID.
2. **Gates** (from resolved `validation.md` using bracket-form `grep`/`Select-String` to avoid self-matching):
   ```bash
   grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -c "✅ PAS[S]"
   grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -vc "✅ PAS[S]"
   ```
   ```powershell
   $r = Select-String -Path specs/phases/phase-<NN>/validation.md -Pattern '^\| V<NN>-'
   ($r | Where-Object { $_.Line -match '✅ PAS[S]' }).Count; ($r | Where-Object { $_.Line -notmatch '✅ PAS[S]' }).Count
   ```
   Report Pre-tag and Release counts separately when separated in `validation.md`.

### Step 6b — Optional Issue Drift Audit (`--with-issues` only)

Skip this step during default `/sdd-status` so local audits stay 100% offline. When
`--with-issues` is explicitly passed, execute read-only `gh` drift checks parallel to local
validation (under `sdd-assistant`, pair `gh-workflows-runner` read-only with
`sdd-spec-validator`) using the canonical 3-class rules (`local-ahead`, `remote-ahead`,
`unplanned-milestone`) in
[`references/cross-doc-validation.md`](references/cross-doc-validation.md#issue-drift-reconciliation---with-issues).
If `gh` is missing, unauthenticated, or no milestone is set, emit `N/A — offline` (non-fatal
warning) and never fail the local audit or mutate remote issues.

### Step 7 — Emit Read-Only Audit Report

Render the structured report from
[`templates/status-validation-report.md`](templates/status-validation-report.md) with:
header metadata, overall verdict (`✅ PASS`, `⚠️ WARN`, or `❌ FAIL`), document inventory &
placement check, `<= 1,000`-line check table, `VR-*` findings, cross-doc traceability matrix,
task & gate progress snapshot, optional `## Issue Drift Audit (--with-issues)` table (or
`N/A (offline / flag omitted)`), and ordered remediation steps.

Conclude with the exact verdict line and make **zero** file or git mutations.

---

## Opt-In Mode: Mid-Phase Checkpoint (`--sync`)

Run **only** when the user invokes `/sdd-status --sync` (or explicitly requests syncing or
committing/pushing progress). Execute Steps 1–7 above first, then:

> **`CHANGELOG.md` ownership:** `CHANGELOG.md` is owned solely by `release-prepare` —
> `--sync` checkpoints confirmed `tasks.md` markers and a gated commit message only. On
> parallel phase branches, keep checkpoints phase-local.

1. **Inspect working tree:** Run `git status --short`. If the working tree is clean, report
   that nothing has changed since the last commit and stop — do not run `git add`, `git commit`,
   or `git push`.
2. **Propose documentation edits & gate approval:** Draft updates for resolved
   `specs/phases/phase-<NN>/tasks.md` (mark `[-]` for active work; mark `[x]` **only** for
   tasks the user explicitly confirmed with verified evidence; never touch a
   `Status: 🔒 Frozen` phase or legacy root file without migration confirmation). Do **not**
   edit `CHANGELOG.md` (owned solely by `release-prepare`).
   Present the exact diff summary and call `ask_followup_question` for explicit approval before
   writing any file.
3. **Apply approved doc updates** and run consistency checks on changed files.
4. **Stage, commit, and push (gated):** Present the explicit `git add <files>` list (never
   blindly `git add .` when unrelated changes exist), Conventional Commit message (per
   [`references/commit-patterns.md`](references/commit-patterns.md) and
   [`references/status-commit-guide.md`](references/status-commit-guide.md), subject `<= 72`
   chars, `Refs <TASK-ID>` trailer), and push/defer option. Ask via `ask_followup_question`
   before committing or pushing.
   - **Pre-approved handoff (`sdd-assistant`):** When invoked with `GATE-COMMIT` (`C-15`) /
     `GATE-PUSH` (`C-19`) already approved by the parent for the exact staged file list, commit
     message, remote, and branch, do not ask again; record the matching approval and execute. Keep the
     `ask_followup_question` gates for standalone use or whenever any detail differs.
   - If `git push` fails due to missing upstream, retry with
     `git push --set-upstream origin <branch>`. Never force-push.
5. **Emit checkpoint summary** using [`templates/status-report.md`](templates/status-report.md)
   showing branch, short commit SHA, modified files, and updated phase counts.

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | Read-only cross-document audit & progress report (or, in `--sync` mode, approved checkpoint commit + summary) |
| Next skill | `sdd-constitution` / `sdd-requirements` / `sdd-plan` / `sdd-tasks` / `sdd-validation` / `sdd-governance` (to fix findings), `task-implement` / `git-workflows` (to continue tasks), or `sdd-rotate-phase` (when all tasks and gates pass) |
| Hand-off condition | Report delivered cleanly; resolve all `❌ FAIL` findings before phase rotation or release tagging |

---

## References

| Document | Contents |
|----------|----------|
| [`references/cross-doc-validation.md`](references/cross-doc-validation.md) | deterministic phase resolution (`D-25`), `VR-*` rules, governance checks, traceability matrix, `<= 1,000`-line rule (`D-24`), `"✅ PAS[S]"` counting |
| [`references/commit-patterns.md`](references/commit-patterns.md) | Conventional Commit format, scopes, and examples (`--sync` mode) |
| [`references/status-commit-guide.md`](references/status-commit-guide.md) | Staging, commit message, push/defer, and upstream rules (`--sync` mode) |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Diagnostics and remediation for audit and `--sync` failure modes |
| [`templates/status-validation-report.md`](templates/status-validation-report.md) | Canonical read-only audit and progress report template |
| [`templates/status-report.md`](templates/status-report.md) | Checkpoint report template (`--sync` mode) |
| [`templates/status-commit-message.md`](templates/status-commit-message.md) | Annotated commit message template (`--sync` mode) |
