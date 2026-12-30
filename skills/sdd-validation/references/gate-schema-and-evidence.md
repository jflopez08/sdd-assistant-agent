# Gate Schema and Evidence — `sdd-validation`

Deterministic phase resolution (`D-25`), canonical `validation.md` schema,
`V<NN>-*` ↔ `EC-<NN>-*` ↔ `T<N>-*` mapping rules, Pre-tag vs. Release marking points,
`re-run` vs. `cited` evidence labelling, the bracket-form `"✅ PAS[S]"` grep convention,
Gate Coverage Summary synchronization, and `VR-VAL-*` validation rules.

---

## Contents

- [Deterministic Phase Resolution](#deterministic-phase-resolution)
- [Canonical `validation.md` Schema](#canonical-validationmd-schema)
- [Gate Mapping Rules](#gate-mapping-rules)
- [Two Marking Points (Pre-tag vs. Release)](#two-marking-points-pre-tag-vs-release)
- [Evidence Labelling (`re-run` vs. `cited`)](#evidence-labelling-re-run-vs-cited)
- [Bracket-Form Grep Convention (`"✅ PAS[S]"`)](#bracket-form-grep-convention--pass)
- [Gate Coverage Summary Synchronization](#gate-coverage-summary-synchronization)
- [Validation Rules](#validation-rules)
- [Validation Report Format](#validation-report-format)

---

## Deterministic Phase Resolution

All phase-aware SDD skills resolve the target phase directory in strict priority order:

| Step | Rule | Outcome |
|------|------|---------|
| **1** | Explicit `--phase <NN>`, gate ID (`V<NN>-XX`), or task-ID prefix (`T<N>-XX` → zero-padded `phase-<NN>`) | Use `specs/phases/phase-<NN>/` directly. Verify directory exists for `Update`/`Validate`; verify `plan.md` and `tasks.md` exist for `Create`. |
| **1.5** | Branch-name inference: inspect `git branch --show-current` against `^(feature/)?phase[-/]?0*([0-9]+)` | If Step 1 is omitted and the branch matches (e.g., `phase/33-*`, `feature/phase-33`, `phase-09-*`), zero-pad the captured number and resolve `specs/phases/phase-<NN>/` automatically before running Step 2. Disambiguates concurrent `Status: 🔵 Active` phase branches cleanly. |
| **2** | Scan `specs/phases/phase-*/validation.md` (or `plan.md` / `tasks.md` if `validation.md` does not yet exist) for `Status: 🔵 Active` or `Status: 🔵 In Progress` | If **1** match → use it. If **> 1** matches → **halt** and ask the user via `ask_followup_question` which phase to target. |
| **3** | Legacy fallback: no active phase directory found | Check root `specs/validation.md`. Read read-only and emit a migration hint recommending permanent `specs/phases/phase-<NN>/` directories. |

**Shell helper (read-only branch inference + active-phase scan, bash):**

```bash
# Step 1.5: branch-name inference
BRANCH=$(git branch --show-current 2>/dev/null || true)
if [[ "$BRANCH" =~ ^(feature/)?phase[-/]?0*([0-9]+) ]]; then
  printf 'specs/phases/phase-%02d/\n' "$((10#${BASH_REMATCH[2]}))"
fi

# Step 2: active-phase header scan
grep -rnE "^\*\*Status:\*\*.*(🔵 Active|🔵 In Progress)" specs/phases/phase-*/validation.md 2>/dev/null || true
```

**PowerShell equivalent:**

```powershell
# Step 1.5: branch-name inference
$branch = git branch --show-current 2>$null
if ($branch -match '^(feature/)?phase[-/]?0*([0-9]+)') {
  "specs/phases/phase-{0:D2}/" -f [int]$Matches[2]
}

# Step 2: active-phase header scan
Select-String -Path "specs\phases\phase-*\validation.md" -Pattern '^\*\*Status:\*\*.*(Active|In Progress)' -ErrorAction SilentlyContinue
```

> **Note:** Never guess the active phase when Step 2 returns multiple matches. Pause and
> confirm via `ask_followup_question`.

---

## Canonical `validation.md` Schema

Every non-frozen `specs/phases/phase-<NN>/validation.md` follows this top-to-bottom layout:

1. **Title & Header Metadata**
   - `# Validation — <Project Name>`
   - `**Phase:** <N> — <Phase Title>`
   - `**Status:** 🔵 Active — <P> of <T> gates passed (<X> pre-tag pending, <Y> release pending)`
     (at phase close, transitions in place to
     `**Status:** 🔒 Frozen — all <T> gates passed (<P_pre> pre-tag, <P_rel> release)`).
2. **Lifecycle Notice (blockquote)**
   - Declares the permanent path `specs/phases/phase-<NN>/validation.md`, the freeze-in-place
     transition (`🔵 Active` → `🔒 Frozen`), and links to prior frozen phase validation files.
3. **`## Introduction`**
   - Concise purpose statement and explicit note that `V<NN>-01` through `V<NN>-<T>` map to
     `EC-<NN>-*` exit criteria in `plan.md` (linked as `[specs/phases/phase-<NN>/plan.md](plan.md)`).
   - `**Baseline ref:**` full and short planning commit SHA, baseline `VERSION`, and planning
     date (from `date +%Y-%m-%d`).
   - `**Two marking points:**` bullets defining **Pre-tag gates** and **Release gates**.
   - `**Evidence labelling:**` defining **re-run** vs. **cited** and noting the bracket-form
     `"✅ PAS[S]"` grep convention.
4. **`## Phase <N> Gate Tables`**
   - `### Pre-tag Gates (V<NN>-01 to V<NN>-<PP>)`
   - `### Release Gates (V<NN>-<RR> to V<NN>-<TT>)`
   - Both tables share the exact 6-column schema:
     `| Gate | Description | Evidence command | Status | Owner | EC |`
   - Status values: `⬜ PENDING`, `🔵 IN PROGRESS`, `❌ FAIL`, or `✅ PASS (YYYY-MM-DD)`.
   - Escape literal regex pipes inside Markdown cells as `\|` so tables render cleanly.
5. **`## Evidence Section`**
   - Grouped under `### V<NN>-01 to V<NN>-<PP> — Pre-tag Gates` and
     `### V<NN>-<RR> to V<NN>-<TT> — Release Gates` (or per-gate subsections when verbose
     logs are required).
   - Every passing entry carries its label (`re-run` or `cited`), date, task ID (if cited),
     command/source, and concise verified output.
6. **`## Gate Coverage Summary`**
   - Workstream rollup table:
     `| Workstream | Gates | Stage | ✅ PASS | ⬜ PENDING |`
     (optionally add `❌ FAIL` if any gate is failing).
   - Final bold `**Total**` row summing every column exactly.

---

## Gate Mapping Rules

Traceability chain: **`EC-<NN>-*` (`plan.md`) ↔ `V<NN>-*` (`validation.md`) ↔ `T<N>-*` (`tasks.md`)**.

| Rule | Guidance |
|------|----------|
| **1:1 default mapping** | Create one `V<NN>-XX` row per `EC-<NN>-*` exit criterion. Split only when a single EC spans both a pre-tag check and a post-release check (or distinct automated tools). |
| **Sequential IDs** | Number gates continuously across Pre-tag and Release tables (`V32-01` .. `V32-17`). Zero-pad to at least two digits (`01`–`99`). Never reuse or renumber once referenced. |
| **`Owner` column** | List exact `T<N>-XX` task IDs from `tasks.md` that produce or verify the gate (e.g. `T32-03, T32-04`). Do not invent IDs. |
| **`EC` column** | List the exact `EC-<NN>-<Workstream><n>` identifier(s) from `plan.md` (e.g. `EC-32-B1`). |
| **`Description` column** | State the verifiable check concisely while preserving the exact 6-column `VR-VAL-05` schema (`Gate \| Description \| Evidence command \| Status \| Owner \| EC`). For issue traceability, include Pass-5-portable `#<N>` or a dynamically derived `[#<N>](https://github.com/<owner>/<repo>/issues/<N>)` link inside `Description` — never hardcode a source repository URL. |
| **`Evidence command` column** | Prefer concrete, runnable, read-only shell commands with expected output in parentheses (e.g. `` `./scripts/ci-validate-personas.sh` exits 0 with 16/16 pass ``). Use `Manual:` only for human-only approvals. |

### Append-Only Pre-Tag Gate Insertion

When adding a new Pre-tag gate to an active `specs/phases/phase-<NN>/validation.md` (e.g. after a mid-phase `Insert-Task` in `tasks.md`):

- **Append-only numbering:** Assign `V<NN>-<max+1>` (zero-padded, strictly above the highest existing `V<NN>-*` ID across both Pre-tag and Release tables).
- **No Release gate renumbering:** Leave existing Pre-tag and Release gate IDs unchanged so all cross-references stay valid; append the new `V<NN>-<max+1>` row to `### Pre-tag Gates` and update the table/evidence range headers accurately if non-contiguous.
- **Keep `VR-VAL-07` / `VR-VAL-13` in lockstep:** Ensure the governing `EC-<NN>-*` criterion maps cleanly (`VR-VAL-07`) and update the top `**Status:**` counter, `## Evidence Section` entry, and `## Gate Coverage Summary` workstream + `**Total**` rows in the same diff (`VR-VAL-13`).
- **Active-phase guard:** Insert only into `Status: 🔵 Active` phases (never `Status: 🔒 Frozen`), and keep all Pre-tag gates passing before tagging (`VR-VAL-11`).

---

## Two Marking Points (Pre-tag vs. Release)

| Aspect | Pre-tag Gates | Release Gates |
|--------|--------------|---------------|
| **When marked `✅ PASS`** | During the pre-release validation task (e.g. `T<N>-16`), **before** creating the release tag. | During the release closeout task (e.g. `T<N>-18`), **after** the release PR is merged, tag is pushed, and release is published. |
| **Typical checks** | Governance records, persona/skill validators, CI test/lint suites, installer dry runs, line-count (`<= 1,000`) & frozen-history audits, zero open `🔴` risks. | `VERSION` & synced `SKILL.md` versions, validated `CHANGELOG.md` & `RELEASE_NOTES.md`, live git tag & non-draft GitHub release, freeze-in-place `Status: 🔒 Frozen` headers, `notes.md`. |
| **Hard rule** | **Zero** Pre-tag gates may be pending or failing when creating the annotated git tag. | **Never** mark a Release gate `✅ PASS` based on a dry run or prior to actual publication. |

---

## Evidence Labelling (`re-run` vs. `cited`)

Every entry in `## Evidence Section` must declare exactly one label:

| Label | Definition | Required Details |
|-------|------------|------------------|
| **`re-run`** | The evidence command was executed during the current validation or closeout task. | Label `re-run`, ISO date (`date +%Y-%m-%d`), exact command executed, key stdout/counts, and exit code. |
| **`cited`** | The evidence was captured by an earlier completed task and is cited from that task's `**Task record:**` in `specs/phases/phase-<NN>/tasks.md`. | Label `cited`, source task ID (e.g. `T32-02`), date from that task record, summarized command, and verified result. |

**Combined example (compact bullet format):**

```markdown
- **V32-02 (cited, T32-02, 2026-12-23):** `./scripts/ci-validate-personas.sh` exited 0 (Parity PASS, Schema 16/16, Skill-group 16/16, 0 errors/warnings).
- **V32-12 (re-run, 2026-12-24):** `./scripts/ci-test.sh all && ./scripts/ci-lint.sh` exited 0 (zero failures).
```

> **Rule:** If a `cited` task record is missing, ambiguous, or lacks an exit code/output, do not
> fabricate it — re-run the read-only evidence command and label the entry **`re-run`**.

---

## Bracket-Form Grep Convention (`"✅ PAS[S]"`)

When a gate row's `Evidence command` column quotes a grep command checking for passing gates,
writing literal `"✅ PASS"` inside that row causes the row to **match itself** even while its
`Status` column still says `⬜ PENDING`.

**Fix:** Always write the regex character-class form `"✅ PAS[S]"` in grep commands stored
inside `validation.md` (and in scripts/docs checking it). The regex matches the exact string
`✅ PASS`, while the literal text `✅ PAS[S]` does **not** match itself.

**Bash examples (read-only):**

```bash
# Count passing gates across the entire phase
grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -c "✅ PAS[S]"

# Count pending/non-passing gates (expected: 0 before tagging for Pre-tag range)
grep -E "^\| V<NN>-(0[1-9]|1[0-4]) " specs/phases/phase-<NN>/validation.md | grep -vc "✅ PAS[S]"

# List exact rows that are not yet passing
grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -v "✅ PAS[S]"
```

**PowerShell equivalent:**

```powershell
Select-String -Path "specs\phases\phase-<NN>\validation.md" -Pattern "^\| V<NN>-" |
  Where-Object { $_.Line -notmatch "✅ PAS[S]" }
```

> **Important:** Note that `grep -c` exits with status `1` when the count is `0`; append `|| true`
> inside `set -euo pipefail` scripts when zero matches is an expected outcome.

---

## Gate Coverage Summary Synchronization

Whenever **any** gate changes status, update all three locations in the same diff:

1. **Gate table row** (`Status` cell: `⬜ PENDING` → `✅ PASS (YYYY-MM-DD)`).
2. **Top header `**Status:**` line:**
   - While active: `**Status:** 🔵 Active — <P> of <T> gates passed (<X> pre-tag pending, <Y> release pending)`
   - At closeout: `**Status:** 🔒 Frozen — all <T> gates passed (<P_pre> pre-tag, <P_rel> release)`
   - Arithmetic invariant: `<P> + <X> + <Y> = <T>` (when no gates are failing/in-progress).
3. **`## Gate Coverage Summary` table:**
   - Each workstream row lists exact gate IDs, `Stage` (`pre-tag` or `release`), `✅ PASS` count,
     and `⬜ PENDING` count.
   - `**Total**` row equals the sum of all workstream rows and matches `<T>`, `<P>`, and
     `<X> + <Y>`.

---

## Validation Rules

| Rule ID | Severity | Check |
|---------|----------|-------|
| `VR-VAL-01` | ❌ FAIL | File exists at permanent path `specs/phases/phase-<NN>/validation.md` (zero-padded `<NN>`). |
| `VR-VAL-02` | ❌ FAIL | Header metadata includes `Phase` and `Status` with accurate passed/pending gate counter. |
| `VR-VAL-03` | ❌ FAIL | Lifecycle notice cites permanent path, freeze-in-place transition, and prior phase validation links. |
| `VR-VAL-04` | ❌ FAIL | `## Introduction` includes Baseline ref, Two marking points, and Evidence labelling (`re-run` / `cited`). |
| `VR-VAL-05` | ❌ FAIL | Separate `Pre-tag Gates` and `Release Gates` tables exist with all 6 required columns (`Gate`, `Description`, `Evidence command`, `Status`, `Owner`, `EC`). |
| `VR-VAL-06` | ❌ FAIL | `## Evidence Section` and `## Gate Coverage Summary` (including `**Total**` row) are present. |
| `VR-VAL-07` | ❌ FAIL | Every `EC-<NN>-*` exit criterion in `specs/phases/phase-<NN>/plan.md` maps to at least one `V<NN>-*` gate. |
| `VR-VAL-08` | ❌ FAIL | Every `Owner` task ID (`T<N>-XX`) exists in `specs/phases/phase-<NN>/tasks.md`. |
| `VR-VAL-09` | ❌ FAIL | All `V<NN>-*` gate IDs are unique, zero-padded, and match the phase number `<NN>`. |
| `VR-VAL-10` | ❌ FAIL | Every `✅ PASS` gate row has a corresponding `## Evidence Section` entry labelled `re-run` or `cited` with a valid `YYYY-MM-DD` date. |
| `VR-VAL-11` | ❌ FAIL | No Release gate is `✅ PASS` while any Pre-tag gate remains pending or failing. |
| `VR-VAL-12` | ❌ FAIL | Embedded gate-counting grep commands use bracket form `"✅ PAS[S]"` (no self-matching `"✅ PASS"` literals in `Evidence command` cells). |
| `VR-VAL-13` | ❌ FAIL | Top `**Status:**` counter, gate table row counts, and `## Gate Coverage Summary` workstream + `**Total**` rows agree 100%. |
| `VR-VAL-14` | ❌ FAIL | File status (`🔵 Active` vs. `🔒 Frozen`) matches `plan.md` and `tasks.md`; no stray root `specs/validation.md` exists for phase-directory repos. |
| `VR-VAL-A01` | ⚠️ WARN | A `✅ PASS` gate's owning task in `tasks.md` is still unchecked `[ ]`. |
| `VR-VAL-A02` | ⚠️ WARN | An `Evidence command` uses `Manual:` without stating who signs off or what artifact proves completion. |
| `VR-VAL-A03` | ⚠️ WARN | A `cited` entry omits the source task ID or date from `tasks.md`. |

---

## Validation Report Format

```markdown
## SDD Validation Report
**Target:** `specs/phases/phase-<NN>/validation.md` (resolved via Step 1|2|3)
**Gates:** `<P> / <T>` passed (`<P_pre>/<T_pre>` pre-tag, `<P_rel>/<T_rel>` release)

| Rule ID | Check | Status | Notes |
|---------|-------|--------|-------|
| `VR-VAL-07` | Full `EC-<NN>-*` coverage | ✅ PASS | All `<N>` ECs mapped |
| `VR-VAL-10` | Labelled evidence (`re-run` / `cited`) | ✅ PASS | All PASS rows evidenced |
| `VR-VAL-12` | Bracket-form `"✅ PAS[S]"` greps | ✅ PASS | 0 self-match literals |
| `VR-VAL-13` | Header & Summary count parity | ✅ PASS | `<P>/<T>` matches everywhere |

**Result:** `✅ PASS` (`0` fail, `0` warn)
```
