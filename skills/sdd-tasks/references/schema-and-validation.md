# Schema and Validation — `sdd-tasks`

Deterministic 3-step phase resolution, canonical `phase-file-examples/tasks.md` schema,
`VR-TASKS-*` validation rules, hard 1,000-line enforcement, and split-phase guidance.

---

## Contents

- [3-Step Phase Resolution](#3-step-phase-resolution)
- [Canonical `phase-file-examples/tasks.md` Schema](#canonical-phase-file-examplestasksmd-schema)
- [Validation Rules](#validation-rules)
- [Line-Count Ceiling Enforcement](#line-count-ceiling-enforcement)
- [Split-Phase Guidance](#split-phase-guidance)
- [Validation Report Format](#validation-report-format)

---

## 3-Step Phase Resolution

All phase-aware SDD skills resolve the target phase directory in strict priority order:

| Step | Rule | Outcome |
|------|------|---------|
| **1** | Explicit `--phase <NN>` argument, or task-ID prefix (`T<N>-XX` → zero-padded `phase-<NN>`) | Use `specs/phases/phase-<NN>/` directly. Verify directory exists for `Update`/`Validate`; verify `plan.md` exists for `Create / Populate`. |
| **2** | Scan `specs/phases/phase-*/tasks.md` (and `plan.md` if `tasks.md` is absent) for `Status: 🔵 Active` or `Status: 🔵 In Progress` | If **1** match → use it. If **> 1** matches → **halt** and ask the user via `ask_followup_question` which phase to target. |
| **3** | Legacy fallback: no active phase directory found | Check root `specs/tasks.md`. Read read-only and emit a migration hint recommending permanent `specs/phases/phase-<NN>/` directories. |

**Shell helper (read-only active-phase scan, bash):**

```bash
grep -rnE "^\*\*Status:\*\*.*(🔵 Active|🔵 In Progress)" specs/phases/phase-*/tasks.md 2>/dev/null || true
```

**PowerShell equivalent:**

```powershell
Select-String -Path "specs\phases\phase-*\tasks.md" -Pattern '^\*\*Status:\*\*.*(Active|In Progress)' -ErrorAction SilentlyContinue
```

> **Note:** Never guess the active phase when Step 2 returns multiple matches. Always pause
> and confirm with `ask_followup_question`.

---

## Canonical `phase-file-examples/tasks.md` Schema

Every Phase 32+ `specs/phases/phase-<NN>/tasks.md` follows this top-to-bottom layout:

1. **Title & Header Metadata**
   - `# Current Tasks — <Project Name>`
   - `**Phase:** <N> — <Phase Title>`
   - `**Version:** <prior> → <target>`
   - `**Target Release:** \`vX.Y.Z\``
   - `**Status:** 🔵 Active` (transitions to `🔒 Frozen` at phase close)
2. **Lifecycle Notice (blockquote)**
   - States permanent path `specs/phases/phase-<NN>/tasks.md`, freeze-in-place transition,
     hard limit `<= 1,000` lines (`wc -l <= 1000`), and prior frozen phases location.
3. **Phase Heading & `### Overview`**
   - Concise 2–4 sentence summary derived from `plan.md` Objectives.
   - `**Workstreams:**` bullet summary (`- **A — <Name>:** <count> tasks (\`T<N>-01\`–\`T<N>-XX\`)`).
4. **`### Task Index`**
   - Short tier-ordering rule note.
   - Markdown table: `| Task ID | Title | Workstream | Dependencies | Done |`.
   - Rows ordered strictly by dependency tier (Tier 0 first, ascending; ID tie-break).
   - `**Parallel opportunities:**` line.
   - `**Conventions for every task:**` concise bullet block (branch naming, baseline SHA,
     skill activation reminders, line limits, `date +%Y-%m-%d`, `**Task record:**` rule).
5. **Workstream-Grouped Task Blocks**
   - `## Workstream <Letter> — <Name>` headings matching the Overview and plan.
   - Each task block `### T<N>-XX — <Title>` contains in exact order:
     1. `- [ ] **Complete**` (or `- [x] **Complete**`)
     2. `**Objective:**` (single verb-first sentence)
     3. `**Expected changes:**` (bulleted paths annotated `(new file)` or `(modified)`)
     4. `**Dependencies:**` (`None` or comma-separated `T<N>-YY` IDs)
     5. `**Implementation Steps:**` (2–8 ordered imperative steps)
     6. `**Validation:**` (fenced `bash` block with `# Expected:` comments, or `# Manual:` for subjective gates)
     7. `**Gate:**` (single binary sentence referencing `EC-<NN>-*` if applicable)
     8. `**Task record:**` (required once marked `[x]`; dated `YYYY-MM-DD — <evidence>`)

---

## Validation Rules

| Rule ID | Severity | Check |
|---------|----------|-------|
| `VR-TASKS-01` | ❌ FAIL | File exists at `specs/phases/phase-<NN>/tasks.md` (zero-padded `<NN>`). |
| `VR-TASKS-02` | ❌ FAIL | Header metadata present: `Phase`, `Version`, `Target Release`, `Status` (`🔵 Active` or `🔒 Frozen`). |
| `VR-TASKS-03` | ❌ FAIL | Lifecycle notice cites permanent path, freeze-in-place transition, and `1,000` line limit. |
| `VR-TASKS-04` | ❌ FAIL | `### Overview` section and `**Workstreams:**` summary present. |
| `VR-TASKS-05` | ❌ FAIL | `### Task Index` table present with `Task ID`, `Title`, `Workstream`, `Dependencies`, `Done` columns. |
| `VR-TASKS-06` | ❌ FAIL | `**Conventions for every task:**` block present. |
| `VR-TASKS-07` | ❌ FAIL | Every task body contains required fields in order: checkbox (`- [ ]`/`- [x] **Complete**`), `Objective`, `Expected changes`, `Dependencies`, `Implementation Steps`, `Validation`, `Gate`. |
| `VR-TASKS-08` | ❌ FAIL | No stray `tasks.md` exists at repository root or outside `specs/phases/phase-<NN>/` (legacy read-only root `specs/tasks.md` emits `⚠️ WARN` if no Phase 32+ active dir exists). |
| `VR-TASKS-09` | ❌ FAIL | 1:1 parity between Task Index IDs and body task headings, with identical `[ ]`/`[x]` checkbox state for every task. |
| `VR-TASKS-10` | ❌ FAIL | Every task marked `[x]` includes a non-empty `**Task record:**` line directly below `**Gate:**`. |
| `VR-TASKS-11` | ❌ FAIL | Dependency graph is acyclic (leveled BFS visits 100% of tasks) and every referenced dependency ID exists in the phase (or cites a prior frozen phase ID explicitly). |
| `VR-TASKS-12` | ❌ FAIL | Task Index is strictly topologically ordered (no task depends on a task appearing in a lower row). |
| `VR-TASKS-13` | ❌ FAIL | **Line limit (Phase 32+):** `wc -l <= 1000`. Failing this blocks approval and hand-off. |
| `VR-TASKS-14` | ❌ FAIL | `Status` matches `specs/phases/phase-<NN>/plan.md` (`🔵 Active` ↔ `🔵 Active`; `🔒 Frozen` ↔ `🔒 Frozen`). |
| `VR-TASKS-A01` | ⚠️ WARN | Line count > 850 lines (approaching 1,000-line ceiling; tighten prose or consider splitting). |
| `VR-TASKS-A02` | ⚠️ WARN | Task `**Validation:**` block uses `# Manual:` without noting a subjective sign-off reason. |
| `VR-TASKS-A03` | ⚠️ WARN | Completed task's `**Task record:**` is missing an ISO `YYYY-MM-DD` date. |

---

## Line-Count Ceiling Enforcement

For **Phase 32 and all subsequent phases (`NN >= 32`)**, `specs/phases/phase-<NN>/tasks.md`
**must not exceed 1,000 lines** (`wc -l <= 1000`). Historical frozen phases (`phase-01`
through `phase-31`) are immutable and grandfathered.

**Check command (bash):**

```bash
LINES=$(wc -l < "specs/phases/phase-<NN>/tasks.md")
echo "tasks.md lines: ${LINES}"
test "${LINES}" -le 1000 && echo "PASS (<= 1000)" || echo "FAIL (> 1000)"
```

**PowerShell equivalent:**

```powershell
$lines = (Get-Content "specs\phases\phase-<NN>\tasks.md").Count
Write-Host "tasks.md lines: $lines"
if ($lines -le 1000) { "PASS (<= 1000)" } else { "FAIL (> 1000)" }
```

**Thresholds:**

| Line Count | Status | Action |
|------------|--------|--------|
| `<= 850` | ✅ PASS | Healthy budget; proceed normally. |
| `851–1000` | ⚠️ WARN | Valid but tight. Keep `**Task record:**` lines single-line so completion updates never push over 1,000. |
| `> 1000` | ❌ FAIL | **Hard stop.** Do not write or approve. Tighten or split the phase. |

---

## Split-Phase Guidance

When a drafted or growing `specs/phases/phase-<NN>/tasks.md` exceeds 1,000 lines:

1. **First check if tightening fits comfortably under 900 lines (leaving headroom for `**Task record:**` lines):**
   - Condense multi-line prose inside `Implementation Steps` into crisp single-sentence bullets.
   - Replace verbose multi-line shell commentary in `**Validation:**` with compact one-line checks and `# Expected:` summaries.
   - Consolidate redundant micro-tasks that touch the same directory and share the same gate.
   - Keep `**Task record:**` entries to one concise line per completed task.
   - Re-run `wc -l`. Never remove required task fields, validation blocks, or task records just to dodge the cap.
2. **If still `> 900–1,000` lines, split into two sequential phases:**
   - Pause and present a split proposal via `ask_followup_question` handing the plan split back to `sdd-plan`.
   - Partition workstreams along a **releasable seam** (e.g., Phase `<NN>`: core schema + implementation + unit validation; Phase `<NN+1>`: downstream integration, docs, and release cut).
   - Keep task IDs strictly scoped (`T<NN>-*` vs. `T<NN+1>-*`) with zero dangling cross-phase task references.
   - Verify **both** `plan.md` and `tasks.md` in each split phase satisfy `wc -l <= 1000`.

---

## Validation Report Format

```markdown
## SDD Tasks Validation Report
**Target Phase:** `specs/phases/phase-<NN>/tasks.md` (resolved via Step 1|2|3)
**Line Count:** `<N> / 1000`
**Tasks:** `<done> / <total>` complete | **Cycles:** `0`

| Rule ID | Check | Status | Notes |
|---------|-------|--------|-------|
| `VR-TASKS-01` | Permanent path exists | ✅ PASS | — |
| `VR-TASKS-11` | Acyclic dependency graph | ✅ PASS | All edges valid |
| `VR-TASKS-12` | Topological Task Index order | ✅ PASS | 0 forward references |
| `VR-TASKS-13` | Line count `<= 1000` | ✅ PASS | 640 / 1000 lines |

**Result:** `✅ PASS` (`0` fail, `0` warn)
```
