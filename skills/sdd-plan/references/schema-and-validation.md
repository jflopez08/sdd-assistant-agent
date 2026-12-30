# Schema and Validation — `sdd-plan`

Deterministic phase resolution (`D-25`), structural validation rules for root `specs/plan.md`
and permanent `specs/phases/phase-<NN>/plan.md`, hard 1,000-line enforcement (`D-24`), and split-phase
guidance.

---

## Contents

- [Deterministic Phase Resolution](#deterministic-phase-resolution)
- [Concurrent Phase Ownership Guidance](#concurrent-phase-ownership-guidance)
- [Validation Rules](#validation-rules)
- [Line-Count Ceiling Enforcement](#line-count-ceiling-enforcement)
- [Split-Phase Guidance](#split-phase-guidance)
- [Validation Report Format](#validation-report-format)

---

## Deterministic Phase Resolution

All phase-aware SDD skills resolve the target phase directory in strict priority order (`D-25`):

| Step | Rule | Outcome |
|------|------|---------|
| **1** | Explicit `--phase <NN>` argument, or task-ID prefix (`T<N>-XX` → zero-padded `phase-<NN>`) | Use `specs/phases/phase-<NN>/` directly. Verify directory exists for `Update`/`Validate`; for `Plan-Next-Phase` confirm it does not already exist unless updating. |
| **1.5** | Branch-name inference: inspect `git branch --show-current` against `^(feature/)?phase[-/]?0*([0-9]+)` | If Step 1 is omitted and the branch matches (e.g., `phase/33-*`, `feature/phase-33`, `phase-09-*`), zero-pad the captured number and resolve `specs/phases/phase-<NN>/` automatically before running Step 2. Disambiguates concurrent `Status: 🔵 Active` phase branches cleanly. |
| **2** | Scan `specs/phases/phase-*/plan.md` (and `tasks.md` if present) for `Status: 🔵 Active` or `Status: 🔵 In Progress` | If **1** match → use it. If **> 1** matches → **halt** and ask the user via `ask_followup_question` which phase to target. |
| **3** | Legacy fallback: no active phase directory found | Check root `specs/plan.md` for inline `## Phase N` sections (or root `specs/tasks.md`). Read read-only and emit a migration hint recommending permanent `specs/phases/phase-<NN>/` directories. |

**Shell helper (read-only branch inference + active-phase scan, bash):**

```bash
# Step 1.5: branch-name inference
BRANCH=$(git branch --show-current 2>/dev/null || true)
if [[ "$BRANCH" =~ ^(feature/)?phase[-/]?0*([0-9]+) ]]; then
  printf 'specs/phases/phase-%02d/\n' "$((10#${BASH_REMATCH[2]}))"
fi

# Step 2: active-phase header scan
grep -rnE "^\*\*Status:\*\*.*(🔵 Active|🔵 In Progress)" specs/phases/phase-*/plan.md 2>/dev/null || true
```

**PowerShell equivalent:**

```powershell
# Step 1.5: branch-name inference
$branch = git branch --show-current 2>$null
if ($branch -match '^(feature/)?phase[-/]?0*([0-9]+)') {
  "specs/phases/phase-{0:D2}/" -f [int]$Matches[2]
}

# Step 2: active-phase header scan
Select-String -Path "specs\phases\phase-*\plan.md" -Pattern '^\*\*Status:\*\*.*(Active|In Progress)' -ErrorAction SilentlyContinue
```

> **Note:** Never guess the active phase when Step 2 returns multiple matches. Always pause
> and confirm with `ask_followup_question`.

---

## Concurrent Phase Ownership Guidance

When two or more phases are planned or executed concurrently on separate phase branches
(`phase/<NN>-<slug>` / `feature/phase-<NN>`):

1. **Assign disjoint file/module ownership:** Partition directories and files cleanly so each
   phase owns a non-overlapping surface area. Document owned paths explicitly under
   `### Workstreams` and note boundaries in `### Dependencies`.
2. **Extract shared prerequisites early:** Land cross-cutting prerequisites (shared schemas,
   base interfaces, central rule files, or shared CLI helpers) on the base branch **before**
   diverging parallel phase branches so neither branch re-implements or edits them concurrently.
3. **Defer shared root living files:** Schedule edits to `CHANGELOG.md`, `specs/plan.md`,
   `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`,
   `specs/spec-index.md`, and `VERSION` for post-merge integration (or `sdd-rotate-phase
   --stage post-merge`) rather than concurrent phase branches.
4. **Cross-check before branching:** Compare `### Deliverables` tables across concurrent active
   phase plans. If two phases touch the same file, sequence one behind the other or extract the
   shared edit into a prerequisite commit first.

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
| `VR-PLAN-A01` | ⚠️ WARN | Active phase row links to `phases/phase-<NN>/plan.md`. |
| `VR-PLAN-A02` | ⚠️ WARN | Root `specs/plan.md` avoids embedding full phase deliverable/workstream bodies. |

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
| `VR-PPLAN-12` | ❌ FAIL | **Line limit (`D-24`):** `wc -l <= 1000` for non-frozen phases. Failing this blocks approval and hand-off. |
| `VR-PPLAN-13` | ❌ FAIL | `Status` matches root `specs/plan.md` (`🔵 Active` ↔ `🔵 In Progress`; `🔒 Frozen` ↔ `✅ Complete`). |
| `VR-PPLAN-A01` | ⚠️ WARN | Line count > 850 lines (approaching 1,000-line ceiling; tighten prose or consider splitting). |
| `VR-PPLAN-A02` | ⚠️ WARN | `Planned On` date is valid ISO `YYYY-MM-DD` and matches repo history. |
| `VR-PPLAN-A03` | ⚠️ WARN | Concurrent active phase plans lack explicit disjoint file/module ownership boundaries or overlap on mutable files. |

---

## Line-Count Ceiling Enforcement

For **all non-frozen phases (`D-24`)**, `specs/phases/phase-<NN>/plan.md`
**must not exceed 1,000 lines** (`wc -l <= 1000`). Pre-existing `Status: 🔒 Frozen` phases
are immutable and grandfathered from this check.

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

### Pre-Creation Line-Budget Formula

Estimate expected file size **before** authoring `plan.md` or `tasks.md` so oversized phases
are split early rather than after drafting:

- **`tasks.md` estimate:** `90 + 30 * N_tasks` (where `N_tasks` is the planned task count)
- **`plan.md` estimate:** `110 + 6 * N_deliverables` (where `N_deliverables` is the Deliverables row count)

| Estimated Lines | Decision | Action |
|-----------------|----------|--------|
| `<= 850` | ✅ PASS | Healthy budget; proceed to draft. |
| `851–1,000` | ⚠️ WARN | Tighten prose/tables before authoring. |
| `> 1,000` | ❌ SPLIT | Halt and propose a sequential two-phase split before authoring. |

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
