# Phase 38 Retrospective and Snapshot Notes

**Phase:** 38 — `sdd-assistant` Issue Remediation (`#55`–`#70`), DRY Consolidation & Post-Install Portability  
**Version:** `v1.31.0` → `v1.32.0`  
**Closed On:** 2026-12-25  
**Release:** https://github.com/jflopez08/sdd-assistant-agent/releases/tag/v1.32.0  
**Release PR:** https://github.com/jflopez08/sdd-assistant-agent/pull/72  
**Snapshot Policy:** Frozen in place under `specs/phases/phase-38/` (`specs/constitution.md` §2.6)

---

## 1. Executive Summary

Phase 38 resolved all **16 open GitHub issues (`#55`–`#70`)** end-to-end (tracked through
`in-progress` → closed citing resolving commit SHAs; `0` open, `0` lingering `in-progress`
labels), consolidated `modes/sdd-assistant.yaml` and `rules/sdd-rules.md` DRYly (single
canonical definitions for `SUBAGENT DELEGATION`, `NORMATIVE RULES`, and 4-state `D-25`
Step 4 preconditions, plus inline 3-tier + meta tagging across all **23** `AVAILABLE SKILLS`),
reordered Task Execution gates (`git-workflows-runner` with optional `commit_message` before
Gate 1 → Gate 5 → conditional Gate 2 on `--no-pr`), standardized non-task branch conventions
in `S-25` (`docs/<slug>`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>`) with compact Shared
Stage 0 pointers and a repo-agnostic Two-Phase Release Pipeline, generalized `D-24` to a
universal active/new-phase `<= 1,000`-line ceiling (pre-existing `Status: 🔒 Frozen` phases
exempt), and enforced post-install portability across all **42/42** installed runtime assets via
`scripts/ci-lint.sh` Pass 5 (`15/15` phase specs checked in Pass 3). Net repository totals
remain **23 skills**, **17 custom agent personas** (+ **2** built-in Bob agents `explore` and
`general` = **19** `allowedSubagents`), **1 rule file** (`95` normative rules), and **1 custom
mode** (`sdd-assistant`), publishing release **`v1.32.0`** (`9b01729`).

All **13 tasks (`T38-01`–`T38-13`)**, **15 validation gates (`V38-01`–`V38-15`)**, and
**15 exit criteria (`EC-38-A1`–`EC-38-F3`)** completed with zero regressions to historical
frozen snapshots (`specs/phases/phase-01/` through `specs/phases/phase-37/`).

---

## 2. Workstream Deliverables Summary

| Workstream | Tasks | Status | Key Deliverables |
|------------|-------|--------|------------------|
| A — Governance Baseline, Constitution & Issue Setup | `T38-01`–`T38-02` | ✅ Complete | Recorded `DEC-P38-01`–`DEC-P38-06` (incl. `#55` residual ADR strictly in `specs/decisions.md`), `RSK-P38-01`–`RSK-P38-05`, and `SPEC-210`–`SPEC-216` (zero historical deletions); verified `in-progress` label & `#55`–`#70` baseline; amended `specs/constitution.md` v1.22 → v1.23 (§2.5, §2.6, §7.6, §9.2) and updated `specs/requirements.md` (`d72b84d`, `08ba0ac`) |
| B — Rules Consolidation & Remediation | `T38-03` | ✅ Complete | Updated `rules/sdd-rules.md` preserving all `95` rule IDs in `- (Letter-##)` prefix format: Portability #2 header cleanup, `C-14` without `create_pull_request`, `S-25`/`D-23` non-task branches, universal `D-24` (Option 1), and 4-state `D-25` Step 4 + 4 standalone/read-only exceptions (`a434c2b`) |
| C — Mode DRY Consolidation, Gates, Branching & Release Pipeline | `T38-04`–`T38-06` | ✅ Complete | Consolidated `modes/sdd-assistant.yaml` (`747L`): single `SUBAGENT DELEGATION` (`#55`, `#66`) & `NORMATIVE RULES` (`#56`, `#65`) blocks with context-injection guard & install commands, count-free `D-25` (`#57`), 1-line `D-25 Step 4` pointer (`#58`), `C-14` summary (`#64`), inline-tagged 23-skill `AVAILABLE SKILLS` (`#70`), Portability #1; reordered Task Execution Stage 3–4 & Example 3 (`#62`, `#67`, `#69`); added Shared Stage 0 + 1-line landing pointers (`#60`), `chore/phase-<NN>-closeout` (`#59`), and repo-agnostic Two-Phase Release Pipeline (`#61`) (`645f756`, `17a17ce`, `39e2484`) |
| D — Personas, Skills & CI Portability Enforcement | `T38-07`–`T38-09` | ✅ Complete | Updated 6 `agent_personas/*.md` files (`git-workflows-runner` `commit_message`, `task-implementer` `.bob/` & `qa-*` fixes, `release-preflight-checker` untracked `RELEASE_NOTES.md` tolerance, `sdd-snapshot-agent` `chore/phase-<NN>-closeout`, Portability #3); updated 12 `skills/*/SKILL.md` + 6 supporting refs/templates (`#57`, `#59`, `#63`, `#64`, Portability #4); extended `scripts/ci-lint.sh` Pass 3 (`15/15` phase specs) and added Pass 5 post-install portability scan (`42/42` portable assets clean, `10/10` injected leaks caught) (`e0860f4`, `ba9d79c`, `8d7b8d1`) |
| E — Governance Sync & Full Validation | `T38-10`–`T38-11` | ✅ Complete | Synced all 6 `AGENTS.md` files (removing stale `phase-file-examples/` from `specs/AGENTS.md`), `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-210`–`SPEC-216` → `Implemented`, v6.5); full CI suite exit `0`; `16/16` issues (`#55`–`#70`) closed citing resolving SHAs (`0` open, `0` `in-progress`); `plan.md` `186L` / `tasks.md` `587L`; empty frozen diff vs `6c09798` (`4bcc0e3`, `493d1b8`) |
| F — Release `v1.32.0` & Freeze-in-Place Closeout | `T38-12`–`T38-13` | ✅ Complete | Recorded `V38-01`–`V38-12` `✅ PASS`, mitigated `RSK-P38-01`–`RSK-P38-05`, bumped `VERSION` & `README.md` to `1.32.0`, synced `23/23` `SKILL.md`, prepended `[v1.32.0]` to `CHANGELOG.md`, drafted `release-notes/RELEASE_NOTES.md` (`validate-changelog.sh` OK, `release.sh --dry-run 1.32.0` exit `0`, full CI exit `0`); PR `#72` passed all 3 CI checks (`14s`, `1m18s`, `1m16s`) and rebase-merged onto `main` (`d72b84d`..`9b01729`); published tag `v1.32.0` (`9b01729`) & GitHub Release; closed `V38-13`–`V38-15` (`15/15`), froze Phase 38 in place, wrote `notes.md`, and updated `specs/plan.md`, `specs/phases/README.md`, and `DEC-P38-06` on `chore/phase-38-closeout` |

---

## 3. Key Technical Achievements

- **DRY, single-source-of-truth orchestrator mode & rules:** Consolidating repeated `SUBAGENT DELEGATION` (`C-20`), `NORMATIVE RULES` (with context-injection guard and actionable install commands), and 4-state `D-25` Step 4 preconditions eliminated drift in `modes/sdd-assistant.yaml` (`747L` final) while annotating all `23` `AVAILABLE SKILLS` inline across 3 execution tiers + meta tier without duplicating skill lists. All `95` rule IDs in `rules/sdd-rules.md` remain intact in `- (Letter-##)` prefix format.
- **Correct gate ordering, non-task branching & repo-agnostic Two-Phase Release Pipeline:** Task Execution Stage 3–4 now validates the proposed `commit_message` via `git-workflows-runner` before Gate 1, enforces Gate 1 → Gate 5 → conditional `gh-workflows-runner` + Gate 2 (omitted when `--no-pr`), and re-opens any gate whose post-gate check fails. `S-25` standardizes `docs/<slug>`, `chore/phase-<NN>-closeout`, and `release/v<X.Y.Z>` with compact Shared Stage 0 pointers and a repo-agnostic Two-Phase Release Pipeline.
- **Enforced post-install portability across all 4 asset classes:** Removing repo-only references (`DEC-P*`, `specs/constitution.md §*`, `phase-file-examples/`, `specs/root-files-conventions.md`, `docs/INSTALL.md`, `scripts/release.sh`) from installed runtime assets (`modes/`, `rules/`, `agent_personas/`, `skills/`) and backing the invariant with `scripts/ci-lint.sh` Pass 5 (`42/42` assets clean) ensures installed artifacts stay self-contained in any consumer repository.

---

## 4. Lessons Learned

- **Automated portability linting catches subtle dead references immediately:** Adding Pass 5 to `scripts/ci-lint.sh` and testing it against `10/10` injected leaks verified both precision and scoping (exempting `DEC-0*` only in `skills/sdd-governance/SKILL.md` and scoping `docs/INSTALL.md`/`scripts/release.sh` checks to non-skill assets) without creating false positives.
- **Explicit commit-message validation before Gate 1 avoids post-commit rework:** Adding the optional `commit_message` input to `agent_personas/git-workflows-runner.md` (with `git log -1` fallback) lets pre-commit checks halt before Gate 1 (`C-13`) instead of discovering lint errors after committing.
- **Intentional historical references need explicit audit criteria:** Checking `specs/constitution.md` for `phase-file-examples` showed 4 intentional non-stale hits (prohibition lists in §2.5/§7.6, immutable historical §9.2 row `1.16`, and §9.2 row `1.23` summary), confirming why audits must distinguish stale normative citations from historical/prohibition text.

---

## 5. Deviations from Initial Plan

- **Two-PR closeout flow using `chore/phase-38-closeout`:** Release PR `#72` carried `T38-01`–`T38-12` and rebase-merged onto `main` (`d72b84d`..`9b01729`) after all 3 GitHub Actions checks passed (`Agent Persona Lint/lint` `14s`, `Skill Lint/lint` `1m18s`, `Skill Eval/Validate changed skill directories` `1m16s`) before tagging `v1.32.0`; freeze-in-place closeout (`T38-13`: `V38-13`–`V38-15`, `notes.md`, `specs/plan.md`, `specs/phases/README.md`, and `DEC-P38-06`) landed on `chore/phase-38-closeout` per the newly codified `S-25` closeout convention (`#59`).
- **Commit SHA rewrite on rebase merge:** Feature-branch SHAs recorded in `T38-01`–`T38-12` evidence were rewritten when PR `#72` rebase-merged onto `main` as `d72b84d`..`9b01729` (full mapping recorded in `specs/phases/phase-38/validation.md`), with `9b01729` tagged as `v1.32.0`.
- **Pass 3 legacy-snapshot exemption:** During `T38-09`, extending `scripts/ci-lint.sh` Pass 3 to non-`🔒 Frozen` phase specs flagged pre-Phase-32 legacy snapshots marked `**Status:** ✅ Complete` (e.g., `phase-25/tasks.md`), so Pass 3 was scoped to exempt pre-Phase-32 `**Status:** ✅ Complete` snapshots while enforcing `<= 1,000` lines on `NN >= 32` and all active/new phases (`15/15` phase specs passing, incl. `phase-26/plan.md`).

---

## 6. Risks

All five Phase 38 risks (`RSK-P38-01` through `RSK-P38-05`) were mitigated and verified before release (`specs/risk-register.md`):

- `RSK-P38-01` (DRY pointer omission breaking rule/delegation visibility in `modes/sdd-assistant.yaml`) — 🟢 Mitigated (`T38-04` single canonical definitions + explicit pointers + grep checks; `T38-11` DRYness & CI audit; `V38-04`, `V38-11`).
- `RSK-P38-02` (`modes/sdd-assistant.yaml` bloat or gate regression during Stage 3–4 / Release Pipeline reordering) — 🟢 Mitigated (`T38-05` Stage 3–4 + Example 3 ordering & `--no-pr`; `T38-06` compact Shared Stage 0 + Two-Phase Release Pipeline, `747L`; `T38-11` persona/CI validation; `V38-05`, `V38-06`, `V38-11`).
- `RSK-P38-03` (false positives in `scripts/ci-lint.sh` Pass 5 portability scan) — 🟢 Mitigated (`T38-09` scoped Pass 5 regexes over `42` installed runtime assets, `10/10` injected leaks caught, exemptions verified; `T38-11` full CI suite; `V38-09`, `V38-11`).
- `RSK-P38-04` (missed multi-file references for `#57`, `#59`, `#63`, `#64`) — 🟢 Mitigated (updated across `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/`, and `skills/`, verified by repo-wide grep & CI audit; `V38-03`, `V38-04`, `V38-06`, `V38-07`, `V38-08`, `V38-11`).
- `RSK-P38-05` (incomplete `#55`–`#70` GitHub issue lifecycle or accidental edits to frozen historical phases) — 🟢 Mitigated (`16/16` issues closed citing resolving commit SHAs with `0` open and `0` `in-progress`; `git diff --name-status 6c09798 -- specs/phases/phase-01 specs/phases/phase-37` returned empty; `V38-11`, `V38-12`).

Zero open `🔴` risks remain at Phase 38 close.

---

## 7. Carryover and Next Steps

Follow-up items (non-blocking, out of scope for `v1.32.0`):

1. **Windows runtime `install.ps1` uninstall smoke test:** Execute a live `-Uninstall` / `-u` (with `-Workspace`, `-DryRun`, `-Clean`, and surgical preservation assertions) smoke test on a Windows runner when available (carried over from Phase 37).
2. **External Bob platform-prompt residual (`#55`):** Continue tracking the residual override behavior documented strictly in `specs/decisions.md` (`DEC-P38-01`) if upstream IBM Bob platform prompts change.
3. **Phase 39 planning:** Use `sdd-plan` to create `specs/phases/phase-39/plan.md` directly at its permanent path (`<= 1,000` lines per universal `D-24`).
