# Cross-Document Validation & Audit Rules — `sdd-status`

Normative reference for `sdd-status` default read-only audits. Covers canonical layout,
deterministic phase resolution (`D-25`), structural `VR-*` rules, optional governance document
checks, placement policy, cross-document traceability, the mandatory `<= 1,000`-line ceiling,
and progress/gate counting conventions.

---

## Contents

- [Document Abbreviations & Canonical Layout](#document-abbreviations--canonical-layout)
- [Deterministic Phase Resolution](#deterministic-phase-resolution)
- [Core Document Structural Rules](#core-document-structural-rules)
- [Optional Governance Documents](#optional-governance-documents)
- [Placement Policy & Frozen Phase Snapshots](#placement-policy--frozen-phase-snapshots)
- [Cross-Document Traceability Matrix](#cross-document-traceability-matrix)
- [Phase Spec Line Ceiling (<= 1,000 Lines)](#phase-spec-line-ceiling--1000-lines)
- [Progress & Gate Counting Conventions](#progress--gate-counting-conventions)
- [Issue Drift Reconciliation (`--with-issues`)](#issue-drift-reconciliation---with-issues)
- [Rule Severity Legend](#rule-severity-legend)

---

## Document Abbreviations & Canonical Layout

| Abbreviation | Canonical Path | Lifecycle |
|--------------|----------------|-----------|
| `CONST` | `specs/constitution.md` | Living (repo-wide authority) |
| `REQ` | `specs/requirements.md` | Living (repo-wide) |
| `PLAN` | `specs/plan.md` | Living (roadmap, architecture, phase dependencies only) |
| `PPLAN` | `specs/phases/phase-<NN>/plan.md` | Permanent per phase (`🔵 Active` → `🔒 Frozen`) |
| `TASKS` | `specs/phases/phase-<NN>/tasks.md` | Permanent per phase (`🔵 Active` → `🔒 Frozen`) |
| `VAL` | `specs/phases/phase-<NN>/validation.md` | Permanent per phase (`🔵 Active` → `🔒 Frozen`) |
| `DEC` | `specs/decisions.md` | Optional governance (append-only ADRs) |
| `RSK` | `specs/risk-register.md` | Optional governance |
| `SPEC` | `specs/spec-index.md` | Optional governance |

---

## Deterministic Phase Resolution

Resolve the target `specs/phases/phase-<NN>/` directory in strict priority order:

1. **Explicit target:** `--phase <NN>`, task-ID prefix (`T<N>-XX`), or gate-ID prefix
   (`V<NN>-XX`) → zero-padded `specs/phases/phase-<NN>/`.
1.5. **Branch-name inference:** If Step 1 is not supplied, inspect `git branch --show-current`.
   If it matches `^(feature/)?phase[-/]?0*([0-9]+)` (e.g., `phase/33-*`, `feature/phase-33`,
   `phase-09-*`), zero-pad the captured number and resolve `specs/phases/phase-<NN>/`
   automatically before falling back to Step 2.
2. **Active status header scan:** Scan `specs/phases/phase-*/tasks.md` and
   `specs/phases/phase-*/plan.md` for `Status: 🔵 Active` or `Status: 🔵 In Progress`.
   - **1 match** → select that directory.
   - **> 1 matches** → **halt** and ask the user via `ask_followup_question` which phase to
     audit (Step 1 or Step 1.5 disambiguates concurrent `Status: 🔵 Active` phase branches cleanly).
3. **Legacy fallback:** If no active phase directory exists, check root `specs/tasks.md`
   (and root `specs/validation.md` if present). Audit strictly read-only and emit a `⚠️ WARN`
   migration hint recommending permanent `specs/phases/phase-<NN>/` directories.

Read-only helper snippet:

```bash
# Step 1.5: branch-name inference
BRANCH=$(git branch --show-current 2>/dev/null || true)
if [[ "$BRANCH" =~ ^(feature/)?phase[-/]?0*([0-9]+) ]]; then
  printf 'specs/phases/phase-%02d/\n' "$((10#${BASH_REMATCH[2]}))"
fi

# Step 2: find active phase directories (unique)
grep -lE "^\*\*Status:\*\*.*(🔵 Active|🔵 In Progress)" \
  specs/phases/phase-*/tasks.md specs/phases/phase-*/plan.md 2>/dev/null \
  | cut -d/ -f1-3 | sort -u
```

---

## Core Document Structural Rules

Rules without an `A` suffix are **required** (`❌ FAIL` if absent). Rules with an `A` suffix
are **advisory** (`⚠️ WARN` if absent). Heading checks use case-insensitive substring matching.

### `specs/constitution.md` (`VR-CONST-*`)

| Rule ID | Check | Requirement |
|---------|-------|-------------|
| `VR-CONST-05` | File present | Must exist; absence is `❌ FATAL` and halts downstream checks |
| `VR-CONST-06` | Placement | Must not appear outside `specs/` |
| `VR-CONST-01` | Coding standards | `## 1` or heading containing "Coding Standards" |
| `VR-CONST-02` | Architecture rules | `## 2` or heading containing "Architecture" (includes §2.6 phase layout & 1,000-line rule) |
| `VR-CONST-03` | Agent rules | `## 7` or heading containing "Agent Rules" |
| `VR-CONST-04` | Versioning | `## 8` or heading containing "Versioning" |
| `VR-CONST-07` | Forbidden patterns | Table or list of forbidden frontmatter patterns |
| `VR-CONST-08` | Required fields | Required-fields table for skill frontmatter |
| `VR-CONST-A01` | PR gates | Advisory: `## 6` / Pull Request Gates present |
| `VR-CONST-A02` | Phase layout | Advisory: §2.6 documents freeze-in-place and `<= 1,000`-line limit |

### `specs/requirements.md` (`VR-REQ-*`)

| Rule ID | Check | Requirement |
|---------|-------|-------------|
| `VR-REQ-04` | File present | `specs/requirements.md` exists |
| `VR-REQ-05` | Placement | Must not appear outside `specs/` |
| `VR-REQ-01` | Problem statement | `## Problem Statement` (or equivalent H1 + body) |
| `VR-REQ-02` | Goals | `## Goals` or `## Functional Goals` |
| `VR-REQ-03` | Users / Personas | `## Users`, `## Personas`, or `## Primary Users` |
| `VR-REQ-A01` | Non-goals | Advisory: `## Non-Goals` present |
| `VR-REQ-A02` | Success criteria | Advisory: `## Success Criteria` or `## Acceptance Criteria` present |

### `specs/plan.md` (`VR-PLAN-*`)

| Rule ID | Check | Requirement |
|---------|-------|-------------|
| `VR-PLAN-04` | File present | `specs/plan.md` exists |
| `VR-PLAN-05` | Placement | Must not appear outside `specs/` |
| `VR-PLAN-01` | Roadmap table | Markdown table with a `Phase` column |
| `VR-PLAN-03` | Architecture | `## Architecture` / `## Architecture Overview` or equivalent |
| `VR-PLAN-06` | Active status | Current phase row includes a status indicator (`🔵 Active`, `🔲 Planned`, `✅ Complete`) |
| `VR-PLAN-A01` | Phase dependencies | Advisory: Phase Dependencies section or cross-phase notes present |
| `VR-PLAN-A02` | Non-goals / constraints | Advisory: living doc contains no bloated per-task lists |

### `specs/phases/phase-<NN>/plan.md` (`VR-PPLAN-*`)

| Rule ID | Check | Requirement |
|---------|-------|-------------|
| `VR-PPLAN-01` | File present | Exists in resolved `specs/phases/phase-<NN>/` |
| `VR-PPLAN-02` | Status header | Contains `**Status:**` (`🔵 Active`, `🔵 In Progress`, or `🔒 Frozen`) |
| `VR-PPLAN-03` | Objectives & deliverables | Objectives and Deliverables sections/tables present |
| `VR-PPLAN-04` | Workstreams & deps | Workstreams and Dependencies sections present |
| `VR-PPLAN-05` | Exit criteria | At least one `EC-<NN>-*` exit criterion defined |
| `VR-PPLAN-06` | Line ceiling | `wc -l <= 1000` for non-frozen phases (`D-24`; pre-existing `Status: 🔒 Frozen` exempt) |
| `VR-PPLAN-A01` | Non-goals | Advisory: explicit Non-Goals section present |

### `specs/phases/phase-<NN>/tasks.md` (`VR-TASKS-*`)

| Rule ID | Check | Requirement |
|---------|-------|-------------|
| `VR-TASKS-07` | File present | Exists in resolved phase dir (or Step 3 legacy root `specs/tasks.md`) |
| `VR-TASKS-08` | Placement | Must not appear outside `specs/` |
| `VR-TASKS-01` | Task index | Markdown table containing `T\d+-\d+` task IDs and checkbox column |
| `VR-TASKS-02` | Task blocks | At least one `### T<N>-XX` task-block heading |
| `VR-TASKS-04` | Goal / Objective | Each task block contains `**Objective:**`, `**Goal:**`, or `**Files:**` |
| `VR-TASKS-05` | Verification | Each task block contains `**Validation:**` or `**Verification:**` |
| `VR-TASKS-06` | Dependencies | Each task block contains `**Dependencies:**` (may be `None`) |
| `VR-TASKS-09` | Checkbox state | Every Task Index row uses `[x]`, `[-]`, or `[ ]` |
| `VR-TASKS-10` | Completion lockstep | If all tasks are `[x]`, verify header/rotation readiness |
| `VR-TASKS-11` | Line ceiling | `wc -l <= 1000` for non-frozen phases (`D-24`; pre-existing `Status: 🔒 Frozen` exempt) |
| `VR-TASKS-A01` | Workstream & Gate | Advisory: Task Index includes `Workstream`/`Dependencies`; blocks include `**Gate:**` |
| `VR-TASKS-A02` | Task records | Advisory: completed `[x]` blocks carry a `**Task record:**` evidence line |

### `specs/phases/phase-<NN>/validation.md` (`VR-VAL-*`)

| Rule ID | Check | Requirement |
|---------|-------|-------------|
| `VR-VAL-05` | File present | Exists in resolved phase dir (or Step 3 legacy root `specs/validation.md`) |
| `VR-VAL-06` | Placement | Must not appear outside `specs/` |
| `VR-VAL-01` | Gates table | Gate section or Markdown table containing `V<NN>-*` gate IDs |
| `VR-VAL-02` | Status indicators | Every gate row shows explicit status (`✅ PASS`, `❌ FAIL`, `⏳ Pending`, `[x]`/`[ ]`) |
| `VR-VAL-03` | Task linkage | Each gate maps to owning `T<N>-*` task ID(s) |
| `VR-VAL-04` | Evidence / command | Each gate includes verification command/criteria; passed gates cite dated evidence (`re-run` or `cited`) |
| `VR-VAL-07` | Rotation readiness | All Pre-tag gates pass before tagging; all Release gates pass before closing phase |
| `VR-VAL-08` | Phase & summary | Header references target phase and counter matches table totals |
| `VR-VAL-A01` | Marking points | Advisory: Pre-tag and Release gates separated cleanly |
| `VR-VAL-A02` | Gate summary | Advisory: Gate Coverage Summary table present and synchronized |

---

## Optional Governance Documents

Checked **only** when present under `specs/`. Missing entries produce `⚠️ WARN`, never
`❌ FAIL`.

| Document | Checks | Severity |
|----------|--------|----------|
| `specs/decisions.md` | Decision table/headings with unique `DEC-*` or `ADR-*` IDs; append-only history | ⚠️ WARN |
| `specs/risk-register.md` | Risk table with `RSK-*` IDs, status emoji (`🔴`/`🟡`/`🟢`/`✅`), mitigating tasks & gates | ⚠️ WARN |
| `specs/spec-index.md` | Capability/spec table with unique `SPEC-*` IDs and valid status labels | ⚠️ WARN |

---

## Placement Policy & Frozen Phase Snapshots

Check that **none** of these filenames exist outside `specs/` (excluding `.git/` and
`phase-file-examples/`):

```bash
find . -maxdepth 3 \
  \( -name "constitution.md" -o -name "requirements.md" -o -name "plan.md" \
     -o -name "tasks.md" -o -name "validation.md" \) \
  -not -path "./specs/*" -not -path "./.git/*" -not -path "./phase-file-examples/*"
```

Any match is reported as `❌ PLACEMENT VIOLATION`.

For sibling directories under `specs/phases/phase-*/`:
- Frozen phases (`Status: 🔒 Frozen`) should contain `plan.md`, `tasks.md`, `validation.md`,
  and `notes.md`. Missing `notes.md` on a frozen phase is a `⚠️ WARN`.
- Active phases (`Status: 🔵 Active`) do **not** require `notes.md` until phase close
  (`sdd-rotate-phase`).

---

## Cross-Document Traceability Matrix

| Relationship | Exact Check | Failure Severity |
|--------------|-------------|------------------|
| `constitution.md` → all docs | Phase path follows §2.6 (`specs/phases/phase-<NN>/`) and line limits | `❌ FAIL` |
| `requirements.md` ↔ `phase-<NN>/plan.md` | Phase objectives align with project goals and non-goals | `⚠️ WARN` if vague |
| `specs/plan.md` ↔ `phase-<NN>/plan.md` | Root roadmap row status matches phase `Status:` header | `❌ FAIL` if contradicted |
| `phase-<NN>/plan.md` ↔ `phase-<NN>/tasks.md` | Every `EC-<NN>-*` referenced by at least one task `**Gate:**` | `❌ FAIL` if unmapped |
| `tasks.md` internal | Task Index rows map 1:1 to `### T<N>-XX` blocks with matching `[x]` state | `❌ FAIL` |
| `tasks.md` dependency order | No Task Index row depends on a task appearing below it | `❌ FAIL` |
| `phase-<NN>/plan.md` ↔ `validation.md` | Every `EC-<NN>-*` maps to at least one `V<NN>-*` gate | `❌ FAIL` if unmapped |
| `phase-<NN>/tasks.md` ↔ `validation.md` | Every `V<NN>-*` references valid `T<N>-*` ID(s); cited records exist | `❌ FAIL` if broken |
| `validation.md` internal lockstep | Top `**Status:**` counter = Gate Coverage Summary = counted gate rows | `❌ FAIL` |
| `risk-register.md` ↔ `tasks`/`validation` | `RSK-P<NN>-*` rows reference existing task IDs and gates | `⚠️ WARN` if stale |

---

## Phase Spec Line Ceiling (`<= 1,000` Lines)

Per permanent phase layout rules (`D-24`), for **all non-frozen phases**:

```bash
wc -l specs/phases/phase-<NN>/plan.md specs/phases/phase-<NN>/tasks.md
```

- `<= 1000` → `✅ PASS`.
- `> 1000` → `❌ FAIL` — halt readiness and recommend tightening prose or splitting the phase
  into two sequential phases via `sdd-plan` and `sdd-tasks`.
- **Exemption:** Pre-existing `Status: 🔒 Frozen` phases are immutable and grandfathered
  (`⏭️ Exempt`). Never edit frozen phase files to shorten them.

---

## Progress & Gate Counting Conventions

### Task Counts (Checkbox-Only)

Derive task counts strictly from the Task Index table checkboxes in the resolved `tasks.md`:
- `[x]` — complete
- `[-]` — in progress
- `[ ]` — pending

Never infer completion from prose, git log, or untracked edits.

### Gate Counts (Bracket-Form `"✅ PAS[S]"`)

Always use the bracket form `"✅ PAS[S]"` in grep commands so any gate row quoting its own
verification command never self-matches:

```bash
# Passed gates (replace <NN> with two-digit phase number)
grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -c "✅ PAS[S]"

# Pending or failing gates
grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -vc "✅ PAS[S]"
```

Report Pre-tag and Release counts separately when separated in `validation.md`.

---

## Issue Drift Reconciliation (`--with-issues`)

Opt-in **read-only** check executed **only** when `--with-issues` is explicitly passed; default
`/sdd-status` stays 100% local/offline and never calls `gh`. Under `sdd-assistant`, run this
read-only via `gh-workflows-runner` in parallel with `sdd-spec-validator`.

### Offline-Safe Fallback

Verify `gh` is installed and authenticated before querying GitHub. If `gh` is unavailable,
unauthenticated, or no active milestone is configured, record **`N/A — offline`** as a
non-fatal `⚠️ WARN` in the report and keep the local audit verdict unaffected.

### Canonical 3-Class Drift Rules

| Drift Class | Detection Condition | Severity | Reconciliation Action |
|-------------|---------------------|----------|-----------------------|
| `local-ahead` | Task is `[x]` (or commit exists locally), yet the linked GitHub issue is still `OPEN` or retains an active `status:*` / `in-progress` label | `⚠️ WARN` | After confirmation, close via `gh issue close` (citing merge SHA on non-default `--base`) and strip active labels; never close `Refs #<N>` issues prematurely |
| `remote-ahead` | Linked GitHub issue is `CLOSED`, yet local `tasks.md` still shows `- [ ]` / `[-]` or is missing `**Task record:**` | `⚠️ WARN` | Verify merged PR/commit evidence, then update `tasks.md` via `sdd-status --sync` or `sdd-tasks` after user confirmation |
| `unplanned-milestone` | Open GitHub issue assigned to the active milestone does not appear in local `tasks.md` | `⚠️ WARN` | Route to `Insert-Task` (via `gh-cli-workflows` Issue-to-Plan / `sdd-tasks`) after user confirmation |

### Paired Read-Only Checks (Bash / PowerShell)

```bash
# 1. Offline guard
if ! command -v gh >/dev/null 2>&1 || ! gh auth status >/dev/null 2>&1; then
  echo "Issue drift audit: N/A — offline"
  exit 0
fi

# 2. Extract linked issue numbers from active phase tasks.md
PHASE_TASKS="specs/phases/phase-<NN>/tasks.md"
LINKED=$(grep -oE '#[0-9]+' "$PHASE_TASKS" | tr -d '#' | sort -un)

# 3. Query milestone issues (omit --milestone if none is set)
MILESTONE="<milestone-title>"
gh issue list --state all --milestone "$MILESTONE" --limit 200 \
  --json number,state,title,labels,url \
  --jq '.[] | {number, state, active_labels: [.labels[].name | select(test("^(status:|in-progress)"))], title, url}'
```

```powershell
# 1. Offline guard
if (-not (Get-Command gh -ErrorAction SilentlyContinue) -or -not (gh auth status 2>$null)) {
  Write-Output "Issue drift audit: N/A — offline"
  return
}

# 2. Extract linked issue numbers from active phase tasks.md
$PhaseTasks = "specs/phases/phase-<NN>/tasks.md"
$Linked = Select-String -Path $PhaseTasks -Pattern '#(\d+)' -AllMatches |
  ForEach-Object { $_.Matches } | ForEach-Object { [int]$_.Groups[1].Value } | Sort-Object -Unique

# 3. Query milestone issues (omit --milestone if none is set)
$Milestone = "<milestone-title>"
gh issue list --state all --milestone $Milestone --limit 200 `
  --json number,state,title,labels,url | ConvertFrom-Json |
  ForEach-Object {
    [PSCustomObject]@{
      number = $_.number; state = $_.state; title = $_.title; url = $_.url
      active_labels = ($_.labels.name | Where-Object { $_ -match '^(status:|in-progress)' }) -join ','
    }
  }
```

Compare `$LINKED` / `$Linked` against the JSON output to classify each discrepancy into
`local-ahead`, `remote-ahead`, or `unplanned-milestone`. Never mutate issues, labels, or
`tasks.md` during the audit.

---

## Rule Severity Legend

| Symbol | Meaning |
|--------|---------|
| `✅ PASS` | Check satisfied; no action required |
| `⚠️ WARN` | Advisory issue or legacy fallback hint; does not block normal progress |
| `❌ FAIL` | Blocking violation (missing core doc/section, broken traceability, placement violation, line-limit breach on non-frozen phase) |
| `❌ FATAL` | Missing `specs/` root or `specs/constitution.md`; stops downstream checks |
| `⏭️ Exempt` | Rule not applicable (e.g., pre-existing `Status: 🔒 Frozen` line ceiling) |
