# Phase 36 Retrospective and Snapshot Notes

**Phase:** 36 — Workspace-Scoped Installation, Apache 2.0 License Unification, `github-cli` → `gh-cli-workflows` Enhancement & `SDD Assistant` Rebrand  
**Version:** `v1.29.0` → `v1.30.0`  
**Closed On:** 2026-12-24  
**Release:** https://github.com/jflopez08/sdd-workflower-agent/releases/tag/v1.30.0  
**Release PR:** https://github.com/jflopez08/sdd-workflower-agent/pull/32  
**Snapshot Policy:** Frozen in place under `specs/phases/phase-36/` (`specs/constitution.md` §2.6)

---

## 1. Executive Summary

Phase 36 delivered workspace-scoped installation (`--workspace`/`-w` in `install.sh` and
`-Workspace` in `install.ps1` with mode-scoped `.bob/rules-sdd-assistant/` and `--clean`/`-Clean`
migration), unified the repository under Apache License 2.0 (canonical root `LICENSE`, retaining
`skills/skill-creator/LICENSE.txt` only), renamed and enhanced `skills/github-cli/` →
`skills/gh-cli-workflows/` to full parity with `skills/git-workflows/`, rebranded active
repository surfaces from `SDD Workflower` / `sdd-workflower-agent` / `sdd-workflower` to
**`SDD Assistant`** / **`sdd-assistant-agent`** / mode slug **`sdd-assistant`**
(`modes/sdd-assistant.yaml`, `rules-sdd-assistant/`), and closed Phase 35 Carryover #1
(`scripts/release.sh` `run_sync --dry-run` propagation). Net repository totals remain
**23 skills**, **17 agent personas**, **1 rule file** (`95` normative rules), and **1 custom
mode** (`sdd-assistant`), publishing release **`v1.30.0`** (`3ecd854`).

All **15 tasks (`T36-01`–`T36-15`)**, **15 validation gates (`V36-01`–`V36-15`)**, and
**15 exit criteria (`EC-36-A1`–`EC-36-F3`)** completed with zero regressions to historical
frozen snapshots (`specs/phases/phase-01/` through `specs/phases/phase-35/`) or
`phase-file-examples/`.

---

## 2. Workstream Deliverables Summary

| Workstream | Tasks | Status | Key Deliverables |
|------------|-------|--------|------------------|
| A — Governance Decisions, License Unification & Constitution | `T36-01`–`T36-03` | ✅ Complete | Recorded `DEC-P36-01`–`DEC-P36-06`, `RSK-P36-01`–`RSK-P36-06`, and `SPEC-195`–`SPEC-202` (zero historical deletions); added canonical Apache 2.0 root `LICENSE`, removed duplicate `skills/subagent-creator/LICENSE.txt`, retained `skills/skill-creator/LICENSE.txt` only; amended `specs/constitution.md` v1.20 → v1.21 and updated `specs/requirements.md` |
| B — `github-cli` → `gh-cli-workflows` Rename & Enhancement | `T36-04`–`T36-06` | ✅ Complete | Renamed `skills/github-cli/` → `skills/gh-cli-workflows/` (`SKILL.md` `343L`, subagent-free, 4 workflows; `README.md` `127L`); added `references/releases.md` & TOCs, 5 `templates/`, 4 `scripts/` (`check_gh_auth.sh`, `pr_status_summary.sh`, `test_gh_scripts.sh` `13/13` pass, `validate_skill.py`), `evals/{evals,train}.json`, and `eval-viewer/{generate_review.py,viewer.html}`; migrated `agent_personas/gh-workflows-runner.md` (fixing `reference/` → `references/`) and 20 active `skills/` files with zero remaining `github-cli` hits |
| C — `SDD Workflower` → `SDD Assistant` Rebrand & Carryover Fix | `T36-07`–`T36-08` | ✅ Complete | Renamed `modes/sdd-workflower.yaml` → `modes/sdd-assistant.yaml` (`slug: sdd-assistant`, `name: 🌱 SDD Assistant`, workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback, `17/17` `allowedSubagents:`) and rebranded `rules/sdd-rules.md` header/intro (`95` prefix-formatted rules intact); rebranded `scripts/` (Check 4 → `modes/sdd-assistant.yaml`, `ci-test.sh` wired to `gh-cli-workflows` tests), `.github/workflows/{skill-lint,agent-persona-lint}.yml`, `templates/modes/mode-template.yaml.doc.md`, and 9 active `skills/` files; fixed `scripts/release.sh` `run_sync` to pass `--dry-run` when `DRY_RUN=true` (Phase 35 Carryover #1) |
| D — Workspace-Scoped Installation, `--clean` Migration & Full Docs Sync | `T36-09`–`T36-11` | ✅ Complete | Added `--workspace`/`-w` to `install.sh` and `-Workspace` to `install.ps1` targeting `<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}` with env-var overrides, skipped `~/.bob` warnings, workspace trust/`.gitignore`/backup notes, `jflopez08/sdd-assistant-agent` defaults, and `--clean`/`-Clean` v1.30.0 migration (`github-cli`, `rules-sdd-workflower`, legacy `sdd-workflower` mode entry); synced all 6 `AGENTS.md` files, `docs/{INSTALL,ARCHITECTURE}.md`, `README.md`, `CONTRIBUTING.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-195`–`SPEC-202` → `Implemented`, `SPEC-022` → `gh-cli-workflows`) |
| E — Validation & Quality Gates | `T36-12`–`T36-13` | ✅ Complete | `ci-test.sh all` (`23/23` skills, `13/13` `gh-cli-workflows` tests, `17/17` personas, `21/21` `validate_agent.py` tests, `15/15` shell syntax), `ci-lint.sh` (`23/23` skills, `10/10` phase specs, `95` rules), `ci-validate.sh` (`23/23`), and `ci-validate-personas.sh` (`17/17`, `Mode-parity: PASS`) all exit `0`; temp-workspace `install.sh --workspace ... --clean` smoke test passed (`23` skills, `17` agents, `['keep-me', 'sdd-assistant']`, no `.bob/settings`); `release.sh --dry-run 1.30.0` exited `0` with clean tree; 2 license files, `plan.md` `166L` / `tasks.md` `671L` (`<= 1000`), empty frozen diff; `V36-01`–`V36-12` marked `✅ PASS` and `RSK-P36-01`–`RSK-P36-06` marked `🟢 Mitigated` |
| F — Release `v1.30.0` & Freeze-in-Place Closeout | `T36-14`–`T36-15` | ✅ Complete | Bumped `VERSION` and `README.md` `Current Version` to `1.30.0`, synced `23/23` `SKILL.md` files, updated `CHANGELOG.md` (`[v1.30.0]`) and `release-notes/RELEASE_NOTES.md` (`validate-changelog.sh` OK, `release.sh --dry-run 1.30.0` exit `0`), passed all 3 GitHub Actions checks (incl. `pwsh` AST & `modes/sdd-assistant.yaml` parity) and rebase-merged PR `#32` (`a0daf36`..`3ecd854`), published tag `v1.30.0` & GitHub release via `./scripts/release.sh 1.30.0`, closed `V36-13`–`V36-15` (`15/15`), froze Phase 36 in place, wrote `notes.md`, and updated `specs/plan.md`, `specs/phases/README.md`, and `DEC-P36-06` |

---

## 3. Key Technical Achievements

- **Workspace-scoped installation with mode isolation & clean migration:** Both `install.sh` (`--workspace`/`-w`) and `install.ps1` (`-Workspace`) now target Bob's exact project layout (`<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}`), avoiding workspace-wide `.bob/rules/` leakage into unrelated modes, preserving explicit env-var overrides, emitting workspace trust and `.gitignore`/backup guidance, and retiring legacy `github-cli`, `rules-sdd-workflower/`, and `sdd-workflower` mode entries cleanly under `--clean`/`-Clean`.
- **Full `gh-cli-workflows` parity with `git-workflows`:** Renamed `skills/github-cli/` to `skills/gh-cli-workflows/` (`SKILL.md` `343/500` lines, 4 workflows, subagent-free per `DEC-P31-01`) and added `references/releases.md` + `## Contents` TOCs, 5 `templates/`, 4 `scripts/` (with `13/13` passing offline unit tests wired into `ci-test.sh`), `evals/{evals,train}.json`, and `eval-viewer/{generate_review.py,viewer.html}`.
- **Clean active-surface rebrand with immutable history:** Migrated brand, repository defaults, mode (`modes/sdd-assistant.yaml`, `slug: sdd-assistant`), rules directory (`rules-sdd-assistant/`), scripts, CI workflows, templates, active skills, and all 6 `AGENTS.md` files to `SDD Assistant` / `sdd-assistant-agent` while leaving frozen `specs/phases/phase-01/`–`phase-35/`, `phase-file-examples/`, and historical `CHANGELOG.md`/`decisions.md` entries untouched.
- **Repository-wide Apache 2.0 license unification & dry-run sync fix:** Added canonical root `LICENSE` (keeping `skills/skill-creator/LICENSE.txt` only for Apache 2.0 §4(a) standalone packaging and deleting duplicate `skills/subagent-creator/LICENSE.txt`), and fixed `scripts/release.sh` `run_sync` to propagate `--dry-run` when `DRY_RUN=true` (closing Phase 35 Carryover #1).

---

## 4. Lessons Learned

- **Mode-scoped rule directories preserve coexistence in shared repositories:** Installing SDD rules to `.bob/rules-sdd-assistant/` (never `.bob/rules/`) and loading workspace-first with global fallback prevents SDD rules from bleeding into non-SDD Bob modes while keeping per-project overrides reliable.
- **CI runners close local tool gaps cleanly:** As in Phase 35, `pwsh` was unavailable on the local Linux host, whereas GitHub Actions `Skill Lint` executed and passed the native PowerShell AST parse check on `install.ps1` in PR `#32` (`1m27s`).
- **Disjoint parallel tiers kept a wide rename clean and low-conflict:** Sequencing `T36-01` → (`T36-02`, `T36-03`, `T36-04`) → (`T36-05`, `T36-06`, `T36-07`) → (`T36-08`, `T36-09`, `T36-10`) → `T36-11` kept concurrent edits cleanly separated and enabled full CI parity before release.

---

## 5. Deviations from Initial Plan

- **Two-PR closeout flow:** Release PR `#32` carried `T36-01`–`T36-14` (plus planning commit) and was rebase-merged into `main` (`a0daf36`..`3ecd854`) after all 3 GitHub Actions checks passed (`Agent Persona Lint` `16s`, `Skill Eval` `1m15s`, `Skill Lint` `1m27s` incl. `pwsh` AST check on `install.ps1`) before tagging `v1.30.0`; freeze-in-place updates, `V36-13`–`V36-15` sign-off, and `notes.md` (`T36-15`) landed on follow-up closeout branch `chore/freeze-phase-36`.
- **Commit SHA rewrite on rebase merge:** Feature-branch SHAs cited in `T36-13` (`V36-01`–`V36-12` evidence) were rewritten when PR `#32` rebase-merged onto `main` (`a0daf36`..`3ecd854`), with `3ecd854` tagged as `v1.30.0`.
- **GitHub repository slug rename deferred to settings action:** Active repository files, docs, and installer defaults were updated to `jflopez08/sdd-assistant-agent` and `v1.30.0` was published cleanly, while renaming the GitHub repository slug itself (`jflopez08/sdd-workflower-agent` → `jflopez08/sdd-assistant-agent`) remains a follow-up maintainer action in GitHub repository settings (GitHub automatically redirects the old slug).

---

## 6. Risks

All six Phase 36 risks (`RSK-P36-01` through `RSK-P36-06`) were mitigated and verified before release (`specs/risk-register.md`):

- `RSK-P36-01` (incomplete rename breaking CI or installers) — 🟢 Mitigated (all active surfaces migrated with zero stray `github-cli`/`sdd-workflower` hits; `ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, and `ci-validate-personas.sh` all exit `0`).
- `RSK-P36-02` (stale global rules or `.bob/rules/` mode leakage in workspace installs) — 🟢 Mitigated (`modes/sdd-assistant.yaml` resolves workspace-first; `install.sh`/`install.ps1` target `.bob/rules-sdd-assistant/` exclusively; temp-workspace e2e smoke test passed).
- `RSK-P36-03` (backup `.bak.*` Git clutter in workspace repos) — 🟢 Mitigated (both installers emit workspace trust, backup, and `.gitignore` guidance; `docs/INSTALL.md` and `README.md` synced).
- `RSK-P36-04` (breaking upgrades for existing `sdd-workflower` / `github-cli` users) — 🟢 Mitigated (`install.sh --clean` and `install.ps1 -Clean` retire `github-cli`, `rules-sdd-workflower/`, and legacy `sdd-workflower` mode entries; seeded workspace smoke test passed; upgrade guide shipped in `CHANGELOG.md` and `RELEASE_NOTES.md`).
- `RSK-P36-05` (accidental edits to frozen historical snapshots) — 🟢 Mitigated (`git diff --name-status a15b783 -- specs/phases/phase-01 specs/phases/phase-35 phase-file-examples` returned empty).
- `RSK-P36-06` (`gh-cli-workflows` exceeding 500 lines or failing skill/test validation) — 🟢 Mitigated (`SKILL.md` `343/500` lines, TOCs/templates/scripts/evals/eval-viewer added, offline `test_gh_scripts.sh` `13/13` pass, `PASS: gh-cli-workflows`).

Zero open `🔴` risks remain at Phase 36 close.

---

## 7. Carryover and Next Steps

Follow-up items (non-blocking, out of scope for `v1.30.0`):

1. **GitHub repository slug rename:** Complete the maintainer rename from `jflopez08/sdd-workflower-agent` to `jflopez08/sdd-assistant-agent` in GitHub repository settings (GitHub automatically redirects the old slug to preserve existing remotes and links).
2. **`install.ps1` end-to-end runtime verification on Windows/PowerShell:** Execute a live `-Workspace` + `-Clean` integration smoke test on a Windows or PowerShell-enabled runner when available (AST syntax is already enforced in CI via `Skill Lint`).
3. **Phase 37 planning:** Use `sdd-plan` to create `specs/phases/phase-37/plan.md` directly at its permanent path (`<= 1,000` lines).
