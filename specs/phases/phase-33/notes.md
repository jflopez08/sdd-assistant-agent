# Phase 33 Retrospective and Snapshot Notes

**Phase:** 33 — Branch-per-Phase Workflow, Conflict-Avoidance Guardrails, Single `rules/sdd-rules.md`, Unified `git-workflows` Skill & Release 1.27.0  
**Version:** `v1.26.0` → `v1.27.0`  
**Closed On:** 2026-12-24  
**Release:** https://github.com/jflopez08/sdd-workflower-agent/releases/tag/v1.27.0  
**Release PR:** https://github.com/jflopez08/sdd-workflower-agent/pull/21  
**Snapshot Policy:** Frozen in place under `specs/phases/phase-33/` (`specs/constitution.md` §2.6)

---

## 1. Executive Summary

Phase 33 expanded `sdd-workflower-agent` beyond single-branch, per-task-PR, `main`-only execution
to support concurrent **branch-per-phase** workflows (`phase/<NN>-<slug>` / `feature/phase-<NN>`),
configurable `--base <branch>` and `--strategy rebase|squash|merge`, automatic Step 1.5
branch-name phase inference, six merge-conflict avoidance guardrails (including `git worktree`
recipes), and two-stage `sdd-rotate-phase` closeout (`--stage phase-branch` / `--stage post-merge`).
It also consolidated the 4 numbered rule files in `rules/` into a single `rules/sdd-rules.md`
(preserving all 91 rule IDs), unified `quick-commit`, `task-commit`, and `git-workflows` into one
subagent-free `skills/git-workflows/` skill (bringing repository totals to **20 skills**,
**15 personas**, and **1 rule file**), absorbed the Phase 32 installer venv/`$py.Source` carryovers,
and published release **`v1.27.0`** (`fadf4b0`).

All **14 tasks (`T33-01`–`T33-14`)**, **15 validation gates (`V33-01`–`V33-15`)**, and
**15 exit criteria (`EC-33-A1`–`EC-33-F3`)** completed with zero regressions to historical
frozen snapshots (`specs/phases/phase-01/` through `specs/phases/phase-32/`) or
`phase-file-examples/`.

---

## 2. Workstream Deliverables Summary

| Workstream | Tasks | Status | Key Deliverables |
|------------|-------|--------|------------------|
| A — Governance Decisions, Rules Consolidation & Constitution | `T33-01`–`T33-03` | ✅ Complete | Recorded `DEC-P33-01`–`DEC-P33-06`, `RSK-P33-01`–`RSK-P33-06`, and `SPEC-176`–`SPEC-181` (zero deletions); merged `01-critical.md`–`04-documentation.md` into `rules/sdd-rules.md` (121L, 91/91 rule IDs) and updated `rules/AGENTS.md`; amended `specs/constitution.md` v1.17 → v1.18 (§1.4, §2.2, §2.5, §2.6, §6.3, §7.5 = 20 skills, §7.6 = 15 personas) |
| B — Unified `git-workflows`, Deprecations & `task-merge` Enhancement | `T33-04`–`T33-06` | ✅ Complete | Consolidated `quick-commit` + `task-commit` + `git-workflows` into `skills/git-workflows/SKILL.md` (317L, merged duplicate `reference/` into `references/`, ported `validate_commit.py`/`pr-body.md`/`commit-message.md`, 8 evals); deleted `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md`; aligned `git-workflows-runner.md` and `agent_personas/AGENTS.md`; enhanced `task-merge` (320L, 9 evals: `--base`, `--strategy`, phase-PR gate) and updated `task-implement`, `task-verify`, `github-cli`, and `subagent-creator` |
| C — Multi-Branch SDD Skills, Two-Stage Rotation, Mode & Installers | `T33-07`–`T33-09` | ✅ Complete | Added Step 1.5 branch-name phase inference (`^(feature/)?phase[-/]?0*([0-9]+)`) and conflict-avoidance guardrails across `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance`, `sdd-status`, `sdd-phase-planner.md`, and `sdd-status-analyzer.md`; added two-stage closeout (`--stage full\|phase-branch\|post-merge`) to `sdd-rotate-phase` (315L, 10 evals) and `sdd-snapshot-agent.md`; updated `modes/sdd-workflower.yaml` (20 skills, 15 personas, `sdd-rules.md`) and `install.sh` / `install.ps1` (`--clean`/`-Clean` removal of 7 retired artifacts + Phase 32 venv/`$py.Source` fixes) |
| D — Repository Documentation & Scoped `AGENTS.md` Sync | `T33-10` | ✅ Complete | Synced `AGENTS.md`, `skills/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md` (`SPEC-176`–`SPEC-181` `Implemented`, retired specs `Superseded`) with zero dangling active references |
| E — Validation & Quality Gates | `T33-11`–`T33-12` | ✅ Complete | `ci-test.sh all` exit 0 (`20/20`, `15/15`, `21/21`, `11/11`), `ci-lint.sh` exit 0 (`plan.md` 158L, `tasks.md` 595L, `git-workflows/SKILL.md` 317L), `install.sh --dry-run` (`20/15/1`) & seeded `--clean --dry-run` (`7/7` retired flagged), empty frozen-history diff vs `65811f3`; `V33-01`–`V33-12` marked `✅ PASS` and `RSK-P33-01`–`RSK-P33-06` marked `🟢 Mitigated` |
| F — Release `v1.27.0` & Freeze-in-Place Closeout | `T33-13`–`T33-14` | ✅ Complete | Bumped `VERSION` to `1.27.0`, synced 20/20 `SKILL.md` files, updated `CHANGELOG.md` (`[v1.27.0]`) and `release-notes/RELEASE_NOTES.md`, validated with `validate-changelog.sh`, rebase-merged PR #21 (`fadf4b0`), pushed tag `v1.27.0` & published GitHub release, closed `V33-13`–`V33-15` (15/15), froze Phase 33 in place, wrote `notes.md`, updated `specs/plan.md`, `specs/phases/README.md`, and `DEC-P33-06` |

---

## 3. Key Technical Achievements

- **Branch-per-phase execution & configurable merges:** `git-workflows` (`--no-pr`, `--base <branch>`) and `task-merge` (`--base <branch>`, `--strategy rebase|squash|merge`, phase-PR completion gate) lift the single-branch, `main`-only, rebase-only limitations while preserving existing per-task PR defaults.
- **Automatic Step 1.5 branch-name phase inference:** Phase-aware SDD skills and spec personas now inspect `git branch --show-current` against `^(feature/)?phase[-/]?0*([0-9]+)` (matching both `phase/<NN>-<slug>` and `feature/phase-<NN>`) before falling back to active-header scans, while retaining explicit `--phase` / ID-prefix precedence.
- **Six conflict-avoidance guardrails & `git worktree` isolation:** Disjoint file/module ownership (`sdd-plan`), phase-scoped IDs (`DEC-P<NN>-*`, `RSK-P<NN>-*`), shared-root-file deferral (`sdd-tasks`, `sdd-governance`), periodic base-branch syncing, merge/squash strategy guidance for divergent phase PRs, and `git worktree` recipes are codified across rules, constitution, skills, and docs.
- **Two-stage `sdd-rotate-phase` closeout:** Added `--stage phase-branch` (pre-PR freeze and `notes.md` strictly inside `specs/phases/phase-<NN>/`) and `--stage post-merge` (shared root living-doc updates on the base branch) while preserving `--stage full` as the default.
- **Single consolidated `rules/sdd-rules.md`:** Merged 4 numbered rule files into one 121-line rule file preserving all **91 rule IDs** (`C-00`–`C-19`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-23`) with explicit intra-file precedence (`C-00`) and updated permanent-phase/branch-per-phase wording.
- **Unified `git-workflows` skill (20 skills / 15 personas):** Consolidated `quick-commit`, `task-commit`, and `git-workflows` into a 317-line subagent-free `SKILL.md` (eliminating duplicate `reference/`), removed `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md`, and passed all CI validators.
- **Guarded `--clean` / `-Clean` upgrades & Phase 32 installer fixes:** `install.sh` and `install.ps1` detect and remove all 7 retired artifacts (4 numbered rules, 2 skills, 1 persona) with replacement hints and old-tag guards; absorbed Phase 32 carryovers (`install.sh` `--system-site-packages` venv; `install.ps1` `$pyExe` → `$py.Source`).

---

## 4. Lessons Learned

- **Parallel disjoint subagents speed up multi-skill updates cleanly:** Partitioning independent tasks (`T33-02`/`T33-03`, `T33-05`/`T33-06`/`T33-07`) across disjoint file sets while serializing shared governance docs and tracking updates avoided merge conflicts and kept task commits atomic.
- **Test regexes against every documented branch shape:** Checking concrete `phase/33-multi-branch-git-rules` and `feature/phase-33` branch names caught that the initial `phase-?` pattern missed the slash separator, prompting a focused widening to `phase[-/]?` across 23 files before release.
- **Verify `GH_HOST` defaults when publishing to `github.com`:** `scripts/release.sh` defaults to `github.ibm.com`, so targeting `github.com` requires explicitly setting `GH_HOST=github.com` (and reviewing the default remains a tracked follow-up).
- **Respect `validate-changelog.sh` heading rules and `v` prefix:** Release notes and `CHANGELOG.md` entries must use the `## [vX.Y.Z] - YYYY-MM-DD` heading contract verified by `scripts/validate-changelog.sh` before tagging.

---

## 5. Deviations from Initial Plan

- **Fresh working branch created for Phase 33:** Started on a clean branch `feature/phase-33-multi-branch-git-rules` instead of the diverged remote `origin/phase/33-multi-branch-git-rules` (at `6ea342b`) to keep history linear and conflict-free.
- **Step 1.5 regex widened from `phase-?` to `phase[-/]?`:** Widened across 23 files (`97add28`) so slash-separated `phase/<NN>-<slug>` branches match identically to hyphenated `feature/phase-<NN>` branches.
- **Eval fixture schema preservation in `sdd-rotate-phase`:** Preserved the existing top-level list format in `skills/sdd-rotate-phase/evals/evals.json` when adding two-stage closeout evals.
- **Deferred Windows `pwsh` AST parse for `install.ps1`:** Because `pwsh` is unavailable on the Linux execution host, `install.ps1` received static checks (`0` undefined `pyExe` references, parity audit) with native PowerShell AST parsing deferred to Windows/CI.
- **Two-PR closeout flow:** Release PR #21 carried `T33-01`–`T33-13` and was rebase-merged into `main` at `fadf4b0` before tagging `v1.27.0`; freeze-in-place updates, `V33-13`–`V33-15` sign-off, and `notes.md` (`T33-14`) landed in a follow-up closeout PR on `chore/freeze-phase-33`.

---

## 6. Risks

All six Phase 33 risks (`RSK-P33-01` through `RSK-P33-06`) were mitigated and verified before release (`specs/risk-register.md`):

- `RSK-P33-01` (stale numbered rule files on user machines) — 🟢 Mitigated (`install.sh` / `install.ps1` `--clean` removal + `RELEASE_NOTES.md` upgrade guidance).
- `RSK-P33-02` (stale retired skills/persona on upgrade) — 🟢 Mitigated (`--clean` / `-Clean` removes `quick-commit`, `task-commit`, and `quick-commit-agent.md` with replacement hints and pinned-tag guard).
- `RSK-P33-03` (`git-workflows/SKILL.md` exceeding 500-line ceiling) — 🟢 Mitigated (final `SKILL.md` is 317 lines, passing Checks 1–10 with detail offloaded to unified `references/`).
- `RSK-P33-04` (rebase conflict amplification on long-lived phase branches) — 🟢 Mitigated (periodic base-branch sync guidance + `--strategy merge|squash` option in `task-merge`).
- `RSK-P33-05` (shared root living-file merge conflicts across concurrent phases) — 🟢 Mitigated (shared-root-file deferral, disjoint ownership, phase-scoped IDs, and two-stage `sdd-rotate-phase`).
- `RSK-P33-06` (dangling `quick-commit`/`task-commit` references in evals/docs) — 🟢 Mitigated (`T33-06`, `T33-07`, `T33-09`, and `T33-10` cleaned all active references; zero dangling active hits).

Zero open `🔴` risks remain at Phase 33 close.

---

## 7. Carryover and Next Steps

Follow-up items discovered during Phase 33 (non-blocking, out of scope for `v1.27.0`):

1. **Harmless legacy docstring/eval examples:** `eval-viewer/generate_review.py` docstring examples (`--skill-dir sdd-docs`) and `skills/task-verify/evals/train.json:111` remain unchanged legacy text outside active contracts.
2. **`scripts/release.sh` host default & CLI UX:** Review the `GH_HOST` default (`github.ibm.com` vs. `github.com`) and consider adding a `--dry-run` CLI flag alias alongside `DRY_RUN=true`.
3. **Windows `pwsh` syntax check for `install.ps1`:** Run PowerShell AST/syntax verification on Windows or a CI runner with `pwsh` installed.
4. **Phase 34 planning:** Use `sdd-plan` to create `specs/phases/phase-34/plan.md` directly at its permanent path (`<= 1,000` lines).
