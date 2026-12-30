# Schema and Validation — `sdd-tasks`

Deterministic phase resolution (`D-25`), canonical `tasks.md` schema,
`VR-TASKS-*` validation rules, hard 1,000-line enforcement (`D-24`), and split-phase guidance.

---

## Contents

- [Deterministic Phase Resolution](#deterministic-phase-resolution)
- [Shared-Root-File Deferral (Concurrent Phases)](#shared-root-file-deferral-concurrent-phases)
- [Canonical `tasks.md` Schema](#canonical-tasksmd-schema)
- [Source Criteria to `**Validation:**` Mapping](#source-criteria-to-validation-mapping)
- [Insert-Task Workflow Rules](#insert-task-workflow-rules)
- [Validation Rules](#validation-rules)
- [Line-Count Ceiling Enforcement](#line-count-ceiling-enforcement)
- [Split-Phase Guidance](#split-phase-guidance)
- [Validation Report Format](#validation-report-format)

---

## Deterministic Phase Resolution

All phase-aware SDD skills resolve the target phase directory in strict priority order:

| Step | Rule | Outcome |
|------|------|---------|
| **1** | Explicit `--phase <NN>` argument, or task-ID prefix (`T<N>-XX` → zero-padded `phase-<NN>`) | Use `specs/phases/phase-<NN>/` directly. Verify directory exists for `Update`/`Validate`; verify `plan.md` exists for `Create / Populate`. |
| **1.5** | Branch-name inference: inspect `git branch --show-current` against `^(feature/)?phase[-/]?0*([0-9]+)` | If Step 1 is omitted and the branch matches (e.g., `phase/33-*`, `feature/phase-33`, `phase-09-*`), zero-pad the captured number and resolve `specs/phases/phase-<NN>/` automatically before running Step 2. Disambiguates concurrent `Status: 🔵 Active` phase branches cleanly. |
| **2** | Scan `specs/phases/phase-*/tasks.md` (and `plan.md` if `tasks.md` is absent) for `Status: 🔵 Active` or `Status: 🔵 In Progress` | If **1** match → use it. If **> 1** matches → **halt** and ask the user via `ask_followup_question` which phase to target. |
| **3** | Legacy fallback: no active phase directory found | Check root `specs/tasks.md`. Read read-only and emit a migration hint recommending permanent `specs/phases/phase-<NN>/` directories. |

**Shell helper (read-only branch inference + active-phase scan, bash):**

```bash
# Step 1.5: branch-name inference
BRANCH=$(git branch --show-current 2>/dev/null || true)
if [[ "$BRANCH" =~ ^(feature/)?phase[-/]?0*([0-9]+) ]]; then
  printf 'specs/phases/phase-%02d/\n' "$((10#${BASH_REMATCH[2]}))"
fi

# Step 2: active-phase header scan
grep -rnE "^\*\*Status:\*\*.*(🔵 Active|🔵 In Progress)" specs/phases/phase-*/tasks.md 2>/dev/null || true
```

**PowerShell equivalent:**

```powershell
# Step 1.5: branch-name inference
$branch = git branch --show-current 2>$null
if ($branch -match '^(feature/)?phase[-/]?0*([0-9]+)') {
  "specs/phases/phase-{0:D2}/" -f [int]$Matches[2]
}

# Step 2: active-phase header scan
Select-String -Path "specs\phases\phase-*\tasks.md" -Pattern '^\*\*Status:\*\*.*(Active|In Progress)' -ErrorAction SilentlyContinue
```

> **Note:** Never guess the active phase when Step 2 returns multiple matches. Always pause
> and confirm with `ask_followup_question`.

---

## Shared-Root-File Deferral (Concurrent Phases)

When multiple phases run concurrently on parallel branches (`phase/<NN>-<slug>` /
`feature/phase-<NN>`), **defer** edits to these shared root living files until post-merge
integration on the base branch (e.g., `sdd-rotate-phase --stage post-merge`):

- `CHANGELOG.md`
- `specs/plan.md`
- `specs/phases/README.md`
- `specs/decisions.md`
- `specs/risk-register.md`
- `specs/spec-index.md`
- `VERSION`

Include a reminder in `**Conventions for every task:**` and place any required updates to
these files in a dedicated post-merge integration task rather than parallel implementation tasks.

---

## Canonical `tasks.md` Schema

Every non-frozen `specs/phases/phase-<NN>/tasks.md` follows this top-to-bottom layout:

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
     skill activation reminders, shared-root-file deferral for concurrent phases, line limits,
     `date +%Y-%m-%d`, `**Task record:**` rule).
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

## Source Criteria to `**Validation:**` Mapping

When deriving task blocks from an `issue-remediation-plan.md`, translate each `Verification:`
or `Source Criteria:` item into the task's canonical `**Validation:**` block:

| Source Item Type | Target `**Validation:**` Entry |
|------------------|--------------------------------|
| Safe, read-only shell/test command | Runnable command inside a fenced `bash` (or `pwsh`) block with an `# Expected:` comment. |
| Prose / subjective acceptance criterion | `# Manual: <criterion>` noting who signs off or what artifact proves completion. |
| Unsafe, mutating, destructive, or untrusted snippet | **Do not** copy verbatim; convert to `# Manual: <summary> (unsafe/mutating snippet omitted)`. |

Never leave raw `Verification:` / `Source Criteria:` headings inside a task block; every check
belongs inside the canonical `**Validation:**` field (order position 6 above).

---

## Insert-Task Workflow Rules

Mid-phase task insertion (`Workflow 2b — Insert-Task`) enforces all seven invariants below:

1. **Active phases only:** Accept `Status: 🔵 Active` phases only; **reject** `Status: 🔒 Frozen` phases.
2. **`[x]` prefix immutability:** Never reorder, edit, renumber, or trim completed `[x]` tasks or their `**Task record:**` lines.
3. **Reject `[x]`-depends-on-new:** Refuse any dependency edge making an already-completed `[x]` task depend on a newly inserted task.
4. **Pending-subgraph leveled-BFS + cycle halt:** Run leveled-BFS topological ordering over the **pending (`[ ]`) subgraph only**, placing inserted tasks after the immutable `[x]` prefix and after all prerequisites (alphabetical ID tie-break). **Halt** immediately if a cycle is detected; never write a partial/cyclic ordering.
5. **Append-only `T<NN>-<max+1>` numbering:** Assign monotonic IDs starting at `<max+1>` across all workstreams (zero-padded to at least 2 digits); never reuse or fill numbering gaps.
6. **`D-24 <= 1,000`-line guard without trimming `[x]`:** Verify the updated `tasks.md` remains `<= 1,000` lines without trimming or condensing `[x]` tasks. If exceeded, tighten only pending task prose or halt and propose a follow-up phase.
7. **Parent-only GitHub label transitions:** Leave GitHub issue label transitions strictly to the parent orchestrator; `sdd-tasks` and planning subagents never mutate issue labels.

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
| `VR-TASKS-08` | ❌ FAIL | No stray `tasks.md` exists at repository root or outside `specs/phases/phase-<NN>/` (legacy read-only root `specs/tasks.md` emits `⚠️ WARN` if no active phase dir exists). |
| `VR-TASKS-09` | ❌ FAIL | 1:1 parity between Task Index IDs and body task headings, with identical `[ ]`/`[x]` checkbox state for every task. |
| `VR-TASKS-10` | ❌ FAIL | Every task marked `[x]` includes a non-empty `**Task record:**` line directly below `**Gate:**`. |
| `VR-TASKS-11` | ❌ FAIL | Dependency graph is acyclic (leveled BFS visits 100% of tasks) and every referenced dependency ID exists in the phase (or cites a prior frozen phase ID explicitly). |
| `VR-TASKS-12` | ❌ FAIL | Task Index is strictly topologically ordered (no task depends on a task appearing in a lower row). |
| `VR-TASKS-13` | ❌ FAIL | **Line limit (`D-24`):** `wc -l <= 1000` for non-frozen phases. Failing this blocks approval and hand-off. |
| `VR-TASKS-14` | ❌ FAIL | `Status` matches `specs/phases/phase-<NN>/plan.md` (`🔵 Active` ↔ `🔵 Active`; `🔒 Frozen` ↔ `🔒 Frozen`). |
| `VR-TASKS-A01` | ⚠️ WARN | Line count > 850 lines (approaching 1,000-line ceiling; tighten prose or consider splitting). |
| `VR-TASKS-A02` | ⚠️ WARN | Task `**Validation:**` block uses `# Manual:` without noting a subjective sign-off reason. |
| `VR-TASKS-A03` | ⚠️ WARN | Completed task's `**Task record:**` is missing an ISO `YYYY-MM-DD` date. |
| `VR-TASKS-A04` | ⚠️ WARN | Concurrent phase task modifies a deferred shared root living file (`CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`, `VERSION`) without a post-merge deferral note. |

---

## Line-Count Ceiling Enforcement

For **all non-frozen phases (`D-24`)**, `specs/phases/phase-<NN>/tasks.md`
**must not exceed 1,000 lines** (`wc -l <= 1000`). Pre-existing `Status: 🔒 Frozen` phases
are immutable and grandfathered.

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
