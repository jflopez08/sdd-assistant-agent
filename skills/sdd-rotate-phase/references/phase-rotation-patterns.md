# Phase Rotation Patterns

Reference for common scenarios encountered during freeze-in-place `sdd-rotate-phase` execution.

---

## Contents

- [1 — Clean Phase (All Tasks and Gates Complete)](#1--clean-phase-all-tasks-and-gates-complete)
- [2 — Phase with Incomplete Tasks](#2--phase-with-incomplete-tasks)
- [3 — Version Tag at Rotation](#3--version-tag-at-rotation)
- [4 — Multi-Workstream Phase](#4--multi-workstream-phase)
- [5 — Phase Without a Git Tag](#5--phase-without-a-git-tag)
- [6 — First Phase (`phase-01` → `phase-02`)](#6--first-phase-phase-01--phase-02)
- [7 — Risk Register Items at Rotation](#7--risk-register-items-at-rotation)
- [8 — Legacy Root-Layout Repository](#8--legacy-root-layout-repository)
- [9 — Two-Stage Closeout (`--stage phase-branch` / `--stage post-merge`)](#9--two-stage-closeout---stage-phase-branch----stage-post-merge)

---

## 1 — Clean Phase (All Tasks and Gates Complete)

**Condition:** Every task in `specs/phases/phase-<NN>/tasks.md` is `[x]`; every gate in
`specs/phases/phase-<NN>/validation.md` matches `"✅ PAS[S]"`; for active and new phases (frozen legacy phases exempt; `D-24`), `plan.md` and
`tasks.md` are both `<= 1,000` lines; exit criteria `EC-<NN>-*` are met; zero `🔴 Open` risks
block closeout.

**Steps:**

1. Confirm readiness via `sdd-status` and present the rotation summary via
   `ask_followup_question`.
2. Flip `Status: 🔵 Active` (or `🔵 In Progress`) to `Status: 🔒 Frozen` in place across
   `specs/phases/phase-<NN>/{plan,tasks,validation}.md`. Do **not** move or wipe any file.
3. Run `date +%Y-%m-%d` and write 7-section `specs/phases/phase-<NN>/notes.md` using
   [`../templates/phase-notes.md`](../templates/phase-notes.md).
4. Update living docs: `specs/plan.md` roadmap row (`✅ Complete`) and `specs/phases/README.md`
   (`CHANGELOG.md` is owned solely by `release-prepare`).
5. Optionally scaffold `specs/phases/phase-<NN+1>/` and commit inline after explicit user
   approval.

---

## 2 — Phase with Incomplete Tasks

**Condition:** One or more tasks in `specs/phases/phase-<NN>/tasks.md` remain `[ ]` or `[-]`.

**Decision tree:**

| Scenario | Recommended action |
|----------|--------------------|
| Task can be finished now | Halt rotation; finish via `task-implement` and mark `[x]` before re-running |
| Task was explicitly descoped | Record the rationale in `specs/decisions.md` and `notes.md` §5/§7; keep the honest checkbox state in frozen `tasks.md` |
| Task is blocked by an external dependency | Document the blocker and carryover plan in `notes.md` §7 |
| Task is partially done and safe to split | Keep `[-]` in frozen `tasks.md` with a progress note and plan follow-up work via `sdd-tasks` in `phase-<NN+1>` |

**Procedure:**

1. Halt before mutating any file and list every incomplete task ID and title.
2. Call `ask_followup_question` to confirm intent (finish now vs. descope/carryover).
3. If the user approves closing with carryovers, record them verbatim in
   `specs/phases/phase-<NN>/notes.md` under `## 7. Carryover and Next Steps`.
4. Never rewrite incomplete tasks as `[x]` to force a clean close.

---

## 3 — Version Tag at Rotation

**Condition:** `specs/plan.md` specifies a release version for this phase (e.g. `v1.26.0`).

**Preferred order:**

1. Close all pre-tag gates and confirm `VERSION` matches the target release.
2. Prepare release notes with `release-prepare`.
3. Open and rebase-merge the release PR, then tag and publish via `release-publish` and
   `gh-cli-workflows` (only after explicit user confirmation).
4. Mark post-release gates `✅ PASS` in `specs/phases/phase-<NN>/validation.md`.
5. Run `sdd-rotate-phase` to flip `plan.md`, `tasks.md`, and `validation.md` to
   `Status: 🔒 Frozen`, record the tag/commit in `notes.md`, and update living docs.

If tagging manually during a combined closeout commit (only with user approval):

```bash
git tag -a v<version> -m "Phase <NN> complete — v<version>"
git push origin v<version>
```

---

## 4 — Multi-Workstream Phase

**Condition:** `specs/phases/phase-<NN>/tasks.md` groups tasks across multiple workstreams
(e.g. Workstream A, B, C).

**Key considerations:**

- All workstreams must reach `[x]` before rotation unless explicitly descoped or carried over.
- Populate `## 2. Workstream Deliverables Summary` in `specs/phases/phase-<NN>/notes.md` as a
  Markdown table summarizing every workstream's deliverables, status, and task range:

```markdown
## 2. Workstream Deliverables Summary

| Workstream | Scope & Key Deliverables | Status |
|------------|--------------------------|--------|
| **A: <Name>** | <Key deliverables and metrics> | Complete (T<NN>-01–T<NN>-03) |
| **B: <Name>** | <Key deliverables and metrics> | Complete (T<NN>-04–T<NN>-07) |
```

---

## 5 — Phase Without a Git Tag

**Condition:** Internal iteration phase that does not publish a semver tag.

**Steps:**

1. Skip `release-prepare`, `release-publish`, and `git tag`.
2. Flip `specs/phases/phase-<NN>/{plan,tasks,validation}.md` to `Status: 🔒 Frozen`.
3. In `notes.md` header `Status at Snapshot`, write `Complete — Internal (no release tag)`.
4. Commit inline after approval: `chore(sdd): freeze phase-<NN> in place and write notes`.

---

## 6 — First Phase (`phase-01` → `phase-02`)

**Condition:** Closing the first phase of a new SDD project. `specs/phases/README.md` may not
exist yet.

**Extra setup:**

1. Ensure `specs/phases/phase-01/{plan,tasks,validation}.md` are frozen in place.
2. Create `specs/phases/README.md` with the Phase History table and Frozen Snapshots section:

```markdown
# Phase History

## Phase History

| Phase | Title | Status | Version | Snapshot |
|-------|-------|--------|---------|----------|
| Phase 1 | <Title> | ✅ Complete | <version or —> | `specs/phases/phase-01/` |

## Frozen Snapshots

### Phase 1 — <Title>

- **Snapshot:** `specs/phases/phase-01/`
- **Closed:** YYYY-MM-DD
- **Version:** <version or —>
- **Files:** `plan.md`, `tasks.md`, `validation.md`, `notes.md`
```

---

## 7 — Risk Register Items at Rotation

**Condition:** `specs/risk-register.md` contains `🔴 Open` risks linked to Phase `<NN>`.

**Procedure:**

1. Surface every `🔴 Open` risk in the Step 2 readiness check and Step 3 confirmation prompt.
2. If mitigated during Phase `<NN>`, update its row in `specs/risk-register.md` to
   `🟢 Mitigated` with the verifying gate/task link (or consult `sdd-governance`).
3. Summarize both mitigated and carried-over risks in `notes.md` under `## 6. Risks`.
4. Do not silently rotate past an unresolved `🔴 Open` risk without explicit user approval.

---

## 8 — Legacy Root-Layout Repository

**Condition:** Resolution Step 3 detects root `specs/tasks.md` / `specs/validation.md` with no
active `specs/phases/phase-<NN>/` directory.

**Procedure:**

1. **Do not** copy-and-wipe root files or trim root `specs/plan.md`.
2. Halt and explain via `ask_followup_question` that this repository uses the pre-Phase-32
   root layout.
3. Offer the user:
   - Migrate to permanent `specs/phases/phase-<NN>/` paths first (recommended), or
   - Abort rotation until layout migration is approved and completed.

---

## 9 — Two-Stage Closeout (`--stage phase-branch` / `--stage post-merge`)

**Condition:** Parallel or branch-per-phase execution (`DEC-P33-02`, `DEC-P33-03`) where editing
shared root living files on a phase PR would cause merge conflicts with other open phases.

**Branch-name inference (Step 1.5):** When `--phase <NN>` is omitted, inspect
`git branch --show-current`. If it matches `^(feature/)?phase[-/]?0*([0-9]+)`, zero-pad the
captured number and resolve `specs/phases/phase-<NN>/` automatically before falling back to
active-header scanning.

**Stage 1 — Pre-PR on `phase/<NN>-*` (`--stage phase-branch`):**

1. Run readiness checks (Step 2: all tasks `[x]`, zero pending `"✅ PAS[S]"` gates, `<= 1,000`
   lines for active and new phases; frozen legacy phases exempt).
2. Flip `specs/phases/phase-<NN>/{plan,tasks,validation}.md` in place to `Status: 🔒 Frozen`.
3. Write 7-section `specs/phases/phase-<NN>/notes.md` using `date +%Y-%m-%d`.
4. Touch **zero** shared root files: do not edit `specs/plan.md`, `specs/phases/README.md`,
   `specs/spec-index.md`, `specs/risk-register.md`, `specs/decisions.md`, or `VERSION`
   (`CHANGELOG.md` is owned solely by `release-prepare`).
5. Commit only `specs/phases/phase-<NN>/` and open/merge the phase PR via `task-merge` /
   `git-workflows`.

**Stage 2 — Post-merge on `<base-branch>` (`--stage post-merge`):**

1. Verify the current branch is `<base-branch>` (not a phase branch) and that
   `specs/phases/phase-<NN>/{plan,tasks,validation}.md` already read `Status: 🔒 Frozen` with a
   non-empty 7-section `specs/phases/phase-<NN>/notes.md`. Halt if any check fails.
2. Update shared living documents (`specs/plan.md` roadmap row, `specs/phases/README.md`,
   and applicable `specs/spec-index.md` / `specs/risk-register.md`) without modifying the
   already-frozen phase artifacts (`CHANGELOG.md` is owned solely by `release-prepare`).
3. Optionally pass `--scaffold-next` to create `specs/phases/phase-<NN+1>/` headers only.
4. Commit only the updated living docs (and optional scaffold) as
   `chore(sdd): post-merge closeout for phase-<NN>`.

**Default (`--stage full`):** Single-branch workflows omit `--stage` and execute Stages 1 and
2 in a single pass with no behavior change.
