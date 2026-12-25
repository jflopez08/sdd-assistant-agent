# Phase 35 Retrospective and Snapshot Notes

**Phase:** 35 — `task-review`/`task-merge` Split, Bash & PowerShell QA Skills/Personas, CI Parity Gates & Public GitHub Alignment  
**Version:** `v1.28.0` → `v1.29.0`  
**Closed On:** 2026-12-24  
**Release:** https://github.com/jflopez08/sdd-workflower-agent/releases/tag/v1.29.0  
**Release PR:** https://github.com/jflopez08/sdd-workflower-agent/pull/28  
**Snapshot Policy:** Frozen in place under `specs/phases/phase-35/` (`specs/constitution.md` §2.6)

---

## 1. Executive Summary

Phase 35 decoupled read-only PR review from mutating PR merging (`skills/task-review/` +
refactored `skills/task-merge/`), expanded QA coverage with Bash and PowerShell skills and
read-only runner personas (`qa-bash`, `qa-powershell`, `qa-runner-bash`,
`qa-runner-powershell`), promoted Phase 34's parity and `install.ps1` PowerShell AST checks into
continuous CI, and aligned release/installer defaults to the public GitHub repository
`github.com/jflopez08/sdd-workflower-agent`. Net repository totals grew cleanly to
**23 skills** (`20 + 3`), **17 agent personas** (`15 + 2`), and **1 rule file** (`95`
normative rules), publishing release **`v1.29.0`** (`ce7f70c`).

All **16 tasks (`T35-01`–`T35-16`)**, **16 validation gates (`V35-01`–`V35-16`)**, and
**16 exit criteria (`EC-35-A1`–`EC-35-F3`)** completed with zero regressions to historical
frozen snapshots (`specs/phases/phase-01/` through `specs/phases/phase-34/`) or
`phase-file-examples/`.

---

## 2. Workstream Deliverables Summary

| Workstream | Tasks | Status | Key Deliverables |
|------------|-------|--------|------------------|
| A — Governance Decisions & Constitution | `T35-01`–`T35-02` | ✅ Complete | Recorded `DEC-P35-01`–`DEC-P35-06`, `RSK-P35-01`–`RSK-P35-06`, and `SPEC-188`–`SPEC-194` (zero deletions); amended `specs/constitution.md` v1.19 → v1.20 (§1.3/§2.2/§7.5 23 skills, §7.6 17 personas & `allowedSubagents:` CI gate, §2.5 prefix CI gate, §9.2) |
| B — `task-merge` Split (`task-review` + `task-merge`) | `T35-03`–`T35-04` | ✅ Complete | Created read-only `skills/task-review/` (`209L`, 5-dimension diff review & phase-PR gate, `PASS: task-review`) and re-pointed `agent_personas/task-reviewer.md` to `use_skill("task-review")`; refactored `skills/task-merge/` (`330L`, `PASS: task-merge`) to merge-only execution with lightweight pre-merge guardrails (`C-17`/`C-19`), removing duplicated `references/review-checklist.md` & `templates/review-report.md` |
| C — Bash & PowerShell QA Skills & Personas | `T35-05`–`T35-08` | ✅ Complete | Created `skills/qa-bash/` (`196L`, `shellcheck`, `shfmt`, `bash -n`, `bats`; `run_checks.sh` `11/11` syntax pass on `scripts/`), `skills/qa-powershell/` (`256L`, `PSScriptAnalyzer`, AST parser, `Pester` v5, `pwsh`/PS 5.1+; missing-`pwsh` handling), and read-only runner personas `agent_personas/qa-runner-bash.md` & `qa-runner-powershell.md` (`groups: [read, execute, skill]`, `validate_agent.py` PASS) |
| D — Tooling, Mode, CI Parity Gates & Docs Sync | `T35-09`–`T35-12` | ✅ Complete | Updated `scripts/release.sh` (`GH_HOST=github.com`, `--dry-run`/`--help` flags) and `install.sh`/`install.ps1` (`github.com` + `jflopez08/sdd-workflower-agent`, optional `GH_TOKEN`); updated `modes/sdd-workflower.yaml` (`23` skills, `17/17` `allowedSubagents:` & `customInstructions`, Stage 2 Bash/PS QA, Stage 5 `task-review`/`task-merge`); promoted CI parity gates (`ci-lint.sh` Pass 4 rules prefix, `ci-validate-personas.sh` Check 4 mode parity, `ci-test.sh` `install.sh` + conditional `pwsh` AST check, `.github/workflows/{skill-lint,agent-persona-lint}.yml` `paths:` & CI `pwsh` AST check); synced 8 docs/`AGENTS.md`/`spec-index.md` files (`SPEC-188`–`SPEC-194` `Implemented`) |
| E — Validation & Quality Gates | `T35-13`–`T35-14` | ✅ Complete | `ci-test.sh all` (`21/21` unit tests, `12/12` shell syntax), `ci-lint.sh` (`23/23` skills, `8/8` phase specs, `95` rules), `ci-validate.sh` (`23/23`), and `ci-validate-personas.sh` (`17/17`, `Mode-parity: PASS`) all exit 0; `install.sh --dry-run` (`23/17/1`, `jflopez08`) & `release.sh --dry-run 1.29.0` (`GH_HOST=github.com`) exit 0; `plan.md` `169L` / `tasks.md` `643L` (`<= 1000`) & empty frozen diff; `V35-01`–`V35-13` marked `✅ PASS` and `RSK-P35-01`–`RSK-P35-06` marked `🟢 Mitigated` |
| F — Release `v1.29.0` & Freeze-in-Place Closeout | `T35-15`–`T35-16` | ✅ Complete | Bumped `VERSION` to `1.29.0`, synced `23/23` `SKILL.md` files, updated `README.md`, `CHANGELOG.md` (`[v1.29.0]`), and `release-notes/RELEASE_NOTES.md` (`validate-changelog.sh` OK, `release.sh --dry-run 1.29.0` exit 0), passed all 3 GitHub Actions checks (incl. `pwsh` AST check) and rebase-merged PR #28 (`e68e3c7`..`ce7f70c`), pushed tag `v1.29.0` & published GitHub release via `./scripts/release.sh 1.29.0`, closed `V35-14`–`V35-16` (`16/16`), froze Phase 35 in place, wrote `notes.md`, and updated `specs/plan.md`, `specs/phases/README.md`, and `DEC-P35-06` |

---

## 3. Key Technical Achievements

- **Clean review/merge separation (`task-review` + `task-merge`):** Extracted the read-only 5-dimension PR/diff review rubric, `references/review-checklist.md`, `templates/review-report.md`, and phase-PR completion gate into `skills/task-review/`, pairing it 1:1 with `agent_personas/task-reviewer.md` while narrowing `skills/task-merge/` strictly to merge execution behind `C-17`/`C-19` with lightweight pre-merge guardrails and no new mutating persona.
- **Bash & PowerShell QA parity with compiled/scripting languages:** Added `skills/qa-bash/` (`shellcheck`, `shfmt`, `bash -n`, `bats`), `skills/qa-powershell/` (`PSScriptAnalyzer`, PowerShell AST parser, `Pester` v5, `pwsh`/PS 5.1+), and companion read-only personas `qa-runner-bash.md` and `qa-runner-powershell.md` (`groups: [read, execute, skill]`), expanding repository totals cleanly to **23 skills** and **17 agent personas**.
- **Promoted continuous CI parity & PowerShell AST gates:** Moved Phase 34's ad-hoc audits directly into CI scripts — `ci-lint.sh` Pass 4 (`rules/sdd-rules.md` `- (Letter-##)` prefix format, 95 rules, zero trailing suffixes), `ci-validate-personas.sh` Check 4 (`modes/sdd-workflower.yaml` `allowedSubagents:` `17/17` parity and `customInstructions` coverage), `ci-test.sh` (`install.sh` syntax + conditional `pwsh` AST check), and `.github/workflows/skill-lint.yml` (`pwsh` AST syntax check on CI runners, verified green in PR #28).
- **Public GitHub alignment & release CLI ergonomics:** Switched default `GH_HOST` to `github.com` and `REPO` to `jflopez08/sdd-workflower-agent` across `scripts/release.sh`, `install.sh`, `install.ps1`, `docs/INSTALL.md`, and `README.md` (keeping `GH_HOST`/`REPO`/`GH_TOKEN` overrides for GHE/private forks), and added `--dry-run` / `--help` CLI flags to `scripts/release.sh`.

---

## 4. Lessons Learned

- **Sequencing mode updates before activating the new CI parity gate avoided churn:** Completing `T35-10` (`17/17` `allowedSubagents:` update) before `T35-11` (promoting Check 4 into `ci-validate-personas.sh`) ensured every intermediate step stayed green.
- **CI runners close local tool gaps cleanly:** `pwsh` was absent on the Linux development host (producing a clean `[WARN]` in `ci-test.sh`), while GitHub Actions `Skill Lint` executed and passed the native PowerShell AST parse check on `install.ps1` in PR #28 (`1m30s`).
- **Disjoint parallel workstreams accelerated Phase 35 delivery:** After `T35-01`, workstreams `T35-02`, `T35-03`, `T35-05`, `T35-06`, and `T35-09` (and subsequently `T35-04`, `T35-07`, and `T35-08`) executed cleanly on non-overlapping files.

---

## 5. Deviations from Initial Plan

- **Two-PR closeout flow:** Release PR #28 carried `T35-01`–`T35-15` and was rebase-merged into `main` (`e68e3c7`..`ce7f70c`) after all 3 GitHub Actions checks passed (`Skill Eval` 1m17s, `Agent Persona Lint` 13s, `Skill Lint` 1m30s incl. `pwsh` AST check on `install.ps1`) before tagging `v1.29.0`; freeze-in-place updates, `V35-14`–`V35-16` sign-off, and `notes.md` (`T35-16`) landed on follow-up closeout branch `chore/freeze-phase-35`.
- **Commit SHA rewrite on rebase merge:** Feature-branch SHAs cited in `T35-14` (`V35-01`–`V35-13` evidence) were rewritten when PR #28 rebase-merged onto `main` (`e68e3c7`..`ce7f70c`), with `ce7f70c` tagged as `v1.29.0`.

---

## 6. Risks

All six Phase 35 risks (`RSK-P35-01` through `RSK-P35-06`) were mitigated and verified before release (`specs/risk-register.md`):

- `RSK-P35-01` (unreviewed standalone `task-merge` bypass) — 🟢 Mitigated (lightweight pre-merge guardrails verify review approval and phase-PR gates; Confirmation Gates `C-17`/`C-19` retained).
- `RSK-P35-02` (missing Bash/PowerShell QA tools on developer hosts) — 🟢 Mitigated (`run_checks.sh` prints clean missing-tool errors and `bootstrap_qa.sh --dry-run` guides installation).
- `RSK-P35-03` (`install.sh`/`install.ps1` URL regressions between `github.com` and GHE) — 🟢 Mitigated (public GitHub defaults verified; `GH_HOST`/`REPO`/`GH_TOKEN` env overrides preserved and documented).
- `RSK-P35-04` (`allowedSubagents:` CI gate failing on intermediate edits) — 🟢 Mitigated (`T35-10` wired `17/17` before `T35-11` activated Check 4; `ci-validate-personas.sh` `Mode-parity: PASS`).
- `RSK-P35-05` (`pwsh` unavailability on local Linux hosts) — 🟢 Mitigated (`ci-test.sh` emits a clean `[WARN]` locally, and `.github/workflows/skill-lint.yml` enforces `pwsh` AST parsing on CI — verified green in PR #28).
- `RSK-P35-06` (doc/count drift across 23 skills and 17 personas) — 🟢 Mitigated (`T35-12` synced all 8 docs/`AGENTS.md`/`spec-index.md` files; zero `jfls/` defaults remaining; CI validates `23/23` skills & `17/17` personas).

Zero open `🔴` risks remain at Phase 35 close.

---

## 7. Carryover and Next Steps

Follow-up items (non-blocking, out of scope for `v1.29.0`):

1. **`scripts/release.sh` `run_sync` dry-run propagation:** Ensure `run_sync` passes `--dry-run` when `DRY_RUN=true` so dry-run invocations mirror the real sync path cleanly without relying on implicit guards.
2. **Phase 36 planning:** Use `sdd-plan` to create `specs/phases/phase-36/plan.md` directly at its permanent path (`<= 1,000` lines).
