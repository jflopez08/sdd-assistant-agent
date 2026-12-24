# Schema and Validation — `sdd-plan`

Deterministic 3-step phase resolution, structural validation rules for root `specs/plan.md`
and permanent `specs/phases/phase-<NN>/plan.md`, hard 1,000-line enforcement, and split-phase
guidance.

---

## Contents

- [3-Step Phase Resolution](#3-step-phase-resolution)
- [Validation Rules](#validation-rules)
- [Line-Count Ceiling Enforcement](#line-count-ceiling-enforcement)
- [Split-Phase Guidance](#split-phase-guidance)
- [Validation Report Format](#validation-report-format)

---

## 3-Step Phase Resolution

All phase-aware SDD skills resolve the target phase directory in strict priority order
(`specs/constitution.md` §2.6):

| Step | Rule | Outcome |
|------|------|---------|
| **1** | Explicit `--phase <NN>` argument, or task-ID prefix (`T<N>-XX` → zero-padded `phase-<NN>`) | Use `specs/phases/phase-<NN>/` directly. Verify directory exists for `Update`/`Validate`; for `Plan-Next-Phase` confirm it does not already exist unless updating. |
| **2** | Scan `specs/phases/phase-*/plan.md` (and `tasks.md` if present) for `Status: 🔵 Active` or `Status: 🔵 In Progress` | If **1** match → use it. If **> 1** matches → **halt** and ask the user via `ask_followup_question` which phase to target. |
| **3** | Legacy fallback: no active phase directory found | Check root `specs/plan.md` for inline `## Phase N` sections (or root `specs/tasks.md`). Read read-only and emit a migration hint recommending permanent `specs/phases/phase-<NN>/` directories. |

**Shell helper (read-only active-phase scan, bash):**

```bash
grep -rnE "^\*\*Status:\*\*.*(🔵 Active|🔵 In Progress)" specs/phases/phase-*/plan.md 2>/dev/null || true
```

**PowerShell equivalent:**

```powershell
Select-String -Path "specs\phases\phase-*\plan.md" -Pattern '^\*\*Status:\*\*.*(Active|In Progress)' -ErrorAction SilentlyContinue
```

> **Note:** Never guess the active phase when Step 2 returns multiple matches. Always pause
> and confirm with `ask_followup_question`.

---

## Validation Rules

### Root Living Roadmap (`specs/plan.md`) — `VR-PLAN-*`

| Rule ID | Severity | Check |
|---------|----------|-------|
| `VR-PLAN-01` | ❌ FAIL | `specs/plan.md` exists inside `specs/`. |
| `VR-PLAN-02` | ❌ FAIL | Roadmap Overview table exists with `Phase`, `Title`, `Status`, `Version Range` columns. |
| `VR-PLAN-03` | ❌ FAIL | `### Phase Dependencies` section exists. |
| `VR-PLAN-04` | ❌ FAIL | `## Architecture Overview` (or equivalent) section exists. |
| `VR-PLAN-05` | ❌ FAIL | No stray `plan.md` exists outside `specs/` and `specs/phases/phase-<NN>/`. |
| `VR-PLAN-06` | ❌ FAIL | Active/in-progress row in Roadmap Overview has a valid status indicator (`📋 Planned`, `🔵 In Progress`, `✅ Complete`, `⏸ Paused`). |
| `VR-PLAN-A01` | ⚠️ WARN | Active phase row (Phase 32+) links to `phases/phase-<NN>/plan.md`. |
| `VR-PLAN-A02` | ⚠️ WARN | Root `specs/plan.md` avoids embedding full Phase 32+ deliverable/workstream bodies. |

### Permanent Phase Plan (`specs/phases/phase-<NN>/plan.md`) — `VR-PPLAN-*`

| Rule ID | Severity | Check |
|---------|----------|-------|
| `VR-PPLAN-01` | ❌ FAIL | File exists at `specs/phases/phase-<NN>/plan.md` (zero-padded `<NN>`). |
| `VR-PPLAN-02` | ❌ FAIL | Header metadata present: `Project`, `Phase`, `Status` (`🔵 Active` or `🔒 Frozen`), `Target Release`, `Planned On`, `Baseline`. |
| `VR-PPLAN-03` | ❌ FAIL | Lifecycle notice cites permanent path, freeze-in-place status transition, and `1,000` line limit. |
| `VR-PPLAN-04` | ❌ FAIL | `### Objectives` present with numbered outcome-oriented goals. |
| `VR-PPLAN-05` | ❌ FAIL | `### Deliverables` Markdown table present (`Deliverable \| Workstream \| Task \| Work Type`). |
| `VR-PPLAN-06` | ❌ FAIL | `### Workstreams` present with at least one `#### Workstream <Letter>` subsection. |
| `VR-PPLAN-07` | ❌ FAIL | `### Non-Goals` present (excludes frozen phases and explicit out-of-scope items). |
| `VR-PPLAN-08` | ❌ FAIL | `### Specs and Phase-Notes Update Tracker` table present. |
| `VR-PPLAN-09` | ❌ FAIL | `### Dependencies` present (predecessor phase/tag + inter-workstream order). |
| `VR-PPLAN-10` | ❌ FAIL | `### Exit Criteria` present with checkbox items using unique `EC-<NN>-*` IDs. |
| `VR-PPLAN-11` | ❌ FAIL | `### Maintainer Decisions Resolved (Planning)` table present. |
| `VR-PPLAN-12` | ❌ FAIL | **Line limit (Phase 32+):** `wc -l <= 1000`. Failing this blocks approval and hand-off. |
| `VR-PPLAN-13` | ❌ FAIL | `Status` matches root `specs/plan.md` (`🔵 Active` ↔ `🔵 In Progress`; `🔒 Frozen` ↔ `✅ Complete`). |
| `VR-PPLAN-A01` | ⚠️ WARN | Line count > 850 lines (approaching 1,000-line ceiling; tighten prose or consider splitting). |
| `VR-PPLAN-A02` | ⚠️ WARN | `Planned On` date is valid ISO `YYYY-MM-DD` and matches repo history. |

---

## Line-Count Ceiling Enforcement

For **Phase 32 and all subsequent phases (`NN >= 32`)**, `specs/phases/phase-<NN>/plan.md`
**must not exceed 1,000 lines** (`wc -l <= 1000`). Historical frozen phases (`phase-01`
through `phase-31`) are immutable and grandfathered from this check.

**Check command (bash):**

```bash
LINES=$(wc -l < "specs/phases/phase-<NN>/plan.md")
echo "plan.md lines: ${LINES}"
test "${LINES}" -le 1000 && echo "PASS (<= 1000)" || echo "FAIL (> 1000)"
```

**PowerShell equivalent:**

```powershell
$lines = (Get-Content "specs\phases\phase-<NN>\plan.md").Count
Write-Host "plan.md lines: $lines"
if ($lines -le 1000) { "PASS (<= 1000)" } else { "FAIL (> 1000)" }
```

**Thresholds:**

| Line Count | Status | Action |
|------------|--------|--------|
| `<= 850` | ✅ PASS | Healthy budget; proceed normally. |
| `851–1000` | ⚠️ WARN | Valid but tight. Tighten prose/tables before drafting `tasks.md`. |
| `> 1000` | ❌ FAIL | **Hard stop.** Do not write or approve. Tighten or split the phase. |

---

## Split-Phase Guidance

When a drafted `specs/phases/phase-<NN>/plan.md` exceeds 1,000 lines (or its projected
`tasks.md` would clearly exceed 1,000 lines):

1. **First try tightening (only if slightly over, e.g. 1,001–1,100 lines):**
   - Replace narrative paragraphs with concise table rows or single-line bullets.
   - Move deep architectural rationale or lengthy options analysis into `specs/decisions.md`
     and link to the `DEC-P<NN>-*` ID from the plan.
   - Re-run `wc -l`. Never strip required sections or `EC-<NN>-*` criteria to dodge the cap.
2. **If still `> 1,000` lines, split into two sequential phases:**
   - Partition workstreams cleanly along a **releasable seam** (e.g., Phase `<NN>`: schema +
     core implementation + unit checks; Phase `<NN+1>`: migrations, downstream integrations,
     docs, and full release cut — or two independent MINOR releases).
   - Assign sequential target releases (e.g., `v1.27.0` and `v1.28.0`) and confirm via
     `ask_followup_question`.
   - Record Phase `<NN+1>`'s dependency on Phase `<NN>` in root `specs/plan.md` Roadmap
     Overview and `### Phase Dependencies`.
   - Keep `EC-<NN>-*` criteria in Phase `<NN>` and `EC-<NN+1>-*` criteria in Phase `<NN+1>`
     with zero dangling cross-phase task references.
   - Verify **both** `plan.md` files satisfy `wc -l <= 1000` before handing off to
     `sdd-tasks`.

---

## Validation Report Format

```markdown
## SDD Plan Validation Report
**Root Roadmap:** `specs/plan.md`
**Target Phase:** `specs/phases/phase-<NN>/plan.md` (resolved via Step 1|2|3)
**Line Count:** `<N> / 1000`

| Rule ID | Check | Status | Notes |
|---------|-------|--------|-------|
| `VR-PLAN-01` | Root roadmap exists | ✅ PASS | — |
| `VR-PPLAN-12` | Line count `<= 1000` | ✅ PASS | 162 / 1000 lines |

**Result:** `✅ PASS` (`0` fail, `0` warn)
```
