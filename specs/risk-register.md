# SDD Workflow Skills — Risk Register

**Version:** 2.12 (Phase 45 — v1.39.0 target; 0 open 🔴 risks)
**Scope:** Phases 1–45 — Skill Metadata, Tooling, Mode Orchestration, Skill Template Alignment, Bob Custom Agent Alignment, Subagent-Free Skills, 8-Skill SDD Lifecycle, Permanent Phase Directories, Branch-per-Phase Workflow, Rules Consolidation, Unified Git Workflows, Agent Persona Consolidation, Task Personas & `allowedSubagents` Mode Configuration, `task-review`/`task-merge` Split, Bash & PowerShell QA Skills/Personas, CI Parity Gates & Public GitHub Alignment, Workspace-Scoped Installation, Apache 2.0 License Unification, `gh-cli-workflows` Enhancement, `SDD Assistant` Rebrand, Issue Remediation (`#38`–`#50`), Built-In Subagent Support, Surgical Installer Uninstall, Issue Remediation (`#55`–`#70`), DRY Consolidation & Post-Install Portability, Issue Remediation (`#74`–`#82`), OS-Aware Command Parity & Extended Portability, Issue Remediation (`#86`–`#94`), DRY Rule Scoping, Release Portability & Ownership Alignment, Issue Remediation (`#98`–`#110`), GitHub Issue-to-Plan Workflow & Runtime Contract Alignment, Issue Remediation (`#114`–`#120`) & Post-Phase-41 Contract Alignment, Issue Remediation (`#124`–`#136`) & Mode/Rules/Naming Contract Alignment, End-to-End GitHub Issue Lifecycle, Portable Triage Helper & SDD Traceability (`#138`–`#143`, `#146`–`#152`), Issue Remediation (`#157`–`#162`), Named Confirmation Gates & Literal Mode Block Scalars
**Review cycle:** At each phase boundary, or after any release incident.

> Cross-reference: [`plan.md` — Risks & Tradeoffs](plan.md#risks--tradeoffs) contains
> the technical risk inventory. This register adds tracking state, task linkage, and
> validation gates.

---

## Status Legend

| Status | Meaning |
|--------|---------|
| 🟢 Mitigated | Control is in place and verified |
| 🟡 Monitored | Control exists but requires ongoing observation |
| 🔵 Accepted | Risk acknowledged; no active mitigation planned |
| 🔴 Open | No mitigation in place; action required |
| ⏸ Deferred | Mitigation planned for future work |

---

## Severity & Probability Scale

| Rating | Severity | Probability |
|--------|----------|-------------|
| H | High — skill broken or version drift visible to users | High — likely within 90 days |
| M | Medium — degraded experience, recoverable | Medium — possible within 90 days |
| L | Low — minor friction, no user impact | Low — unlikely within 90 days |

---

## Risk Index

| ID | Title | Severity | Probability | Status | Mitigating Task(s) | Validation Gate |
|----|-------|----------|-------------|--------|--------------------|-----------------|
| [R-01](#r-01-sed-portability) | `sed` behavior differs macOS vs Linux | M | M | 🟢 Mitigated | T1-14 (use python3) | [V-R01](#validation-gate-v-r01) |
| [R-02](#r-02-skill-body-truncation) | SKILL.md body accidentally truncated | H | L | 🟢 Mitigated | T1-14 (frontmatter-only patch), T1-16 | [V-R02](#validation-gate-v-r02) |
| [R-03](#r-03-new-skills-miss-audit) | New skills added after audit miss metadata fields | M | M | 🟡 Monitored | DEC-007 (`skill-creator` consultation), Phase 2 CI lint gate | [V-R03](#validation-gate-v-r03) |
| [R-04](#r-04-version-line-in-body) | `version:` appears in skill body (not frontmatter) | L | L | 🟢 Mitigated | T1-14 (boundary-aware parser) | [V-R04](#validation-gate-v-r04) |
| [R-05](#r-05-release-engineer-skips-sync) | Release engineer forgets to run sync script | M | M | 🟡 Monitored | T1-18 (sync in release-publish) | [V-R05](#validation-gate-v-r05) |
| [R-06](#r-06-version-file-divergence) | VERSION file diverges from latest git tag | M | L | 🟡 Monitored | Release-publish skill writes VERSION first | [V-R06](#validation-gate-v-r06) |
| [R-07](#r-07-poorly-authored-agent-persona) | Agent persona added to `agents/` without `persona-creator` | M | L | 🟡 Monitored | DEC-008 (`subagent-creator` consultation; formerly `persona-creator`) | [V-R07](#validation-gate-v-r07) |
| [R-08](#r-08-validate_commitpy-rejects-non-standard-scopes-used-by-the-project) | `validate_commit.py` rejects non-standard scopes | M | M | 🟢 Mitigated | Advisory-only scope check; T9-05 delivered | [V-R08](#validation-gate-v-r08) |
| [R-09](#r-09-advisory-main-branch-warning-creates-false-sense-of-safety) | Advisory main-branch warning creates false sense of safety | L | L | 🔵 Accepted | `references/branch-strategy.md` clarifies remote is authoritative; T9-02 delivered | [V-R09](#validation-gate-v-r09) |
| [R-10](#r-10-advisory-main-branch-warning-false-sense-of-safety-for-teams-using-branch-protection) | Advisory warning creates false sense of safety for teams using remote branch protection | L | L | 🔵 Accepted | `references/branch-strategy.md` documents that remote branch protection is the authoritative gate; T9-02 delivered | [V-R10](#validation-gate-v-r10) |
| [R-11](#r-11-golangci-lint-version-divergence) | `golangci-lint` version installed by `bootstrap_qa.sh` diverges from template | M | M | 🟡 Monitored | Script pins minimum version; template header documents requirement; T10-08 delivered | [V-R11](#validation-gate-v-r11) |
| [R-12](#r-12-go-qa-runner-non-compiling-module) | `go-qa-runner` invoked against a module that does not compile | M | M | 🟡 Monitored | `run_checks.sh` runs `go build ./...` pre-flight; agent schema includes Blocking Issues section; T10-09, T10-10 delivered | [V-R12](#validation-gate-v-r12) |
| [R-13](#r-13-clippy-version-divergence) | `clippy.toml` lint entry unsupported by installed `clippy` version | M | M | 🟡 Monitored | Template header documents minimum Rust toolchain version; `bootstrap_qa.sh` ensures toolchain components present; T11-07, T11-10 delivered | [V-R13](#validation-gate-v-r13) |
| [R-14](#r-14-rust-qa-runner-non-compiling-workspace) | `rust-qa-runner` invoked against a workspace that does not compile | M | M | 🟡 Monitored | `run_checks.sh` runs `cargo check` pre-flight; agent schema includes `blocking_issues` section; T11-11, T11-12 delivered | [V-R14](#validation-gate-v-r14) |
| [R-15](#r-15-bootstrap_qash-venv-path-conflict) | `bootstrap_qa.sh` creates `.venv` that conflicts with project's existing venv | M | M | 🟡 Monitored | Script checks `VIRTUAL_ENV` first; `--venv <path>` provides explicit override; T12-10 delivered | [V-R15](#validation-gate-v-r15) |
| [R-16](#r-16-ruff-target-version-incompatibility) | `ruff.toml` template rules incompatible with legacy Python 2-era code | L | L | 🔵 Accepted | Template documents `target-version` field; `references/linting-config.md` covers per-file ignore patterns; T12-07, T12-03 delivered | [V-R16](#validation-gate-v-r16) |
| [R-17](#r-17-setup_hookssh-overwrites-existing-hooks) | `setup_hooks.sh` silently overwrites user-authored git hooks | M | M | 🟡 Monitored | Script checks for existing hook, warns before overwriting, backs up to `<hook>.bak`; T13-07 delivered | [V-R17](#validation-gate-v-r17) |
| [R-18](#r-18-validate_commitsh-rejects-legitimate-commits) | `validate_commit.sh` rejects locally valid commit formats as non-conforming | M | L | 🟡 Monitored | Configurable scope allowlist; `--advisory` flag available; T13-08 delivered | [V-R18](#validation-gate-v-r18) |
| [R-19](#r-19-validate_commitsh-format-drift-from-validate_commitpy) | `validate_commit.sh` rules drift from `validate_commit.py` over time | M | M | 🟡 Monitored | T13-15 aligns both validators; shared `commits.md` reference is the authoritative source of truth | [V-R19](#validation-gate-v-r19) |
| [R-20](#r-20-template-mandatory-sections-push-near-limit-skillmd-files-over-500-lines) | Adding `## ⚠️ Mandatory Rules` and `## Subagent Delegation` pushes near-limit `SKILL.md` files over 500 lines | H | H | 🟢 Mitigated | T29-01 audits line headroom; T29-07 extracts excess prose into `references/` | [V-R20](#validation-gate-v-r20) |
| [R-21](#r-21-blind-template-restructuring-degrades-external-origin-skills) | Blind template restructuring degrades workflows in external-origin skills (`persona-creator`, `skill-creator`, `github-cli`) | M | M | 🟢 Mitigated | T29-02 confirmation gate (`DEC-P29-02`) selects full vs. targeted alignment per skill | [V-R21](#validation-gate-v-r21) |
| [R-22](#r-22-upstream-template-placeholders-or-tiered-paths-leak-into-skills) | Upstream `support-troubleshooter-agent` personas or tiered `skills/<tier>/` paths leak from `templates/skills/` into `skills/` | H | M | 🟢 Mitigated | T29-06 portability grep checks and T29-08 / T29-12 `ci-validate-openers.sh` enforcement | [V-R22](#validation-gate-v-r22) |
| [R-23](#r-23-subagent-guidemd-opener-or-referencesmd-toc-anchor-regressions) | Bulk edits to `references/subagent-guide.md` and `references/*.md` `## Contents` TOCs introduce opener failures or broken anchors | M | M | Superseded / Closed (Phase 31 — `subagent-guide.md` retired) | T29-08 runs `ci-validate-openers.sh` per batch; T29-09 verifies `#anchor` targets mechanically | [V-R23](#validation-gate-v-r23) |
| [R-24](#r-24-dangling-persona-creator-references-after-rename-to-subagent-creator) | Renaming `skills/persona-creator` → `skills/subagent-creator` leaves dangling references in skills, rules, `AGENTS.md`, or `specs/constitution.md` | M | M | 🟢 Mitigated | T30-01/T30-02 run repo-wide exclusion grep; T30-12 updates all scoped `AGENTS.md` files in same PR | [V-R24](#validation-gate-v-r24) |
| [R-25](#r-25-inline-yaml-lists-silently-ignored-by-bob-at-runtime) | Inline YAML lists (`groups: [read]`) slip into `agent_personas/*.md` or `subagent-creator` examples and are silently ignored by Bob at runtime | H | M | 🟢 Mitigated | T30-05/T30-09 enforce raw-text block-list detection in `validate_agent.py` with unit tests | [V-R25](#validation-gate-v-r25) |
| [R-26](#r-26-drift-between-scriptsvalidate_agentpy-and-skillssubagent-creatorscriptsvalidate_agentpy) | Drift between `scripts/validate_agent.py` and `skills/subagent-creator/scripts/validate_agent.py` | M | M | 🟢 Mitigated | T30-09 synchronizes both copies; T30-10 enforces diff parity in `scripts/ci-validate-personas.sh` | [V-R26](#validation-gate-v-r26) |
| [R-27](#r-27-expanding-skillssubagent-creatorskillmd-exceeds-500-line-cap) | Expanding `skills/subagent-creator/SKILL.md` with all 10 groups, 7 frontmatter fields, and full tool catalogue exceeds the 500-line cap | H | H | 🟢 Mitigated | T30-04 keeps `SKILL.md` concise and places exhaustive `groups`/`allowTools`/`denyTools` tables in `references/tooling-and-evals.md` | [V-R27](#validation-gate-v-r27) |
| [R-28](#r-28-stale-bobskillspersona-creator-left-on-user-machines-after-upgrade) | Existing users with `~/.bob/skills/persona-creator/` installed retain a stale copy alongside `subagent-creator` after upgrading to `v1.24.0` | L | M | 🟢 Mitigated | T30-14 documents rename and manual cleanup note in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` | [V-R28](#validation-gate-v-r28) |
| [R-29](#r-29-overly-strict-allowtools--denytools-validation-rejects-mcp-server-tool-names) | Overly strict `allowTools` / `denyTools` validation rejects valid MCP server tool names | M | M | 🟢 Mitigated | T30-05/T30-09 validate built-in names against `core-concepts/tools` and allow MCP tool names when `mcp` is in `groups` | [V-R29](#validation-gate-v-r29) |
| [R-30](#r-30-removing-subagent-delegation-leaves-incomplete-steps-or-dangling-references) | Removing `## Subagent Delegation` from 13 skills leaves incomplete workflow steps or dangling references to `subagent-guide.md` / `companion-skills.md` | H | M | 🟢 Mitigated | T31-05/T31-06 ensure every step is self-contained inline and run repo-wide grep for removed tokens | [V-R30](#validation-gate-v-r30) |
| [R-31](#r-31-deleting-ci-validate-openerssh-breaks-skill-lintyml-or-ci-testsh) | Deleting `scripts/ci-validate-openers.sh` breaks `.github/workflows/skill-lint.yml` or `scripts/ci-test.sh` | M | M | 🟢 Mitigated | T31-08/T31-09 update `.github/workflows/skill-lint.yml`, `scripts/ci-test.sh`, and `scripts/AGENTS.md` before local CI verification | [V-R31](#validation-gate-v-r31) |
| [R-32](#r-32-validate-skillsh-rejects-subagent-creatorskillmd-for-spawn_subagent-mention) | `scripts/validate-skill.sh` rejects `skills/subagent-creator/SKILL.md` if it mentions `spawn_subagent` while documenting Bob's tool groups | M | M | 🟢 Mitigated | T31-03/T31-07 keep exhaustive tool-name listings (including `spawn_subagent`) in `skills/subagent-creator/references/tooling-and-evals.md` (`DEC-P31-03`) | [V-R32](#validation-gate-v-r32) |
| [R-33](#r-33-constitutionmd-and-skill-creator-drift-from-new-validator-checks) | `specs/constitution.md` and `skills/skill-creator/` drift out of sync with the new subagent-free validator checks | M | M | 🟢 Mitigated | T31-04/T31-10 update `specs/constitution.md`, `templates/skills/`, and `skills/skill-creator/` in the same PR and verify with `validate-skill.sh` 20/20 | [V-R33](#validation-gate-v-r33) |
| [R-34](#r-34-stale-subagent-guidemd-or-companion-skillsmd-left-on-user-machines-after-upgrade) | Users upgrading to `v1.25.0` retain stale `references/subagent-guide.md` or `references/companion-skills.md` files in `~/.bob/skills/<skill>/references/` | L | M | 🟢 Mitigated | T31-12 documents removed reference files and clean-reinstall (`--clean`) note in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` | [V-R34](#validation-gate-v-r34) |
| RSK-P32-01 | Stale legacy skill installs left in `~/.bob/skills/` on upgrade (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`) | M | H | 🟢 Mitigated | T32-13 verifies `--clean` installer support; T32-17 documents `--clean` upgrade guidance in `CHANGELOG.md` and `RELEASE_NOTES.md` | [V-RSK-P32-01](#validation-gate-v-rsk-p32-01) |
| RSK-P32-02 | Legacy repositories using root `specs/tasks.md` fail to resolve active tasks | M | M | 🟢 Mitigated | T32-05–T32-07, T32-09–T32-10, T32-12 implement Step 3 fallback to root `specs/tasks.md` with migration hint | [V-RSK-P32-02](#validation-gate-v-rsk-p32-02) |
| RSK-P32-03 | Multi-active-phase ambiguity during status header scan | M | L | 🟢 Mitigated | T32-06, T32-09, T32-12 enforce deterministic 3-step resolution and `ask_followup_question` disambiguation when multiple phases are active | [V-RSK-P32-03](#validation-gate-v-rsk-p32-03) |
| RSK-P32-04 | Phase `plan.md` or `tasks.md` breaches the 1,000-line ceiling (`NN >= 32`) | H | M | 🟢 Mitigated | T32-05, T32-06, T32-09 enforce limit procedurally; T32-14 adds CI check in `scripts/ci-lint.sh`; T32-15 audits Phase 32 line counts | [V-RSK-P32-04](#validation-gate-v-rsk-p32-04) |
| RSK-P32-05 | Mode or persona drift vs. the 8-skill SDD lifecycle and freeze-in-place paths | M | M | 🟢 Mitigated | T32-02 aligns 5 SDD personas (`ci-validate-personas.sh`); T32-13 updates `modes/sdd-workflower.yaml` with zero deprecated-skill references | [V-RSK-P32-05](#validation-gate-v-rsk-p32-05) |
| RSK-P32-06 | Eval fixture staleness (pre-Phase-31 subagent assertions remain in `evals/evals.json`) | L | M | 🟢 Mitigated | T32-09, T32-10, T32-12 refresh `evals/evals.json` in `sdd-status`, `sdd-rotate-phase`, and `task-verify` | [V-RSK-P32-06](#validation-gate-v-rsk-p32-06) |
| RSK-P33-01 | Stale numbered rule files (`01-critical.md`–`04-documentation.md`) left on user machines on upgrade | M | H | 🟢 Mitigated | T33-09 (`--clean`/`-Clean`), T33-11 (dry-run audit), T33-13 (release notes) | [V-RSK-P33-01](#validation-gate-v-rsk-p33-01) (`V33-08`, `V33-11`, `V33-14`) |
| RSK-P33-02 | Stale retired skills (`quick-commit`, `task-commit`) and persona (`quick-commit-agent.md`) left on user machines on upgrade | M | H | 🟢 Mitigated | T33-09 (`--clean`/`-Clean`), T33-11 (dry-run audit), T33-13 (release notes) | [V-RSK-P33-02](#validation-gate-v-rsk-p33-02) (`V33-08`, `V33-11`, `V33-14`) |
| RSK-P33-03 | `skills/git-workflows/SKILL.md` exceeding 500-line ceiling during 3-way merge | H | M | 🟢 Mitigated | T33-04 (extract verbose prose to `references/`), T33-11 (line-count & CI audit) | [V-RSK-P33-03](#validation-gate-v-rsk-p33-03) (`V33-03`, `V33-10`) |
| RSK-P33-04 | Rebase conflict amplification on long-lived multi-commit phase branches | M | M | 🟢 Mitigated | T33-04 (periodic sync & worktrees), T33-06 (`--strategy rebase\|squash\|merge`) | [V-RSK-P33-04](#validation-gate-v-rsk-p33-04) (`V33-03`, `V33-05`) |
| RSK-P33-05 | Shared root living-file merge conflicts across concurrent phase branches | M | M | 🟢 Mitigated | T33-07 (deferral guardrails & scoped IDs), T33-08 (two-stage `sdd-rotate-phase`) | [V-RSK-P33-05](#validation-gate-v-rsk-p33-05) (`V33-06`, `V33-07`) |
| RSK-P33-06 | Dangling `quick-commit`/`task-commit`/`quick-commit-agent`/numbered-rule references in evals, mode, or docs | M | H | 🟢 Mitigated | T33-06, T33-07, T33-09, T33-10, T33-11 (repo-wide grep & CI validation) | [V-RSK-P33-06](#validation-gate-v-rsk-p33-06) (`V33-05`, `V33-06`, `V33-08`, `V33-09`, `V33-10`) |
| RSK-P34-01 | Stale retired personas (`sdd-status-analyzer.md`, `release-preflight-{clean-tree,tag-check,test-suite}.md`) left on user machines on upgrade | M | H | 🟢 Mitigated | T34-09 (`--clean`/`-Clean`), T34-11 (dry-run audit), T34-13 (release notes) | [V-RSK-P34-01](#validation-gate-v-rsk-p34-01) (`V34-08`, `V34-10`, `V34-13`) |
| RSK-P34-02 | `task-implementer` over-broad tool or unconfirmed git mutation risk | H | M | 🟢 Mitigated | T34-07 (least-privilege `groups:` & confirmation-gate guard), T34-11 (CI persona validation) | [V-RSK-P34-02](#validation-gate-v-rsk-p34-02) (`V34-06`, `V34-10`) |
| RSK-P34-03 | `allowedSubagents` YAML schema mismatch with IBM Bob | H | M | 🟢 Mitigated | T34-09 (flat block-list syntax & PyYAML parity check), T34-11 (mode validation) | [V-RSK-P34-03](#validation-gate-v-rsk-p34-03) (`V34-08`, `V34-10`) |
| RSK-P34-04 | Loss of per-task status output after retiring `sdd-status-analyzer.md` | M | M | 🟢 Mitigated | T34-03 (`scope: "status-only"`, `tasks`/`in_progress_ids`/`next_pending_id` & Step 1.5 in `sdd-spec-validator.md`), T34-11 (CI validation) | [V-RSK-P34-04](#validation-gate-v-rsk-p34-04) (`V34-03`, `V34-10`) |
| RSK-P34-05 | Dangling references to retired personas in docs, mode, or `AGENTS.md` | M | H | 🟢 Mitigated | T34-09 (mode cleanup), T34-10 (docs & `AGENTS.md` sync), T34-11 (repo-wide grep & CI validation) | [V-RSK-P34-05](#validation-gate-v-rsk-p34-05) (`V34-08`, `V34-09`, `V34-10`) |
| RSK-P34-06 | Rule omission or ID drift during mode-to-rules consolidation and `- (Letter-##)` prefix reformatting | H | M | 🟢 Mitigated | T34-08 (preserve 91 IDs + append `C-20`, `D-24`–`D-26` = 95 rules; prefix regex check), T34-09 (mode trim), T34-11 (CI audit) | [V-RSK-P34-06](#validation-gate-v-rsk-p34-06) (`V34-07`, `V34-08`, `V34-10`) |
| RSK-P35-01 | Unreviewed standalone `task-merge` bypass risk | H | M | 🟢 Mitigated | T35-04 (lightweight pre-merge guardrails: review-status prompt, `BLOCKED` halt, phase-PR gate), T35-10 (Stage 5 `task-review` → `C-17` → `task-merge`) | [V-RSK-P35-01](#validation-gate-v-rsk-p35-01) (`V35-04`, `V35-09`, `V35-12`) |
| RSK-P35-02 | Missing Bash/PowerShell QA tools (`shellcheck`, `shfmt`, `bats`, `pwsh`, `PSScriptAnalyzer`, `Pester`) on developer hosts | M | H | 🟢 Mitigated | T35-05 (`qa-bash` `run_checks.sh` graceful missing-tool reporting & `bootstrap_qa.sh`), T35-06 (`qa-powershell` graceful missing-tool reporting & `bootstrap_qa.sh`) | [V-RSK-P35-02](#validation-gate-v-rsk-p35-02) (`V35-05`, `V35-06`) |
| RSK-P35-03 | `install.sh`/`install.ps1` URL regressions between `github.com` and GHE hosts | M | M | 🟢 Mitigated | T35-09 (default `github.com`/`jflopez08/sdd-workflower-agent`, retain `GH_HOST`/`REPO`/`GH_TOKEN` overrides), T35-12 (`docs/INSTALL.md` sync), T35-13 (dry-run audit) | [V-RSK-P35-03](#validation-gate-v-rsk-p35-03) (`V35-08`, `V35-11`, `V35-12`) |
| RSK-P35-04 | `allowedSubagents:` CI gate failing on intermediate edits | M | M | 🟢 Mitigated | T35-10 (update `allowedSubagents:` to 17/17 before enabling CI check), T35-11 (promote Check 4 to `ci-validate-personas.sh`) | [V-RSK-P35-04](#validation-gate-v-rsk-p35-04) (`V35-09`, `V35-10`) |
| RSK-P35-05 | `pwsh` unavailability on local Linux hosts | L | H | 🟢 Mitigated | T35-11 (conditional `pwsh` check with `[WARN]` in `ci-test.sh`; unconditional check in `.github/workflows/skill-lint.yml`) | [V-RSK-P35-05](#validation-gate-v-rsk-p35-05) (`V35-10`, `V35-14`) |
| RSK-P35-06 | Doc/count drift across 23 skills and 17 personas | M | M | 🟢 Mitigated | T35-02 (`constitution.md` v1.20), T35-12 (scoped `AGENTS.md`, `docs/`, `README.md`, `spec-index.md`), T35-13 (full CI & grep audit) | [V-RSK-P35-06](#validation-gate-v-rsk-p35-06) (`V35-02`, `V35-11`, `V35-12`) |
| RSK-P36-01 | Incomplete rename (`sdd-workflower` / `github-cli`) breaking CI or installers | H | M | 🟢 Mitigated | T36-04, T36-06, T36-07, T36-08, T36-09, T36-10, T36-11, T36-12 | [V-RSK-P36-01](#validation-gate-v-rsk-p36-01) (`V36-04`, `V36-06`, `V36-07`, `V36-08`, `V36-12`) |
| RSK-P36-02 | Stale global rules or `.bob/rules/` mode leakage in workspace installs | H | M | 🟢 Mitigated | T36-07 (workspace-first rule resolution), T36-09 (`install.sh --workspace` → `.bob/rules-sdd-assistant/`), T36-10 (`install.ps1 -Workspace`), T36-12 (e2e test) | [V-RSK-P36-02](#validation-gate-v-rsk-p36-02) (`V36-07`, `V36-09`, `V36-10`, `V36-12`) |
| RSK-P36-03 | Backup `.bak.*` Git clutter in workspace repos | L | M | 🟢 Mitigated | T36-09 (`install.sh` backup/overwrite & `.gitignore` guidance), T36-10 (`install.ps1` parity), T36-11 (`docs/INSTALL.md` guidance) | [V-RSK-P36-03](#validation-gate-v-rsk-p36-03) (`V36-09`, `V36-10`, `V36-11`) |
| RSK-P36-04 | Breaking upgrades for existing `sdd-workflower` / `github-cli` users | M | H | 🟢 Mitigated | T36-09 (`--clean` migration), T36-10 (`-Clean` migration), T36-12 (seeded `--clean` test), T36-14 (`CHANGELOG.md` & `RELEASE_NOTES.md`) | [V-RSK-P36-04](#validation-gate-v-rsk-p36-04) (`V36-09`, `V36-10`, `V36-12`, `V36-14`) |
| RSK-P36-05 | Accidental edits to frozen historical snapshots | H | M | 🟢 Mitigated | T36-08 (exclusion-safe rebrand), T36-11 (living docs only), T36-12 (`git diff` frozen-history audit) | [V-RSK-P36-05](#validation-gate-v-rsk-p36-05) (`V36-08`, `V36-11`, `V36-12`) |
| RSK-P36-06 | `gh-cli-workflows` exceeding 500 lines or failing skill/test validation | H | M | 🟢 Mitigated | T36-04 (`SKILL.md <= 500` lines), T36-05 (`references/` TOCs, `scripts/` offline tests, `evals/`), T36-12 (full CI suite) | [V-RSK-P36-06](#validation-gate-v-rsk-p36-06) (`V36-04`, `V36-05`, `V36-12`) |
| RSK-P37-01 | CI Check 4 regression from built-in `explore`/`general` subagents | H | M | 🟢 Mitigated | T37-03 (allow-list `explore`/`general` in `ci-validate-personas.sh` Check 4, verify 19 entries), T37-12 (full CI suite) | [V-RSK-P37-01](#validation-gate-v-rsk-p37-01) (`V37-03`, `V37-11`) |
| RSK-P37-02 | Accidental deletion of user skills/personas/modes during `--uninstall` | H | M | 🟢 Mitigated | T37-08 (`install.sh` surgical removal), T37-09 (`install.ps1` parity), T37-10 (`test_install_uninstall.sh` preservation tests) | [V-RSK-P37-02](#validation-gate-v-rsk-p37-02) (`V37-08`, `V37-09`) |
| RSK-P37-03 | `ci-lint.sh` Pass 4 breakage from `rules/sdd-rules.md` reorganization | H | M | 🟢 Mitigated | T37-07 (preserve 95 rule IDs & `- (Letter-##) ` prefix format, run `ci-lint.sh`), T37-12 (full CI suite) | [V-RSK-P37-03](#validation-gate-v-rsk-p37-03) (`V37-07`, `V37-11`) |
| RSK-P37-04 | Missed `rules/sdd-rules.md` or `name: "general"` references in mode/skills/personas | M | H | 🟢 Mitigated | T37-03 (rewrite `name: "general"`), T37-05 (mode cleanup), T37-06 (skill/persona cleanup), T37-07 (rules cleanup), T37-12 (grep & CI audit) | [V-RSK-P37-04](#validation-gate-v-rsk-p37-04) (`V37-03`, `V37-05`, `V37-06`, `V37-07`) |
| RSK-P37-05 | Incomplete GitHub issue lifecycle (`#38`–`#50`) or frozen-phase edits | H | M | 🟢 Mitigated | T37-03–T37-07 (`in-progress` → closed with commit SHA), T37-12 (issue closure & `git diff` frozen-history audit) | [V-RSK-P37-05](#validation-gate-v-rsk-p37-05) (`V37-11`, `V37-12`) |
| RSK-P38-01 | DRY pointer omission breaking rule/delegation visibility (`modes/sdd-assistant.yaml`) | H | M | 🟢 Mitigated | T38-04 (single canonical definitions + explicit pointers + grep checks), T38-11 (DRYness & CI audit) | [V-RSK-P38-01](#validation-gate-v-rsk-p38-01) (`V38-04`, `V38-11`) |
| RSK-P38-02 | `modes/sdd-assistant.yaml` bloat or gate regression during Stage 3–4 / Release Pipeline reordering | H | M | 🟢 Mitigated | T38-05 (Stage 3–4 + Example 3 ordering & `--no-pr`), T38-06 (compact Shared Stage 0 + Two-Phase Release Pipeline), T38-11 (persona/CI validation) | [V-RSK-P38-02](#validation-gate-v-rsk-p38-02) (`V38-05`, `V38-06`, `V38-11`) |
| RSK-P38-03 | False positives in `scripts/ci-lint.sh` Pass 5 portability scan | M | H | 🟢 Mitigated | T38-09 (scoped Pass 5 regexes over 4 installed asset classes, testing illustrative `DEC-001` & optional `scripts/release.sh` detection), T38-11 (full CI suite) | [V-RSK-P38-03](#validation-gate-v-rsk-p38-03) (`V38-09`, `V38-11`) |
| RSK-P38-04 | Missed multi-file references for `#57`, `#59`, `#63`, `#64` | M | H | 🟢 Mitigated | T38-03 (`rules/sdd-rules.md`), T38-04 (`modes/sdd-assistant.yaml`), T38-06 (`chore/phase-<NN>-closeout`), T38-07 (`agent_personas/`), T38-08 (`skills/`), T38-11 (repo-wide grep & CI audit) | [V-RSK-P38-04](#validation-gate-v-rsk-p38-04) (`V38-03`, `V38-04`, `V38-06`, `V38-07`, `V38-08`, `V38-11`) |
| RSK-P38-05 | Incomplete `#55`–`#70` GitHub issue lifecycle or accidental edits to frozen historical phases | H | M | 🟢 Mitigated | T38-01–T38-09 (`in-progress` → closed citing commit SHAs), T38-11 (issue closure & `git diff` frozen-history audit vs `6c09798`) | [V-RSK-P38-05](#validation-gate-v-rsk-p38-05) (`V38-11`, `V38-12`) |
| RSK-P39-01 | `C-02`/`D-08` Pass 4 format or `D-21` approval breakage (`rules/sdd-rules.md`, `specs/constitution.md` §7) | H | M | 🟢 Mitigated | T39-02 (`constitution.md` v1.24 w/ `D-21` approval), T39-03 (preserve 95 rule IDs & `- (Letter-##) ` format + `ci-lint.sh`), T39-12 (full CI audit) | [V-RSK-P39-01](#validation-gate-v-rsk-p39-01) (`V39-02`, `V39-03`, `V39-12`) |
| RSK-P39-02 | `--workspace --uninstall` / `-Workspace -Uninstall` deleting shared global fallback `sdd-rules.md` | H | M | 🟢 Mitigated | T39-04 (`install.sh`, `install.ps1` isolation + `test_install_uninstall.sh` regression tests), T39-12 (full CI audit) | [V-RSK-P39-02](#validation-gate-v-rsk-p39-02) (`V39-04`, `V39-12`) |
| RSK-P39-03 | OS-awareness additions bloating `skills/*/SKILL.md` beyond `S-23` 500-line cap or leaking repo-only refs | H | H | 🟢 Mitigated | T39-09 (concise DRY inline pairs + `references/` extraction + `wc -l <= 500` & `ci-lint.sh`), T39-12 (line-limit & portability audit) | [V-RSK-P39-03](#validation-gate-v-rsk-p39-03) (`V39-09`, `V39-12`) |
| RSK-P39-04 | Extended `scripts/ci-lint.sh` Pass 5 false positives on guarded source-repo notes or `DEC-0*` examples | M | H | 🟢 Mitigated | T39-10 (scoped Pass 5 regexes allowing explicit `"source repository"` notes & `sdd-governance` `DEC-0*` exemption), T39-12 (full CI suite) | [V-RSK-P39-04](#validation-gate-v-rsk-p39-04) (`V39-10`, `V39-12`) |
| RSK-P39-05 | Incomplete `#74`–`#82` GitHub issue lifecycle or accidental edits to frozen historical phases | H | M | 🟢 Mitigated | T39-01–T39-10 (`in-progress` → closed citing commit SHAs), T39-12 (issue closure & `git diff` frozen-history audit vs `da6a6af`) | [V-RSK-P39-05](#validation-gate-v-rsk-p39-05) (`V39-12`, `V39-13`) |
| RSK-P40-01 | 18-rule conditional relocation or `D-21` Pass 4 format breakage (`rules/sdd-rules.md`, `specs/constitution.md`) | H | M | 🟢 Mitigated | T40-02 (`constitution.md` v1.25 w/ `D-21`), T40-03 (preserve 95 IDs & `- (Letter-##) ` format + `ci-lint.sh`), T40-12 (full CI audit) | [V-RSK-P40-01](#validation-gate-v-rsk-p40-01) (`V40-02`, `V40-03`, `V40-12`) |
| RSK-P40-02 | `sdd-spec-validator` `execute` scope creep beyond read-only OS-aware allow-list (`agent_personas/sdd-spec-validator.md`) | H | M | 🟢 Mitigated | T40-02 (`§7.6` allow-list contract), T40-05 (explicit Bash + PowerShell read-only allow-list & no-mutation guard), T40-09 (`sdd-status` no-`--sync` note), T40-12 (audit) | [V-RSK-P40-02](#validation-gate-v-rsk-p40-02) (`V40-02`, `V40-05`, `V40-09`, `V40-12`) |
| RSK-P40-03 | `set -euo pipefail` breaking edge cases in `git-workflows` utility scripts (`clean_branches.sh`, `setup_hooks.sh`, `validate_commit.sh`) | M | M | 🟢 Mitigated | T40-09 (guard expected non-zero probes + `bash -n` + unit tests), T40-10 (wire `test_clean_branches.sh` into `ci-test.sh`), T40-12 (full CI audit) | [V-RSK-P40-03](#validation-gate-v-rsk-p40-03) (`V40-09`, `V40-10`, `V40-12`) |
| RSK-P40-04 | Pass 5 `rules/sdd-rules.md` regex false positives on guarded source-repo notes (`scripts/ci-lint.sh`) | M | H | 🟢 Mitigated | T40-07 (fix 4 paths to `.bob/rules-sdd-assistant/sdd-rules.md`), T40-10 (scoped Pass 5 regex excluding `rules-sdd-assistant/` & `"source repository"` + negative test), T40-12 (full CI audit) | [V-RSK-P40-04](#validation-gate-v-rsk-p40-04) (`V40-07`, `V40-10`, `V40-12`) |
| RSK-P40-05 | Incomplete `#86`–`#94` GitHub issue lifecycle or accidental edits to frozen historical phases | H | M | 🟢 Mitigated | T40-02–T40-10 (`in-progress` → closed citing commit SHAs), T40-12 (issue closure & `git diff` frozen-history audit vs `4060c17`) | [V-RSK-P40-05](#validation-gate-v-rsk-p40-05) (`V40-12`, `V40-13`) |
| RSK-P41-01 | `S-20`–`S-24` conditional relocation or `D-21` Pass 4 format breakage (`rules/sdd-rules.md`, `specs/constitution.md`) | H | M | 🟢 Mitigated | T41-02 (`constitution.md` v1.26 w/ `D-21`), T41-03 (preserve 95 IDs `50/45` & `- (Letter-##) ` format + `ci-lint.sh`), T41-13 (full CI audit) | [V-RSK-P41-01](#validation-gate-v-rsk-p41-01) (`V41-02`, `V41-03`, `V41-13`) |
| RSK-P41-02 | `gh-cli-workflows/SKILL.md` exceeding `500` lines (`S-23`) or triggering Check 8 / Pass 5 (`templates/issue-remediation-plan.md`) | H | M | 🟢 Mitigated | T41-07 (concise `SKILL.md <= 500L`, extract recipes to `references/issues.md`, portable template, `validate-skill.sh` + `test_gh_scripts.sh` + `ci-lint.sh`), T41-13 (line-limit & Pass 5 `227`-file audit) | [V-RSK-P41-02](#validation-gate-v-rsk-p41-02) (`V41-07`, `V41-13`) |
| RSK-P41-03 | `task-reviewer` lossless verdict mapping or 5-input scope (`paths`/`diff_range`) regressions (`#102`, `#103`) | H | M | 🟢 Mitigated | T41-04 (mode alignment), T41-06 (`task-reviewer.md` 5 inputs & verdict rules), T41-08 (canonical table in `review-checklist.md` + `task-review`/`task-merge` pointers + `validate-skill.sh`), T41-13 (full CI audit) | [V-RSK-P41-03](#validation-gate-v-rsk-p41-03) (`V41-04`, `V41-06`, `V41-08`, `V41-13`) |
| RSK-P41-04 | `git-workflows` Workflow 1/2 confusion or dynamic protected-branch gaps (`<base-branch> ∪ {main, master, develop}`, `#106`) | M | M | 🟢 Mitigated | T41-06 (`git-workflows-runner.md` `D-22`), T41-08 (3-row `S-25` Workflow 1 & `task-merge` tables + dynamic protected-branch lists + `branching.md` sync), T41-13 (full CI audit) | [V-RSK-P41-04](#validation-gate-v-rsk-p41-04) (`V41-06`, `V41-08`, `V41-13`) |
| RSK-P41-05 | Compact headless delegation notes across 10 skills violating `validate-skill.sh` Checks 8–9 or `S-23` line cap (`#108`) | M | M | 🟢 Mitigated | T41-04 (single canonical mode rule), T41-08/T41-10/T41-11 (Check-8-safe 2-line headless notes + `validate-skill.sh` per skill), T41-13 (full CI audit) | [V-RSK-P41-05](#validation-gate-v-rsk-p41-05) (`V41-04`, `V41-08`, `V41-10`, `V41-11`, `V41-13`) |
| RSK-P41-06 | Incomplete `#98`–`#110` GitHub issue lifecycle or accidental edits to frozen historical phases | H | M | 🟢 Mitigated | T41-02–T41-11 (`in-progress` → closed citing commit SHAs), T41-13 (`13/13` issue closure & `git diff` frozen-history audit vs `d20fb5b`) | [V-RSK-P41-06](#validation-gate-v-rsk-p41-06) (`V41-13`, `V41-14`) |
| RSK-P42-01 | `clean_branches.sh` remote-only ref edge cases (`origin/trunk`, no local branch, unresolvable base exit `1`) (`#117`) | M | M | 🟢 Mitigated | T42-03 (`git-workflows-runner.md` alignment), T42-04 (script-level `D-22` fallback + `test_clean_branches.sh` unit tests), T42-07 (full CI audit) | [V-RSK-P42-01](#validation-gate-v-rsk-p42-01) (`V42-03`, `V42-04`, `V42-07`) |
| RSK-P42-02 | `sdd-snapshot-agent` accidental overwrite of existing `phase-<NN+1>/` or `phase-branch` leak (`#118`) | H | M | 🟢 Mitigated | T42-03 (`scaffold_next` `full`/`post-merge` only, no-overwrite guard, `files_written` reuse, no invented date + `ci-validate-personas.sh`), T42-07 (full CI audit) | [V-RSK-P42-02](#validation-gate-v-rsk-p42-02) (`V42-03`, `V42-07`) |
| RSK-P42-03 | Stale `CHANGELOG.md` refs missed in evals, templates, or secondary docs (`evals/train.json`, `commit-patterns.md`, `troubleshooting.md`) (`#114`) | M | M | 🟢 Mitigated | T42-05 (cleanup across `sdd-rotate-phase`/`sdd-status` incl. `evals/train.json`, retain `rotation-checklist.md:181` guard), T42-07 (repo-wide grep & CI audit) | [V-RSK-P42-03](#validation-gate-v-rsk-p42-03) (`V42-05`, `V42-07`) |
| RSK-P42-04 | Incomplete `#114`–`#120` GitHub issue lifecycle or accidental edits to frozen historical phases (`phase-01`–`phase-41`) | H | M | 🟢 Mitigated | T42-02–T42-05 (`in-progress` → closed citing commit SHAs), T42-07 (`7/7` issue closure & `git diff` frozen-history audit vs `f150234`) | [V-RSK-P42-04](#validation-gate-v-rsk-p42-04) (`V42-07`, `V42-08`) |
| RSK-P43-01 | `rules/sdd-rules.md` Pass 4 or Pass 5 violation (malformed bullets, trailing suffixes, unguarded source-repo paths) (`#124`–`#126`, `#136`) | H | M | 🟢 Mitigated | T43-02 (preserve `95` rules `50/45`, Pass-4-safe Markdown table, `###` sub-headings, `ci-lint.sh` Passes 4–5), T43-09 (full CI audit) | [V-RSK-P43-01](#validation-gate-v-rsk-p43-01) (`V43-02`, `V43-09`) |
| RSK-P43-02 | Accidental widening of `D-25` Step 1.5 regex breaking `task-review`/`task-merge` phase-PR completion gates (`#125`) | H | M | 🟢 Mitigated | T43-02, T43-04, T43-06 (explicit `--phase <NN>` notes only; preserve `^(feature/)?phase[-/]?0*([0-9]+)` regex), T43-09 (regex & CI audit) | [V-RSK-P43-02](#validation-gate-v-rsk-p43-02) (`V43-02`, `V43-05`, `V43-06`, `V43-09`) |
| RSK-P43-03 | Missed `T<N><Letter>-XX` / lowercase branch hits or invalid eval JSON during 21-file cleanup (`#126`) | M | H | 🟢 Mitigated | T43-02, T43-03, T43-04, T43-07 (21-file cleanup + `json.tool` + `validate-skill.sh`), T43-09 (repo-wide grep & full CI audit) | [V-RSK-P43-03](#validation-gate-v-rsk-p43-03) (`V43-02`, `V43-03`, `V43-05`, `V43-07`, `V43-09`) |
| RSK-P43-04 | Mode workflow/example drift or Pass 5 violation (`specs/constitution.md` + `§7/§8` same line, unguarded `rules/sdd-rules.md`) in `modes/sdd-assistant.yaml` (`#124`, `#127`–`#135`) | H | M | 🟢 Mitigated | T43-03, T43-05 (aligned Task Execution, Release Pipeline, Purpose, Standalone Ops, Knowledge Capture, Examples 1/2/4 + `ci-lint.sh` Pass 5), T43-09 (full CI audit) | [V-RSK-P43-04](#validation-gate-v-rsk-p43-04) (`V43-03`, `V43-04`, `V43-09`) |
| RSK-P43-05 | Incomplete `#124`–`#136` GitHub issue lifecycle or accidental edits to frozen historical phases (`phase-01`–`phase-42`) | H | M | 🟢 Mitigated | T43-02–T43-07 (`in-progress` → closed citing commit SHAs), T43-09 (`13/13` issue closure & `git diff` frozen-history audit) | [V-RSK-P43-05](#validation-gate-v-rsk-p43-05) (`V43-09`, `V43-10`) |
| RSK-P44-01 | Pass 5 portability leaks across modified runtime assets (literal `DEC-P44`/`DEC-004`, unguarded `agent_personas/`, or hardcoded source-repo URLs) (`#139`, `#143`, `#146`, `#149`) | H | M | 🟢 Mitigated | T44-04, T44-07, T44-09, T44-10 (Pass-5-safe `DEC-P<NN>-<XX>` / `#<N>` placeholders + `ci-lint.sh` Pass 5), T44-12 (full CI audit) | [V-RSK-P44-01](#validation-gate-v-rsk-p44-01) (`V44-04`, `V44-07`, `V44-09`, `V44-10`, `V44-12`) |
| RSK-P44-02 | Premature issue closures on partial multi-task PRs or split-brain `in-progress` vs. `status:in-progress` labels (`#140`, `#141`, `#148`, `#152`) | H | M | 🟢 Mitigated | T44-04 (taxonomy + legacy fallback), T44-05 (`Refs #<N>` rule), T44-06 (`task-review` block + `task-merge` cleanup), T44-12 (issue/label audit) | [V-RSK-P44-02](#validation-gate-v-rsk-p44-02) (`V44-04`, `V44-05`, `V44-06`, `V44-12`) |
| RSK-P44-03 | Headless persona boundary violations (adding `execute` or remote mutations to read-only personas) (`#138`, `#140`, `#142`, `#150`, `#152`) | H | M | 🟢 Mitigated | T44-02 (preserve read-only/JSON contracts), T44-08 (keep `sdd-spec-validator` offline), T44-09 (parent-only mutations), T44-12 (`ci-validate-personas.sh`) | [V-RSK-P44-03](#validation-gate-v-rsk-p44-03) (`V44-02`, `V44-08`, `V44-09`, `V44-12`) |
| RSK-P44-04 | `SKILL.md > 500` lines (`S-23`), `phase-44/{plan,tasks}.md > 1,000` lines (`D-24`), or invalid `skills/*/evals/*.json` (`#138`, `#146`, `#147`) | M | H | 🟢 Mitigated | T44-04, T44-05–T44-08 (`validate-skill.sh` line caps), T44-10 (automated `ci-test.sh` eval JSON validation), T44-12 (line-limit & full CI audit) | [V-RSK-P44-04](#validation-gate-v-rsk-p44-04) (`V44-04`, `V44-08`, `V44-10`, `V44-12`) |
| RSK-P44-05 | Incomplete `13`-issue lifecycle (`#138`–`#143`, `#146`–`#152`) or accidental edits to frozen historical phases (`phase-01`–`phase-43`) | H | M | 🟢 Mitigated | T44-02–T44-10 (active label → closed citing resolving commit SHAs), T44-12 (`13/13` issue closure & `git diff` frozen-history audit vs `164a32e`) | [V-RSK-P44-05](#validation-gate-v-rsk-p44-05) (`V44-12`, `V44-13`) |
| RSK-P45-01 | Missed/partial `Gates?\s*[1-5]` rename or accidental edit to append-only/frozen history (`#162`) | H | M | 🟢 Mitigated | T45-02–T45-05 (scoped named-gate rename keeping history untouched), T45-06 (`ci-lint.sh` Pass 5 `\bgates?\s*[1-5]\b` guard), T45-08 (grep & frozen-history audit) | [V-RSK-P45-01](#validation-gate-v-rsk-p45-01) (`V45-02`, `V45-06`, `V45-08`) |
| RSK-P45-02 | `SKILL.md > 500L` (`S-23`) or `phase-45/{plan,tasks}.md > 1,000L` (`D-24`) from longer `GATE-*` names | M | M | 🟢 Mitigated | T45-05 (concise `SKILL.md` edits + `validate-skill.sh`), T45-08 (line-limit audit across all `23` skills & `phase-45/`) | [V-RSK-P45-02](#validation-gate-v-rsk-p45-02) (`V45-05`, `V45-08`) |
| RSK-P45-03 | Unintended line-wrap breakage when switching `modes/sdd-assistant.yaml` `whenToUse`/`customInstructions` from `>-` to `\|-` (`#159`, `#160`) | H | M | 🟢 Mitigated | T45-03 (preserve Markdown structure under `\|-`, keep `description: >-`), T45-06 (`test_install_uninstall.sh` YAML round-trip multi-line assertions), T45-08 (`ci-validate-personas.sh`) | [V-RSK-P45-03](#validation-gate-v-rsk-p45-03) (`V45-03`, `V45-06`, `V45-08`) |
| RSK-P45-04 | `sdd-snapshot-agent` Step 1.5 regression on `chore/phase-<NN>-closeout` or `post-merge` (`#158`) | H | M | 🟢 Mitigated | T45-03 (`branch` derivation for `phase/*`, explicit `phase` for `post-merge`/`chore/*`), T45-04 (Option A least-privilege + Mode A JSON halt), T45-05 (`sdd-rotate-phase` sync), T45-08 (full CI audit) | [V-RSK-P45-04](#validation-gate-v-rsk-p45-04) (`V45-03`, `V45-04`, `V45-05`, `V45-08`) |
| RSK-P45-05 | Incomplete `6`-issue lifecycle or lingering active labels (`#157`–`#162`) | H | M | 🟢 Mitigated | T45-02–T45-07 (active label → closed citing resolving commit SHAs), T45-08 (`6/6` issue closure, active-label & frozen-history audit vs `61ce4e3`) | [V-RSK-P45-05](#validation-gate-v-rsk-p45-05) (`V45-08`, `V45-09`) |

---

## Risk Details

### R-01: `sed` portability (macOS vs Linux)

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** `sed -i ''` (macOS) and `sed -i` (Linux) have incompatible flag syntax.
  A script using one will fail on the other platform.
- **Mitigation:** DEC-003 — use `python3` for in-place YAML patching; avoids `sed` entirely.
  See T1-14.
- **Residual risk:** None for the sync script. If future scripts use `sed`, they must follow
  the pattern in constitution.md §1.2.

#### Validation Gate V-R01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `sync-skill-versions.sh` runs successfully on macOS | Exit 0 | ⬜ PENDING | |
| No `sed -i` calls in `sync-skill-versions.sh` | `grep 'sed -i'` finds nothing | ⬜ PENDING | |

---

### R-02: SKILL.md body accidentally truncated

- **Severity:** H | **Probability:** L | **Status:** 🟢 Mitigated
- **Description:** An in-place patch script that naively replaces `version:` could accidentally
  truncate the file if the write fails partway through, or corrupt content if it writes outside
  the frontmatter block.
- **Mitigation:** The python3 patch function (plan.md §Implementation Notes) splits on `---`
  delimiters, only modifies `parts[1]` (frontmatter), and reassembles all three parts before
  writing. Post-patch YAML validity check (Gate V-03) catches any corruption.
- **Residual risk:** Low. A file is written atomically only if the python script completes
  without exception. The `set -euo pipefail` in the shell wrapper exits on any python error.

#### Validation Gate V-R02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Gate V-05 (no content corruption) passes | All SKILL.md bodies byte-identical after sync | ⬜ PENDING | |
| Gate V-03 (YAML validity) passes | All SKILL.md files parse cleanly | ⬜ PENDING | |

---

### R-03: New skills added after audit miss metadata fields

- **Severity:** M | **Probability:** M | **Status:** 🟡 Monitored
- **Description:** Phase 1 audits existing skills and patches them. A new skill added or
  modified after Phase 1 may not follow the metadata standard if the author is unaware or
  forgets.
- **Mitigation (Phase 1 — procedural):** DEC-007 mandates that contributors activate the
  `skill-creator` skill before editing any file in the managed skill directories
  (see `constitution.md` §7.5). This provides authoring-time guidance so schema
  requirements are applied proactively rather than caught only at review.
- **Mitigation (Phase 2 — automated):** Phase 2 will add `scripts/lint-skill-metadata.sh`
  and wire it into GitHub Actions CI as a required PR gate.
- **Residual risk (Phase 1):** Low-medium. The procedural control (DEC-007) reduces
  probability; the Gate V-01 check and the §6.2 review checklist item catch any misses.

#### Validation Gate V-R03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `skill-creator` consultation rule documented | `constitution.md §7.5` exists | ⬜ PENDING | |
| §6.2 PR review checklist includes `skill-creator` item | Entry present in checklist | ⬜ PENDING | |
| Phase 2 CI lint gate added | `.github/workflows/skill-lint.yml` exists | ⬜ PENDING (Phase 2) | |

---

### R-04: `version:` appears in skill body (not frontmatter)

- **Severity:** L | **Probability:** L | **Status:** 🟢 Mitigated
- **Description:** If a skill body contains the text `version:` (e.g. in a code example), a
  naive regex substitution might modify that line instead of (or in addition to) the frontmatter
  `version:` line.
- **Mitigation:** The python3 patch function only operates on `parts[1]` (between the first
  and second `---` delimiters), never on the body (`parts[2]`).

#### Validation Gate V-R04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Sync script run against a SKILL.md containing `version:` in its body | Body unchanged; only frontmatter version updated | ⬜ PENDING | |

---

### R-05: Release engineer forgets to run sync script

- **Severity:** M | **Probability:** M | **Status:** 🟡 Monitored
- **Description:** If the release engineer uses `git tag` directly instead of `release-publish`,
  the sync script is not called and `metadata.version` falls out of sync.
- **Mitigation:** T1-18 integrates the sync call into `release-publish/SKILL.md` workflow.
  Phase 2 CI adds enforcement via GitHub Actions.
- **Monitoring:** After each release, the release engineer should run:
  ```bash
  VERSION=$(cat VERSION); grep -r 'version:' */SKILL.md | grep -v "\"$VERSION\""
  ```
  If any output appears, the sync was missed.

#### Validation Gate V-R05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `release-publish/SKILL.md` references sync script (Gate V-04) | Match found | ⬜ PENDING | |

---

### R-06: VERSION file diverges from latest git tag

- **Severity:** M | **Probability:** L | **Status:** 🟡 Monitored
- **Description:** If a git tag is pushed without updating the VERSION file first, the sync
  script will update skills to the old version.
- **Mitigation:** `release-publish` skill writes the VERSION file before tagging. The
  constitution §8.2 mandates this order.

#### Validation Gate V-R06

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| VERSION file updated before `git tag` in `release-publish` steps | Confirmed in `release-publish/SKILL.md` order | ⬜ PENDING | |

---

### R-07: Poorly authored agent persona added to `agents/`

- **Severity:** M | **Probability:** L | **Status:** 🟡 Monitored
- **Description:** When a skill is enhanced to leverage subagents, a contributor may author a
  persona YAML file in `agents/` without consulting the `persona-creator` skill. The result
  may be a persona with an unclear identity, a poorly scoped system prompt, excessive tool
  assignments, no canonical output schema, or missing behavior constraints — degrading the
  subagent's reliability and usefulness.
- **Mitigation:** DEC-008 mandates that contributors activate the `subagent-creator` skill
  (formerly `persona-creator`) before creating or modifying any file in `agent_personas/`
  (formerly `agents/`). This is codified in `constitution.md` §7.6.
- **Residual risk:** Low. The `subagent-creator` consultation requirement and the general PR
  review process provide two checkpoints.

#### Validation Gate V-R07

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `subagent-creator` consultation rule documented (formerly `persona-creator`) | `constitution.md §7.6` exists | ✅ PASS | Added in Phase 1 amendment |
| DEC-008 recorded in `decisions.md` | Entry present | ✅ PASS | Added in Phase 1 amendment |
| SPEC-023 recorded in `spec-index.md` | Entry present | ✅ PASS | Added in Phase 1 amendment |

### R-08: `validate_commit.py` rejects non-standard scopes used by the project

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** `validate_commit.py` enforces conventional commit rules including scope
  format. Projects with non-standard but internally consistent scopes (e.g., numeric
  suffixes, emoji, internal shortcodes) may trigger false positives that block the commit
  workflow.
- **Mitigation:** Scope validation in `validate_commit.py` is advisory only — the tool
  reports unknown scopes to stderr but exits 0 (not 1) for scope-only violations. Breaking
  the commit flow on unknown scopes would make the script non-portable across projects.
  `references/conventional-commits.md` documents the advisory-vs-blocking distinction
  clearly.
- **Residual risk:** Low. The advisory-only scope check means scope violations never silently
  pass (they are visible in output) but never break workflows for projects with valid
  custom scopes.
- **Task:** T9-04 (create `validate_commit.py`)
- **Introduced:** Phase 9

#### Validation Gate V-R08

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `validate_commit.py` run with non-standard scope | Exit 0; scope warning on stderr | ✅ PASS | `python3 validate_commit.py "fix(scope@weird): test"` exits 0; WARNING on stderr (T9-12 verification) |
| `validate_commit.py` run with invalid type | Exit 1; error on stderr | ✅ PASS | `python3 validate_commit.py "badtype(scope): test"` exits 1; ERROR on stderr (T9-12 verification) |

---

### R-09: Advisory main-branch warning creates false sense of safety

- **Severity:** L | **Probability:** L | **Status:** 🔵 Accepted
- **Description:** The advisory warning added in DEC-021 may lead users to believe the skill
  enforces branch protection at the remote level. Teams relying on the warning as a
  substitute for remote branch protection rules may inadvertently allow direct pushes to
  protected branches.
- **Mitigation:** `references/branch-strategy.md` explicitly documents that remote branch
  protection rules at the git host (GitHub branch protection, GitLab protected branches) are
  the authoritative gate. The skill's advisory is a best-effort guardrail and not a security
  control. This is stated in the first paragraph of the reference file.
- **Residual risk:** Low. The advisory is opt-out (user confirms explicitly) rather than
  opt-in. Teams that require hard protection must configure it at the remote.
- **Task:** T9-02 (create `branch-strategy.md`)
- **Introduced:** Phase 9

#### Validation Gate V-R09

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `quick-commit/references/branch-strategy.md` exists | File present and non-empty | ✅ PASS | File delivered by T9-02; confirmed present (T9-12 verification) |
| File includes disclaimer that remote branch protection is authoritative | Text present in first paragraph | ✅ PASS | Section 1 heading: "Remote Branch Protection Is the Authoritative Gate" (T9-12 verification) |

---

### R-10: Advisory main-branch warning — false sense of safety for teams using branch protection

- **Severity:** L | **Probability:** L | **Status:** 🔵 Accepted
- **Description:** Teams that rely on remote branch protection rules (e.g., GitHub branch
  protection, GitLab protected branches) may treat the `quick-commit` advisory warning as a
  sufficient substitute for those controls. If a user acknowledges the advisory and pushes
  directly to `main`, remote protection rules remain the actual enforcement point; the skill's
  advisory is a best-effort guardrail only.
- **Mitigation:** `references/branch-strategy.md` explicitly documents in its first section
  that remote branch protection rules are the authoritative gate. The skill's advisory is
  described as a best-effort UX nudge, not a security control.
- **Residual risk:** Low. Users who require enforced protection must configure it at the remote.
  The reference file makes this clear.
- **Task:** T9-02 (create `branch-strategy.md`)
- **Introduced:** Phase 9

#### Validation Gate V-R10

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `quick-commit/references/branch-strategy.md` exists | File present and non-empty | ✅ PASS | File delivered by T9-02; confirmed present (T9-12 verification) |
| File explicitly states that remote branch protection is the authoritative gate | Text present in first section | ✅ PASS | Section 1 heading: "Remote Branch Protection Is the Authoritative Gate" (T9-12 verification) |

---

### R-11: `golangci-lint` version divergence

- **Severity:** M | **Probability:** M | **Status:** 🟡 Monitored
- **Description:** `bootstrap_qa.sh` installs `golangci-lint` using `go install`. The version
  installed at install-time may differ from the minimum version assumed by the template
  `.golangci.yml` in `go-qa/templates/`. Linters enabled in the template config may not exist
  in an older `golangci-lint` binary, causing `run_checks.sh` to fail unexpectedly.
- **Mitigation:** `bootstrap_qa.sh` checks the installed version against a minimum constant and
  exits with an actionable error if the version is too old. The `go-qa/templates/.golangci.yml`
  file header documents the minimum required version. T10-08 and T10-06 delivered the controls.
- **Residual risk:** Low-medium. Version pinning is advisory (via `go install latest`) rather
  than enforced by a lockfile; contributors must re-run `bootstrap_qa.sh` when the minimum
  version requirement is bumped.
- **Introduced:** Phase 10

#### Validation Gate V-R11

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `bootstrap_qa.sh` documents minimum `golangci-lint` version | Minimum version constant present in script | ✅ PASS | Delivered in T10-08 |
| `go-qa/templates/.golangci.yml` header states minimum version | Comment present at top of file | ✅ PASS | Delivered in T10-06 |

---

### R-12: `go-qa-runner` invoked against a non-compiling module

- **Severity:** M | **Probability:** M | **Status:** 🟡 Monitored
- **Description:** The `go-qa-runner` headless agent persona may be spawned against a Go module
  that does not compile. Running `golangci-lint` or `go test` against a non-compiling module
  produces confusing output and false lint failures, masking the root cause.
- **Mitigation:** `run_checks.sh` runs `go build ./...` as the first check and exits early with
  a clear compile-error message if the build fails. The `go-qa-runner.yaml` agent schema
  includes a `blocking_issues` output section that the agent populates with compile errors
  before attempting any further analysis. T10-09 (`run_checks.sh`) and T10-10
  (`go-qa-runner.yaml`) delivered the controls.
- **Residual risk:** Low. The pre-flight build check catches compile errors at the earliest
  possible stage. The agent schema enforces structured reporting even in failure cases.
- **Introduced:** Phase 10

#### Validation Gate V-R12

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `run_checks.sh` runs `go build ./...` as first check | `go build` step present and exits non-zero on failure | ✅ PASS | Delivered in T10-09 |
| `agents/go-qa-runner.yaml` includes `blocking_issues` in output schema | Field present in agent YAML | ✅ PASS | Delivered in T10-10 |

---

### R-13: `clippy.toml` version divergence

- **Severity:** M | **Probability:** M | **Status:** 🟡 Monitored
- **Description:** `rust-qa/templates/clippy.toml` enables lints that were introduced in a
  specific version of `clippy`. Projects using an older stable Rust toolchain may find that
  `cargo clippy` rejects or silently ignores entries in the template config, causing
  unexpected lint failures or missed checks.
- **Mitigation:** The `rust-qa/templates/clippy.toml` header documents the minimum Rust
  toolchain version required. `bootstrap_qa.sh` installs `clippy` via `rustup component add`
  and validates its availability. T11-07 (`clippy.toml`) and T11-10 (`bootstrap_qa.sh`)
  delivered the controls.
- **Residual risk:** Low-medium. Rust edition and toolchain pinning is the project's
  responsibility; the template header makes the requirement explicit but cannot enforce it.
- **Introduced:** Phase 11

#### Validation Gate V-R13

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `rust-qa/templates/clippy.toml` header states minimum Rust edition | Comment present at top of file | ✅ PASS | Delivered in T11-07 |
| `bootstrap_qa.sh` installs `clippy` via `rustup component add` | Component add step present in script | ✅ PASS | Delivered in T11-10 |

---

### R-14: `rust-qa-runner` invoked against a non-compiling workspace

- **Severity:** M | **Probability:** M | **Status:** 🟡 Monitored
- **Description:** The `rust-qa-runner` headless agent persona may be spawned against a Rust
  workspace that does not compile. Running `cargo clippy` or `cargo test` against a
  non-compiling workspace produces confusing output and false lint failures, masking the
  root cause.
- **Mitigation:** `run_checks.sh` runs `cargo check` as the first check and marks all
  downstream checks as `[SKIP]` if the build fails, exiting 1 with a clear compile-error
  message. The `rust-qa-runner.yaml` agent schema includes a `blocking_issues` output field
  that the agent populates with compile errors before attempting further analysis. T11-11
  (`run_checks.sh`) and T11-12 (`rust-qa-runner.yaml`) delivered the controls.
- **Residual risk:** Low. The pre-flight check catches compile errors at the earliest possible
  stage. The agent schema enforces structured reporting even in failure cases.
- **Introduced:** Phase 11

#### Validation Gate V-R14

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `run_checks.sh` runs `cargo check` as first check | `cargo check` step present and exits non-zero on failure | ✅ PASS | Delivered in T11-11 |
| `agents/rust-qa-runner.yaml` includes `blocking_issues` in output schema | Field present in agent YAML | ✅ PASS | Delivered in T11-12 |

---

### R-15: `bootstrap_qa.sh` venv path conflict

- **Severity:** M | **Probability:** M | **Status:** 🟡 Monitored
- **Description:** `bootstrap_qa.sh` defaults to creating a virtual environment at
  `<project-dir>/.venv`. If the project already uses a venv at a different path (e.g.
  `venv/`, `.virtualenv/`, or a path managed by `pyenv-virtualenv`), running the script
  without flags will create a second, conflicting venv and install packages into the wrong
  location.
- **Mitigation:** The script inspects `$VIRTUAL_ENV` first; if set, it installs packages
  into the active venv rather than creating `.venv`. The `--venv <path>` flag provides an
  explicit override. Prints `[INFO] Using active venv: $VIRTUAL_ENV` when deferring to the
  environment variable. T12-10 (`bootstrap_qa.sh`) delivered the control.
- **Residual risk:** Medium. Projects that do not activate a venv before running the script
  and do not pass `--venv` will still get a `.venv` at the project root. The `references/`
  docs and `--dry-run` mode make the behaviour transparent.
- **Introduced:** Phase 12

#### Validation Gate V-R15

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `bootstrap_qa.sh` checks `$VIRTUAL_ENV` before creating `.venv` | `VIRTUAL_ENV` check present and skips creation when set | ✅ PASS | Delivered in T12-10 |
| `bootstrap_qa.sh` accepts `--venv <path>` flag | Flag handled in argument parsing | ✅ PASS | Delivered in T12-10 |

---

### R-16: `ruff.toml` target-version incompatibility

- **Severity:** L | **Probability:** L | **Status:** 🔵 Accepted
- **Description:** The `python-qa/templates/ruff.toml` sets `target-version = "py311"`.
  Projects targeting Python 3.8 or earlier may see `ruff` reject rules that are not
  available for their target version, or apply rules that produce false positives against
  legacy syntax.
- **Mitigation:** The template includes a comment documenting the `target-version` field
  and directs users to update it to match their project's minimum supported Python version.
  `references/linting-config.md` covers per-file ignore patterns for legacy files.
  T12-07 (`ruff.toml`) and T12-03 (`linting-config.md`) delivered the controls.
- **Residual risk:** Low. The risk only affects teams that copy the template without reading
  the inline comment. The `--dry-run` flag on `bootstrap_qa.sh` makes the template write
  transparent before it occurs.
- **Introduced:** Phase 12

#### Validation Gate V-R16

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `python-qa/templates/ruff.toml` documents `target-version` field | Comment present pointing users to update the value | ✅ PASS | Delivered in T12-07 |
| `python-qa/references/linting-config.md` covers per-file ignore patterns | Section on per-file overrides present | ✅ PASS | Delivered in T12-03 |

---

### R-17: `setup_hooks.sh` overwrites existing hooks

- **Severity:** M | **Probability:** M | **Status:** 🟡 Monitored
- **Description:** `git-workflows/scripts/setup_hooks.sh` installs hooks into the project's
  `.git/hooks/` directory. If the developer has authored custom hooks (e.g., a `commit-msg`
  hook that enforces Jira ticket references), running `setup_hooks.sh` without guards will
  silently overwrite them, discarding customisations that may be critical to that project's
  workflow.
- **Mitigation:** The script detects existing hooks before writing. If a hook file already
  exists, the script prints a warning and creates a `<hook>.bak` backup before overwriting.
  Users can restore the original by renaming the backup. Introduced in T13-07.
- **Residual risk:** Medium. Projects that re-run the script after restoring their hook from
  backup will lose the backup on the second run. Teams with complex hook chains should use
  a hook manager (e.g., `pre-commit`) rather than this script directly.
- **Introduced:** Phase 13

#### Validation Gate V-R17

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `setup_hooks.sh` detects and backs up existing hooks | `<hook>.bak` created when hook already exists | ✅ PASS | Delivered in T13-07 |
| `setup_hooks.sh` prints a warning before overwriting | Warning message emitted to stderr | ✅ PASS | Delivered in T13-07 |

---

### R-18: `validate_commit.sh` rejects legitimate commits

- **Severity:** M | **Probability:** L | **Status:** 🟡 Monitored
- **Description:** `git-workflows/scripts/validate_commit.sh` enforces Conventional Commits
  format (`<type>(<scope>): <subject>`). Projects that use a non-standard but internally
  consistent commit format (e.g., prefixing with ticket IDs, omitting scope) may find that
  the validator rejects commits that are perfectly valid for their team's workflow. This can
  block `commit-msg` hook installations from functioning smoothly.
- **Mitigation:** The script supports a configurable scope allowlist via a `--allow-scope`
  flag. An `--advisory` mode is available that reports violations without blocking the
  commit. Teams with non-standard formats should use advisory mode. Introduced in T13-08.
- **Residual risk:** Low-medium. Teams that install the `commit-msg` hook without reviewing
  the validator's rules may be surprised by rejections. The `git-workflows/reference/commits.md`
  reference documents the format and the advisory flag.
- **Introduced:** Phase 13

#### Validation Gate V-R18

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `validate_commit.sh` supports `--advisory` flag | Flag handled; exits 0 regardless of violation | ✅ PASS | Delivered in T13-08 |
| `git-workflows/reference/commits.md` documents Conventional Commits format | Format spec and advisory mode documented | ✅ PASS | Delivered in T13-03 |

---

### R-19: `validate_commit.sh` format drift from `validate_commit.py`

- **Severity:** M | **Probability:** M | **Status:** 🟡 Monitored
- **Description:** `git-workflows/scripts/validate_commit.sh` (shell implementation) and
  `quick-commit/scripts/validate_commit.py` (Python implementation) both validate Conventional
  Commits format. As each evolves independently, their rule sets may drift — a commit accepted
  by one may be rejected by the other, creating inconsistent CI vs. local developer experience.
- **Mitigation:** T13-15 explicitly aligned the two implementations. Both are documented
  against `git-workflows/reference/commits.md` as the authoritative format reference.
  Any future change to either validator should be reflected in the companion file.
  Cross-references in both files point to `commits.md` as the single source of truth.
- **Residual risk:** Medium. Both validators are owned by different workstreams (`git-workflows`
  vs. `quick-commit`) and may be updated in future phases without cross-updating the other.
  A CI integration test that exercises both against the same corpus would reduce this risk.
- **Introduced:** Phase 13

#### Validation Gate V-R19

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `validate_commit.sh` and `validate_commit.py` both reference `commits.md` | Cross-reference present in each file | ✅ PASS | Delivered in T13-15 |
| Both validators accept the same set of well-formed Conventional Commits | Manual spot-check: same 10 inputs produce the same pass/fail result | ✅ PASS | Delivered in T13-15 |

---

### R-20: Template mandatory sections push near-limit `SKILL.md` files over 500 lines

- **Severity:** H | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Several skills in `skills/` are already close to the 500-line `SKILL.md` cap (`persona-creator` at 498 lines, `skill-creator` at 483, `rust-qa` at 475, `python-qa` at 434, `go-qa` at 416, `github-cli` at 401). Adding `## ⚠️ Mandatory Rules`, `## Subagent Delegation`, and `## Companion Skills and Agent Personas` without refactoring prose will violate the 500-line ceiling enforced by `constitution.md` §1.1 and `scripts/validate-skill.sh`.
- **Mitigation:** `T29-01` measures exact line-budget headroom for all 20 skills before edits begin, and `T29-07` extracts verbose examples, tables, and reference prose into `references/*.md` so every `SKILL.md` stays ≤ 500 lines.
- **Residual risk:** Low; enforced by `validate-skill.sh` and `ci-lint.sh` (`T29-11`–`T29-12`).
- **Introduced:** Phase 29 (maps to `R-P29-01` in `specs/plan.md`)

#### Validation Gate V-R20

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Every `skills/*/SKILL.md` file is ≤ 500 lines | `wc -l` ≤ 500 for all 20 `SKILL.md` files | ✅ PASS | All 20 `SKILL.md` files ≤ 456 lines after `T29-07` extraction and `T29-10` intro links (`validate-skill.sh` 20/20 pass in `T29-12`). |

---

### R-21: Blind template restructuring degrades external-origin skills

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Newly added skills `persona-creator`, `skill-creator`, and `github-cli` carry specialized step workflows and bundled tooling (`scripts/`, `eval-viewer/`, `agents/`). Forcing rigid section renames without reviewing each skill's workflow could break internal script/eval references or degrade usability.
- **Mitigation:** `T29-01` evaluates each skill individually and `T29-02` (`DEC-P29-02`) serves as a mandatory confirmation gate to decide full vs. targeted template adoption before `T29-05`–`T29-11` execute. `T29-11` aligns any `validate-skill.sh` extensions with confirmed exemptions.
- **Residual risk:** Low after `DEC-P29-02` confirmation and `T29-12` validation sweep.
- **Introduced:** Phase 29 (maps to `R-P29-02` and `R-P29-06` in `specs/plan.md`)

#### Validation Gate V-R21

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `DEC-P29-02` recorded in `specs/decisions.md` before skill edits | Decision entry exists and confirmed scope table present in `specs/t29-01-skill-template-audit.md` | ✅ PASS | `DEC-P29-02` recorded in `specs/decisions.md` and 20-skill `Confirmed Adoption Scope` table in `specs/t29-01-skill-template-audit.md` (`T29-02`). |
| `scripts/validate-skill.sh` passes for all 20 skills | Exit 0 across `skills/*/` | ✅ PASS | `validate-skill.sh` 20/20 pass (`T29-12`). |

---

### R-22: Upstream template placeholders or tiered paths leak into `skills/`

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** `templates/skills/` contains provenance notes and examples referencing `support-troubleshooter-agent` personas and tiered `skills/<tier>/<name>/` paths (`core/`, `specialized/`), whereas `sdd-workflower-agent` uses a flat `skills/<name>/` layout and `agent_personas/*.md` personas. Copying template blocks without replacing all placeholders or stripping tier paths would break skill portability and CI opener checks.
- **Mitigation:** `T29-06` runs explicit portability checks rejecting `skills/core/`, `skills/specialized/`, and cross-skill paths; `T29-08` and `T29-12` run `scripts/ci-validate-openers.sh` verifying every named persona exists in `agent_personas/`.
- **Residual risk:** Low; automated checks deterministically catch both path and persona-name leaks.
- **Introduced:** Phase 29 (maps to `R-P29-03` in `specs/plan.md`)

#### Validation Gate V-R22

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero `skills/core/` or `skills/specialized/` paths in `skills/` | `grep -rn "skills/core/\|skills/specialized/" skills/` returns empty | ✅ PASS | `grep -rn "skills/core/\|skills/specialized/" skills/` returns empty (`T29-06`, `T29-12`). |
| `scripts/ci-validate-openers.sh` passes against `agent_personas/` | Exit 0 | ✅ PASS | `ci-validate-openers.sh` passes 6/6 self-test and 14/14 guides (`T29-08`, `T29-12`). |

---

### R-23: `subagent-guide.md` opener or `references/*.md` TOC anchor regressions

- **Severity:** M | **Probability:** M | **Status:** Superseded / Closed (Phase 31 — `subagent-guide.md` retired)
- **Description:** Updating 13 `references/subagent-guide.md` files and inserting `## Contents` TOCs across ~90+ `references/*.md` files could inadvertently alter canonical opener lines or introduce broken `#anchor` links.
- **Mitigation:** `T29-08` executes `scripts/ci-validate-openers.sh --self-test` and `scripts/ci-validate-openers.sh` immediately after each batch of `subagent-guide.md` updates; `T29-09` derives TOC anchors mechanically from actual `##` headings and runs an automated anchor check.
- **Residual risk:** Low; verified in `T29-08`, `T29-09`, and `T29-12`.
- **Introduced:** Phase 29 (maps to `R-P29-04` and `R-P29-05` in `specs/plan.md`)

#### Validation Gate V-R23

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `scripts/ci-validate-openers.sh` exits 0 after `subagent-guide.md` alignment | Exit 0 | ✅ PASS | `ci-validate-openers.sh` exits 0 (`T29-08`, `T29-12`). |
| All `## Contents` links in `skills/*/references/*.md` resolve to valid headings | Zero broken anchors reported | ✅ PASS | 135/135 `skills/*/references/*.md` contain `^## Contents` with 0 broken `#anchor` links (`T29-09`, `T29-10`). |

---

### R-24: Dangling `persona-creator` references after rename to `subagent-creator`

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Renaming `skills/persona-creator/` to `skills/subagent-creator/` affects references across root and scoped `AGENTS.md` files, `README.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`, companion skills (`skill-creator`, `sdd-plan-next-phase`, `sdd-rotate-phase`), and `specs/constitution.md`. Missing any active reference breaks governance and onboarding consistency.
- **Mitigation:** `T30-01` and `T30-02` run a repo-wide exclusion grep (`--exclude-dir=.git --exclude-dir=phases --exclude="CHANGELOG.md" --exclude="decisions.md" --exclude="plan.md" --exclude="RELEASE_NOTES.md"`) verifying zero active `persona-creator` hits, and `T30-12` updates all affected `AGENTS.md` files in the same PR per `constitution.md` §9.
- **Residual risk:** Low; frozen snapshots under `specs/phases/` intentionally retain historical names (`ASSUMPTION-P30-04`).
- **Introduced:** Phase 30 (maps to `R-P30-01` in `specs/plan.md`)

#### Validation Gate V-R24

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero active `persona-creator` references across repo | Exclusion grep returns empty | ✅ PASS | Zero active `persona-creator` hits in `AGENTS.md`, `README.md`, `docs/`, `rules/`, `skills/`, `agent_personas/`, `scripts/`, `.github/`, `modes/` (`T30-01`, `T30-02`, `T30-12`). |

---

### R-25: Inline YAML lists silently ignored by Bob at runtime

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Official IBM Bob documentation specifies that `groups`, `allowTools`, and `denyTools` must use multi-line YAML block lists (one `- item` per line). Inline YAML arrays (e.g. `groups: [read]`) are valid YAML to `yaml.safe_load` but are silently ignored by Bob at runtime, causing the agent to fall back to default groups (`read`, `edit`, `execute`).
- **Mitigation:** `T30-05` and `T30-09` enforce raw-text block-list detection in `validate_agent.py` before YAML parsing, and `scripts/tests/test_validate_agent.py` includes negative unit tests for inline lists in `groups`, `allowTools`, and `denyTools`.
- **Residual risk:** Low once enforced in `.github/workflows/agent-persona-lint.yml` (`T30-11`).
- **Introduced:** Phase 30 (maps to `R-P30-02` in `specs/plan.md`)

#### Validation Gate V-R25

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `validate_agent.py` rejects inline YAML lists in `groups`, `allowTools`, `denyTools` | Unit tests in `test_validate_agent.py` pass | ✅ PASS | `validate_agent.py` rejects inline YAML lists in `groups`, `allowTools`, `denyTools`; `test_inline_yaml_lists_rejected` in `scripts/tests/test_validate_agent.py` passes (21/21 unit tests OK, `T30-09`). |

---

### R-26: Drift between `scripts/validate_agent.py` and `skills/subagent-creator/scripts/validate_agent.py`

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Both `scripts/validate_agent.py` (used by repo CI) and `skills/subagent-creator/scripts/validate_agent.py` (bundled with the skill) validate custom-agent personas. Updating only one copy would cause local skill checks and CI checks to diverge.
- **Mitigation:** `T30-09` synchronizes both copies identically (`ASSUMPTION-P30-01`), and `T30-10` includes a `diff` parity check inside `scripts/ci-validate-personas.sh` so any future drift fails CI immediately.
- **Residual risk:** Low; mechanically enforced on every PR touching `scripts/` or `skills/subagent-creator/`.
- **Introduced:** Phase 30 (maps to `R-P30-03` in `specs/plan.md`)

#### Validation Gate V-R26

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `scripts/validate_agent.py` and `skills/subagent-creator/scripts/validate_agent.py` are identical | `diff -u` exits 0 | ✅ PASS | `diff -u scripts/validate_agent.py skills/subagent-creator/scripts/validate_agent.py` exits 0 (`PARITY OK`, enforced by `scripts/ci-validate-personas.sh` Check 1, `T30-09`/`T30-10`). |

---

### R-27: Expanding `skills/subagent-creator/SKILL.md` exceeds 500-line cap

- **Severity:** H | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** `skills/persona-creator/SKILL.md` is already near the 500-line ceiling enforced by `constitution.md` §1.3 and `scripts/validate-skill.sh`. Adding documentation for all 10 `groups`, 7 optional frontmatter fields, individual Bob tool names, `## Output Constraints`, and runtime behavior directly into `SKILL.md` would breach the 500-line cap.
- **Mitigation:** `T30-04` keeps `skills/subagent-creator/SKILL.md` concise and places the exhaustive `groups` / `allowTools` / `denyTools` reference tables and tool catalogue in `skills/subagent-creator/references/tooling-and-evals.md`.
- **Residual risk:** Low; deterministically checked by `wc -l` and `scripts/validate-skill.sh`.
- **Introduced:** Phase 30 (maps to `R-P30-04` in `specs/plan.md`)

#### Validation Gate V-R27

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `skills/subagent-creator/SKILL.md` is ≤ 500 lines | `wc -l` ≤ 500 and `validate-skill.sh` exits 0 | ✅ PASS | `skills/subagent-creator/SKILL.md` is 455 lines (≤ 500) and passes `scripts/validate-skill.sh` (`T30-04`/`T30-11`). |

---

### R-28: Stale `~/.bob/skills/persona-creator/` left on user machines after upgrade

- **Severity:** L | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Existing users who installed v1.23.0 or earlier without `--clean` will retain `~/.bob/skills/persona-creator/` alongside the newly installed `~/.bob/skills/subagent-creator/` after upgrading to `v1.24.0`, potentially triggering duplicate skill matches.
- **Mitigation:** `T30-14` documents the `persona-creator` → `subagent-creator` rename and explicit cleanup instruction (`rm -rf ~/.bob/skills/persona-creator` or reinstall with `--clean`) in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`.
- **Residual risk:** Low; non-destructive and easily resolved by users running `--clean` or removing the old directory.
- **Introduced:** Phase 30 (maps to `R-P30-05` in `specs/plan.md`)

#### Validation Gate V-R28

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` document `persona-creator` cleanup | Migration note present in `1.24.0` release notes | ✅ PASS | Explicit upgrade cleanup note (`rm -rf ~/.bob/skills/persona-creator` or reinstall with `--clean`) added under `[v1.24.0] - 2026-12-23` in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`; `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` exits 0 (`T30-14`). |

---

### R-29: Overly strict `allowTools` / `denyTools` validation rejects MCP server tool names

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Individual built-in Bob tool names are fixed (`core-concepts/tools`), but MCP server tool names vary dynamically depending on which MCP servers a user connects. A hard allowlist that rejects all unrecognized tool names would break valid custom agents using `mcp`.
- **Mitigation:** `T30-05` and `T30-09` validate built-in tool names against the documented `core-concepts/tools` catalogue while permitting MCP/custom tool names when `mcp` is declared in `groups:` (and warning rather than hard-failing on unrecognized tool names when `mcp` is present, per `ASSUMPTION-P30-02`).
- **Residual risk:** Low; covered by positive and negative fixtures in `scripts/tests/test_validate_agent.py`.
- **Introduced:** Phase 30 (maps to `R-P30-06` in `specs/plan.md`)

#### Validation Gate V-R29

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `validate_agent.py` accepts MCP tool names in `allowTools` when `mcp` is in `groups` | Unit test in `test_validate_agent.py` passes | ✅ PASS | `test_valid_custom_mcp_tools_when_mcp_group_enabled` passes in `scripts/tests/test_validate_agent.py` (21/21 unit tests OK, `T30-09`). |

---

### R-30: Removing Subagent Delegation leaves incomplete steps or dangling references

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Stripping `## Subagent Delegation`, `spawn_subagent` calls, `references/subagent-guide.md`, and `references/companion-skills.md` from the 13 skills that previously delegated could leave incomplete inline step instructions or broken markdown links.
- **Mitigation:** `T31-05` and `T31-06` review every workflow step to ensure each skill executes cleanly and completely inline in the active context, and run repo-wide `grep` checks across `skills/*/SKILL.md`, `skills/*/README.md`, and `skills/*/references/*.md` for `subagent-guide`, `companion-skills`, and `spawn_subagent`.
- **Residual risk:** Low; mechanically verified by the updated `scripts/validate-skill.sh` in `T31-09`.
- **Introduced:** Phase 31 (maps to `R-P31-01` in `specs/plan.md`)

#### Validation Gate V-R30

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero `subagent-guide`, `companion-skills`, or `spawn_subagent` references remain in `skills/*/SKILL.md` and `skills/*/README.md` | `grep` returns empty and `validate-skill.sh` passes 20/20 | ✅ PASS | All 14 `subagent-guide.md` and 20 `companion-skills.md` files deleted (`T31-04`); zero `subagent-guide`/`companion-skills`/`spawn_subagent` hits in `skills/*/SKILL.md` and `skills/*/README.md`; all 20 `SKILL.md` ≤ 428 lines (max `github-cli/SKILL.md`); `scripts/validate-skill.sh` (Checks 1–10) 20/20 pass (`T31-05`–`T31-09`). |

---

### R-31: Deleting `ci-validate-openers.sh` breaks `skill-lint.yml` or `ci-test.sh`

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Removing `scripts/ci-validate-openers.sh` without simultaneously removing all references in `.github/workflows/skill-lint.yml`, `scripts/ci-test.sh`, and `scripts/AGENTS.md` would cause CI workflow failures.
- **Mitigation:** `T31-08` and `T31-09` retire `scripts/ci-validate-openers.sh`, remove all references from `.github/workflows/skill-lint.yml` and `scripts/`, and verify `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, and `ci-test.sh all` locally before PR submission.
- **Residual risk:** Low; deterministically caught by local CI verification and GitHub Actions on the PR.
- **Introduced:** Phase 31 (maps to `R-P31-02` in `specs/plan.md`)

#### Validation Gate V-R31

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero `ci-validate-openers` references in `scripts/` and `.github/workflows/`, and `ci-test.sh all` exits 0 | `grep` returns empty and `ci-test.sh all` passes | ✅ PASS | `scripts/ci-validate-openers.sh` deleted (`T31-08`); zero `ci-validate-openers` hits in `scripts/` and `.github/workflows/`; `bash scripts/ci-test.sh all` exits 0 (21/21 `validate_agent.py` unit tests OK, 11/11 shell script syntax checks OK, `T31-09`). |

---

### R-32: `validate-skill.sh` rejects `subagent-creator/SKILL.md` for `spawn_subagent` mention

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** `skills/subagent-creator/` documents IBM Bob's built-in tools (including `spawn_subagent`). If `spawn_subagent` remains in `skills/subagent-creator/SKILL.md`, a uniform `spawn_subagent` prohibition in `scripts/validate-skill.sh` would fail on `subagent-creator`.
- **Mitigation:** `T31-03` (`DEC-P31-03`) and `T31-07` place exhaustive Bob tool-catalogue listings (including `spawn_subagent`) exclusively in `skills/subagent-creator/references/tooling-and-evals.md` so all 20 `SKILL.md` files pass the same zero-exemption check.
- **Residual risk:** Low; verified directly by `./scripts/validate-skill.sh skills/subagent-creator`.
- **Introduced:** Phase 31 (maps to `R-P31-03` in `specs/plan.md`)

#### Validation Gate V-R32

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `scripts/validate-skill.sh skills/subagent-creator` exits 0 with zero per-skill exemptions | Exit 0 | ✅ PASS | `skills/subagent-creator/SKILL.md` (420 lines) and `README.md` contain zero `spawn_subagent` mentions while `references/tooling-and-evals.md` retains the Bob tool catalogue (`DEC-P31-03`); `scripts/validate-skill.sh skills/subagent-creator` exits 0 with zero per-skill exemptions (`T31-07`–`T31-09`). |

---

### R-33: `constitution.md` and `skill-creator` drift from new validator checks

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** If `specs/constitution.md`, `templates/skills/`, or `skills/skill-creator/` continue referencing `uses_subagents`, `subagent-guide.md`, or `companion-skills.md` after `scripts/validate-skill.sh` forbids them, future authors will be given contradictory guidance.
- **Mitigation:** `T31-01`/`T31-02` (`templates/skills/`), `T31-04` (`skills/skill-creator/`), `T31-08` (`scripts/validate-skill.sh`), and `T31-10` (`specs/constitution.md` and scoped `AGENTS.md` files) are delivered together in the same Phase 31 PR and verified with `validate-skill.sh` across all 20 skills.
- **Residual risk:** Low; single-PR delivery eliminates cross-PR drift.
- **Introduced:** Phase 31 (maps to `R-P31-04` in `specs/plan.md`)

#### Validation Gate V-R33

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `specs/constitution.md`, `templates/skills/`, `skills/skill-creator/`, and `scripts/validate-skill.sh` enforce the same subagent-free contract | `validate-skill.sh` passes 20/20 and governance grep clean | ✅ PASS | `specs/constitution.md` updated to v1.15 (Phase 31 — v1.25.0) alongside `templates/skills/`, `skills/skill-creator/`, `modes/sdd-workflower.yaml`, scoped `AGENTS.md`, and `scripts/validate-skill.sh` Checks 1–10 (`T31-04`, `T31-08`–`T31-10`); 20/20 skills pass `validate-skill.sh`. |

---

### R-34: Stale `subagent-guide.md` or `companion-skills.md` left on user machines after upgrade

- **Severity:** L | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Users upgrading to `v1.25.0` by running the installer over an existing `~/.bob/skills/` directory without `--clean` will retain stale `references/subagent-guide.md` and `references/companion-skills.md` files from `v1.24.0` or earlier.
- **Mitigation:** `T31-12` documents the removed reference files and recommends reinstalling with `--clean` (or removing stale files) in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`.
- **Residual risk:** Low; non-destructive and clearly communicated in release notes.
- **Introduced:** Phase 31 (maps to `R-P31-05` in `specs/plan.md`)

#### Validation Gate V-R34

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` document removed reference files and `--clean` reinstall guidance | Migration note present in `1.25.0` release notes | ✅ PASS | Explicit `R-34` upgrade cleanup note (`--clean` reinstall / manual removal of `~/.bob/skills/<skill>/references/subagent-guide.md` and `companion-skills.md`) included in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`; `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` exits 0 (`T31-12`). |

---

### RSK-P32-01: Stale skill installs on upgrade (4 retired legacy skills left in `~/.bob/skills/`)

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Users upgrading from `v1.25.0` to `v1.26.0` without `--clean` retain the 4 removed legacy skill directories (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`) inside `~/.bob/skills/`, causing overlapping trigger phrases and outdated workflows alongside the new 8-skill lifecycle.
- **Mitigation:** `T32-13` verifies `install.sh` and `install.ps1` `--clean` behavior detects/removes the 4 retired skill directories; `T32-15` tests `--clean --dry-run` against a synthetic stale skill dir; `T32-17` prominently documents `--clean` reinstall and manual removal in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` (`DEC-P32-06`).
- **Residual risk:** Low once release notes and `--clean` dry-run checks are verified (`V32-13`, `V32-16`).
- **Introduced:** Phase 32

#### Validation Gate V-RSK-P32-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `install.sh --clean --dry-run` flags/handles the 4 retired skills and release notes document `--clean` upgrade guidance | `V32-13` and `V32-16` pass | ✅ PASS | `install.sh --clean --dry-run` flagged all 4 retired skills with replacement hints (`V32-13`, `T32-15`); release notes `--clean` guidance drafted in `T32-17`. |

---

### RSK-P32-02: Legacy root `specs/tasks.md` repos

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Downstream repositories still organized around the pre-Phase-32 root `specs/tasks.md` and `specs/validation.md` layout could fail when running updated `sdd-*` or `task-*` skills that expect `specs/phases/phase-<NN>/`.
- **Mitigation:** `DEC-P32-02` mandates a 3-step phase resolution algorithm across `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-status`, `sdd-rotate-phase`, `task-implement`, `task-verify`, `task-commit`, and `task-merge`: Step 3 falls back to root `specs/tasks.md` when no active `specs/phases/phase-*/` directory exists and prints a non-blocking migration hint pointing to `specs/constitution.md` §2.6.
- **Residual risk:** Low; preserves full compatibility while guiding incremental adoption.
- **Introduced:** Phase 32

#### Validation Gate V-RSK-P32-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Phase-aware SDD and `task-*` skills document Step 3 fallback to root `specs/tasks.md` with migration hint | `V32-04`, `V32-06`, `V32-09` pass | ✅ PASS | `V32-04` (`T32-05`/`T32-06`), `V32-06` (`T32-09`), `V32-07` (`T32-10`), and `V32-09` (`T32-12`) all passed with Step 3 fallback documented (2026-12-23). |

---

### RSK-P32-03: Multi-active-phase ambiguity during header scan

- **Severity:** M | **Probability:** L | **Status:** 🟢 Mitigated
- **Description:** If a repository accidentally has two `specs/phases/phase-*/tasks.md` (or `plan.md`) files marked `Status: 🔵 Active` or `🔵 In Progress` at the same time (e.g., during parallel planning of `phase-<NN+1>/`), Step 2 header scanning could pick the wrong phase silently.
- **Mitigation:** Under `DEC-P32-02`, Step 1 (`--phase <NN>` or task-ID prefix `T<N>-XX`) takes strict priority over scanning; when Step 2 finds more than one active phase directory, skills must stop and disambiguate via `ask_followup_question` rather than guessing.
- **Residual risk:** Low; deterministic prompt-on-ambiguity prevents silent cross-phase edits.
- **Introduced:** Phase 32

#### Validation Gate V-RSK-P32-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `sdd-status`, `sdd-tasks`, and `task-*` skills halt and ask via `ask_followup_question` on multi-active-phase conflicts | `V32-04`, `V32-06`, `V32-09` pass | ✅ PASS | `V32-04` (`T32-05`/`T32-06`), `V32-06` (`T32-09`), and `V32-09` (`T32-12`) all passed with prompt-on-ambiguity rules verified (2026-12-23). |

---

### RSK-P32-04: Phase `plan.md` / `tasks.md` 1,000-line limit breach

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Feature-heavy phases could expand `specs/phases/phase-<NN>/plan.md` or `tasks.md` past the mandatory 1,000-line ceiling (`DEC-P32-04`, `specs/constitution.md` §2.6), eroding readability and agent context budgets.
- **Mitigation:** `sdd-plan` (`T32-05`), `sdd-tasks` (`T32-06`), and `sdd-status` (`T32-09`) enforce `wc -l <= 1000` with explicit split-phase guidance; `T32-14` adds an automated check to `scripts/ci-lint.sh` failing any `specs/phases/phase-<NN>/{plan,tasks}.md` with `NN >= 32` exceeding 1,000 lines; `T32-15` verifies Phase 32 files directly.
- **Residual risk:** Low once enforced in `scripts/ci-lint.sh` (`V32-11`, `V32-14`).
- **Introduced:** Phase 32

#### Validation Gate V-RSK-P32-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `scripts/ci-lint.sh` fails on `phase-32+/{plan,tasks}.md` > 1,000 lines and Phase 32 files are both `<= 1000` lines | `V32-11`, `V32-12`, and `V32-14` pass | ✅ PASS | `scripts/ci-lint.sh` Pass 3 verified (synthetic 1001L FAIL, real `plan.md` 162L, `tasks.md` 658L) across `V32-11`, `V32-12`, `V32-14` (2026-12-23). |

---

### RSK-P32-05: Mode / persona drift vs. 8-skill lifecycle

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** After replacing 4 legacy SDD skills with 6 new ones and updating phase paths to `specs/phases/phase-<NN>/`, `modes/sdd-workflower.yaml` or `agent_personas/*.md` could still invoke deprecated skill names (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`) or reference copy-and-wipe rotation semantics.
- **Mitigation:** `T32-02` audits all 5 SDD personas against the 8-skill names and validates all 16 personas via `scripts/ci-validate-personas.sh`; `T32-13` updates `modes/sdd-workflower.yaml` and asserts zero grep hits for deprecated skill names plus valid YAML syntax via venv PyYAML.
- **Residual risk:** Low; mechanically checked by `V32-02` and `V32-10`.
- **Introduced:** Phase 32

#### Validation Gate V-RSK-P32-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `scripts/ci-validate-personas.sh` exits 0 (16/16) and `modes/sdd-workflower.yaml` has zero deprecated-skill references | `V32-02` and `V32-10` pass | ✅ PASS | `ci-validate-personas.sh` 16/16 PASS (`V32-02`, `T32-02`); `modes/sdd-workflower.yaml` 0 deprecated refs and valid YAML (`V32-10`, `T32-13`, 2026-12-23). |

---

### RSK-P32-06: Eval fixture staleness (pre-Phase-31 subagent assertions)

- **Severity:** L | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Existing `evals/evals.json` files inside refactored skills (`sdd-status`, `sdd-rotate-phase`, `task-verify`) may retain pre-Phase-31 assertions expecting `spawn_subagent` delegation or `subagent-guide.md` references, causing misleading eval failures under the subagent-free contract (`DEC-P31-01`).
- **Mitigation:** `T32-09` (`sdd-status`), `T32-10` (`sdd-rotate-phase`), and `T32-12` (`task-verify`) refresh `evals/evals.json` to assert inline subagent-free execution and valid JSON structure, verified during `scripts/validate-skill.sh` and `T32-15`.
- **Residual risk:** Low; new skills (`T32-03`–`T32-08`) are authored with subagent-free evals from day one.
- **Introduced:** Phase 32

#### Validation Gate V-RSK-P32-06

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Refreshed `evals/evals.json` in `sdd-status`, `sdd-rotate-phase`, and `task-verify` contain zero pre-Phase-31 subagent assertions and pass JSON validation | `V32-06`, `V32-07`, `V32-09` pass | ✅ PASS | Refreshed `evals/evals.json` in `sdd-status` (7 cases, `V32-06`), `sdd-rotate-phase` (7 cases, `V32-07`), and `task-verify` (6 cases, `V32-09`) verified valid JSON and subagent-free (2026-12-23). |

---

### RSK-P33-01: Stale numbered rule files left on user machines on upgrade

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Users upgrading from `v1.26.0` to `v1.27.0` without `--clean` / `-Clean` retain the 4 retired numbered rule files (`01-critical.md`, `02-code-style.md`, `03-testing.md`, `04-documentation.md`) alongside the new consolidated `rules/sdd-rules.md`, risking duplicate or conflicting rule instructions in Bob.
- **Mitigation:** `T33-09` updates `install.sh --clean` and `install.ps1 -Clean` to detect and remove the 4 retired numbered rule files with replacement hints; `T33-11` verifies `--clean --dry-run` against a seeded stale install; `T33-13` documents `--clean` / `-Clean` reinstall and manual removal in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` (`DEC-P33-04`, `DEC-P33-06`).
- **Residual risk:** Low; `install.sh` / `install.ps1` `--clean`/`-Clean`, dry-run detection (`V33-08`, `V33-11`), and release-notes upgrade guide (`T33-13`, `validate-changelog.sh` OK) verified. Formal `V33-14` sign-off occurs in `T33-14`.
- **Introduced:** Phase 33

#### Validation Gate V-RSK-P33-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `install.sh --clean --dry-run` flags all 4 retired numbered rule files and release notes document `--clean` upgrade guidance | `V33-08`, `V33-11`, and `V33-14` pass | ✅ PASS (2026-12-24) | `V33-08` (`T33-09`, `9f14f89`: `install.sh` `bash -n` OK, `install.ps1` `-Clean` parity), `V33-11` (`T33-11`, `a4fc755`: `--clean --dry-run` flagged 7/7 retired artifacts incl. 4 numbered rules), and `T33-13` (`CHANGELOG.md` `[v1.27.0]` & `RELEASE_NOTES.md` `--clean` Upgrade Guide pass `validate-changelog.sh`). |

---

### RSK-P33-02: Stale retired skills and persona left on user machines on upgrade

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Users upgrading from `v1.26.0` to `v1.27.0` without `--clean` / `-Clean` retain the retired `quick-commit` and `task-commit` skill directories and `quick-commit-agent.md` persona alongside unified `skills/git-workflows/`, creating overlapping trigger phrases and outdated delegation surfaces.
- **Mitigation:** `T33-09` updates `install.sh --clean` and `install.ps1 -Clean` to detect and remove `quick-commit`, `task-commit`, and `quick-commit-agent.md` with replacement hints; `T33-11` verifies seeded `--clean --dry-run`; `T33-13` documents upgrade cleanup in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` (`DEC-P33-05`, `DEC-P33-06`).
- **Residual risk:** Low; `install.sh` / `install.ps1` `--clean`/`-Clean`, dry-run detection (`V33-08`, `V33-11`), and release-notes upgrade guide (`T33-13`, `validate-changelog.sh` OK) verified. Formal `V33-14` sign-off occurs in `T33-14`.
- **Introduced:** Phase 33

#### Validation Gate V-RSK-P33-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `install.sh --clean --dry-run` flags `quick-commit`, `task-commit`, and `quick-commit-agent.md` and release notes document `--clean` upgrade guidance | `V33-08`, `V33-11`, and `V33-14` pass | ✅ PASS (2026-12-24) | `V33-08` (`T33-09`, `9f14f89`: `install.sh` `bash -n` OK, `install.ps1` `-Clean` parity), `V33-11` (`T33-11`, `a4fc755`: `--clean --dry-run` flagged 7/7 retired artifacts incl. `quick-commit`, `task-commit`, `quick-commit-agent.md`), and `T33-13` (`CHANGELOG.md` `[v1.27.0]` & `RELEASE_NOTES.md` `--clean` Upgrade Guide pass `validate-changelog.sh`). |

---

### RSK-P33-03: `skills/git-workflows/SKILL.md` exceeding 500-line ceiling during 3-way merge

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Merging `quick-commit`, `task-commit`, and `git-workflows` plus branch-per-phase, conflict-avoidance, and `git worktree` recipes into one skill risks pushing `skills/git-workflows/SKILL.md` past the mandatory 500-line ceiling enforced by `scripts/validate-skill.sh`.
- **Mitigation:** `T33-04` keeps `SKILL.md` concise as an execution router and extracts detailed commit, PR, branching, conflict-avoidance, and `git worktree` recipes into unified `skills/git-workflows/references/`; `T33-11` enforces `wc -l <= 500` via `scripts/ci-validate.sh` and `scripts/ci-lint.sh`.
- **Residual risk:** Low; `SKILL.md` is `317/500` lines and continuously enforced by CI (`V33-03`, `V33-10`).
- **Introduced:** Phase 33

#### Validation Gate V-RSK-P33-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `skills/git-workflows/SKILL.md` is `<= 500` lines, has no duplicate `reference/` dir, and passes `scripts/validate-skill.sh` Checks 1–10 | `V33-03` and `V33-10` pass | ✅ PASS (2026-12-24) | `V33-03` (`T33-04`, `3530993`): `SKILL.md` `317L` (`<= 500`), `reference/` merged into `references/` & deleted, Checks 1–10 `PASS`; `V33-10` (`T33-11`, `a4fc755`): `ci-lint.sh` confirmed `317/500` & `ci-test.sh all` exit `0`. |

---

### RSK-P33-04: Rebase conflict amplification on long-lived multi-commit phase branches

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Replaying many commits on a long-lived phase branch against a moving base branch amplifies merge conflicts across commits and wastes reviewer/agent effort when `rebase` is applied blindly.
- **Mitigation:** `T33-04` documents periodic base syncing and `git worktree` isolation in `skills/git-workflows/`; `T33-06` adds explicit `--strategy rebase|squash|merge` support to `skills/task-merge/`, keeping `rebase` default for short-lived task PRs while recommending `squash` or `merge` for divergent multi-commit phase PRs (`DEC-P33-01`, `DEC-P33-03`).
- **Residual risk:** Low; periodic sync, worktrees, and selectable merge strategies are documented and validated (`V33-03`, `V33-05`).
- **Introduced:** Phase 33

#### Validation Gate V-RSK-P33-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `git-workflows` documents periodic sync/worktrees and `task-merge` supports `--strategy rebase\|squash\|merge` with phase-PR guidance | `V33-03` and `V33-05` pass | ✅ PASS (2026-12-24) | `V33-03` (`T33-04`, `3530993`): `git-workflows` `PASS` (`317L`, `8` evals, `test_clean_branches.sh` `10/10`); `V33-05` (`T33-06`, `e062ab2`): `task-merge` `PASS` (`320L`, `9` evals covering `--base`, `--strategy`, phase-PR gate). |

---

### RSK-P33-05: Shared root living-file merge conflicts across concurrent phase branches

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Concurrent phase branches editing shared root living files (`CHANGELOG.md`, `specs/plan.md`, `specs/phases/README.md`, `specs/decisions.md`, `specs/risk-register.md`, `specs/spec-index.md`, `VERSION`) before merge guarantee recurring textual merge conflicts.
- **Mitigation:** `T33-07` embeds disjoint ownership planning, phase-scoped IDs (`T<NN>-XX`, `V<NN>-XX`, `DEC-P<NN>-<XX>`, `RSK-P<NN>-<XX>`), and shared-root-file deferral warnings in `sdd-plan`, `sdd-tasks`, `sdd-governance`, and `sdd-status`; `T33-08` adds two-stage `sdd-rotate-phase` closeout (`--stage phase-branch` strictly inside `specs/phases/phase-<NN>/`, `--stage post-merge` on base branch) (`DEC-P33-02`, `DEC-P33-03`).
- **Residual risk:** Low; guardrails and two-stage rotation are implemented and validated across SDD skills and personas (`V33-06`, `V33-07`).
- **Introduced:** Phase 33

#### Validation Gate V-RSK-P33-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| SDD skills enforce deferral/scoped-ID guardrails and `sdd-rotate-phase` implements `--stage phase-branch` / `--stage post-merge` | `V33-06` and `V33-07` pass | ✅ PASS (2026-12-24) | `V33-06` (`T33-07`, `bbd5ebb`; regex widened `d391e76`): all `5` SDD skills & personas `PASS`; `V33-07` (`T33-08`, `e08899e`): `sdd-rotate-phase` (`315L`, `10` evals) & `sdd-snapshot-agent.md` `PASS`. |

---

### RSK-P33-06: Dangling retired-asset references in evals, mode, or docs

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** After removing `rules/01-critical.md`–`04-documentation.md`, `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md`, stale references could survive inside `evals/evals.json`, cross-skill docs, `modes/sdd-workflower.yaml`, scoped `AGENTS.md` files, or user documentation.
- **Mitigation:** `T33-06` and `T33-07` clean cross-skill refs and eval fixtures; `T33-09` updates `modes/sdd-workflower.yaml`; `T33-10` syncs `AGENTS.md`, `skills/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, and `specs/spec-index.md`; `T33-11` runs repo-wide dangling-reference grep checks and full CI validation.
- **Residual risk:** Low; zero dangling active references verified across skills, mode, personas, and active docs (`V33-05`, `V33-06`, `V33-08`, `V33-09`, `V33-10`).
- **Introduced:** Phase 33

#### Validation Gate V-RSK-P33-06

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero dangling active references to `quick-commit`, `task-commit`, `quick-commit-agent`, or `01-critical.md`–`04-documentation.md` remain across skills, mode, evals, and active docs | `V33-05`, `V33-06`, `V33-08`, `V33-09`, and `V33-10` pass | ✅ PASS (2026-12-24) | `V33-05` (`e062ab2`), `V33-06` (`bbd5ebb`), `V33-08` (`9f14f89`: mode `0` retired hits), `V33-09` (`90b7bdc`: docs `0` dangling active refs), and `V33-10` (`a4fc755`: `ci-test.sh all` & `ci-lint.sh` exit `0`) all passed. |

---

### RSK-P34-01: Stale retired personas left on user machines on upgrade

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Users upgrading from `v1.27.0` to `v1.28.0` without `--clean` / `-Clean` retain the 4 retired agent persona files (`sdd-status-analyzer.md`, `release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, and `release-preflight-test-suite.md`) in `~/.bob/agents/` alongside the consolidated `sdd-spec-validator.md` and `release-preflight-checker.md` personas, causing stale or conflicting subagent listings.
- **Mitigation:** `T34-09` adds all 4 retired persona filenames to `install.sh --clean` and `install.ps1 -Clean` with replacement hints; `T34-11` verifies seeded `--clean --dry-run` detection; `T34-13` documents `--clean` / `-Clean` upgrade steps and manual cleanup commands in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` (`DEC-P34-02`, `DEC-P34-03`, `DEC-P34-05`).
- **Residual risk:** Low; `install.sh` / `install.ps1` `--clean`/`-Clean` handling, dry-run detection (`V34-08`, `V34-10`), and release-notes `--clean` upgrade guidance (`T34-13`, `validate-changelog.sh` OK) verified. Formal `V34-13` gate sign-off occurs in `T34-14`.
- **Introduced:** Phase 34

#### Validation Gate V-RSK-P34-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `install.sh --clean --dry-run` flags all 4 retired personas (`sdd-status-analyzer.md`, `release-preflight-{clean-tree,tag-check,test-suite}.md`), `install.ps1 -Clean` has parity, and release notes document `--clean` upgrade guidance | `V34-08`, `V34-10`, and `V34-13` pass | ✅ PASS (2026-12-24) | `V34-08` (`T34-09`, `ea25601`: `install.sh` `bash -n` OK, `install.ps1` `-Clean` parity for all 4 retired personas), `V34-10` (`T34-11`, `1273b24`: seeded `--clean --dry-run` detected 4/4 retired personas with replacement hints), and `T34-13` (`CHANGELOG.md` `[v1.28.0]` & `release-notes/RELEASE_NOTES.md` `--clean`/`-Clean` + manual `rm` Upgrade Guide for all 4 retired personas pass `validate-changelog.sh`). |

---

### RSK-P34-02: `task-implementer` over-broad tool or unconfirmed git mutation risk

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Because `agent_personas/task-implementer.md` requires `edit` and `execute` groups to implement arbitrary single tasks (code, tests, scripts, docs, skills, personas), over-broad tool grants or lax behavioral guardrails could allow it to spawn recursive subagents, switch modes, or run unconfirmed `git commit`, `git push`, `git tag`, or PR creation/merge commands bypassing `sdd-workflower`'s confirmation gates.
- **Mitigation:** `T34-07` scopes `task-implementer.md` strictly to `groups:` (`read`, `edit`, `execute`, `mcp`, `skill`, `todo`), explicitly excluding `mode`, `subagent`, `subtask`, and `workflow`, and embeds explicit non-negotiable rules forbidding unconfirmed git commits, pushes, tags, or PR mutations (`DEC-P34-04`); `T34-11` validates all personas via `scripts/ci-validate-personas.sh` and group-exclusion checks.
- **Residual risk:** Low; least-privilege `groups:` scoping, excluded groups, and confirmation-gate guardrails are verified (`V34-06`, `V34-10`).
- **Introduced:** Phase 34

#### Validation Gate V-RSK-P34-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `task-implementer.md` declares exactly `read`, `edit`, `execute`, `mcp`, `skill`, `todo` (excluding `mode`, `subagent`, `subtask`, `workflow`), forbids unconfirmed git/PR mutations, and passes `scripts/ci-validate-personas.sh` | `V34-06` and `V34-10` pass | ✅ PASS (2026-12-24) | `V34-06` (`T34-07`, `612a936`: `task-implementer.md` declares `read`, `edit`, `execute`, `mcp`, `skill`, `todo`, excludes `mode`/`subagent`/`subtask`/`workflow`, forbids unconfirmed git/PR mutations) and `V34-10` (`T34-11`, `1273b24`: `ci-validate-personas.sh` `15/15` `PASS`, `ci-test.sh all` exit `0`). |

---

### RSK-P34-03: `allowedSubagents` YAML schema mismatch with IBM Bob

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** IBM Bob parses `allowedSubagents:` as a mode-level flat multi-line YAML block-list of custom-agent persona names (`- <name>` per line). Using inline list syntax (`[...]`), nested maps, incorrect indentation, or mismatched persona names would cause Bob to silently ignore or reject subagent delegation in `modes/sdd-workflower.yaml`.
- **Mitigation:** `T34-09` authors `allowedSubagents:` as a flat multi-line YAML block-list matching all 15 `agent_personas/*.md` `name:` values verbatim and verifies parsing + 15/15 set parity + `customInstructions` coverage via PyYAML (`DEC-P34-05`); `T34-11` re-runs the full mode and CI validation suite.
- **Residual risk:** Low; PyYAML schema parsing, flat block-list format, 15/15 persona parity, and workflow wiring are verified (`V34-08`, `V34-10`).
- **Introduced:** Phase 34

#### Validation Gate V-RSK-P34-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `modes/sdd-workflower.yaml` parses cleanly via PyYAML, declares `allowedSubagents:` in flat multi-line block-list syntax matching `agent_personas/*.md` `name:` values 15/15, and wires all 15 personas in `customInstructions` | `V34-08` and `V34-10` pass | ✅ PASS (2026-12-24) | `V34-08` (`T34-09`, `ea25601`: PyYAML parse OK, `allowedSubagents:` flat multi-line block-list `15/15` exact match with `agent_personas/*.md`, `15/15` wired in `customInstructions`) and `V34-10` (`T34-11`, `1273b24`: mode `allowedSubagents` check & full CI suite exit `0`). |

---

### RSK-P34-04: Loss of per-task status output after retiring `sdd-status-analyzer.md`

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Retiring `agent_personas/sdd-status-analyzer.md` risks losing fast per-task checkbox status reporting (`tasks` array by workstream, `in_progress_ids`, `next_pending_id`, and plain-text progress summary) or forcing callers to run slow full 5-spec validation whenever they only need a progress check.
- **Mitigation:** `T34-03` adds `scope: "status-only"` and Step 1.5 branch-name phase inference (`^(feature/)?phase[-/]?0*([0-9]+)`) to `agent_personas/sdd-spec-validator.md`, and extends `## Output Constraints` with `tasks` (`id`, `title`, `status`, `workstream`), `in_progress_ids`, and `next_pending_id` before deleting `sdd-status-analyzer.md` (`DEC-P34-02`).
- **Residual risk:** Low; `sdd-spec-validator.md` preserves full status-reporting parity and passes schema validation (`V34-03`, `V34-10`).
- **Introduced:** Phase 34

#### Validation Gate V-RSK-P34-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `agent_personas/sdd-spec-validator.md` includes `scope: "status-only"`, Step 1.5 branch-name inference, and `tasks`/`in_progress_ids`/`next_pending_id` in `## Output Constraints`, and passes `scripts/ci-validate-personas.sh` | `V34-03` and `V34-10` pass | ✅ PASS (2026-12-24) | `V34-03` (`T34-03`, `3d91b7c`: `sdd-spec-validator.md` adds `scope: "status-only"`, Step 1.5 inference, and `tasks`/`in_progress_ids`/`next_pending_id` schema; `sdd-status-analyzer.md` deleted) and `V34-10` (`T34-11`, `1273b24`: `ci-validate-personas.sh` `15/15` `PASS`). |

---

### RSK-P34-05: Dangling references to retired personas in docs, mode, or `AGENTS.md`

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** After removing `sdd-status-analyzer.md` and the 3 legacy `release-preflight-{clean-tree,tag-check,test-suite}.md` personas, stale references could remain in `modes/sdd-workflower.yaml`, `agent_personas/AGENTS.md`, root `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, or `specs/spec-index.md`, misleading users and agents.
- **Mitigation:** `T34-09` cleans `modes/sdd-workflower.yaml`; `T34-10` synchronizes all scoped `AGENTS.md` files, user documentation, and `specs/spec-index.md`; `T34-11` runs repo-wide active-doc grep verification and the full CI validation suite (`DEC-P34-02`, `DEC-P34-03`, `DEC-P34-05`).
- **Residual risk:** Low; zero dangling active references verified across mode config, scoped `AGENTS.md` files, active docs, and `specs/spec-index.md` (`V34-08`, `V34-09`, `V34-10`).
- **Introduced:** Phase 34

#### Validation Gate V-RSK-P34-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero dangling active references to `sdd-status-analyzer` or `release-preflight-{clean-tree,tag-check,test-suite}` remain in `modes/sdd-workflower.yaml`, `agent_personas/AGENTS.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, or `docs/INSTALL.md` | `V34-08`, `V34-09`, and `V34-10` pass | ✅ PASS (2026-12-24) | `V34-08` (`T34-09`, `ea25601`: mode `0` retired persona refs), `V34-09` (`T34-10`, `2b74c51`: `agent_personas/AGENTS.md`, `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/spec-index.md` synced with `0` dangling active refs), and `V34-10` (`T34-11`, `1273b24`: full CI suite exit `0`). |

---

### RSK-P34-06: Rule omission or ID drift during mode-to-rules consolidation and `- (Letter-##)` prefix reformatting

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Trimming inline rules from `modes/sdd-workflower.yaml`, consolidating net-new rules into `rules/sdd-rules.md`, and reformatting all existing bullets from trailing suffix (`(Letter-##)`) to leading prefix (`- (Letter-##) <Rule-definition>`) risks accidentally dropping a normative rule, renumbering an existing ID (`C-00`–`C-19`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-23`), or leaving mixed suffix/prefix bullets behind.
- **Mitigation:** `T34-08` audits every rule in `modes/sdd-workflower.yaml` against `rules/sdd-rules.md`, preserves all 91 existing rule IDs verbatim without renumbering, appends only `C-20` and `D-24`–`D-26` (95 rules total), and mechanically verifies `^- \([CSTD]-[0-9]{2}\) ` count equals `95` with `0` trailing suffix matches (`DEC-P34-06`); `T34-09` trims `modes/sdd-workflower.yaml` only after `T34-08` completes, retaining critical orchestrator rules inline; `T34-11` re-verifies counts and CI checks.
- **Residual risk:** Low; all 91 existing IDs preserved + 4 appended (`95` prefix-formatted bullets, `0` trailing suffixes) and critical inline mode rules verified (`V34-07`, `V34-08`, `V34-10`).
- **Introduced:** Phase 34

#### Validation Gate V-RSK-P34-06

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `rules/sdd-rules.md` preserves all 91 existing IDs plus `C-20` and `D-24`–`D-26` (`95` rules matching `^- \([CSTD]-[0-9]{2}\) `, `0` trailing suffix IDs), `rules/AGENTS.md` matches, and `modes/sdd-workflower.yaml` retains critical inline rules | `V34-07`, `V34-08`, and `V34-10` pass | ✅ PASS (2026-12-24) | `V34-07` (`T34-08`, `31a8b6f`: `rules/sdd-rules.md` `95` prefix-formatted rules, `0` trailing suffix IDs; `rules/AGENTS.md` updated), `V34-08` (`T34-09`, `ea25601`: `modes/sdd-workflower.yaml` trimmed to critical inline rules only), and `V34-10` (`T34-11`, `1273b24`: rules format & CI audit exit `0`). |

---

### RSK-P35-01: Unreviewed standalone `task-merge` bypass risk

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Splitting `skills/task-merge/` into read-only `skills/task-review/` and merge-only `skills/task-merge/` creates a risk that a caller invokes `task-merge` directly without running `task-review` first, potentially merging unreviewed changes, a `BLOCKED` PR, or an incomplete phase branch PR.
- **Mitigation:** `T35-04` embeds lightweight pre-merge guardrails in `skills/task-merge/SKILL.md` (prompt via `ask_followup_question` recommending `task-review` when unreviewed, halt on any `BLOCKED` verdict, and verify `tasks.md` checkboxes + `validation.md` pre-tag gates on phase-branch PRs), while keeping remote merges behind `C-17`/`C-19`. `T35-10` enforces Stage 5 `task-review` → Confirmation Gate 3 (`C-17`) → `task-merge` ordering in `modes/sdd-workflower.yaml` (`DEC-P35-01`).
- **Residual risk:** Low; pre-merge guardrails, duplicated review-file removal, Stage 5 orchestration wiring, and full CI suite are verified (`V35-04`, `V35-09`, `V35-12`).
- **Introduced:** Phase 35

#### Validation Gate V-RSK-P35-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `skills/task-merge/SKILL.md` references `task-review`, enforces pre-merge guardrails (unreviewed prompt, `BLOCKED` halt, phase-PR check), retains `C-17`/`C-19`, and `modes/sdd-workflower.yaml` wires Stage 5 `task-review` → `C-17` → `task-merge` | `V35-04`, `V35-09`, and `V35-12` pass | ✅ PASS (2026-12-24) | `V35-04` (`T35-04`, `61a62d2`: `task-merge` `330L`, `PASS: task-merge`, duplicated review files removed, `task-review` cross-referenced), `V35-09` (`T35-10`, `a76555e`: Stage 5 updated for `task-review`/`task-merge` split), and `V35-12` (`T35-13`, `3fd9d69`: full CI suite exit `0`). |

---

### RSK-P35-02: Missing Bash/PowerShell QA tools (`shellcheck`, `shfmt`, `bats`, `pwsh`, `PSScriptAnalyzer`, `Pester`) on developer hosts

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Developer machines and minimal CI containers frequently lack one or more of `shellcheck`, `shfmt`, `bats`, `pwsh`, `PSScriptAnalyzer`, or `Pester`, which could cause `qa-bash` / `qa-powershell` runner scripts to fail cryptically or silently report false passes.
- **Mitigation:** `T35-05` and `T35-06` build `run_checks.sh` in both skills to explicitly detect missing tools, emit clean `[FAIL]`/`[WARN]` diagnostics with actionable install hints (never silent skips reported as pass), and provide `bootstrap_qa.sh --dry-run` (`DEC-P35-02`, `DEC-P35-03`).
- **Residual risk:** Low; both `qa-bash` and `qa-powershell` runner scripts pass `bash -n`, validate cleanly, and handle missing tools explicitly (`V35-05`, `V35-06`).
- **Introduced:** Phase 35

#### Validation Gate V-RSK-P35-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `skills/qa-bash/scripts/run_checks.sh` and `skills/qa-powershell/scripts/run_checks.sh` pass `bash -n`, handle missing tools cleanly with explicit status/hints, and both skills pass `scripts/validate-skill.sh` | `V35-05` and `V35-06` pass | ✅ PASS (2026-12-24) | `V35-05` (`T35-05`, `ae507ed`: `qa-bash` `196L`, `PASS: qa-bash`, `bash -n` OK, `run_checks.sh --project-dir scripts --scope syntax` `11/11` PASS) and `V35-06` (`T35-06`, `3174f18`: `qa-powershell` `256L`, `PASS: qa-powershell`, `bash -n` OK, missing-`pwsh` handling verified). |

---

### RSK-P35-03: `install.sh`/`install.ps1` URL regressions between `github.com` and GHE hosts

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Switching default remote host/repo values from `github.ibm.com` / `jfls/sdd-workflower-agent` to `github.com` / `jflopez08/sdd-workflower-agent` across `install.sh`, `install.ps1`, `scripts/release.sh`, `docs/INSTALL.md`, and `README.md` risks breaking API/raw URL construction, leaving stale `jfls/` URLs, or regressing `GH_HOST`/`REPO`/`GH_TOKEN` overrides for GitHub Enterprise and private-fork users.
- **Mitigation:** `T35-09` updates defaults cleanly while preserving `GH_HOST`, `REPO`, and `GH_TOKEN` overrides and describing `GH_TOKEN` as optional for public GitHub; `T35-12` aligns `docs/INSTALL.md` and `README.md`; `T35-13` verifies `bash install.sh --dry-run` and `./scripts/release.sh --dry-run 1.29.0` (`DEC-P35-04`).
- **Residual risk:** Low; defaults, overrides, doc URLs, and dry-run checks are all verified with zero legacy `jfls/`/`github.ibm.com` defaults (`V35-08`, `V35-11`, `V35-12`).
- **Introduced:** Phase 35

#### Validation Gate V-RSK-P35-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `install.sh`, `install.ps1`, `scripts/release.sh`, `docs/INSTALL.md`, and `README.md` default to `github.com`/`jflopez08/sdd-workflower-agent`, contain zero `jfls/sdd-workflower-agent` defaults, retain `GH_HOST`/`REPO`/`GH_TOKEN` overrides, and pass dry-run checks | `V35-08`, `V35-11`, and `V35-12` pass | ✅ PASS (2026-12-24) | `V35-08` (`T35-09`, `518b9d7`: `bash -n` OK, `github.com` & `jflopez08/sdd-workflower-agent` defaults set, zero `jfls/`/`github.ibm.com`, `release.sh --help` exit `0`), `V35-11` (`T35-12`, `8a9c913`: docs synced, zero `jfls/`), and `V35-12` (`T35-13`, `3fd9d69`: `install.sh --dry-run` `23/17/1` `jflopez08` & `release.sh --dry-run 1.29.0` exit `0` targeting `GH_HOST=github.com`). |

---

### RSK-P35-04: `allowedSubagents:` CI gate failing on intermediate edits

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Promoting the `modes/sdd-workflower.yaml` `allowedSubagents:` + `customInstructions` 1:1 parity check into `scripts/ci-validate-personas.sh` causes CI to fail whenever a persona file is added, renamed, or removed without simultaneously updating `modes/sdd-workflower.yaml` in the same PR or commit sequence.
- **Mitigation:** `T35-10` brings `modes/sdd-workflower.yaml` to exact 17/17 parity before `T35-11` enables Check 4 in `scripts/ci-validate-personas.sh` and expands `.github/workflows/agent-persona-lint.yml` `paths:` to include `modes/sdd-workflower.yaml` (`DEC-P35-05`).
- **Residual risk:** Low; `17/17` parity is enforced by `ci-validate-personas.sh` Check 4 and triggered on `modes/sdd-workflower.yaml` changes (`V35-09`, `V35-10`).
- **Introduced:** Phase 35

#### Validation Gate V-RSK-P35-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `scripts/ci-validate-personas.sh` Check 4 verifies `allowedSubagents:` 17/17 parity and `customInstructions` coverage and exits 0; `.github/workflows/agent-persona-lint.yml` triggers on `modes/sdd-workflower.yaml` | `V35-09` and `V35-10` pass | ✅ PASS (2026-12-24) | `V35-09` (`T35-10`, `a76555e`: `17/17` `allowedSubagents:` & `customInstructions` parity PASS) and `V35-10` (`T35-11`, `dcf495c`: `ci-validate-personas.sh` `17/17` `Mode-parity: PASS`, workflow YAML OK). |

---

### RSK-P35-05: `pwsh` unavailability on local Linux hosts

- **Severity:** L | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Local Linux developer environments frequently do not have PowerShell (`pwsh`) installed, so making `install.ps1` AST syntax checking unconditionally mandatory in `scripts/ci-test.sh` would block local test runs.
- **Mitigation:** `T35-11` gates the `install.ps1` AST check in `scripts/ci-test.sh` on `command -v pwsh` (logging an explicit `[WARN]` when absent locally) while adding an unconditional `pwsh` AST syntax check step in `.github/workflows/skill-lint.yml` (`DEC-P35-05`).
- **Residual risk:** Low; local runs degrade cleanly with `[WARN]` (`V35-10`), while unconditional `pwsh` AST syntax checking on `install.ps1` is enforced in `.github/workflows/skill-lint.yml` on Release PR CI (tracked to completion in `V35-16` / `T35-16`).
- **Introduced:** Phase 35

#### Validation Gate V-RSK-P35-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `scripts/ci-test.sh` runs `pwsh` AST check when available (or logs `[WARN]` when absent) and `.github/workflows/skill-lint.yml` runs the AST check unconditionally and passes in CI | `V35-10` and `V35-14` pass | ✅ PASS (2026-12-24) | `V35-10` (`T35-11`, `dcf495c`: `ci-test.sh all` `12/12` shell syntax + clean `[WARN]` when `pwsh` absent locally; `.github/workflows/skill-lint.yml` unconditional `pwsh` AST step YAML-verified and enforced on Release PR CI, audited at `T35-16`). |

---

### RSK-P35-06: Doc/count drift across 23 skills and 17 personas

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Expanding from 20 skills / 15 personas to 23 skills / 17 personas requires updating `specs/constitution.md`, `modes/sdd-workflower.yaml`, four scoped `AGENTS.md` files, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `README.md`, and `specs/spec-index.md`; missing any surface leaves inconsistent counts or incomplete inventories.
- **Mitigation:** `T35-02` amends `specs/constitution.md` (v1.20), `T35-10` updates `modes/sdd-workflower.yaml`, `T35-12` synchronizes all scoped `AGENTS.md` files, `docs/`, `README.md`, and `specs/spec-index.md`, and `T35-13` runs full CI plus grep verification across all updated surfaces (`DEC-P35-06`).
- **Residual risk:** Low; all normative, mode, doc, scoped `AGENTS.md`, and `spec-index.md` surfaces consistently reflect `23` skills and `17` personas (`V35-02`, `V35-11`, `V35-12`).
- **Introduced:** Phase 35

#### Validation Gate V-RSK-P35-06

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `specs/constitution.md` (v1.20), scoped `AGENTS.md` files, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `README.md`, and `specs/spec-index.md` consistently reflect 23 skills and 17 personas with zero missing entries | `V35-02`, `V35-11`, and `V35-12` pass | ✅ PASS (2026-12-24) | `V35-02` (`T35-02`, `84ed615`: `constitution.md` v1.20 updated), `V35-11` (`T35-12`, `8a9c913`: 8 doc/`AGENTS.md`/`spec-index.md` files synced to `23` skills / `17` personas, `SPEC-188`–`194` `Implemented`), and `V35-12` (`T35-13`, `3fd9d69`: full CI suite `23/23` skills, `17/17` personas, `95` rules exit `0`). |

---

### RSK-P36-01: Incomplete rename (`sdd-workflower` / `github-cli`) breaking CI or installers

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Renaming `skills/github-cli/` → `skills/gh-cli-workflows/`, `modes/sdd-workflower.yaml` → `modes/sdd-assistant.yaml`, `rules-sdd-workflower/` → `rules-sdd-assistant/`, and `sdd-workflower-agent` → `sdd-assistant-agent` risks leaving stale references in scripts, GitHub Actions workflows, personas, active skills, templates, or installers that break CI checks or installations.
- **Mitigation:** `T36-04`, `T36-06`, `T36-07`, `T36-08`, `T36-09`, `T36-10`, and `T36-11` migrate every active surface systematically; `T36-12` runs repo-wide active-surface grep audits plus the full CI suite (`DEC-P36-03`, `DEC-P36-04`).
- **Residual risk:** Low; all active surfaces migrated with zero stray `github-cli`/`sdd-workflower` hits and full CI suite passing (`V36-04`, `V36-06`, `V36-07`, `V36-08`, `V36-11`, `V36-12`).
- **Introduced:** Phase 36

#### Validation Gate V-RSK-P36-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero dangling active references to `github-cli`, `modes/sdd-workflower.yaml`, `rules-sdd-workflower`, or `sdd-workflower-agent` remain outside frozen archives and `--clean` migration lists; full CI suite passes | `V36-04`, `V36-06`, `V36-07`, `V36-08`, and `V36-12` pass | ✅ PASS (2026-12-24) | `V36-04` (`T36-04`, `337470d`), `V36-06` (`T36-06`, `0e807ea`), `V36-07` (`T36-07`, `f4260b6`), `V36-08` (`T36-08`, `2e3d5b7`), and `V36-11`/`V36-12` (`T36-12`, `45c5fb4`: zero active `github-cli`/`sdd-workflower` hits; `ci-test.sh all`, `ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh` all exit `0`). |

---

### RSK-P36-02: Stale global rules or `.bob/rules/` mode leakage in workspace installs

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Installing rules into workspace-wide `<ws>/.bob/rules/` leaks SDD rules into unrelated Bob modes, while missing workspace-first resolution in `modes/sdd-assistant.yaml` can cause a workspace-scoped install to silently load stale global rules from `~/.bob/rules-sdd-assistant/` (or legacy `~/.bob/rules-sdd-workflower/`).
- **Mitigation:** `T36-07` enforces workspace-first rule resolution in `modes/sdd-assistant.yaml`; `T36-09` (`install.sh --workspace`/`-w`) and `T36-10` (`install.ps1 -Workspace`) install rules strictly into `<ws>/.bob/rules-sdd-assistant/sdd-rules.md` (never `<ws>/.bob/rules/`); `T36-12` runs an end-to-end workspace install check (`DEC-P36-01`).
- **Residual risk:** Low; workspace-first resolution, mode-scoped `.bob/rules-sdd-assistant/` installation, and end-to-end temp-workspace smoke test are verified (`V36-07`, `V36-09`, `V36-10`, `V36-11`, `V36-12`).
- **Introduced:** Phase 36

#### Validation Gate V-RSK-P36-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Workspace installs place `sdd-rules.md` strictly under `<ws>/.bob/rules-sdd-assistant/` (never `<ws>/.bob/rules/`), `modes/sdd-assistant.yaml` resolves workspace-first, and end-to-end workspace install check passes | `V36-07`, `V36-09`, `V36-10`, and `V36-12` pass | ✅ PASS (2026-12-24) | `V36-07` (`T36-07`, `f4260b6`: workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback), `V36-09` (`T36-09`, `1cace23` & `T36-10`, `f37382e`: `install.sh --workspace`/`install.ps1 -Workspace` target `.bob/rules-sdd-assistant/`), and `V36-11` (`T36-12`, `45c5fb4`: temp-workspace e2e passed with `23` skills, `17` agents, `['keep-me', 'sdd-assistant']`, no `.bob/settings`). |

---

### RSK-P36-03: Backup `.bak.*` Git clutter in workspace repos

- **Severity:** L | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Repeated workspace-scoped installs that create timestamped `.bak.*` backups under `<ws>/.bob/` can clutter `git status` or accidentally be committed inside target repositories.
- **Mitigation:** `T36-09` and `T36-10` implement safe backup handling with clear operator messaging and `.gitignore` guidance for workspace `.bob/` backup files; `T36-11` documents workspace backup and trust guidance in `docs/INSTALL.md` and `README.md` (`DEC-P36-01`).
- **Residual risk:** Low; workspace trust, backup, and `.gitignore` guidance are implemented in both installers and documented (`V36-09`, `V36-10`).
- **Introduced:** Phase 36

#### Validation Gate V-RSK-P36-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `install.sh`, `install.ps1`, and `docs/INSTALL.md` emit clear backup/`.gitignore` and workspace-trust guidance for workspace installs | `V36-09`, `V36-10`, and `V36-11` pass | ✅ PASS (2026-12-24) | `V36-09` (`T36-09`, `1cace23` & `T36-10`, `f37382e`: workspace trust/`.gitignore`/backup notes in `install.sh` & `install.ps1`) and `V36-10` (`T36-11`, `69bcf1d`: `docs/INSTALL.md` & `README.md` synced). |

---

### RSK-P36-04: Breaking upgrades for existing `sdd-workflower` / `github-cli` users

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Users upgrading from `v1.29.0` to `v1.30.0` without cleanup retain stale `github-cli` skills, `rules-sdd-workflower/` directories, and legacy `sdd-workflower` mode entries alongside `gh-cli-workflows`, `rules-sdd-assistant/`, and `sdd-assistant`.
- **Mitigation:** `T36-09` (`install.sh --clean`) and `T36-10` (`install.ps1 -Clean`) detect and retire `github-cli`, `rules-sdd-workflower/`, and legacy `sdd-workflower` mode entries with migration hints; `T36-12` tests seeded `--clean`; `T36-14` documents upgrade steps in `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` (`DEC-P36-03`, `DEC-P36-04`, `DEC-P36-06`).
- **Residual risk:** Low; `install.sh --clean`, `install.ps1 -Clean` parity, and seeded workspace migration smoke test (`V36-09`, `V36-11`) are verified; release-notes upgrade guide is drafted and validated in `T36-14` / `V36-14`.
- **Introduced:** Phase 36

#### Validation Gate V-RSK-P36-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Seeded `install.sh --clean --dry-run` detects `github-cli`, `rules-sdd-workflower/`, and legacy `sdd-workflower` mode entries, `install.ps1 -Clean` matches parity, and release notes document upgrade cleanup | `V36-09`, `V36-10`, `V36-12`, and `V36-14` pass | ✅ PASS (2026-12-24) | `V36-09` (`T36-09`, `1cace23` & `T36-10`, `f37382e`: `--clean`/`-Clean` v1.30.0 migration for `github-cli`, `rules-sdd-workflower`, `sdd-workflower` mode entry) and `V36-11` (`T36-12`, `45c5fb4`: seeded temp-workspace `--clean` removed legacy dirs and retained `['keep-me', 'sdd-assistant']`; `CHANGELOG.md`/`RELEASE_NOTES.md` upgrade guide tracked in `T36-14`/`V36-14`). |

---

### RSK-P36-05: Accidental edits to frozen historical snapshots

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Repository-wide rebrand operations from `sdd-workflower` to `sdd-assistant` and `github-cli` to `gh-cli-workflows` risk inadvertently mutating frozen phase directories (`specs/phases/phase-01/`–`phase-35/`), `phase-file-examples/`, `phase-planning-prompts/`, or historical `CHANGELOG.md` / `specs/decisions.md` entries, violating `specs/constitution.md` §2.6.
- **Mitigation:** `T36-08` and `T36-11` restrict edits strictly to active files and living specs; `T36-12` runs `git diff` frozen-history audits confirming zero mutations to frozen directories or historical records (`DEC-P36-04`).
- **Residual risk:** Low; `git diff --name-status a15b783 -- specs/phases/phase-01 specs/phases/phase-35 phase-file-examples` returned empty (`V36-08`, `V36-10`, `V36-12`).
- **Introduced:** Phase 36

#### Validation Gate V-RSK-P36-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `git diff` against Phase 36 baseline shows zero edits inside `specs/phases/phase-01/`–`phase-35/`, `phase-file-examples/`, `phase-planning-prompts/`, or historical `CHANGELOG.md` / `specs/decisions.md` entries | `V36-08`, `V36-11`, and `V36-12` pass | ✅ PASS (2026-12-24) | `V36-08` (`T36-08`, `2e3d5b7`), `V36-10` (`T36-11`, `69bcf1d`), and `V36-12` (`T36-12`, `45c5fb4` / re-run in `T36-13`: `git diff --name-status a15b783 -- specs/phases/phase-01 specs/phases/phase-35 phase-file-examples` returned empty). |

---

### RSK-P36-06: `gh-cli-workflows` exceeding 500 lines or failing skill/test validation

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Restructuring `skills/github-cli/` into `skills/gh-cli-workflows/` and expanding it with `git-workflows`-style workflows, `references/`, `templates/`, `scripts/` (+ offline tests), `evals/`, and `eval-viewer/` risks exceeding the 500-line `SKILL.md` ceiling, missing TOCs, or failing `validate-skill.sh` / offline script tests.
- **Mitigation:** `T36-04` keeps `SKILL.md <= 500` lines and subagent-free by delegating detailed command recipes to `references/`; `T36-05` adds `## Contents` TOCs, executable strict-mode scripts, offline `test_gh_scripts.sh`, `evals/`, and `eval-viewer/`; `T36-12` runs `validate-skill.sh` and the full CI suite (`DEC-P36-03`).
- **Residual risk:** Low; `SKILL.md` is `343/500` lines, offline tests pass `13/13`, and full CI validation passes (`V36-04`, `V36-05`, `V36-11`).
- **Introduced:** Phase 36

#### Validation Gate V-RSK-P36-06

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `skills/gh-cli-workflows/SKILL.md` is `<= 500` lines, all `references/*.md` carry `## Contents` TOCs, `scripts/test_gh_scripts.sh` passes offline, and `scripts/validate-skill.sh skills/gh-cli-workflows` exits 0 | `V36-04`, `V36-05`, and `V36-12` pass | ✅ PASS (2026-12-24) | `V36-04` (`T36-04`, `337470d`: `SKILL.md` `343L`, subagent-free), `V36-05` (`T36-05`, `92ee0a9`: TOCs, `5` templates, `4` scripts incl. `test_gh_scripts.sh` `13/13`, `evals/`, `eval-viewer/`, `PASS: gh-cli-workflows`), and `V36-11` (`T36-12`, `45c5fb4`: `ci-test.sh all` `23/23` skills & `13/13` `gh-cli-workflows` tests exit `0`). |

---

### RSK-P37-01: CI Check 4 regression from built-in `explore`/`general` subagents

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Adding IBM Bob's built-in `explore` and `general` agents to `modes/sdd-assistant.yaml` `allowedSubagents:` (`19` entries total) violates the existing 1:1 custom-persona parity check in `scripts/ci-validate-personas.sh` Check 4 unless the validator explicitly allow-lists both built-ins while preserving strict parity checks against unknown or duplicate entries and `customInstructions` coverage for the 17 custom personas.
- **Mitigation:** `T37-03` updates `scripts/ci-validate-personas.sh` Check 4 with `BUILTIN_ALLOWED_SUBAGENTS = {"explore", "general"}` alongside `modes/sdd-assistant.yaml` and `rules/sdd-rules.md` (`DEC-P37-01`), and `T37-12` re-runs the full CI suite on the final branch state.
- **Residual risk:** Low; `modes/sdd-assistant.yaml` declares all `19` entries (`17` custom personas + `explore` and `general`) and `scripts/ci-validate-personas.sh` Check 4 enforces strict parity (`V37-03`, `V37-11`).
- **Introduced:** Phase 37

#### Validation Gate V-RSK-P37-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `modes/sdd-assistant.yaml` `allowedSubagents:` lists all 17 custom personas + built-in `explore` and `general` (`19` entries, zero duplicates/unknowns) and `scripts/ci-validate-personas.sh` Check 4 passes | `V37-03` and `V37-11` pass | ✅ PASS (2026-12-25) | `V37-03` (`T37-03`, `e3b8bdf`: `19` `allowedSubagents` entries with `explore`/`general` allow-listed in Check 4) and `V37-11` (`T37-12`, `7d6336d` / re-run in `T37-13`: `ci-validate-personas.sh` exits `0`). |

---

### RSK-P37-02: Accidental deletion of user skills/personas/modes during `--uninstall`

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Implementing `-u` / `--uninstall` (`install.sh`) and `-Uninstall` / `-u` (`install.ps1`) risks deleting unrelated user-authored skills, custom personas, or other Bob modes in `custom_modes.yaml` if ownership matching is overly broad, YAML removal corrupts sibling entries, or `--dry-run` mutates files.
- **Mitigation:** `T37-08` (`install.sh`) and `T37-09` (`install.ps1`) restrict deletion strictly to `sdd-assistant-agent`-owned assets (23 bundled skills, 17 bundled personas, `rules-sdd-assistant/`, and the `sdd-assistant` mode entry only) with `--dry-run`, `--workspace`/`-w`, `--clean`, offline/piped, and idempotent behavior (`DEC-P37-05`); `T37-10` verifies preservation of unrelated user assets via automated `scripts/tests/test_install_uninstall.sh` wired into `scripts/ci-test.sh`.
- **Residual risk:** Low; both installers pass syntax checks and `scripts/tests/test_install_uninstall.sh` passes `54/54` assertions including surgical preservation, `--dry-run`, post-clean empty dir fix, offline piped execution, and idempotency (`V37-08`, `V37-09`).
- **Introduced:** Phase 37

#### Validation Gate V-RSK-P37-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `install.sh` (`-u`/`--uninstall`) and `install.ps1` (`-Uninstall`/`-u`) pass syntax checks and `scripts/tests/test_install_uninstall.sh` confirms global, workspace, `--dry-run`, preservation of unrelated user assets, idempotency, and offline/piped runs | `V37-08` and `V37-09` pass | ✅ PASS (2026-12-25) | `V37-08` (`T37-08` `469c56c`, `T37-09` `1ed5fd6`: surgical `-u`/`--uninstall` & `-Uninstall`/`-u` parity) and `V37-09` (`T37-10` `7b59341`: `54/54` assertions passing in `test_install_uninstall.sh` + post-clean empty dir fix; re-run green via `ci-test.sh all` in `T37-13`). |

---

### RSK-P37-03: `ci-lint.sh` Pass 4 breakage from `rules/sdd-rules.md` reorganization

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Reorganizing `rules/sdd-rules.md` to introduce the conditional 5th section (`## Skills-Repository Rules`) and generalize undefined references (`C-09`, `T-04`, `S-31`–`S-33`, `T-05`–`T-06`) risks dropping or duplicating rule IDs or breaking the leading-prefix bullet format (`^- \([CSTD]-[0-9]{2}\) `) enforced by `scripts/ci-lint.sh` Pass 4.
- **Mitigation:** `T37-07` preserves all 95 unchanged rule IDs (`C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`) and prefix format (`DEC-P37-03`), verifies count `95`, and runs `./scripts/ci-lint.sh`; `T37-12` re-runs the full CI suite.
- **Residual risk:** Low; all `95` rules remain intact in canonical `- (Letter-##)` prefix format with the conditional 5th `## Skills-Repository Rules` section and `ci-lint.sh` passes (`V37-07`, `V37-11`).
- **Introduced:** Phase 37

#### Validation Gate V-RSK-P37-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `rules/sdd-rules.md` retains exactly `95` rules in `- (Letter-##) ` format, contains `## Skills-Repository Rules`, has zero undefined local references, and passes `scripts/ci-lint.sh` Pass 4 | `V37-07` and `V37-11` pass | ✅ PASS (2026-12-25) | `V37-07` (`T37-07`, `0bc910c`: `95` rules preserved, conditional 5th section, zero undefined local refs) and `V37-11` (`T37-12`, `7d6336d` / re-run in `T37-13`: `ci-lint.sh` Pass 4 exits `0`). |

---

### RSK-P37-04: Missed `rules/sdd-rules.md` or `name: "general"` references in mode/skills/personas

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Legacy `name: "general"` invocations for named-persona workflow stages and bare repo-relative `rules/sdd-rules.md` or hardcoded `main` references are scattered across `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `skills/task-review/`, `agent_personas/task-reviewer.md`, and `agent_personas/release-preflight-checker.md`; missing any occurrence leaves runtime path or delegation failures intact.
- **Mitigation:** `T37-03`, `T37-05`, `T37-06`, and `T37-07` run targeted grep assertions across every edited surface (`DEC-P37-01`, `DEC-P37-02`, `DEC-P37-04`); `T37-12` audits full repo compliance before tagging.
- **Residual risk:** Low; all targeted grep assertions across `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `skills/task-review/`, `agent_personas/task-reviewer.md`, and `agent_personas/release-preflight-checker.md` pass (`V37-03`, `V37-05`, `V37-06`, `V37-07`).
- **Introduced:** Phase 37

#### Validation Gate V-RSK-P37-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero `name: "general"` in named-persona calls/`C-20`/`T-07`; zero bare `rules/sdd-rules.md` in `modes/sdd-assistant.yaml`, `skills/task-review/`, and `agent_personas/task-reviewer.md`; zero hardcoded `clean on \`main\`` in mode; `base_branch` handled in `release-preflight-checker.md` | `V37-03`, `V37-05`, `V37-06`, and `V37-07` pass | ✅ PASS (2026-12-25) | `V37-03` (`e3b8bdf`), `V37-05` (`5d0133e`), `V37-06` (`c0e1684`), and `V37-07` (`0bc910c`): all path/delegation/`base_branch` checks verified and audited in `T37-12` (`7d6336d`). |

---

### RSK-P37-05: Incomplete GitHub issue lifecycle (`#38`–`#50`) or frozen-phase edits

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Remediating 13 multi-file GitHub issues (`#38`–`#50`, including cross-task issues `#42`, `#46`, `#50`) risks leaving issues open, omitting `in-progress` label cleanup or resolving commit SHAs, or accidentally editing frozen historical phase snapshots (`specs/phases/phase-01/`–`phase-36/`, `phase-file-examples/`) in violation of `specs/constitution.md` §2.6.
- **Mitigation:** `T37-03`–`T37-07` track every issue from `in-progress` through closure with resolving commit SHAs (closing multi-task issues once their final task lands); `T37-12` executes an explicit `gh issue list --state open` audit covering `#38`–`#50` plus a `git diff --name-status 35a7597` frozen-history check (`DEC-P37-06`).
- **Residual risk:** Low; `13/13` issues (`#38`–`#50`) are closed citing resolving commit SHAs with `0` open and `0` `in-progress`, frozen-phase diff vs `35a7597` is empty, and Phase 37 living files remain under `1000` lines (`V37-11`, `V37-12`).
- **Introduced:** Phase 37

#### Validation Gate V-RSK-P37-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 13 issues (`#38`–`#50`) closed removing `in-progress` and citing resolving commit SHAs; `git diff --name-status 35a7597 -- specs/phases/phase-01 specs/phases/phase-36 phase-file-examples` is empty; Phase 37 `plan.md`/`tasks.md` `<= 1000` lines | `V37-11` and `V37-12` pass | ✅ PASS (2026-12-25) | `V37-11`/`V37-12` (`T37-12` `7d6336d`: `13/13` issues `#38`–`#50` closed, `0` open, `0` `in-progress`; re-run in `T37-13`: `plan.md` `200L`, `tasks.md` `614L`, empty frozen diff vs `35a7597`). |

---

### RSK-P38-01: DRY pointer omission breaking rule/delegation visibility (`modes/sdd-assistant.yaml`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Consolidating 5 repeated delegation blocks and 4 repeated rule-loading blocks in `modes/sdd-assistant.yaml` into single canonical definitions inside `roleDefinition` (`DEC-P38-01`) risks losing operational visibility at workflow decision points or omitting the actionable install message, built-in `explore`/`general` note, or `C-20` override statement if any replaced site drops its pointer.
- **Mitigation:** `T38-04` retains exact canonical text once in `roleDefinition` (`SUBAGENT DELEGATION — MANDATORY (C-20)` and `NORMATIVE RULES — MANDATORY LOADING (C-00)`), replaces every removed copy with an explicit pointer, and validates counts via grep assertions plus `./scripts/ci-validate-personas.sh`; `T38-11` performs the final DRYness and CI audit.
- **Residual risk:** Low; `modes/sdd-assistant.yaml` holds single canonical definitions (`ad-hoc/non-persona exploration` = `1`, `overrides the generic` = `1`) with explicit pointers at every replaced site and passes `ci-validate-personas.sh` (`V38-04`, `V38-11`).
- **Introduced:** Phase 38

#### Validation Gate V-RSK-P38-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `modes/sdd-assistant.yaml` contains exactly 1 copy of `ad-hoc/non-persona exploration` and `overrides the generic`, retains `https://github.com/jflopez08/sdd-assistant-agent`, links pointers at all replaced sites, and passes `ci-validate-personas.sh` | `V38-04` and `V38-11` pass | ✅ PASS (2026-12-25) | `V38-04` (`856e7c9`: `-19` lines, single canonical `SUBAGENT DELEGATION` & `NORMATIVE RULES` blocks with GitHub URL + install commands, `ad-hoc/non-persona exploration` = `1`, `overrides the generic` = `1`); re-verified in `T38-11` (`c1eba22`). |

---

### RSK-P38-02: `modes/sdd-assistant.yaml` bloat or gate regression during Stage 3–4 / Release Pipeline reordering

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Reordering Task Execution Stages 3–4 (`commit_message` lint before Gate 1, Gate 1 → Gate 5 → conditional Gate 2 on `--no-pr`, gate re-open rule) and restructuring Workflow 4 into a repo-agnostic Two-Phase Release Pipeline alongside Shared Stage 0 (`DEC-P38-03`) risks bloating `modes/sdd-assistant.yaml`, breaking YAML validity, or accidentally omitting confirmation gates (`C-15`, `C-16`, `C-18`, `C-19`).
- **Mitigation:** `T38-05` and `T38-06` execute sequentially on `modes/sdd-assistant.yaml` using compact Shared Stage 0 + 1-line landing pointers, align Examples 3 and 4 with the updated stage orders, and run `./scripts/ci-validate-personas.sh` after each task; `T38-11` re-runs the full CI suite.
- **Residual risk:** Low; `modes/sdd-assistant.yaml` ends at `747L`, preserves all ordered confirmation gates (`C-15`, `C-16`, `C-18`, `C-19`), and passes `ci-validate-personas.sh` (`V38-05`, `V38-06`, `V38-11`).
- **Introduced:** Phase 38

#### Validation Gate V-RSK-P38-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Workflow 3 & Example 3 preserve `commit_message` pre-Gate-1 lint, Gate 1 → Gate 5 → conditional Gate 2 (`--no-pr`), and gate re-open rule; Shared Stage 0, `chore/phase-<NN>-closeout`, and Two-Phase Release Pipeline (`release/v<X.Y.Z>`, Gate 4 + Gate 5) are present and pass `ci-validate-personas.sh` | `V38-05`, `V38-06`, and `V38-11` pass | ✅ PASS (2026-12-25) | `V38-05` (`d730899`) and `V38-06` (`5901ffd`): ordered gates, `--no-pr`, Shared Stage 0, `chore/phase-<NN>-closeout`, and repo-agnostic Two-Phase Release Pipeline verified (`747L`); full CI passed in `T38-11` (`c1eba22`). |

---

### RSK-P38-03: False positives in `scripts/ci-lint.sh` Pass 5 portability scan

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Adding an automated Pass 5 portability scan across `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `agent_personas/*.md`, and `skills/*/SKILL.md` (`DEC-P38-05`) risks flagging legitimate illustrative examples (such as `DEC-001` in `skills/sdd-governance/SKILL.md`) or optional runtime auto-detection logic (such as detecting `scripts/release.sh` if present in `release-prepare`/`release-publish`) as repo-only leaks.
- **Mitigation:** `T38-09` scopes Pass 5 regexes strictly to prohibited repo-only leaks (`specs/root-files-conventions.md`, `phase-file-examples/`, `DEC-P[0-9]+`, `specs/constitution\.md.*§[0-9]`, bare `§2\.6`/`§7\.[56]`, and checks `DEC-0[0-9]+` carefully so illustrative templates do not false-positive), verifying `./scripts/ci-lint.sh` passes cleanly across all 4 asset classes; `T38-11` re-runs the full CI suite.
- **Residual risk:** Low; Pass 5 passes `42/42` installed runtime assets with zero false positives while catching `10/10` injected leaks in isolated testing (`V38-09`, `V38-11`).
- **Introduced:** Phase 38

#### Validation Gate V-RSK-P38-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `bash -n scripts/ci-lint.sh` and `./scripts/ci-lint.sh` Passes 1–5 exit `0` with zero false positives on illustrative `sdd-governance` examples or optional `release-prepare`/`release-publish` script detection | `V38-09` and `V38-11` pass | ✅ PASS (2026-12-25) | `V38-09` (`b78e72f`: `42/42` assets clean, `DEC-0*` exempted only in `sdd-governance/SKILL.md`, `docs/INSTALL.md`/`scripts/release.sh` scoped to non-skill assets, `10/10` injected leaks caught); re-run green in `T38-11` (`c1eba22`). |

---

### RSK-P38-04: Missed multi-file references for `#57`, `#59`, `#63`, `#64`

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Four issues span multiple layers across rules, mode, agent personas, and skills: stale `"3-step"` phase-resolution counts (`#57`), `post-merge` closeout branching (`#59`), hardcoded `"Phase 32+"` line-count wording (`#63`), and the non-existent `create_pull_request` tool (`#64`). Missing any occurrence leaves inconsistent instructions after Phase 38 closes.
- **Mitigation:** `T38-03`, `T38-04`, `T38-06`, `T38-07`, and `T38-08` execute targeted exclusion greps across every edited layer before closing each multi-task issue; `T38-11` runs a final repository-wide CI and grep audit.
- **Residual risk:** Low; all multi-layer exclusion greps and `ci-lint.sh` Passes 1–5 pass with zero remaining leaks (`V38-03`, `V38-04`, `V38-06`, `V38-07`, `V38-08`, `V38-11`).
- **Introduced:** Phase 38

#### Validation Gate V-RSK-P38-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero `create_pull_request`, `3-step`, `Phase 32+`, `phase-file-examples`, `specs/root-files-conventions`, `DEC-P[0-9]`, or `specs/constitution\.md.*§` leaks remain across `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/*.md`, and `skills/*/SKILL.md`; `chore/phase-<NN>-closeout` aligned across mode, `sdd-rotate-phase`, and `sdd-snapshot-agent` | `V38-03`, `V38-04`, `V38-06`, `V38-07`, `V38-08`, and `V38-11` pass | ✅ PASS (2026-12-25) | `V38-03` (`6e68172`), `V38-04` (`856e7c9`), `V38-06` (`5901ffd`), `V38-07` (`03cca35`), `V38-08` (`13c6093`): all multi-layer greps clean and `chore/phase-<NN>-closeout` aligned; audited in `T38-11` (`c1eba22`). |

---

### RSK-P38-05: Incomplete `#55`–`#70` GitHub issue lifecycle or accidental edits to frozen historical phases

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Remediating 16 GitHub issues (`#55`–`#70`, with 9 spanning multiple tasks: `#55`, `#57`, `#58`, `#59`, `#60`, `#61`, `#63`, `#64`, `#67`) risks leaving issues open, omitting `in-progress` label cleanup or resolving commit SHAs, or accidentally modifying frozen historical snapshots (`specs/phases/phase-01/`–`phase-37/`) in violation of `specs/constitution.md` §2.6.
- **Mitigation:** `T38-01`–`T38-09` move every issue to `in-progress` + `@me` on its first task and close it only once its final task lands with resolving commit SHA(s) cited; `T38-11` executes an explicit `gh issue list` audit for `#55`–`#70` and `in-progress`, plus `git diff --name-status 6c09798 -- specs/phases/phase-01 specs/phases/phase-37`.
- **Residual risk:** Low; `16/16` issues (`#55`–`#70`) are closed citing resolving commit SHAs with `0` open and `0` `in-progress`, frozen-phase diff vs `6c09798` is empty, and Phase 38 living files stay under `1,000` lines (`V38-11`, `V38-12`).
- **Introduced:** Phase 38

#### Validation Gate V-RSK-P38-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 16 issues (`#55`–`#70`) closed removing `in-progress` and citing resolving commit SHAs; `git diff --name-status 6c09798 -- specs/phases/phase-01 specs/phases/phase-37` is empty; Phase 38 `plan.md`/`tasks.md` `<= 1000` lines | `V38-11` and `V38-12` pass | ✅ PASS (2026-12-25) | `V38-11`/`V38-12` (`T38-11` `c1eba22`: `16/16` issues `#55`–`#70` closed citing SHAs, `0` open, `0` `in-progress`; re-run in `T38-12`: `plan.md` `186L`, `tasks.md` `587L`, empty frozen diff vs `6c09798`). |

---

### RSK-P39-01: `C-02`/`D-08` Pass 4 format or `D-21` approval breakage (`rules/sdd-rules.md`, `specs/constitution.md` §7)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Amending `C-02` (`#77`), extending `S-26` to 11 types (`#80`), rewriting the `## Skills-Repository Rules` trigger, moving `D-08` next to `D-09` in always-on rules, and hardening `T-05`/`T-06` (`#81`) risks dropping or duplicating one of the `95` rule IDs, breaking `scripts/ci-lint.sh` Pass 4 prefix formatting (`^- \([CSTD]-[0-9]{2}\) `), or editing `specs/constitution.md` §7 out of sync with `D-21`.
- **Mitigation:** `T39-02` amends `specs/constitution.md` §7 (v1.24) citing maintainer approval on `#77` per `D-21`; `T39-03` preserves all `95` unchanged rule IDs and leading-prefix bullet format, verifies exact rule count (`95`), and runs `./scripts/ci-lint.sh`; `T39-12` re-runs the full CI suite before tagging.
- **Residual risk:** Low; `specs/constitution.md` v1.24 records `D-21` approval for §7.7 (`C-02`, `S-26`), `rules/sdd-rules.md` retains all `95` rules in `- (Letter-##)` prefix format with `D-08` before `D-09`, single Skills-Repo trigger, and hardened `T-05`/`T-06`, and `ci-lint.sh` Pass 4 passes cleanly (`V39-02`, `V39-03`, `V39-12`).
- **Introduced:** Phase 39

#### Validation Gate V-RSK-P39-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `specs/constitution.md` v1.24 records `D-21` approval for §7 (`C-02`, `S-26`); `rules/sdd-rules.md` retains exactly `95` rules in `- (Letter-##) ` format with `D-08` before `D-09`, single Skills-Repo trigger, hardened `T-05`/`T-06`, and passes `scripts/ci-lint.sh` Pass 4 | `V39-02`, `V39-03`, and `V39-12` pass | ✅ PASS (2026-12-25) | `V39-02` (`T39-02`, `20c1c54`: `constitution.md` v1.24 §7.7 `D-21` approval); `V39-03` (`T39-03`, `43d599e`: `95` rules preserved in `- (Letter-##)` format, `C-02`, 11-type `S-26`, always-on `D-08`, hardened `T-05`/`T-06`); re-run green in `T39-12` (`7b3a05d`). |

---

### RSK-P39-02: `--workspace --uninstall` / `-Workspace -Uninstall` deleting shared global fallback `sdd-rules.md`

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Changing `install.sh` (`--workspace` / `-w`) and `install.ps1` (`-Workspace`) to also populate `~/.bob/rules-sdd-assistant/sdd-rules.md` (`$HOME\.bob\rules-sdd-assistant\sdd-rules.md`) as global fallback (`#75` Option 1) risks having `--workspace --uninstall` / `-Workspace -Uninstall` accidentally delete the shared global copy, breaking sibling workspaces that rely on it, or breaking `RULES_DIR` overrides / `--dry-run` safety.
- **Mitigation:** `T39-04` populates global fallback only when `RULES_DIR` is unset, respects `--dry-run` / `-DryRun`, removes only `<workspace>/.bob/rules-sdd-assistant/sdd-rules.md` during workspace uninstall, and adds regression tests in `scripts/tests/test_install_uninstall.sh` covering fallback install, idempotency, dry-run, and uninstall isolation; `T39-12` re-runs `ci-test.sh all`.
- **Residual risk:** Low; `test_install_uninstall.sh` verifies fallback install, `RULES_DIR` override, `--dry-run` safety, idempotency, and workspace uninstall isolation across `74/74` assertions (`V39-04`, `V39-12`).
- **Introduced:** Phase 39

#### Validation Gate V-RSK-P39-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `install.sh` and `install.ps1` populate global fallback on workspace installs (respecting `RULES_DIR` and `--dry-run`/`-DryRun`), preserve global fallback on workspace uninstall, and pass `scripts/tests/test_install_uninstall.sh` plus `scripts/ci-test.sh syntax` | `V39-04` and `V39-12` pass | ✅ PASS (2026-12-25) | `V39-04` (`T39-04`, `08089ac`: `install.sh`, `install.ps1`, `test_install_uninstall.sh` `74/74` assertions passed, `ci-test.sh syntax` `16/16` OK; `pwsh` skipped locally, enforced in CI); re-run green in `T39-12` (`7b3a05d`, `21/21` `.sh` syntax OK). |

---

### RSK-P39-03: OS-awareness additions bloating `skills/*/SKILL.md` beyond `S-23` 500-line cap or leaking repo-only refs

- **Severity:** H | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Adding Windows/PowerShell equivalents alongside every Linux/macOS command and `~/.bob/` path across all 16 Unix-command `skills/*/SKILL.md` files (plus `rules/`, `modes/`, and `agent_personas/`) risks pushing near-limit `SKILL.md` files over the `500`-line ceiling (`S-23`), duplicating verbose tables in violation of DRY principles, or accidentally introducing repo-only references.
- **Mitigation:** `T39-09` uses concise DRY inline equivalents (extracting dense script tables into `references/` where needed), enforces `SKILL.md <= 500` lines via `awk`, and runs `./scripts/validate-skill.sh` and `./scripts/ci-lint.sh`; `T39-12` runs the full OS-awareness, line-limit, and portability audit.
- **Residual risk:** Low; all 23 `skills/*/SKILL.md` files remain `<= 500` lines (max `420L` in `skills/subagent-creator/SKILL.md`), OS-awareness audit reports `0` gaps across all 4 layers, and `ci-lint.sh` Passes 1–5 exit `0` (`V39-09`, `V39-12`).
- **Introduced:** Phase 39

#### Validation Gate V-RSK-P39-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 23 `skills/*/SKILL.md` files stay `<= 500` lines (`S-23`), all 16 Unix-command skills include Windows/PowerShell equivalents, and `validate-skill.sh` + `ci-lint.sh` exit `0` | `V39-09` and `V39-12` pass | ✅ PASS (2026-12-25) | `V39-09` (`T39-09`, `e5d085f`: `16` Unix-command `SKILL.md` + `task-{implement,merge,verify}/SKILL.md` updated, max `SKILL.md` `420L` `subagent-creator`); re-run green in `T39-12` (`7b3a05d`: `0` OS-awareness gaps, `ci-lint.sh` `23/23` skills & `226` portable files clean). |

---

### RSK-P39-04: Extended `scripts/ci-lint.sh` Pass 5 false positives on guarded source-repo notes or `DEC-0*` examples

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Extending `scripts/ci-lint.sh` Pass 5 to scan installed skill support files (`skills/*/README.md`, `skills/*/references/*.md`, `skills/*/templates/*.md`, `skills/*/evals/*.json`) and block `"Phase 32+"` and unguarded `agent_personas/` / `"this repository's root"` leaks (`#76`, `#82`) risks false positives on explicitly guarded `"source repository"` origin notes or illustrative `DEC-0*` examples (e.g. `sdd-governance`).
- **Mitigation:** `T39-10` scopes Pass 5 regexes to allow explicitly guarded `"source repository"` notes per `#82` and preserve the `sdd-governance` illustrative `DEC-0*` exemption, verifying `bash -n scripts/ci-lint.sh` and `./scripts/ci-lint.sh` exit `0`; `T39-12` re-runs the full CI suite.
- **Residual risk:** Low; 3-class Pass 5 scans `226` files (`42` primary + `184` skill support) with zero false positives while catching `4/4` injected leaks and allowing `3/3` guarded mentions in isolated negative testing (`V39-10`, `V39-12`).
- **Introduced:** Phase 39

#### Validation Gate V-RSK-P39-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `scripts/ci-lint.sh` Pass 5 scans `SKILL.md` plus `README.md`, `references/*.md`, `templates/*.md`, and `evals/*.json`, blocks `"Phase 32+"` and unguarded source-repo leaks, and exits `0` with zero false positives | `V39-10` and `V39-12` pass | ✅ PASS (2026-12-25) | `V39-10` (`T39-10`, `1e2820c`: 3-class Pass 5 across `226` files [`42` primary + `184` skill support], negative test caught `4/4` injected leaks & allowed `3/3` guarded mentions, `test_validate_commit.sh` `24/24` wired in `ci-test.sh`); re-run green in `T39-12` (`7b3a05d`). |

---

### RSK-P39-05: Incomplete `#74`–`#82` GitHub issue lifecycle or accidental edits to frozen historical phases

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Remediating 9 GitHub issues (`#74`–`#82`, with 8 spanning multiple tasks: `#74`, `#75`, `#76`, `#77`, `#79`, `#80`, `#81`, `#82`) risks leaving issues open, omitting `in-progress` label cleanup or resolving commit SHAs, or accidentally modifying frozen historical snapshots (`specs/phases/phase-01/`–`phase-38/`) in violation of `specs/constitution.md` §2.6.
- **Mitigation:** `T39-01`–`T39-10` move every issue to `in-progress` + `@me` on its first task and close it only once its final task lands with resolving commit SHA(s) cited; `T39-12` executes explicit `gh issue list` audits for `#74`–`#82` and `in-progress`, plus `git diff --name-status da6a6af -- specs/phases/phase-01 specs/phases/phase-38`.
- **Residual risk:** Low; `9/9` issues (`#74`–`#82`) are closed citing resolving commit SHAs with `0` open and `0` `in-progress`, frozen-phase diff vs `da6a6af` is empty, and Phase 39 living files stay under `1,000` lines (`V39-12`, `V39-13`).
- **Introduced:** Phase 39

#### Validation Gate V-RSK-P39-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 9 issues (`#74`–`#82`) closed removing `in-progress` and citing resolving commit SHAs; `git diff --name-status da6a6af -- specs/phases/phase-01 specs/phases/phase-38` is empty; Phase 39 `plan.md`/`tasks.md` `<= 1000` lines | `V39-12` and `V39-13` pass | ✅ PASS (2026-12-25) | `V39-12`/`V39-13` (`T39-12`, `7b3a05d`: `9/9` issues `#74`–`#82` closed citing SHAs, `0` open, `0` `in-progress`; re-run in `T39-13`: `plan.md` `173L`, `tasks.md` `617L`, max `SKILL.md` `420L`, empty frozen diff vs `da6a6af`). |

---

### RSK-P40-01: 18-rule conditional relocation or `D-21` Pass 4 format breakage (`rules/sdd-rules.md`, `specs/constitution.md`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Relocating all 18 source-repository rules (`S-14`–`S-19`, `T-01`–`T-02`, `T-11`–`T-15`, `D-01`, `D-02`, `D-05`, `D-19`, `D-20`) under `## Skills-Repository Rules (Conditional)` (`#91`), updating `S-15`, and replacing `D-22` with the canonical 5-step `<base-branch>` ladder (`#89`) risks dropping or duplicating one of the `95` rule IDs, breaking `scripts/ci-lint.sh` Pass 4 prefix formatting (`^- \([CSTD]-[0-9]{2}\) `), leaving source-repo refs in always-on sections, or editing `specs/constitution.md` out of sync with `D-21`.
- **Mitigation:** `T40-02` amends `specs/constitution.md` to v1.25 (per `D-21`); `T40-03` preserves exact `95` rule IDs (`40` conditional + `55` always-on) in `- (Letter-##)` format, verifies zero `scripts/` / `docs/ARCHITECTURE.md` / `.github/workflows/` refs above the conditional heading, and runs `./scripts/ci-lint.sh`; `T40-12` re-runs the full CI suite before tagging.
- **Residual risk:** Low; `specs/constitution.md` v1.25 aligns with `D-21`, `rules/sdd-rules.md` preserves all `95` rule IDs (`55` always-on + `40` conditional) with `0` source-repo refs above the conditional heading, `S-15` aggregator exception + PowerShell parity, and canonical 5-step `D-22`, and `ci-lint.sh` Pass 4 exits `0` (`V40-02`, `V40-03`, `V40-12`).
- **Introduced:** Phase 40

#### Validation Gate V-RSK-P40-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `specs/constitution.md` v1.25 aligns with `D-21`; `rules/sdd-rules.md` retains exactly `95` rules in `- (Letter-##) ` format with all 18 source-repo rules under `## Skills-Repository Rules (Conditional)`, `S-15` aggregator exception + PowerShell parity, canonical 5-step `D-22`, and passes `scripts/ci-lint.sh` Pass 4 | `V40-02`, `V40-03`, and `V40-12` pass | ✅ PASS (2026-12-25) | `V40-02` (`T40-02`, `e2040a9`: `constitution.md` v1.25 `D-21` approval); `V40-03` (`T40-03`, `e33e2b2`: `55` always-on + `40` conditional = `95` rules, `0` source-repo refs above conditional section, `S-15` exception + PS, 5-step `D-22`); re-run green in `T40-12` (`35f4254`). |

---

### RSK-P40-02: `sdd-spec-validator` `execute` scope creep beyond read-only OS-aware allow-list (`agent_personas/sdd-spec-validator.md`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Granting the `execute` tool group to `agent_personas/sdd-spec-validator.md` (`#90` Option 1) widens the persona's technical permission boundary beyond `[read, skill]`. Without an explicit OS-aware read-only allow-list and clear prohibition on edits or mutating git commands, future edits or prompts could invoke mutating shell commands or `--sync`.
- **Mitigation:** `T40-02` codifies the allow-list boundary in `specs/constitution.md` §7.6; `T40-05` explicitly enumerates allowed read-only commands for macOS/Linux (`wc -l`, `grep`, `find`, `date +%Y-%m-%d`, `git branch --show-current`, `git status --short`) and Windows PowerShell (`Measure-Object -Line`, `Select-String`, `Get-ChildItem`, `Get-Date -Format yyyy-MM-dd`, plus git read-only commands) while forbidding file edits and mutating git commands; `T40-09` notes `sdd-status` never passes `--sync`; `T40-12` audits persona validation and allow-list wording.
- **Residual risk:** Low; `specs/constitution.md` §7.6 and `agent_personas/sdd-spec-validator.md` explicitly codify the OS-aware read-only allow-list with strict no-mutation guards, `skills/sdd-status/SKILL.md` notes no `--sync`, and `ci-validate-personas.sh` passes `17/17` (`V40-02`, `V40-05`, `V40-09`, `V40-12`).
- **Introduced:** Phase 40

#### Validation Gate V-RSK-P40-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `agent_personas/sdd-spec-validator.md` defines `execute` with explicit OS-aware read-only allow-list and strict no-mutation guard, passes `ci-validate-personas.sh`, and `skills/sdd-status/SKILL.md` aligns (`#90`) | `V40-02`, `V40-05`, `V40-09`, and `V40-12` pass | ✅ PASS (2026-12-25) | `V40-02` (`T40-02`, `e2040a9`: `§7.6` allow-list); `V40-05` (`T40-05`, `41d6772`: `[read, execute, skill]` with Bash + PS read-only allow-list); `V40-09` (`T40-09`, `af1f5b0`: `sdd-status` no-`--sync` note); re-run green in `T40-12` (`35f4254`, `17/17` personas). |

---

### RSK-P40-03: `set -euo pipefail` breaking edge cases in `git-workflows` utility scripts

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Upgrading `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` from `set -u` to `set -euo pipefail` (`#91`) can cause premature exits on expected non-zero probes (e.g., empty `grep` matches, missing optional git refs/hooks, or non-matching branch checks) if those probes are not explicitly guarded.
- **Mitigation:** `T40-09` inspects and guards every expected non-zero probe cleanly while preserving existing exit codes, running `bash -n`, `test_clean_branches.sh`, and `test_validate_commit.sh`; `T40-10` wires `test_clean_branches.sh` into `scripts/ci-test.sh` so regressions fail CI automatically; `T40-12` re-runs `ci-test.sh all`.
- **Residual risk:** Low; all 3 utility scripts declare `set -euo pipefail` with guarded probes (plus fixed `bad substitution` in `clean_branches.sh`), pass `bash -n` and edge-case/unit tests, and `test_clean_branches.sh` (`10/10`) runs inside `scripts/ci-test.sh all` (`V40-09`, `V40-10`, `V40-12`).
- **Introduced:** Phase 40

#### Validation Gate V-RSK-P40-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 3 utility scripts declare `set -euo pipefail`, pass `bash -n`, pass `test_clean_branches.sh` and `test_validate_commit.sh`, and `scripts/ci-test.sh all` runs `test_clean_branches.sh` cleanly | `V40-09`, `V40-10`, and `V40-12` pass | ✅ PASS (2026-12-25) | `V40-09` (`T40-09`, `af1f5b0`: `set -euo pipefail` + guarded probes, `test_clean_branches.sh` `10/10`, `test_validate_commit.sh` `24/24`, `setup_hooks.sh` 6 edge cases); `V40-10` (`T40-10`, `2e9f9d7`: wired in `ci-test.sh`); re-run green in `T40-12` (`35f4254`). |

---

### RSK-P40-04: Pass 5 `rules/sdd-rules.md` regex false positives on guarded source-repo notes (`scripts/ci-lint.sh`)

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Adding an unguarded `rules/sdd-rules.md` portability check to `scripts/ci-lint.sh` Pass 5 (`#92`) risks triggering false positives on valid `.bob/rules-sdd-assistant/sdd-rules.md` paths or lines that explicitly cite `rules/sdd-rules.md` as a `"source repository"` origin note across the 3 scanned asset classes.
- **Mitigation:** `T40-07` replaces all 4 unguarded `rules/sdd-rules.md` references in `skills/` with `.bob/rules-sdd-assistant/sdd-rules.md`; `T40-10` scopes the Pass 5 regex to exclude `rules-sdd-assistant/` and lines marked `"source repository"` (mirroring the `agent_personas/` guard) and verifies via isolated negative testing that unguarded leaks fail and guarded mentions pass; `T40-12` re-runs the full CI suite.
- **Residual risk:** Low; all 4 `rules/sdd-rules.md` paths are fixed to `.bob/rules-sdd-assistant/sdd-rules.md`, Pass 5 enforces `(?<!rules-sdd-assistant/)rules/sdd-rules\.md` across all `226` files (`42` primary + `184` support) with zero false positives and `4/4` negative test checks passing (`V40-07`, `V40-10`, `V40-12`).
- **Introduced:** Phase 40

#### Validation Gate V-RSK-P40-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero unguarded `rules/sdd-rules.md` paths remain in `skills/`; `scripts/ci-lint.sh` Pass 5 catches injected unguarded leaks, allows `.bob/rules-sdd-assistant/sdd-rules.md` and `"source repository"` notes, and exits `0` | `V40-07`, `V40-10`, and `V40-12` pass | ✅ PASS (2026-12-25) | `V40-07` (`T40-07`, `e8e8f3e`: 4 paths → `.bob/rules-sdd-assistant/sdd-rules.md`); `V40-10` (`T40-10`, `2e9f9d7`: Pass 5 regex across `226` files, negative test `4/4` PASS); re-run green in `T40-12` (`35f4254`, `0` unguarded hits). |

---

### RSK-P40-05: Incomplete `#86`–`#94` GitHub issue lifecycle or accidental edits to frozen historical phases

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Remediating 9 GitHub issues (`#86`–`#94`, with 7 spanning multiple tasks: `#87`, `#88`, `#89`, `#90`, `#91`, `#92`, `#93`) risks leaving issues open, omitting `in-progress` label cleanup or resolving commit SHAs, or accidentally modifying frozen historical snapshots (`specs/phases/phase-01/`–`phase-39/`) in violation of `specs/constitution.md` §2.6.
- **Mitigation:** `T40-02`–`T40-10` move every issue to `in-progress` + `@me` on its first task and close it only once its final task lands with resolving commit SHA(s) cited; `T40-12` executes explicit `gh issue list` audits for `#86`–`#94` and `in-progress`, plus `git diff --name-status 4060c17 -- specs/phases/phase-01 specs/phases/phase-39`.
- **Residual risk:** Low; `9/9` issues (`#86`–`#94`) are closed citing resolving commit SHAs with `0` open and `0` `in-progress`, frozen-phase diff vs `4060c17` is empty, and Phase 40 living files stay under `1,000` lines (`V40-12`, `V40-13`).
- **Introduced:** Phase 40

#### Validation Gate V-RSK-P40-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 9 issues (`#86`–`#94`) closed removing `in-progress` and citing resolving commit SHAs; `git diff --name-status 4060c17 -- specs/phases/phase-01 specs/phases/phase-39` is empty; Phase 40 `plan.md`/`tasks.md` `<= 1000` lines | `V40-12` and `V40-13` pass | ✅ PASS (2026-12-25) | `V40-12`/`V40-13` (`T40-12`, `35f4254`: `9/9` issues `#86`–`#94` closed citing SHAs, `0` open, `0` `in-progress`; re-run in `T40-13`: `plan.md` `171L`, `tasks.md` `612L`, max `SKILL.md` `420L`, empty frozen diff vs `4060c17`). |

---

### RSK-P41-01: `S-20`–`S-24` conditional relocation or `D-21` Pass 4 format breakage (`rules/sdd-rules.md`, `specs/constitution.md`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Relocating `S-20`–`S-24` from always-on `## Code Style Rules` into `## Skills-Repository Rules (Conditional)` (`#109`), updating `T-10` to `"Validation block"`, and aligning `D-03` to `D-22` (`#105`) risks dropping or duplicating one of the `95` rule IDs, breaking `scripts/ci-lint.sh` Pass 4 prefix formatting (`^- \([CSTD]-[0-9]{2}\) `), leaving skill-style rules in always-on sections, or editing `specs/constitution.md` §7 out of sync with `D-21`.
- **Mitigation:** `T41-02` amends `specs/constitution.md` to v1.26 (§2.5, §7.6 per `D-21`); `T41-03` preserves all `95` unchanged rule IDs (`50` always-on + `45` conditional) in `- (Letter-##)` format, verifies zero `S-20`–`S-24` rules above `## Skills-Repository Rules (Conditional)`, and runs `./scripts/ci-lint.sh`; `T41-13` re-runs the full CI suite before tagging.
- **Residual risk:** Low; `specs/constitution.md` `v1.26` aligns with `D-21`, `rules/sdd-rules.md` (`136L`) preserves all `95` rule IDs (`50` always-on + `45` conditional with `S-20`–`S-24` relocated), `T-10` uses `Validation block`, `D-03` references `D-22`, and `ci-lint.sh` Pass 4 exits `0` (`V41-02`, `V41-03`, `V41-13`).
- **Introduced:** Phase 41

#### Validation Gate V-RSK-P41-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `specs/constitution.md` v1.26 aligns with `D-21`; `rules/sdd-rules.md` retains exactly `95` rules (`50` always-on + `45` conditional) in `- (Letter-##) ` format with `S-20`–`S-24` conditional, `T-10` `Validation block`, `D-03` `D-22`, and passes `scripts/ci-lint.sh` Pass 4 | `V41-02`, `V41-03`, and `V41-13` pass | ✅ PASS (2026-12-29) | `V41-02` (`T41-02`, `2db067f`: `constitution.md` `v1.25` → `v1.26`, `948L`; `requirements.md`, `450L`); `V41-03` (`T41-03`, `aafb39c`: `rules/sdd-rules.md`, `136L`, `50 always-on + 45 conditional = 95`, `S-20`–`S-24` conditional, `T-10` `Validation block`, `D-03` `D-22`); re-run green in `T41-13` (`f088b37`). |

---

### RSK-P41-02: `gh-cli-workflows/SKILL.md` exceeding `500` lines or triggering Check 8 / Pass 5

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Expanding `skills/gh-cli-workflows/` with OS-aware single/multi-issue reading, ambiguity classification, remediation plan generation (`templates/issue-remediation-plan.md`), and issue lifecycle recipes risks pushing `SKILL.md` past the `500`-line limit (`S-23`), introducing forbidden Check-8 phrases, or leaking unguarded source-repository references into the new template or docs scanned by `ci-lint.sh` Pass 5 (`227` files).
- **Mitigation:** `T41-07` keeps `SKILL.md` concise (`<= 500` lines) by placing paired Bash/PowerShell recipes in `references/issues.md` and the portable plan structure in `templates/issue-remediation-plan.md`, running `validate-skill.sh`, `test_gh_scripts.sh`, and `ci-lint.sh`; `T41-13` re-verifies line counts and Pass 5 across all `227` files.
- **Residual risk:** Low; `skills/gh-cli-workflows/SKILL.md` stays well under `500` lines (`353L`), `templates/issue-remediation-plan.md` (`82L`) is portable, `evals/evals.json` parses cleanly (+2 evals), `test_gh_scripts.sh` passes `13/13`, and `ci-lint.sh` Pass 5 exits `0` across `227` files (`42` primary + `185` support) (`V41-07`, `V41-13`).
- **Introduced:** Phase 41

#### Validation Gate V-RSK-P41-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `skills/gh-cli-workflows/SKILL.md` `<= 500` lines, `templates/issue-remediation-plan.md` non-empty & portable, `evals/evals.json` valid JSON, and `validate-skill.sh`, `test_gh_scripts.sh`, plus `ci-lint.sh` Pass 5 (`227` files) exit `0` | `V41-07` and `V41-13` pass | ✅ PASS (2026-12-29) | `V41-07` (`T41-07`, `7985b28`: `SKILL.md` `353L`, `templates/issue-remediation-plan.md` `82L`, `references/issues.md` `563L`, `evals.json` +2 evals, `test_gh_scripts.sh` `13/13`); re-run green in `T41-13` (`f088b37`, Pass 5 `227` files = `42 + 185`, exit `0`). |

---

### RSK-P41-03: `task-reviewer` verdict-mapping or 5-input scope regressions (`#102`, `#103`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Unifying all 5 dimension titles, tightening lossless verdict mapping (`"approve"` only when all 5 dimensions are `"pass"` and `blocking_findings: []`; `"comment"` never treated as approval), and expanding `task-reviewer.md` / `task-review/SKILL.md` from 3 inputs to 5 (`paths`, `diff_range`, plus full-file and standalone no-`specs/` fallbacks) risks inconsistent schema wording across persona, checklist, `task-merge`, and mode.
- **Mitigation:** `T41-04` aligns `modes/sdd-assistant.yaml` Code & Configuration Review and Task Stage 5; `T41-06` updates `agent_personas/task-reviewer.md` (validated by `ci-validate-personas.sh`); `T41-08` maintains one canonical 4-row mapping table in `skills/task-review/references/review-checklist.md` with DRY 1-line pointers from `task-review`, `task-merge`, persona, and mode, passing `validate-skill.sh`.
- **Residual risk:** Low; all 5 dimension titles, lossless verdict mapping, and 5-input scope (`paths`, `diff_range`) are aligned across mode, `task-reviewer.md`, `review-checklist.md`, `task-review`, and `task-merge` with `ci-validate-personas.sh` and `validate-skill.sh` green (`V41-04`, `V41-06`, `V41-08`, `V41-13`).
- **Introduced:** Phase 41

#### Validation Gate V-RSK-P41-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 5 dimension titles match verbatim across `task-reviewer.md`, `task-review`, and `review-checklist.md`; canonical lossless mapping table prevents `"comment"`-as-approval; `paths` & `diff_range` supported end to end with `ci-validate-personas.sh` and `validate-skill.sh` green | `V41-04`, `V41-06`, `V41-08`, and `V41-13` pass | ✅ PASS (2026-12-29) | `V41-04` (`T41-04`, `6c10c0f`: `modes/sdd-assistant.yaml` `837L`); `V41-06` (`T41-06`, `11d9adb`: `task-reviewer.md` `135L`); `V41-08` (`T41-08`, `9d3e9ac`: `task-review` `213L`, `task-merge` `337L` + refs/template); re-run green in `T41-13` (`f088b37`). |

---

### RSK-P41-04: `git-workflows` Workflow 1/2 confusion or dynamic protected-branch gaps (`#106`)

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Generalizing `git-workflows` Workflow 1 and `task-merge` to classify all 5 `S-25` branch families (non-task `docs/`, `chore/phase-<NN>-closeout`, `release/v<X.Y.Z>` skipping `tasks.md` / phase gate while keeping commit/push/PR and review/confirmation gates) risks blurring Workflow 1 with ad-hoc no-PR Workflow 2 or missing custom resolved `D-22` `<base-branch>` protections.
- **Mitigation:** `T41-06` updates `agent_personas/git-workflows-runner.md` to protect `<resolved-base-branch> (D-22) ∪ {main, master, develop}`; `T41-08` defines explicit 3-row classification tables in `git-workflows/SKILL.md` and `task-merge/SKILL.md` (keeping Workflow 2 strictly ad-hoc no-PR) and updates `branching.md` (`#105`, `#106`), validated by `validate-skill.sh` and `ci-lint.sh`.
- **Residual risk:** Low; all 5 `S-25` branch families are classified cleanly in `git-workflows` Workflow 1 and `task-merge` while keeping Workflow 2 strictly ad-hoc no-PR, and dynamic `<resolved-base-branch> (D-22) ∪ {main, master, develop}` protection is aligned end to end (`V41-06`, `V41-08`, `V41-13`).
- **Introduced:** Phase 41

#### Validation Gate V-RSK-P41-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 5 `S-25` branch families classified cleanly in `git-workflows` Workflow 1 and `task-merge` (Workflow 2 remains ad-hoc no-PR); `<resolved-base-branch> (D-22) ∪ {main, master, develop}` enforced across `git-workflows`, `branching.md`, `task-merge`, `task-review`, and `git-workflows-runner.md` | `V41-06`, `V41-08`, and `V41-13` pass | ✅ PASS (2026-12-29) | `V41-06` (`T41-06`, `11d9adb`: `git-workflows-runner.md` `73L`); `V41-08` (`T41-08`, `9d3e9ac`: `git-workflows` `327L`, `task-merge` `337L`, `task-review` `213L`, `branching.md`); re-run green in `T41-13` (`f088b37`). |

---

### RSK-P41-05: Headless delegation notes violating `validate-skill.sh` Checks 8–9 (`#108`)

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Adding headless-delegation notes across all 10 delegated `skills/*/SKILL.md` files risks accidentally introducing Check-8 forbidden phrases (`## Subagent Delegation`, `spawn_subagent`, etc.), removing or weakening Check-9 elements (`## ⚠️ Mandatory Rules`, `ask_followup_question` for standalone runs), or exceeding the `500`-line `S-23` cap.
- **Mitigation:** `T41-04` centralizes the canonical **Headless Delegated Execution** rule once in `modes/sdd-assistant.yaml`; `T41-08`, `T41-10`, and `T41-11` add only compact 2-line Check-8-safe notes under Operating Assumptions in each delegated skill (preserving standalone `ask_followup_question` prompts) and run `./scripts/validate-skill.sh` on every modified skill plus `./scripts/ci-lint.sh`.
- **Residual risk:** Low; all 10 delegated skills include compact Check-8-safe headless notes, remain well under `500` lines (max `SKILL.md` `420L` `subagent-creator`), and pass `validate-skill.sh` Checks 1–10 and `ci-lint.sh` Passes 1–5 (`V41-04`, `V41-08`, `V41-10`, `V41-11`, `V41-13`).
- **Introduced:** Phase 41

#### Validation Gate V-RSK-P41-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 10 delegated skills include compact headless notes, keep `SKILL.md <= 500` lines, and pass `validate-skill.sh` Checks 1–10 and `ci-lint.sh` Passes 1–5 | `V41-04`, `V41-08`, `V41-10`, `V41-11`, and `V41-13` pass | ✅ PASS (2026-12-29) | `V41-04` (`T41-04`, `6c10c0f`: canonical rule in `modes/sdd-assistant.yaml`); `V41-08` (`T41-08`, `9d3e9ac`), `V41-10` (`T41-10`, `ecc348a`: `sdd-rotate-phase` `328L`, `sdd-status` `302L`, 6 authoring skills `196L`–`266L`), `V41-11` (`T41-11`, `8eb19e3`: `task-verify` `133L`, `task-implement` `132L`); re-run green in `T41-13` (`f088b37`). |

---

### RSK-P41-06: Incomplete `#98`–`#110` GitHub issue lifecycle or accidental edits to frozen historical phases

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Remediating 13 GitHub issues (`#98`–`#110`, with 11 spanning multiple tasks) risks leaving issues open, omitting `in-progress` label cleanup or resolving commit SHAs, or accidentally modifying frozen historical snapshots (`specs/phases/phase-01/`–`phase-40/`) in violation of `specs/constitution.md` §2.6.
- **Mitigation:** `T41-02`–`T41-11` move every issue to `in-progress` + `@me` on its first task and close it only once its final task lands with every resolving commit SHA cited; `T41-13` executes explicit `gh issue list` audits for `#98`–`#110` and `in-progress`, plus `git diff --name-status d20fb5b -- specs/phases/phase-01 specs/phases/phase-40`.
- **Residual risk:** Low; `13/13` issues (`#98`–`#110`) are closed citing resolving commit SHAs with `0` open and `0` `in-progress`, frozen-phase diff vs `d20fb5b` is empty, and Phase 41 living files stay under `1,000` lines (`V41-13`, `V41-14`).
- **Introduced:** Phase 41

#### Validation Gate V-RSK-P41-06

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 13 issues (`#98`–`#110`) closed removing `in-progress` and citing resolving commit SHAs; `git diff --name-status d20fb5b -- specs/phases/phase-01 specs/phases/phase-40` is empty; Phase 41 `plan.md`/`tasks.md` `<= 1000` lines | `V41-13` and `V41-14` pass | ✅ PASS (2026-12-29) | `V41-13` (`T41-13`, `f088b37`: `13/13` issues `#98`–`#110` closed citing SHAs, `0` open, `0` `in-progress`, empty frozen diff vs `d20fb5b`); re-run in `T41-14`: `plan.md` `162L`, `tasks.md` `690L`, max `SKILL.md` `420L`, empty frozen diff vs `d20fb5b`. |

---

### RSK-P42-01: `clean_branches.sh` remote-only ref edge cases (`origin/trunk`, no local branch, unresolvable base exit `1`) (`#117`)

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Updating `skills/git-workflows/scripts/clean_branches.sh` to drop hardcoded `main` fallback and implement script-checkable `D-22` resolution (`origin/HEAD` → `origin/main` → `origin/master` → local `main` → local `master` → exit `1` asking for `--base`) risks mis-resolving remote-only refs (e.g., `origin/trunk` with no local branch), breaking `--dry-run`/exit codes under `set -euo pipefail`, or leaking `specs/constitution.md` parsing into shell scripts.
- **Mitigation:** `T42-03` aligns `agent_personas/git-workflows-runner.md` (`L25`, `L37`) with the script-level fallback; `T42-04` implements explicit fallback order without parsing `specs/constitution.md`, preserves `--dry-run`/`set -euo pipefail`, and adds unit tests covering remote-only refs and unresolvable-base exit `1` in `test_clean_branches.sh`; `T42-07` re-runs the full CI suite.
- **Residual risk:** Low; `clean_branches.sh` resolves remote-only refs and exits `1` with `--base` hint when unresolvable, keeps `specs/constitution.md` parsing out, passes `test_clean_branches.sh` (`14/14`), and full CI exited `0` (`V42-03`, `V42-04`, `V42-07`).
- **Introduced:** Phase 42

#### Validation Gate V-RSK-P42-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `clean_branches.sh` resolves `origin/HEAD` → `origin/main` → `origin/master` → local `main` → local `master` (incl. remote-only refs like `origin/trunk`), exits `1` asking for `--base` when unresolvable, keeps `specs/constitution.md` parsing out, and `test_clean_branches.sh` + `git-workflows-runner.md` pass CI | `V42-03`, `V42-04`, and `V42-07` pass | ✅ PASS (2026-12-29) | `V42-03` (`T42-03`, `e0f538d`: `git-workflows-runner.md` `+2/-2` script-level `D-22` fallback); `V42-04` (`T42-04`, `e37fccb`: `clean_branches.sh` `+45/-10`, `test_clean_branches.sh` `14/14`, `validate-skill.sh` `3/3`); re-run green in `T42-07` (`2bfeeb2`: full CI exit `0`, zero `default: main` in `skills/`). |

---

### RSK-P42-02: `sdd-snapshot-agent` accidental overwrite of existing `phase-<NN+1>/` or `phase-branch` leak (`#118`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Adding optional `scaffold_next: true` support to `agent_personas/sdd-snapshot-agent.md` risks overwriting pre-existing `specs/phases/phase-<NN+1>/{plan,tasks,validation}.md` files, creating next-phase stubs during `phase-branch` stage runs, inventing dates for placeholder headers (`C-05`), or introducing an unexpected new top-level JSON key instead of reusing `files_written`.
- **Mitigation:** `T42-03` restricts `scaffold_next` strictly to `full` and `post-merge` (skipping with a warning in `phase-branch`), enforces a no-overwrite check recording skips in `warnings`, forbids fabricated dates for placeholders, reuses `files_written`, and validates via `ci-validate-personas.sh`; `T42-07` re-runs the full CI suite.
- **Residual risk:** Low; `sdd-snapshot-agent.md` enforces `full`/`post-merge`-only `scaffold_next`, no-overwrite guard, `files_written` reuse, and no invented dates, passing `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`) and full CI (`V42-03`, `V42-07`).
- **Introduced:** Phase 42

#### Validation Gate V-RSK-P42-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `sdd-snapshot-agent.md` restricts `scaffold_next` to `full`/`post-merge` (skips `phase-branch` with warning), enforces no-overwrite on existing `phase-<NN+1>/`, reuses `files_written`, invents no dates, and passes `ci-validate-personas.sh` | `V42-03` and `V42-07` pass | ✅ PASS (2026-12-29) | `V42-03` (`T42-03`, `e0f538d`: `sdd-snapshot-agent.md` `+11/-9`, `execute` omitted, `ci-validate-personas.sh` `17/17` + `19` `allowedSubagents`); re-run green in `T42-07` (`2bfeeb2`: full CI exit `0`). |

---

### RSK-P42-03: Stale `CHANGELOG.md` refs missed in evals, templates, or secondary docs (`evals/train.json`, `commit-patterns.md`, `troubleshooting.md`) (`#114`)

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Phase 41 removed primary `CHANGELOG.md` write paths (`#99`), yet secondary docs, templates, references, and eval fixtures (`evals/train.json`, `commit-patterns.md:122`, `troubleshooting.md` §9) retained stale `CHANGELOG.md` edit or `## [Unreleased]` instructions. Missing any file leaves contradictory ownership guidance or breaks the read-only guard at `rotation-checklist.md:181`.
- **Mitigation:** `T42-05` audits and cleans all files under `skills/sdd-rotate-phase/` and `skills/sdd-status/` (including `evals/train.json`, `commit-patterns.md:122`, and `troubleshooting.md` §9) while preserving the `rotation-checklist.md:181` read-only guard and running `validate-skill.sh`; `T42-07` re-runs repo-wide grep and full CI checks.
- **Residual risk:** Low; all 15 stale files across `skills/sdd-rotate-phase/` and `skills/sdd-status/` (including both `evals/train.json` files) are cleaned with `rotation-checklist.md:181` read-only guard retained, valid JSON evals (`3/3`), and passing `validate-skill.sh` + `ci-lint.sh` Pass 5 (`227/227`) (`V42-05`, `V42-07`).
- **Introduced:** Phase 42

#### Validation Gate V-RSK-P42-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero stale `CHANGELOG.md` write refs across `skills/sdd-rotate-phase/` and `skills/sdd-status/` (incl. `evals/train.json`, `commit-patterns.md:122`, `troubleshooting.md` §9); `rotation-checklist.md:181` read-only guard retained; `validate-skill.sh` & `ci-lint.sh` Pass 5 exit `0` | `V42-05` and `V42-07` pass | ✅ PASS (2026-12-29) | `V42-05` (`T42-05`, `54a7428`: 15 files cleaned incl. `sdd-rotate-phase/evals/train.json:51` and `sdd-status/evals/train.json:23,27`, `rotation-checklist.md:181` guard retained, `json.tool` `3/3`, `validate-skill.sh` `2/2`); re-run green in `T42-07` (`2bfeeb2`: `ci-lint.sh` Pass 5 `227/227`, full CI exit `0`). |

---

### RSK-P42-04: Incomplete `#114`–`#120` GitHub issue lifecycle or accidental edits to frozen historical phases (`phase-01`–`phase-41`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Remediating 7 GitHub issues (`#114`–`#120`, with `#117` spanning personas and skills) risks leaving issues open, omitting `in-progress` label cleanup or resolving commit SHAs, or accidentally modifying frozen historical snapshots (`specs/phases/phase-01/`–`phase-41/`) in violation of `specs/constitution.md` §2.6.
- **Mitigation:** `T42-02`–`T42-05` move each issue to `in-progress` + `@me` on its first task and close it only once its final task lands with every resolving commit SHA cited; `T42-07` runs `gh issue list` audits for `#114`–`#120` and `in-progress`, plus `git diff --name-status f150234 -- specs/phases/phase-01 specs/phases/phase-41`.
- **Residual risk:** Low; `7/7` issues (`#114`–`#120`) are closed citing resolving commit SHAs with `0` open and `0` `in-progress`, frozen-phase diff vs `f150234` is empty, and Phase 42 living files remain well under `1,000` lines (`V42-07`, `V42-08`).
- **Introduced:** Phase 42

#### Validation Gate V-RSK-P42-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 7 issues (`#114`–`#120`) closed removing `in-progress` and citing resolving commit SHAs; `git diff --name-status f150234 -- specs/phases/phase-01 specs/phases/phase-41` is empty; Phase 42 `plan.md`/`tasks.md` `<= 1000` lines | `V42-07` and `V42-08` pass | ✅ PASS (2026-12-29) | `V42-07` (`T42-07`, `2bfeeb2`: `7/7` issues `#114`–`#120` `CLOSED` citing SHAs, `0` open, `0` `in-progress`, empty frozen diff vs `f150234`); re-run in `T42-08`: `plan.md` `120L`, `tasks.md` `387L`, max `SKILL.md` `420L`, empty frozen diff vs `f150234`. |

---

### RSK-P43-01: `rules/sdd-rules.md` Pass 4 or Pass 5 violation (malformed bullets, trailing suffixes, unguarded source-repo paths) (`#124`–`#126`, `#136`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Editing `rules/sdd-rules.md` to add the bounded `C-20` exception (`#124`), `D-25` Step 1.5 explicit `--phase <NN>` note (`#125`), numeric `T<NN>-<XX>` / `D-03` `T02-01` grammar (`#126`), header lookup table, `D-08`/`D-09` vs. `D-01`/`D-02` boundary, and `###` conditional sub-headings (`#136`) risks dropping or duplicating one of the `95` rule IDs (`50/45`), introducing extra `- ` bullets or trailing ` (X-NN)` suffixes failing Pass 4, or leaking unguarded source-repo paths failing Pass 5.
- **Mitigation:** `T43-02` uses a Markdown table (zero `- ` bullets outside rule lines), preserves all `95` rule IDs (`50` always-on + `45` conditional), guards any source-repo path references, and runs `./scripts/ci-lint.sh`; `T43-09` re-runs the full CI suite before tagging.
- **Residual risk:** Low; `rules/sdd-rules.md` (`155L`) retains exactly `95` rules (`50` always-on + `45` conditional) with a Pass-4-safe 4-row Markdown table, `3` `###` sub-headings, zero malformed bullets/trailing suffixes, and passes `ci-lint.sh` Passes 4–5 (`227/227` portable files) (`V43-02`, `V43-09`).
- **Introduced:** Phase 43

#### Validation Gate V-RSK-P43-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `rules/sdd-rules.md` retains exactly `95` rules (`50` always-on + `45` conditional) with zero extra `- ` bullets, zero trailing ` (X-NN)` suffixes, and passes `scripts/ci-lint.sh` Passes 4–5 | `V43-02` and `V43-09` pass | ✅ PASS (2026-12-29) | `V43-02` (`T43-02`, `743a1af`: `rules/sdd-rules.md` `155L`, `+25/-6`, `95` rules `50/45`, `ci-lint.sh` Passes 4–5 exit `0`); re-run green in `T43-09` (`6eb11af`: full CI exit `0`, `227/227` portable files). |

---

### RSK-P43-02: Accidental widening of `D-25` Step 1.5 regex breaking `task-review`/`task-merge` phase-PR completion gates (`#125`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Documenting explicit `--phase <NN>` handling for `chore/` and `docs/` branches across `rules/sdd-rules.md` and the 4 persona/skill cross-reference files risks accidentally widening the `^(feature/)?phase[-/]?0*([0-9]+)` branch-inference regex, which could cause unrelated closeout/doc branches to trigger `task-review` or `task-merge` phase-PR completion gates.
- **Mitigation:** `T43-02`, `T43-04`, and `T43-06` add concise explicit `--phase <NN>` caller notes only, explicitly leaving `^(feature/)?phase[-/]?0*([0-9]+)` untouched across `task-review`, `task-merge`, and related personas/rules; `T43-09` audits regex parity and runs full CI.
- **Residual risk:** Low; `^(feature/)?phase[-/]?0*([0-9]+)` remains strictly unchanged across `task-review`/`task-merge`, and all 4 persona/skill cross-references document explicit `--phase <NN>` for `chore/`/`docs/` branches and pass CI (`V43-02`, `V43-05`, `V43-06`, `V43-09`).
- **Introduced:** Phase 43

#### Validation Gate V-RSK-P43-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `D-25` Step 1.5 regex `^(feature/)?phase[-/]?0*([0-9]+)` preserved unmodified; all 4 persona/skill cross-references document explicit `--phase <NN>` for `chore/`/`docs/` branches and pass CI | `V43-02`, `V43-05`, `V43-06`, and `V43-09` pass | ✅ PASS (2026-12-29) | `V43-02` (`T43-02`, `743a1af`), `V43-05` (`T43-04`, `a7c2c7f`: `sdd-snapshot-agent.md`, `sdd-spec-validator.md`), `V43-06` (`T43-06`, `918ccc9`: `sdd-rotate-phase`/`sdd-plan` `SKILL.md` `329L`/`267L`, `task-review`/`task-merge` regex unchanged, `validate-skill.sh` `2/2`); re-run green in `T43-09` (`6eb11af`: full CI exit `0`). |

---

### RSK-P43-03: Missed `T<N><Letter>-XX` / lowercase branch hits or invalid eval JSON during 21-file cleanup (`#126`)

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Unifying task IDs to purely numeric zero-padded `T<NN>-<XX>` across `21` files (`rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/task-verifier.md`, and `18` files across `6` skills including `evals/*.json`) risks missing legacy `T<N><Letter>-XX` / lowercase branch-example occurrences or introducing syntax errors into `evals/*.json`.
- **Mitigation:** `T43-02`, `T43-03`, `T43-04`, and `T43-07` execute the full 21-file cleanup, validate every modified `evals/*.json` with `python3 -m json.tool`, and run `validate-skill.sh` / `ci-validate-personas.sh`; `T43-09` runs a repo-wide grep sweep and full CI audit.
- **Residual risk:** Low; `0` `t[0-9]+[a-z]-[0-9]+` (case-insensitive) hits remain across `rules/`, `modes/`, `agent_personas/`, and `skills/`, all touched `evals/*.json` pass `python3 -m json.tool`, and `validate-skill.sh` + `ci-validate-personas.sh` + full CI exit `0` (`V43-02`, `V43-03`, `V43-05`, `V43-07`, `V43-09`).
- **Introduced:** Phase 43

#### Validation Gate V-RSK-P43-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero remaining non-canonical `T<N><Letter>-XX` / lowercase branch hits across all `21` targeted runtime files; all touched `evals/*.json` pass `json.tool`; `validate-skill.sh` & `ci-validate-personas.sh` exit `0` | `V43-02`, `V43-03`, `V43-05`, `V43-07`, and `V43-09` pass | ✅ PASS (2026-12-29) | `V43-02` (`T43-02`, `743a1af`), `V43-03` (`T43-03`, `966d6d8`), `V43-05` (`T43-04`, `a7c2c7f`), `V43-07` (`T43-07`, `0523b01`: `19` files, `96` replacements + `3` grammar updates, `json.tool` pass, `validate-skill.sh` `6/6`); re-run green in `T43-09` (`6eb11af`: `0` `t[0-9]+[a-z]-[0-9]+` hits, full CI exit `0`). |

---

### RSK-P43-04: Mode workflow/example drift or Pass 5 violation in `modes/sdd-assistant.yaml` (`#124`, `#127`–`#135`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Broad updates to `modes/sdd-assistant.yaml` across Task Execution (`#124`, `#127`, `#132`, `#133`), Release Pipeline & Purpose (`#130`, `#131`, `#135`), Standalone Operations (`#128`), Knowledge Capture (`#129`), and Examples 1, 2, 4 (`#134`) risk drifting examples out of sync with authoritative pipeline sections or triggering `ci-lint.sh` Pass 5 violations (e.g., `specs/constitution.md` and `§7`/`§8` on the same line, or unguarded `rules/sdd-rules.md` references).
- **Mitigation:** `T43-03` and `T43-05` keep every line Pass-5-portable (using `.bob/rules-sdd-assistant/sdd-rules.md` or guarded source-repo notes; avoiding `specs/constitution.md` + `§7`/`§8` on the same line), align Examples 1, 2, 4 directly with the updated pipelines, and run `ci-validate-personas.sh` + `ci-lint.sh`; `T43-09` re-runs the full CI suite.
- **Residual risk:** Low; `modes/sdd-assistant.yaml` (`874L`) passes `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`) and `ci-lint.sh` Pass 5 (`227/227` files) with Task Execution, Release Pipeline, Purpose, Standalone Ops, Knowledge Capture, and Examples 1, 2, 4 aligned (`V43-03`, `V43-04`, `V43-09`).
- **Introduced:** Phase 43

#### Validation Gate V-RSK-P43-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `modes/sdd-assistant.yaml` passes `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`) and `ci-lint.sh` Pass 5 (`227` files) with Task Execution, Release Pipeline, Purpose, Standalone Ops, Knowledge Capture, and Examples 1, 2, 4 aligned | `V43-03`, `V43-04`, and `V43-09` pass | ✅ PASS (2026-12-29) | `V43-03` (`T43-03`, `966d6d8`: `842L`, `+19/-15`, `#124`/`#126`*/`#127`/`#132`/`#133`), `V43-04` (`T43-05`, `931dab0`: `874L`, `+86/-54`, `#128`–`#131`/`#134`/`#135`); re-run green in `T43-09` (`6eb11af`: `ci-validate-personas.sh` `17/17` + `19`, `ci-lint.sh` `227/227`, full CI exit `0`). |

---

### RSK-P43-05: Incomplete `#124`–`#136` GitHub issue lifecycle or accidental edits to frozen historical phases (`phase-01`–`phase-42`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Remediating 13 GitHub issues (`#124`–`#136`, with several spanning rules, mode, personas, and skills) risks leaving issues open, omitting `in-progress` label cleanup or resolving commit SHAs, or accidentally modifying frozen historical snapshots (`specs/phases/phase-01/`–`phase-42/`) in violation of `specs/constitution.md` §2.6.
- **Mitigation:** `T43-02`–`T43-07` move each issue to `in-progress` + `@me` on its first task and close it only once its final task lands with every resolving commit SHA cited; `T43-09` executes explicit `gh issue list` audits for `#124`–`#136` and `in-progress`, plus `git diff --name-status` frozen-history audit over `specs/phases/phase-01`–`phase-42`.
- **Residual risk:** Low; `13/13` issues (`#124`–`#136`) are closed citing resolving commit SHAs with `0` open and `0` `in-progress`, frozen-phase diff vs `0c5428c` is empty, and Phase 43 living files remain well under `1,000` lines (`V43-09`, `V43-10`).
- **Introduced:** Phase 43

#### Validation Gate V-RSK-P43-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 13 issues (`#124`–`#136`) closed removing `in-progress` and citing resolving commit SHAs; frozen-phase diff over `specs/phases/phase-01`–`phase-42` is empty; Phase 43 `plan.md`/`tasks.md` `<= 1000` lines | `V43-09` and `V43-10` pass | ✅ PASS (2026-12-29) | `V43-09` (`T43-09`, `6eb11af`: `13/13` issues `#124`–`#136` `CLOSED` citing SHAs, `0` open, `0` `in-progress`, empty frozen diff vs `0c5428c`); re-run in `T43-10`: `plan.md` `130L`, `tasks.md` `474L`, max `SKILL.md` `420L`, empty frozen diff vs `0c5428c`. |

---

### RSK-P44-01: Pass 5 portability leaks across modified runtime assets (`#139`, `#143`, `#146`, `#149`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Updating `gh-cli-workflows`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance`, `modes/sdd-assistant.yaml`, and 5 `evals/evals.json` suites risks introducing literal `DEC-P44` / `DEC-004` references (outside `skills/sdd-governance/SKILL.md`), unguarded `agent_personas/` or `rules/sdd-rules.md` paths, or hardcoded source-repo URLs that fail `scripts/ci-lint.sh` Pass 5 after installation into consumer repositories.
- **Mitigation:** Use Pass-5-safe placeholders (`DEC-P<NN>-<XX>`, `DEC-<NNN>`, `#<N>`) in all runtime assets and templates, run `scripts/ci-lint.sh` after every editing task (`T44-04`, `T44-07`, `T44-09`, `T44-10`), and execute the full Pass 5 sweep in `T44-12`.
- **Residual risk:** Low; all runtime assets and eval JSONs use Pass-5-safe placeholders (`DEC-P<NN>-<XX>`, `#<N>`) and `ci-lint.sh` Pass 5 passes across `227/227` portable files (`42` primary + `185` support) with `0` violations (`V44-04`, `V44-07`, `V44-09`, `V44-10`, `V44-12`).
- **Introduced:** Phase 44

#### Validation Gate V-RSK-P44-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero `ci-lint.sh` Pass 5 leaks (literal `DEC-P44`/`DEC-004`, unguarded `agent_personas/` or `rules/sdd-rules.md`, hardcoded source-repo URLs) across all portable runtime assets & eval JSONs | `V44-04`, `V44-07`, `V44-09`, `V44-10`, and `V44-12` pass | ✅ PASS (2026-12-29) | `V44-04` (`T44-04`, `3c3a72e`), `V44-07` (`T44-07`, `991e78d`), `V44-09` (`T44-09`, `5bca587`: `DEC-P<NN>-<XX>`), `V44-10` (`T44-10`, `20c04eb`: `9` PII-free portable scenarios); re-run green in `T44-12` (`0fece23`) and `T44-13` (`ci-lint.sh` Passes 1–5 exit `0`, `227/227` portable files). |

---

### RSK-P44-02: Premature issue closures or split-brain `in-progress` vs. `status:in-progress` labels (`#140`, `#141`, `#148`, `#152`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Introducing `status:*`/`type:*` labels alongside legacy flat labels (`in-progress`, `bug`, `enhancement`) and adding PR closing keywords risks split-brain label states or accidental auto-closure of multi-task issues by partial PRs.
- **Mitigation:** Lock legacy fallback detection in `gh-workflows-runner.md` and `issue_triage_summary.py`, enforce `Refs #<N>` for partial multi-task PRs across all 3 PR templates (`T44-05`), block premature `Closes`/`Fixes` in `task-review` (`T44-06`), gate post-merge cleanup/non-default `--base` closes behind confirmation in `task-merge` (`T44-06`), and audit active labels in `T44-12`.
- **Residual risk:** Low; `status:*`/`type:*` + legacy label fallback, harmonized `## Related Issues` (`Refs #<N>` multi-task safety), `task-review` premature-`Closes` block, and confirmation-gated `task-merge` reconciliation are verified, and `0` lingering active status/`in-progress` labels remain (`V44-04`, `V44-05`, `V44-06`, `V44-12`).
- **Introduced:** Phase 44

#### Validation Gate V-RSK-P44-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Harmonized `## Related Issues` (`Refs #<N>` multi-task safety), `task-review` premature-`Closes` block, `task-merge` confirmation-gated label cleanup, and legacy label fallback all verified; `0` lingering active status/`in-progress` labels at closeout | `V44-04`, `V44-05`, `V44-06`, and `V44-12` pass | ✅ PASS (2026-12-29) | `V44-04` (`T44-04`, `3c3a72e`: `references/issues.md` `813L` + `pr-body.md`), `V44-05` (`T44-05`, `3292cfa`: `pull-requests.md` `736L`, `Refs #<N>`, `--body-file`), `V44-06` (`T44-06`, `73451bd`: `task-review` `,body` + `task-merge` `Linked Issues Reconciled`), `V44-12` (`T44-12`, `0fece23`: `13/13` closed, `0` active status/`in-progress` labels). |

---

### RSK-P44-03: Headless persona boundary violations (`execute`/remote mutations) (`#138`, `#140`, `#142`, `#150`, `#152`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Extending `gh-workflows-runner.md`, `sdd-phase-planner.md`, `task-reviewer.md`, and `--with-issues` drift auditing risks leaking mutating git/`gh` commands or unnecessary `execute` permissions into least-privilege headless personas, or breaking offline `sdd-spec-validator` guarantees.
- **Mitigation:** Preserve exact existing JSON schemas and read-only boundaries in `T44-02`, keep `sdd-spec-validator` and default `/sdd-status` 100% local/offline in `T44-08`, keep all remote label/assignee/issue mutations exclusively in parent mode behind `ask_followup_question` (`C-03`) in `T44-09`, and verify via `ci-validate-personas.sh` in `T44-12`.
- **Residual risk:** Low; all 17 personas retain least-privilege/read-only boundaries and backward-compatible JSON schemas, `sdd-spec-validator` remains offline, remote mutations stay parent-only behind `ask_followup_question`, and `ci-validate-personas.sh` passes (`17/17` + `19` `allowedSubagents`) (`V44-02`, `V44-08`, `V44-09`, `V44-12`).
- **Introduced:** Phase 44

#### Validation Gate V-RSK-P44-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `gh-workflows-runner`, `sdd-phase-planner`, `task-reviewer`, and `sdd-spec-validator` retain least-privilege/read-only boundaries and backward-compatible JSON schemas; `ci-validate-personas.sh` passes (`17/17` + `19` `allowedSubagents`) | `V44-02`, `V44-08`, `V44-09`, and `V44-12` pass | ✅ PASS (2026-12-29) | `V44-02` (`T44-02`, `65d6f6f`: `gh-workflows-runner.md` `69L`, `sdd-phase-planner.md` `84L`, `task-reviewer.md` `135L`), `V44-08` (`T44-08`, `9b1af95`: offline `sdd-spec-validator` & default `/sdd-status`), `V44-09` (`T44-09`, `5bca587`: parent-only mutations in `modes/sdd-assistant.yaml` `898L`); re-run green in `T44-12` (`0fece23`) and `T44-13` (`ci-validate-personas.sh` `17/17` + `19`). |

---

### RSK-P44-04: `SKILL.md > 500` lines (`S-23`), `phase-44/{plan,tasks}.md > 1,000` lines (`D-24`), or invalid eval JSON (`#138`, `#146`, `#147`)

- **Severity:** M | **Probability:** H | **Status:** 🟢 Mitigated
- **Description:** Broad updates across 10+ skills (`gh-cli-workflows`, `git-workflows`, `task-review`, `task-merge`, `sdd-plan`, `sdd-tasks`, `sdd-validation`, `sdd-governance`, `sdd-status`, `sdd-rotate-phase`, `release-prepare`) and 5 `evals/evals.json` suites risk exceeding the `500`-line `SKILL.md` cap (`S-23`), pushing `phase-44/{plan,tasks}.md` past `1,000` lines (`D-24`), or introducing invalid JSON/schema defects in `evals/*.json`.
- **Mitigation:** Place detailed recipes in `references/` and keep `SKILL.md` files terse (`validate-skill.sh` on every touched skill), monitor `wc -l` on `phase-44/{plan,tasks}.md`, wire automated `skills/*/evals/*.json` JSON/schema validation into `scripts/ci-test.sh` (`T44-10`), and re-check all ceilings in `T44-12`.
- **Residual risk:** Low; all `23/23` `skills/*/SKILL.md` are `<= 500L` (max `431L`), `phase-44/{plan,tasks}.md` are `160L`/`618L` (`<= 1,000L`), and automated `ci-test.sh` validates all `37/37` `skills/*/evals/*.json` files (`V44-04`, `V44-08`, `V44-10`, `V44-12`).
- **Introduced:** Phase 44

#### Validation Gate V-RSK-P44-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All `23/23` `skills/*/SKILL.md` `<= 500` lines, `specs/phases/phase-44/{plan,tasks}.md <= 1,000` lines, and all `skills/*/evals/*.json` pass automated `scripts/ci-test.sh` validation | `V44-04`, `V44-08`, `V44-10`, and `V44-12` pass | ✅ PASS (2026-12-29) | `V44-04` (`T44-04`, `3c3a72e`: `gh-cli-workflows/SKILL.md` `357L`), `V44-08` (`T44-08`, `9b1af95`: `sdd-status` `319L`, `sdd-rotate-phase` `335L`, `release-prepare` `431L`), `V44-10` (`T44-10`, `20c04eb`: `37/37` evals JSON validated in `ci-test.sh`), re-run in `T44-13` (`plan.md` `160L`, `tasks.md` `618L`, max `SKILL.md` `431L`, `ci-test.sh all` exit `0`). |

---

### RSK-P44-05: Incomplete `13`-issue lifecycle (`#138`–`#143`, `#146`–`#152`) or accidental edits to frozen historical phases (`phase-01`–`phase-43`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Resolving 13 multi-task GitHub enhancement issues (`#138`–`#143`, `#146`–`#152`) risks leaving an issue open, forgetting active-label removal or resolving commit SHAs, or accidentally modifying frozen historical snapshots (`specs/phases/phase-01/`–`phase-43/`) in violation of `specs/constitution.md` §2.6.
- **Mitigation:** Move each issue to active (`@me` + `in-progress`/`status:in-progress`) on its first task and close it only once its final task is verified, committed, and pushed citing every resolving commit SHA; run explicit `gh issue list` closure/label audits and `git diff --name-status 164a32e -- specs/phases/phase-01 ... specs/phases/phase-43` in `T44-12`.
- **Residual risk:** Low; `13/13` issues (`#138`–`#143`, `#146`–`#152`) are closed citing resolving commit SHAs with `0` active status/`in-progress` labels, frozen-phase diff vs `164a32e` is empty, and `phase-44/{plan,tasks}.md` remain well under `1,000` lines (`V44-12`, `V44-13`).
- **Introduced:** Phase 44

#### Validation Gate V-RSK-P44-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 13 issues (`#138`–`#143`, `#146`–`#152`) closed removing active status/`in-progress` labels and citing resolving commit SHAs; frozen-phase diff over `specs/phases/phase-01`–`phase-43` vs `164a32e` is empty | `V44-12` and `V44-13` pass | ✅ PASS (2026-12-29) | `V44-12` (`T44-12`, `0fece23`: `13/13` issues `#138`–`#143`, `#146`–`#152` `CLOSED` citing SHAs, `0` active status/`in-progress` labels, empty frozen diff vs `164a32e`); re-run in `T44-13`: `plan.md` `160L`, `tasks.md` `618L`, max `SKILL.md` `431L`, empty frozen diff vs `164a32e`. |

---

### RSK-P45-01: Missed/partial `Gates?\s*[1-5]` rename or accidental edit to append-only/frozen history (`#162`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Replacing numbered confirmation gates (`Gate 1`–`Gate 5`) with action-named gates (`GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE`) across active policy, rules, mode, personas, skills, scripts, and living docs risks missing stale `Gates?\s*[1-5]` occurrences in active runtime surfaces, breaking `C-15`–`C-19` rule IDs, or accidentally mutating append-only/frozen historical records (`specs/phases/phase-01/`–`phase-44/`, historical `CHANGELOG.md` entries, or prior `specs/decisions.md` ADRs).
- **Mitigation:** Scope renames strictly to active files (`T45-02`–`T45-05`, `T45-07`), preserve `C-15`–`C-19` IDs and append-only/frozen history, add a permanent `\bgates?\s*[1-5]\b` guard in `scripts/ci-lint.sh` Pass 5 (`T45-06`), and run repo-wide active-file grep + frozen-history diff audits (`T45-08`).
- **Residual risk:** Low; `0` stale `\bgates?\s*[1-5]\b` references remain in active runtime/doc surfaces (`docs/INSTALL.md:441-445` migration table and `docs/ARCHITECTURE.md:652,659` historical Phase 38/39 bullets only), `scripts/ci-lint.sh` Pass 5 enforces the guard across `227/227` portable files, `C-15`–`C-19` IDs are preserved, and frozen history vs `61ce4e3` is unmodified (`V45-02`, `V45-06`, `V45-08`).
- **Introduced:** Phase 45

#### Validation Gate V-RSK-P45-01

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| Zero stale `\bgates?\s*[1-5]\b` references in active runtime/doc surfaces, `scripts/ci-lint.sh` Pass 5 enforces the guard, `C-15`–`C-19` IDs preserved, and append-only/frozen history (`phase-01`–`phase-44`, prior ADRs, historical `CHANGELOG.md`) untouched | `V45-02`, `V45-06`, and `V45-08` pass | ✅ PASS (2026-12-31) | `V45-02` (`T45-02`, `f99a971`: `constitution.md` `v1.27` + `rules/sdd-rules.md` `95` rules), `V45-06` (`T45-06`, `82956ae`: `ci-lint.sh` `579L` Pass 5 `\bgates?\s*[1-5]\b` guard across `227/227` files), `V45-08` (`T45-08`, `dfd4741`: `0` active stale hits, empty frozen diff vs `61ce4e3`); re-run green in `T45-09` (`ci-lint.sh` exit `0`). |

---

### RSK-P45-02: `SKILL.md > 500L` (`S-23`) or `phase-45/{plan,tasks}.md > 1,000L` (`D-24`) from longer `GATE-*` names

- **Severity:** M | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Longer action-named gate tokens (`GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE`) and accompanying cross-reference notes could trigger extra wrapping or push near-limit `skills/*/SKILL.md` files past the `500`-line ceiling (`S-23`) or `specs/phases/phase-45/{plan,tasks}.md` past `1,000` lines (`D-24`).
- **Mitigation:** Keep `GATE-*` edits terse and inline where possible (`T45-05`), run `scripts/validate-skill.sh` on every modified skill, and verify `wc -l <= 500` across all `23` `SKILL.md` files and `wc -l <= 1000` on `phase-45/{plan,tasks}.md` in `T45-08`.
- **Residual risk:** Low; all `23/23` `skills/*/SKILL.md` are `<= 500L` (max `431L`: `skills/release-prepare/SKILL.md`), and `specs/phases/phase-45/{plan,tasks}.md` are `135L`/`501L` (`<= 1,000L`) (`V45-05`, `V45-08`).
- **Introduced:** Phase 45

#### Validation Gate V-RSK-P45-02

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All `23/23` `skills/*/SKILL.md` are `<= 500` lines (`S-23`) and `specs/phases/phase-45/{plan,tasks}.md` are `<= 1,000` lines (`D-24`) | `V45-05` and `V45-08` pass | ✅ PASS (2026-12-31) | `V45-05` (`T45-05`, `9129c93`: `sdd-rotate-phase` `337L`, `git-workflows` `328L`, `task-merge` `345L`, `release-publish` `385L`, `sdd-status` `319L`), `V45-08` (`T45-08`, `dfd4741`: max `SKILL.md` `431L`, `ci-lint.sh` Pass 3 `29/29`); re-run in `T45-09`: `plan.md` `135L`, `tasks.md` `501L`, max `SKILL.md` `431L`. |

---

### RSK-P45-03: Unintended line-wrap breakage when switching `modes/sdd-assistant.yaml` `whenToUse`/`customInstructions` from `>-` to `|-` (`#159`, `#160`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Converting `whenToUse` and `customInstructions` from YAML folded block scalars (`>-`) to literal block scalars (`|-`) in `modes/sdd-assistant.yaml` preserves explicit newlines verbatim. Any unintended hard-wrapped prose lines, indentation slips, or installer YAML re-serialization bugs could distort Markdown headings/tables/lists or alter `description: >-`.
- **Mitigation:** Keep `description: >-` folded, carefully inspect every converted paragraph/list/table under `whenToUse: |-` and `customInstructions: |-` (`T45-03`), add multi-line YAML round-trip assertions in `scripts/tests/test_install_uninstall.sh` (`T45-06`), and verify PyYAML parsing + `ci-validate-personas.sh` (`T45-08`).
- **Residual risk:** Low; `modes/sdd-assistant.yaml` (`897L`) uses `|-` for `whenToUse` and `customInstructions` (keeping `description: >-` folded), passes PyYAML parsing and `ci-validate-personas.sh` (`17/17` + `19` `allowedSubagents`), and `test_install_uninstall.sh` (`76/76`) locks multi-line round-trip preservation (`V45-03`, `V45-06`, `V45-08`).
- **Introduced:** Phase 45

#### Validation Gate V-RSK-P45-03

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `modes/sdd-assistant.yaml` uses `\|-` for `whenToUse` and `customInstructions` (keeping `description: >-`), parses cleanly with zero unintended line-wrap breakage, and `scripts/tests/test_install_uninstall.sh` multi-line round-trip assertions pass | `V45-03`, `V45-06`, and `V45-08` pass | ✅ PASS (2026-12-31) | `V45-03` (`T45-03`, `7860c32`: `897L`, `7` table rows, standalone `STEP 1`/`STEP 2` bullets, `0` collapsed headers, `5` trigger groups), `V45-06` (`T45-06`, `82956ae`: `test_install_uninstall.sh` `600L` `76/76`), `V45-08` (`T45-08`, `dfd4741`); re-run green in `T45-09` (`ci-validate-personas.sh` + `ci-test.sh all` exit `0`). |

---

### RSK-P45-04: `sdd-snapshot-agent` Step 1.5 regression on `chore/phase-<NN>-closeout` or `post-merge` (`#158`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Updating `sdd-snapshot-agent` Step 1.5 branch inference under Option A (least-privilege `[read, edit, skill]`, no `execute`, caller-supplied `branch` for `phase/*`, explicit `phase: "<NN>"` for `post-merge` / `chore/phase-<NN>-closeout`) risks regressing `D-25` closeout behavior if `branch` is mistakenly relied on for non-`phase/*` branches or if missing-input invocations fail silently instead of returning the deterministic Mode A JSON halt.
- **Mitigation:** Add cross-platform `branch` (`git branch --show-current`) in `Runner Input Derivation` for `phase/*` branches only and mandate explicit `phase: "<NN>"` for `post-merge` / `chore/phase-<NN>-closeout` (`T45-03`), enforce least-privilege `[read, edit, skill]` and deterministic Mode A JSON halt in `agent_personas/sdd-snapshot-agent.md` (`T45-04`), sync `skills/sdd-rotate-phase/SKILL.md` (`T45-05`), and verify via `ci-validate-personas.sh` and `validate-skill.sh` (`T45-08`).
- **Residual risk:** Low; `sdd-snapshot-agent.md` (`102L`) preserves `[read, edit, skill]` (no `execute`) with Option A Step 1.5 + Mode A JSON halt, `modes/sdd-assistant.yaml` derives `branch` for `phase/*` and mandates explicit `phase` for `post-merge`/`chore/phase-<NN>-closeout`, and `skills/sdd-rotate-phase/SKILL.md` (`337L`) is synced (`V45-03`, `V45-04`, `V45-05`, `V45-08`).
- **Introduced:** Phase 45

#### Validation Gate V-RSK-P45-04

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| `sdd-snapshot-agent.md` keeps `[read, edit, skill]` (no `execute`), implements Option A Step 1.5 + Mode A JSON halt, `modes/sdd-assistant.yaml` derives `branch` for `phase/*` & mandates explicit `phase` for `post-merge`/`chore/phase-<NN>-closeout`, and `skills/sdd-rotate-phase/SKILL.md` stays synced | `V45-03`, `V45-04`, `V45-05`, and `V45-08` pass | ✅ PASS (2026-12-31) | `V45-03` (`T45-03`, `7860c32`), `V45-04` (`T45-04`, `0400205`: `102L`, 7-key JSON contract preserved, zero `execute`), `V45-05` (`T45-05`, `9129c93`: `sdd-rotate-phase/SKILL.md` `337L`), `V45-08` (`T45-08`, `dfd4741`); re-run green in `T45-09` (`ci-validate-personas.sh` `17/17` + `19`, `ci-validate.sh` `23/23`). |

---

### RSK-P45-05: Incomplete `6`-issue lifecycle or lingering active labels (`#157`–`#162`)

- **Severity:** H | **Probability:** M | **Status:** 🟢 Mitigated
- **Description:** Resolving 6 GitHub issues (`#157`–`#162`, with `#158`, `#159`, `#160`, and `#162` spanning multiple tasks) risks leaving an issue open, omitting active-label cleanup or resolving commit SHAs, or accidentally modifying frozen historical snapshots (`specs/phases/phase-01/`–`phase-44/`).
- **Mitigation:** Move each issue to active (`@me` + `in-progress`/`status:in-progress`) on its first task and close it only once its final task is verified, committed, and pushed citing every resolving commit SHA; run explicit `gh issue list` closure/label audits and frozen-phase diff audit vs `61ce4e3` in `T45-08`.
- **Residual risk:** Low; `6/6` issues (`#157`–`#162`) are closed citing resolving commit SHAs with `0` active status/`in-progress` labels, frozen-phase diff vs `61ce4e3` is empty, and `phase-45/{plan,tasks}.md` remain well under `1,000` lines (`V45-08`, `V45-09`).
- **Introduced:** Phase 45

#### Validation Gate V-RSK-P45-05

| Check | Required | Result | Evidence |
|-------|----------|--------|----------|
| All 6 issues (`#157`–`#162`) closed removing active status/`in-progress` labels and citing resolving commit SHAs; frozen-phase diff over `specs/phases/phase-01`–`phase-44` vs `61ce4e3` is empty | `V45-08` and `V45-09` pass | ✅ PASS (2026-12-31) | `V45-08` (`T45-08`, `dfd4741`: `6/6` issues `#157`–`#162` `CLOSED` citing SHAs, `0` `in-progress` / active status labels, empty frozen diff vs `61ce4e3`); re-run in `T45-09`: `plan.md` `135L`, `tasks.md` `501L`, max `SKILL.md` `431L`, empty frozen diff vs `61ce4e3`. |
