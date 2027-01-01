---
name: sdd-rotate-phase
description: Freeze a completed SDD phase in place under specs/phases/phase-XX/, generate its 7-section retrospective notes.md, update living roadmap and history records, and optionally scaffold the next phase directory. Use this skill whenever an SDD phase is finishing and you need to close it, mark specs/phases/phase-XX/ artifacts frozen without moving files or trimming root plan.md, write notes.md, or prepare phase NN+1. Also trigger for "/sdd-rotate-phase", "complete the current phase", "freeze phase XX", "rotate phase", or "close phase and prepare phase N+1".
metadata:
  author: "Product Excellence Office"
  version: "1.39.0"
  display_name: Rotate Phase (SDD)
  short_description: Freezes a completed SDD phase in place under specs/phases/phase-XX/, writes 7-section notes.md, updates living records, and optionally scaffolds phase NN+1.
  iconName: renew
  example_prompts:
    - "/sdd-rotate-phase"
    - "/sdd-rotate-phase --phase 32"
    - "/sdd-rotate-phase --phase 33 --stage phase-branch"
    - "Freeze the current phase in place and write notes.md"
    - "Run post-merge closeout for phase 33"
  argument-hint: "[--phase <NN>] [--stage <full|phase-branch|post-merge>] [--scaffold-next]"
  user-invocable: true
  disable-model-invocation: false
---

# Rotate Phase (SDD)

Close a completed spec-driven development (SDD) phase by **freezing its permanent
`specs/phases/phase-<NN>/` artifacts in place** via status metadata (`Status: 🔵 Active` →
`Status: 🔒 Frozen`), generating a 7-section retrospective `specs/phases/phase-<NN>/notes.md`,
updating living roadmap/history records (`CHANGELOG.md` is owned solely by `release-prepare`),
and optionally scaffolding `specs/phases/phase-<NN+1>/`.

**Permanent-path invariant (permanent phase layout, `D-24`):** Phase artifacts are never moved,
copied, wiped, or trimmed out of root `specs/plan.md`. Never create root `specs/tasks.md` or
`specs/validation.md` stubs for the next phase.

**Supporting files:**

- [`references/phase-rotation-patterns.md`](references/phase-rotation-patterns.md) — clean
  freeze, incomplete tasks, version tags, multi-workstream notes, no-tag phases, first phase,
  legacy root layout, and open risks.
- [`references/rotation-checklist.md`](references/rotation-checklist.md) — step-by-step
  freeze-in-place checklist, living-doc invariants, and post-rotation verification commands.
- [`references/troubleshooting.md`](references/troubleshooting.md) — diagnostics for already
  frozen phases, incomplete tasks, pending gates, line-limit breaches, and stale statuses.
- [`templates/phase-notes.md`](templates/phase-notes.md) — canonical 7-section `notes.md`
  template.
- [`templates/rotation-commit-message.md`](templates/rotation-commit-message.md) —
  Conventional Commits template for freeze-in-place rotation commits.

---

## Position in the Workflow

| Aspect | Description |
|--------|-------------|
| Stage | Phase Closeout — freezes `specs/phases/phase-<NN>/` in place and records retrospective notes |
| Runs after | `task-merge`, `sdd-status`, and (when releasing) `release-publish` |
| Runs before | `sdd-plan`, `sdd-tasks`, and `sdd-validation` (for `phase-<NN+1>`) |
| Inputs expected | Completed `specs/phases/phase-<NN>/{plan,tasks,validation}.md`, living `specs/plan.md`, and clean `sdd-status` readiness audit |

---

## Operating Assumptions

- Commands run from the repository root containing `specs/`.
- Phase artifacts live permanently under `specs/phases/phase-<NN>/` (zero-padded two-digit
  phase number, e.g., `phase-32/`).
- Living root documents (`specs/constitution.md`, `specs/requirements.md`, `specs/plan.md`,
  `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`) are never wiped or
  rotated; only targeted status/row updates are made.
- Pre-existing `Status: 🔒 Frozen` phases are immutable and grandfathered from the
  `<= 1,000`-line ceiling (`D-24`).
- In standalone mode, all rotation steps execute inline in the active context; under
  `sdd-assistant`, `sdd-snapshot-agent` performs file edits only and the parent owns git
  operations.
- **When delegated to `sdd-snapshot-agent` (headless):** Use caller-supplied `phase` (or
  `branch` for Step 1.5 inference on `phase/*` branches; explicit `phase` is mandatory for
  `post-merge` / `chore/phase-<NN>-closeout` per `D-25`), `stage`, `date` (from
  `date +%Y-%m-%d` / `Get-Date -Format yyyy-MM-dd`), `scaffold_next`, and rotation approval;
  skip Step 3 `ask_followup_question` prompt and all shell/git commands (Step 7.2 is
  **parent-only**). Return missing inputs or readiness blockers as blocking warnings.
- Never guess dates, commit SHAs, tag hashes, task counts, gate counts, or line counts; run
  `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) before writing any dated record.

---

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| Freeze artifacts **in place** by flipping `Status: 🔵 Active` (or `🔵 In Progress`) to `Status: 🔒 Frozen` inside `specs/phases/phase-<NN>/{plan,tasks,validation}.md`. | Do not move or copy phase files, clear or wipe `specs/tasks.md` / `specs/validation.md`, or trim completed sections out of root `specs/plan.md`. |
| Run the `sdd-status` readiness check first (all tasks `[x]`, all gates `"✅ PAS[S]"`, non-frozen `plan.md`/`tasks.md` `<= 1,000` lines per `D-24`) and halt if blockers exist. | Do not rotate past unchecked tasks, failing/pending gates, or `> 1,000`-line non-frozen phase specs without explicit user resolution. |
| Guard against re-freezing in `full` / `phase-branch`: halt immediately if `specs/phases/phase-<NN>/` is already `Status: 🔒 Frozen` or `notes.md` already exists. In `post-merge`, invert this check: halt if the phase is **not** yet `Status: 🔒 Frozen` or `notes.md` is missing/empty. | Do not overwrite an existing frozen phase or clobber `notes.md`, and do not run `post-merge` before `phase-branch` completes. |
| In `--stage phase-branch`, touch **zero** shared root files (`specs/plan.md`, `specs/phases/README.md`, `specs/spec-index.md`, `specs/risk-register.md`, `specs/decisions.md`, `VERSION`). | Do not edit shared living docs on a pre-PR phase branch. |
| Always use the bracket form **`"✅ PAS[S]"`** in automated gate-counting `grep`/`Select-String` checks against `validation.md` so self-quoting gate rows never skew totals. | Do not use plain `"✅ PASS"` in automated gate-counting grep commands. |
| Write all SDD artifacts inside `specs/` (never at project root); only git operations occur outside `specs/`. `CHANGELOG.md` is owned solely by `release-prepare`. | Do not create `phases/phase-<NN>/`, `tasks.md`, `validation.md`, or `notes.md` at the repo root, and do not write `CHANGELOG.md`. |

---

## Closeout Modes (`--stage`)

Default: **`--stage full`**. Pass `--stage` explicitly for conflict-free branch-per-phase closeout:

| Stage | Where to run | Phase-local artifacts (`plan`, `tasks`, `validation`, `notes.md`) | Shared root files (`specs/plan.md`, `specs/phases/README.md`, `specs/spec-index.md`, `specs/risk-register.md`, `specs/decisions.md`, `VERSION`) | Optional `phase-<NN+1>/` scaffold |
|-------|--------------|-------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------|
| `phase-branch` | On `phase/<NN>-*` before opening the phase PR | Runs readiness checks, flips `Status: 🔒 Frozen`, writes 7-section `notes.md` | **Untouched (strictly zero edits)** | Not run |
| `post-merge` | On `chore/phase-<NN>-closeout` cut from `<base-branch>` per `S-25` / `C-01` (or `<base-branch>` only with explicit `C-01` approval) after the phase PR lands | Read-only precondition: must already be `Status: 🔒 Frozen` with non-empty `notes.md` | Updates roadmap row, `phases/README.md`, and applicable `spec-index.md` / `risk-register.md` | Allowed (`--scaffold-next`) |
| `full` *(default)* | Linear single-branch workflow | Runs readiness checks, flips `Status: 🔒 Frozen`, writes 7-section `notes.md` | Updates living docs in the same pass | Allowed (`--scaffold-next`) |

---

## Deterministic Phase Resolution

Resolve the target `specs/phases/phase-<NN>/` directory in strict priority order:

1. **Explicit target:** Use `--phase <NN>` (or a phase number passed by the user, e.g., `32` →
   `specs/phases/phase-32/`), or derive zero-padded `<NN>` from a task-ID/gate-ID prefix
   (`T<N>-XX` / `V<NN>-XX`).
1.5. **Branch-name inference:** If Step 1 (`--phase <NN>`) is not supplied, inspect
   `git branch --show-current`. If it matches `^(feature/)?phase[-/]?0*([0-9]+)` (e.g.,
   `feature/phase-33`, `phase-33-multi-branch`, or `phase-09-core`), zero-pad the captured
   number and resolve `specs/phases/phase-<NN>/` automatically before falling back to Step 2.
   Per `D-25` Step 1, non-phase `S-25` branches (`chore/phase-<NN>-closeout`) and `post-merge` already-frozen phases do not match Step 1.5 and therefore require explicit `--phase <NN>`.
2. **Active status header scan:** Scan `specs/phases/phase-*/tasks.md` and
   `specs/phases/phase-*/plan.md` for `Status: 🔵 Active` or `Status: 🔵 In Progress`.
   - Exactly **1** match → select that phase directory.
   - **> 1** matches → **halt** and ask the user via `ask_followup_question` which phase to
     close (Step 1 or Step 1.5 disambiguates concurrent active phase branches cleanly).
3. **Legacy fallback:** When no active phase directory exists, check root `specs/tasks.md`
   (and root `specs/validation.md`). **Do not** silently copy-and-wipe legacy root files;
   surface a migration notice and ask the user via `ask_followup_question` how to proceed.

Compute the next phase number as `NN+1`, zero-padded to two digits (e.g., `32` → `33`).

---

## Workflow (Freeze-in-Place Rotation)

### Step 1 — Resolve Target Phase & Stage

1. Confirm `specs/` exists at the repository root and parse `--stage <full|phase-branch|post-merge>`
   (default: `full`). Reject any unknown `--stage` value before reading further.
2. Resolve `specs/phases/phase-<NN>/` using **Deterministic Phase Resolution** above
   (record which step resolved it: `Step 1`, `Step 1.5`, `Step 2`, or `Step 3`).
3. Confirm `specs/phases/phase-<NN>/{plan,tasks,validation}.md` exist.
4. Check frozen state / `notes.md` according to `--stage`:
   - **`full` or `phase-branch`:** If the phase is already `Status: 🔒 Frozen` or `notes.md`
     already exists, **stop immediately** and ask via `ask_followup_question` (inspect vs.
     abort vs. run `--stage post-merge`).
   - **`post-merge`:** Verify all three artifacts already read `Status: 🔒 Frozen` and
     `specs/phases/phase-<NN>/notes.md` exists and is non-empty (`test -s`; PowerShell: `(Get-Item <file>).Length -gt 0`). If not, **stop
     immediately** and instruct the user via `ask_followup_question` to complete
     `--stage phase-branch` (or merge the phase PR) first.

### Step 2 — Run `sdd-status` Readiness Check (`full` & `phase-branch` only)

In **`post-merge`**, skip task/line-limit authoring checks (the phase is already frozen and
merged); instead confirm `specs/phases/phase-<NN>/notes.md` has all 7 required headings and
verify the current branch is `chore/phase-<NN>-closeout` cut from `<base-branch>` per `S-25` /
`C-01` (or `<base-branch>` only with explicit `C-01` approval — not a `phase/<NN>-*` branch).

In **`full`** and **`phase-branch`**, run the read-only `sdd-status` checks against
`specs/phases/phase-<NN>/` before proposing any mutation:

1. **Tasks complete:** Confirm every Task Index row and task block in
   `specs/phases/phase-<NN>/tasks.md` is `[x]` (no `[ ]` or `[-]`).
   - If incomplete tasks remain, list every ID/title and follow the decision tree in
     [`references/phase-rotation-patterns.md`](references/phase-rotation-patterns.md#2--phase-with-incomplete-tasks).
2. **Gates passing:** Count pending gates using the bracket-form regex (`grep` / PowerShell `Select-String`):
   ```bash
   grep -E "^\| V<NN>-" specs/phases/phase-<NN>/validation.md | grep -vc "✅ PAS[S]"
   ```
   ```powershell
   (Select-String -Path specs/phases/phase-<NN>/validation.md -Pattern '^\| V<NN>-' | Where-Object { $_.Line -notmatch '✅ PAS[S]' }).Count
   ```
   Expected: `0`. List every pending/failing gate ID by name if non-zero.
3. **Line-count cap (`D-24`):** For non-frozen phases, verify both phase specs stay within
   1,000 lines (`wc -l` / PowerShell `Measure-Object -Line`):
   ```bash
   wc -l specs/phases/phase-<NN>/plan.md specs/phases/phase-<NN>/tasks.md
   ```
   ```powershell
   'plan.md','tasks.md' | ForEach-Object { (Get-Content "specs/phases/phase-<NN>/$_" | Measure-Object -Line).Lines }
   ```
   Expected: both `<= 1000`. Pre-existing `Status: 🔒 Frozen` phases are exempt.
4. **Exit criteria & living risks:** Verify `EC-<NN>-*` criteria in
   `specs/phases/phase-<NN>/plan.md` are satisfied and inspect `specs/risk-register.md` (if
   present) for any `🔴 Open` risks linked to this phase.
5. **Version / tag alignment (if releasing):** If `specs/plan.md` assigns a release version to
   Phase `<NN>`, verify `VERSION` and the published git tag/release match (or confirm whether
   this phase has no tag).
6. **Issue & milestone closeout audit (optional, when GitHub issues are linked):** Run the
   read-only `CLOSED` / lingering-label audit and confirmation-gated milestone closeout
   checklist in
   [`references/rotation-checklist.md#1b--issue-closure--milestone-closeout-audit`](references/rotation-checklist.md#1b--issue-closure--milestone-closeout-audit)
   — executed strictly by the **parent or `gh-workflows-runner`** (never `sdd-snapshot-agent`,
   preserving its no-`execute` contract); record `N/A — offline` if `gh` is unavailable.

If **any** readiness blocker fails (`incomplete tasks`, `pending gates > 0`, `> 1,000` lines,
or unresolved `🔴 Open` risks), **halt before writing any file**, list each blocker clearly,
and ask the user via `ask_followup_question` whether to fix blockers first (recommended) or
record explicit descopes/carryovers.

### Step 3 — Gate Irreversible Rotation with `ask_followup_question`

Before mutating any file, present a concise rotation plan summary:

- Target phase directory (`specs/phases/phase-<NN>/`), resolved step (`Step 1` / `1.5` / `2`), and `--stage` (`full` | `phase-branch` | `post-merge`)
- Task count (`X/X [x]`), gate count (`Y/Y` passing), and `plan.md`/`tasks.md` line counts (or frozen + `notes.md` verification for `post-merge`)
- Exact files to update (`full`: Steps 4–6; `phase-branch`: Steps 4–5 **only, zero shared root files**; `post-merge`: Step 6 **only, frozen artifacts untouched**)
- Whether to also scaffold `specs/phases/phase-<NN+1>/` (`full` / `post-merge` only; optional)
- Whether to commit/tag/push after file updates (optional; gated separately if desired)

Call `ask_followup_question` for explicit confirmation before executing Steps 4–7.

### Step 4 — Freeze Phase Artifacts in Place (`full` & `phase-branch` only)

*(Skip in `--stage post-merge`; artifacts are already frozen.)*

Update the status metadata **in place** across all three phase artifacts (do **not** move,
copy, rename, delete, or rewrite their bodies):

1. `specs/phases/phase-<NN>/plan.md` — change `Status: 🔵 Active` (or `🔵 In Progress`) to
   `Status: 🔒 Frozen` (update any `**Status:**` header line only).
2. `specs/phases/phase-<NN>/tasks.md` — change `Status: 🔵 Active` (or `🔵 In Progress`) to
   `Status: 🔒 Frozen`.
3. `specs/phases/phase-<NN>/validation.md` — change active status to `Status: 🔒 Frozen`
   (preserving the final gate count and all `✅ PASS` / evidence rows intact).

Do **not** touch `specs/constitution.md`, `specs/requirements.md`, or historical phases.
Do **not** wipe or create root `specs/tasks.md` or `specs/validation.md`.
Do **not** trim completed sections out of root `specs/plan.md`.

### Step 5 — Write 7-Section `specs/phases/phase-<NN>/notes.md` (`full` & `phase-branch` only)

*(Skip in `--stage post-merge`; verify existing `notes.md` is non-empty with all 7 headings.)*

1. Run `date +%Y-%m-%d` (PowerShell: `Get-Date -Format yyyy-MM-dd`) — or use the
   caller-supplied `date` when delegated to `sdd-snapshot-agent` — to capture the exact
   snapshot date.
2. Author `specs/phases/phase-<NN>/notes.md` using
   [`templates/phase-notes.md`](templates/phase-notes.md) (exact 7-section format):
   - Header metadata: `Phase`, `Snapshot Date`, `Status at Snapshot`, `Governing Decisions`
   - `## 1. Executive Summary`
   - `## 2. Workstream Deliverables Summary` (plus optional `**Resolved Issues:**` line when GitHub issues are tracked)
   - `## 3. Key Technical Achievements`
   - `## 4. Lessons Learned`
   - `## 5. Deviations from Initial Plan`
   - `## 6. Risks`
   - `## 7. Carryover and Next Steps` (optional: promote deferred items to GitHub issues via confirmation-gated `gh-cli-workflows` *Reverse SDD-to-GitHub Promotion*)
3. Replace **all** template placeholders and remove HTML comments. Write `None.` explicitly
   where a section has no entries rather than omitting any of the 7 headings.

### Step 6 — Update Living Documents (`full` & `post-merge` only)

*(**Skip completely in `--stage phase-branch`** — touch zero shared root files: `specs/plan.md`, `specs/phases/README.md`, `specs/spec-index.md`, `specs/risk-register.md`, `specs/decisions.md`, `VERSION`.)*

1. **`specs/plan.md`** — update only the Phase `<NN>` row in the Roadmap Overview table from
   `🔵 In Progress` / `🔵 Active` to `✅ Complete` (with its link to
   `phases/phase-<NN>/plan.md` intact). Do **not** trim architecture, dependencies, or other
   roadmap rows.
2. **`specs/phases/README.md`** (create if absent) — add Phase `<NN>` to the Phase History
   table and add a Frozen Snapshots entry citing `specs/phases/phase-<NN>/`, close date,
   version (if any), and files (`plan.md`, `tasks.md`, `validation.md`, `notes.md`).
3. **`CHANGELOG.md` (not modified here):** `CHANGELOG.md` is owned solely by
   `release-prepare`; do not write phase-completion entries during rotation.
4. **Optional governance updates (only when applicable):**
   - `specs/spec-index.md` — promote capabilities delivered in Phase `<NN>` to `Implemented`.
   - `specs/risk-register.md` — ensure mitigated `RSK-P<NN>-*` rows read `🟢 Mitigated` and
     note any remaining risks in `notes.md` §6.

### Step 7 — Optional Scaffold for `specs/phases/phase-<NN+1>/` & Git Commit

1. **Optional next-phase scaffold (`full` & `post-merge` only):** Only if the user selected
   `--scaffold-next` or approved scaffolding in Step 3 (skipped in `--stage phase-branch`):
   - Create `specs/phases/phase-<NN+1>/` with lightweight placeholder headers (marked
     `Status: 🔲 Planned` / ready for authoring — **no** fabricated tasks or gates) for
     `plan.md`, `tasks.md`, and `validation.md`.
   - Do **not** create root `specs/tasks.md` or `specs/validation.md`.
   - Recommend running `sdd-plan`, then `sdd-tasks`, then `sdd-validation` to populate them
     within the `<= 1,000`-line limit.
2. **Git operations (standalone/parent-only — only after explicit `ask_followup_question` approval):**
   - Under `sdd-assistant`, Step 7.2 is **parent-only**: the parent commits, pushes, and opens
     the PR via `git-workflows` behind `GATE-COMMIT` / `GATE-PUSH` / `GATE-PR` / `GATE-MERGE` (`sdd-snapshot-agent` skips all git
     commands).
   - In standalone mode, run git commands inline using
     [`templates/rotation-commit-message.md`](templates/rotation-commit-message.md).
   - Stage only the explicit changed paths for the active `--stage`:
     - `phase-branch`: `specs/phases/phase-<NN>/` only (zero shared root files).
     - `post-merge`: updated living docs (`specs/plan.md`, `specs/phases/README.md`,
       applicable `specs/spec-index.md` / `specs/risk-register.md`, and
       `specs/phases/phase-<NN+1>/` if scaffolded).
     - `full`: both sets of paths above.
   - Commit with `chore(sdd): freeze phase-<NN> in place and write notes` (or
     `chore(sdd): post-merge closeout for phase-<NN>` for `--stage post-merge`).
   - If releasing a tag, coordinate with `release-publish` and `gh-cli-workflows` (never tag before
     gates pass). For branch/PR strategy, consult `git-workflows`.
   - Never force-push.

---

## Report Summary

```text
✅ Phase <NN> closeout complete (--stage <full|phase-branch|post-merge>)

Phase directory:   specs/phases/phase-<NN>/ (no files moved)
Resolved via:      Step <1 | 1.5 | 2 | 3>
Status flipped:    plan.md, tasks.md, validation.md → Status: 🔒 Frozen (or verified in post-merge)
Notes written:     specs/phases/phase-<NN>/notes.md (7 sections, YYYY-MM-DD | verified in post-merge)
Living docs:       <updated list | untouched (--stage phase-branch)>
Next phase:        specs/phases/phase-<NN+1>/ (scaffolded | not scaffolded)

Next steps:
  - (--stage phase-branch) Open/merge the phase PR, then run /sdd-rotate-phase --phase <NN> --stage post-merge on chore/phase-<NN>-closeout (cut from <base-branch> per S-25 / C-01)
  - (--stage post-merge / full) Run sdd-plan → sdd-tasks → sdd-validation for phase-<NN+1> (<= 1,000 lines) and sdd-status to verify
```

---

## Hand-off

| Aspect | Description |
|--------|-------------|
| Produces | `phase-branch`: in-place frozen `specs/phases/phase-<NN>/{plan,tasks,validation}.md` + 7-section `notes.md` (zero root edits). `post-merge`: updated living docs (`specs/plan.md`, `specs/phases/README.md`, optional `spec-index.md`/`risk-register.md`) + optional `phase-<NN+1>/` scaffold (`CHANGELOG.md` is owned solely by `release-prepare`). `full`: both in one pass. |
| Next skill | After `phase-branch`: `task-merge` / `git-workflows` PR merge, then `sdd-rotate-phase --stage post-merge`. After `post-merge` / `full`: `sdd-plan` → `sdd-tasks` → `sdd-validation` (and `sdd-status` to verify); `release-publish` / `gh-cli-workflows` when a release tag is involved |
| Hand-off condition | Selected `--stage` outputs match the Closeout Modes table, 7-section `notes.md` is complete with verified date, and zero stale root stubs were created |

---

## References

| Document | Contents |
|----------|----------|
| [`references/phase-rotation-patterns.md`](references/phase-rotation-patterns.md) | Clean freeze, incomplete tasks, version tags, multi-workstream notes, no-tag phases, first phase, legacy root layout, and open risks |
| [`references/rotation-checklist.md`](references/rotation-checklist.md) | Step-by-step freeze-in-place checklist, living-doc invariants, and verification commands |
| [`references/troubleshooting.md`](references/troubleshooting.md) | Diagnostics for already-frozen phases, incomplete tasks, pending gates, line-limit violations, and stale roadmap rows |
| [`templates/phase-notes.md`](templates/phase-notes.md) | Canonical 7-section `notes.md` template |
| [`templates/rotation-commit-message.md`](templates/rotation-commit-message.md) | Conventional Commits template for freeze-in-place rotation commits |
