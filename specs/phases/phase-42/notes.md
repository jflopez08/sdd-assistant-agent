# Phase 42 Retrospective and Snapshot Notes

**Phase:** 42 — `sdd-assistant` Issue Remediation (`#114`–`#120`) & Post-Phase-41 Contract Alignment  
**Version:** `v1.35.0` → `v1.36.0`  
**Closed On:** 2026-12-29  
**Release:** https://github.com/jflopez08/sdd-assistant-agent/releases/tag/v1.36.0  
**Release PR:** https://github.com/jflopez08/sdd-assistant-agent/pull/122  
**Snapshot Policy:** Frozen in place under `specs/phases/phase-42/` (`specs/constitution.md` §2.6)

---

## 1. Executive Summary

Phase 42 resolved all **7 open post-Phase-41 GitHub issues (`#114`–`#120`)** end-to-end
(tracked through `in-progress` → `CLOSED` citing resolving commit SHAs; `0` open, `0` lingering
`in-progress` labels) and tightened runtime, persona, script, template, and eval contracts
without adding skills, personas, or rules. Key deliverables include splitting `task-verifier`
(`overall_status`) vs. `qa-runner-*` (`blocking_issues` non-`null` / failing findings) fail-fast
and completion wording in `modes/sdd-assistant.yaml` (`#116`), pairing conditional Gate 5
(`C-19`, naming the personal branch for `--force-with-lease`) with Gate 3 (`C-17`) before
`task-merge --strategy rebase` (`#119`), adding opt-in `scaffold_next` placeholder scaffolding
in `agent_personas/sdd-snapshot-agent.md` (`#118`), marking `project context`
optional/self-discovered in `agent_personas/release-qa-reviewer.md` (`#120`), removing residual
`default: main` templates and implementing script-level `D-22` fallback (incl. remote-only
refs) in `skills/git-workflows/scripts/clean_branches.sh` (`#117`), unifying dimension 5 to
`"Architecture & Maintainability"` across `skills/task-review/` (`#115`), and cleaning **15**
secondary `CHANGELOG.md` write-ref files across `skills/sdd-rotate-phase/` and
`skills/sdd-status/` (`#114`). Net repository totals remain **23 skills**, **17 custom agent
personas** (+ **2** built-in Bob agents `explore` and `general` = **19** `allowedSubagents`),
**1 rule file** (`95` rules: **50 always-on** + **45 conditional**), and **1 custom mode**
(`sdd-assistant`), publishing release **`v1.36.0`** (annotated tag object `e6cfe35` → commit
`cbf9a21`).

All **9 tasks (`T42-01`–`T42-09`)**, **11 validation gates (`V42-01`–`V42-11`)**, and
**11 exit criteria (`EC-42-A1`–`EC-42-E3`)** completed with zero regressions to historical
frozen snapshots (`specs/phases/phase-01/` through `specs/phases/phase-41/`).

---

## 2. Workstream Deliverables Summary

| Workstream | Tasks | Status | Key Deliverables |
|------------|-------|--------|------------------|
| A — Governance Baseline & Mode Remediation | `T42-01`–`T42-02` | ✅ Complete | Recorded `DEC-P42-01`–`DEC-P42-05`, `RSK-P42-01`–`RSK-P42-04` (`V-RSK-P42-01`–`04`), and `SPEC-243`–`SPEC-247` (`specs/risk-register.md` `v2.9`, `specs/spec-index.md` `v6.12`; zero historical deletions); verified `in-progress` label & `#114`–`#120` baseline; updated `modes/sdd-assistant.yaml` (`838L`, `+5/-4`) splitting Stage 2 (`L561`) & Completion Criteria (`L585`) (`#116`) and pairing conditional Gate 5 (`C-19`) with Gate 3 (`C-17`) in Stage 5 (`L576`) & Example 3 (`L740`) for `--strategy rebase` (`#119`) (`a0b55db`, `1cae654`) |
| B — Agent Personas Remediation | `T42-03` | ✅ Complete | Updated `agent_personas/sdd-snapshot-agent.md` (`+11/-9`: optional `scaffold_next` in `full`/`post-merge` only, skipped w/ warning in `phase-branch`, no-overwrite guard, `files_written` reuse, no invented date, `execute` omitted, `#118`), `agent_personas/release-qa-reviewer.md` (`+3/-4`: optional/self-discovered `project context`, `<VERSION>` required, `#120`), and `agent_personas/git-workflows-runner.md` (`+2/-2`: script-level `D-22` fallback, `#117`*) (`51de2a7`) |
| C — Skills Remediation | `T42-04`–`T42-05` | ✅ Complete | Cleaned `15` stale `CHANGELOG.md` write-ref files across `skills/sdd-rotate-phase/` (incl. `evals/train.json:51`) and `skills/sdd-status/` (incl. `templates/status-commit-message.md:22,74`, `templates/status-report.md`, `evals/train.json:23,27`, `references/commit-patterns.md:121`, OS-aware read-only `references/troubleshooting.md` §9) retaining `rotation-checklist.md:181` guard (`#114`, `c0d576a`); unified `"Architecture & Maintainability"` in `skills/task-review/` (`#115`), replaced `default: main` in both `pr-body.md` templates, added script-level `D-22` fallback to `clean_branches.sh` (`+45/-10`) & expanded `test_clean_branches.sh` (`14/14`) (`#117`, `c258e92`) |
| D — Governance Sync & Full Validation | `T42-06`–`T42-07` | ✅ Complete | Synced `9` governance/docs files (root/`skills/`/`agent_personas/`/`scripts/` `AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/ARCHITECTURE.md`, `specs/plan.md` `Architecture Overview`, `specs/spec-index.md` `v6.13` with `SPEC-243`–`SPEC-247` `5/5 Implemented`); full CI exit `0` (`ci-lint.sh` Pass 5 `227/227`, `ci-validate.sh` `23/23`, `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents`, `ci-test.sh all`: `13/13` gh, `24/24` commit, `14/14` branches, `74/74` install/uninstall, `21/21` `validate_agent.py`, `21/21` `.sh` syntax); `7/7` issues (`#114`–`#120`) `CLOSED` citing SHAs (`0` `in-progress`); empty frozen diff vs `f150234` (`f6423b9`, `f49e0a4`) |
| E — Release `v1.36.0` & Freeze-in-Place Closeout | `T42-08`–`T42-09` | ✅ Complete | Recorded `V42-01`–`V42-08` `✅ PASS`, mitigated `RSK-P42-01`–`RSK-P42-04`, bumped `VERSION` & `README.md` to `1.36.0`, synced `23/23` `SKILL.md`, validated `CHANGELOG.md` `[v1.36.0]` & `RELEASE_NOTES.md`, ran `release.sh --dry-run 1.36.0` (`cbf9a21`); PR `#122` passed all 3 CI checks (`12s`, `1m14s`, `1m24s`) and rebase-merged onto `main` (`a0b55db`..`cbf9a21`); published tag `v1.36.0` (`e6cfe35` → `cbf9a21`) & GitHub Release; post-publish QA passed; closed `V42-09`–`V42-11` (`11/11`), froze Phase 42 in place, wrote `notes.md`, and updated `specs/plan.md`, `specs/phases/README.md`, and `DEC-P42-05` via `chore/phase-42-closeout` |

---

## 3. Key Technical Achievements

- **Precise mode fail-fast and gate-pairing contracts with zero persona churn:** Splitting Stage 2 and Completion Criteria in `modes/sdd-assistant.yaml` accurately reflects both `task-verifier` (`overall_status`) and the 5 `qa-runner-*` schemas (`blocking_issues` non-`null` / failing findings) without modifying any `qa-runner-*.md` file. Pairing conditional Gate 5 (`C-19`) with Gate 3 (`C-17`) ensures `--force-with-lease` pushes during `--strategy rebase` always carry explicit branch-named approval.
- **Safe, portable persona & script contracts:** `sdd-snapshot-agent.md` now supports opt-in `scaffold_next` strictly within `full`/`post-merge` with no-overwrite protection, `files_written` reuse, and no invented dates, while `release-qa-reviewer.md` explicitly treats `project context` as optional/self-discovered. `clean_branches.sh` resolves remote-only default branches (`origin/trunk`) via script-checkable `D-22` fallback without parsing `specs/constitution.md`, backed by `14/14` assertions in `test_clean_branches.sh`.
- **Complete single-writer & naming alignment across secondary files:** Eliminating all `15` stale `CHANGELOG.md` write references across `skills/sdd-rotate-phase/` and `skills/sdd-status/` (including `evals/train.json` and `templates/status-commit-message.md`) and renaming `"Architecture & Alignment"` → `"Architecture & Maintainability"` removes subtle drift from docs, templates, troubleshooting guides, and eval fixtures alike.

---

## 4. Lessons Learned

- **Auditing `evals/train.json` and secondary templates catches hidden drift:** `T42-05` discovered two additional stale `CHANGELOG.md` write claims (`sdd-rotate-phase/evals/train.json:51` and `sdd-status/templates/status-commit-message.md:22,74`) beyond the initial issue checklist — sweeping entire skill directories rather than only `SKILL.md` prevented recurring contradictions.
- **Fixing orchestration mismatch in the caller beats churning five schemas:** Resolving `#116` in `modes/sdd-assistant.yaml` (5 lines changed) kept all 5 `qa-runner-*.md` personas unchanged, DRY, and backward compatible.
- **Keeping Markdown parsing out of shell utilities protects portability:** Having `clean_branches.sh` implement only git-ref `D-22` fallback (`origin/HEAD` → `origin/main` → `origin/master` → local `main` → local `master` → exit `1` with `--base` hint) keeps standalone scripts repo-agnostic and cleanly tested.

---

## 5. Deviations from Initial Plan

- **Two-PR closeout flow via `chore/phase-42-closeout`:** Release PR `#122` (`phase/42-issue-remediation`) carried `T42-01`–`T42-08` and rebase-merged onto `main` (`a0b55db`..`cbf9a21`) after all 3 GitHub Actions checks passed on first run (`Agent Persona Lint/lint` `12s`, `Skill Eval/Validate changed skill directories` `1m14s`, `Skill Lint/lint` `1m24s`) before tagging `v1.36.0` (`e6cfe35` → `cbf9a21`); freeze-in-place closeout (`T42-09`: `V42-09`–`V42-11`, `notes.md`, `specs/plan.md`, `specs/phases/README.md`, and `DEC-P42-05`) landed via `chore/phase-42-closeout` per `S-25`.
- **Commit ordering & SHA rewrite on rebase merge:** Feature-branch SHAs recorded during `T42-01`–`T42-08` (with `T42-05` committed ahead of `T42-04`) were rewritten when PR `#122` rebase-merged onto `main` as `a0b55db`..`cbf9a21` (full mapping recorded in `specs/phases/phase-42/validation.md`), with `cbf9a21` tagged as `v1.36.0`.
- **Two extra stale `CHANGELOG.md` files cleaned in `T42-05`:** Beyond the files listed in the initial task scope, `T42-05` also cleaned `skills/sdd-rotate-phase/evals/train.json:51` and `skills/sdd-status/templates/status-commit-message.md:22,74` (`15` files total) to eliminate all remaining write claims.

---

## 6. Risks

All four Phase 42 risks (`RSK-P42-01` through `RSK-P42-04`) were mitigated and verified before release (`specs/risk-register.md`):

- `RSK-P42-01` (`clean_branches.sh` remote-only ref edge cases, `#117`) — 🟢 Mitigated (`T42-03` `git-workflows-runner.md` alignment; `T42-04` script-level `D-22` fallback + `test_clean_branches.sh` `14/14`; `T42-07` full CI audit; `V42-03`, `V42-04`, `V42-07`).
- `RSK-P42-02` (`sdd-snapshot-agent` accidental overwrite of existing `phase-<NN+1>/` or `phase-branch` leak, `#118`) — 🟢 Mitigated (`T42-03` `scaffold_next` restricted to `full`/`post-merge`, no-overwrite guard, `files_written` reuse, no invented date + `ci-validate-personas.sh`; `T42-07` full CI audit; `V42-03`, `V42-07`).
- `RSK-P42-03` (stale `CHANGELOG.md` refs missed in evals, templates, or secondary docs, `#114`) — 🟢 Mitigated (`T42-05` cleanup across `15` files in `sdd-rotate-phase`/`sdd-status` incl. `evals/train.json` + retained `rotation-checklist.md:181` guard; `T42-07` repo-wide grep & CI audit; `V42-05`, `V42-07`).
- `RSK-P42-04` (incomplete `#114`–`#120` GitHub issue lifecycle or accidental edits to frozen historical phases) — 🟢 Mitigated (`T42-02`–`T42-05` `in-progress` → closed citing commit SHAs; `T42-07` `7/7` issue closure & empty `git diff` vs `f150234` across `phase-01`–`phase-41`; `V42-07`, `V42-08`).

Zero open `🔴` risks remain at Phase 42 close.

---

## 7. Carryover and Next Steps

Follow-up items (non-blocking, out of scope for `v1.36.0`):

1. **Lowercase `"verification block"` cleanup in `task-verify` eval fixtures (carried over from Phase 41):** Update `"verification block"` to `"validation block"` in `skills/task-verify/evals/evals.json:4` and `skills/task-verify/evals/train.json:51` (plus optional `"verification blocks"` wording in `skills/sdd-constitution/templates/constitution.md.template:130`).
2. **Minor Phase 40 wording observations (carried over):** Restate Gate 5 (`C-19`) / `C-02` guard wording inline in `skills/task-merge/references/troubleshooting.md:46-68`, `skills/git-workflows/references/pull-requests.md:360-367`, and `skills/git-workflows/references/troubleshooting.md:170`.
3. **Pre-existing support-file portability cleanup (30 skill support files, carried over from Phases 39–41):** Clean legacy `phase-file-examples`, `DEC-P*`, `§2.6`, `DEC-021`, and `§7.[56]` references surfaced across `30` skill support files, then tighten `support_file_patterns` in `scripts/ci-lint.sh`.
4. **Minor `skills/subagent-creator/SKILL.md` consistency note (carried over from Phases 39–41):** Align minor frontmatter/shorthand `~/.bob/agents/` wording with dual-OS path phrasing (`$HOME\.bob\agents\` on Windows) in a future polish pass (`420L`, `80L` below `S-23`).
5. **Windows runtime `install.ps1` uninstall & `pwsh` AST smoke test (carried over):** Execute a live `-Uninstall` / `-u` smoke test and `pwsh` AST check on a Windows runner when available (`pwsh` skipped locally during `T42-07`).
6. **Phase 43 planning:** Use `sdd-plan` (or the **GitHub Issue-to-Plan** workflow) to create `specs/phases/phase-43/plan.md` directly at its permanent path (`<= 1,000` lines per universal `D-24`).
