# Changelog

All notable changes to the SDD Workflow Skills will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [v1.39.0] - 2026-12-31

### Added
- **Phase 45 governance baseline (`DEC-P45-01`–`DEC-P45-05`, `RSK-P45-01`–`RSK-P45-05`, `SPEC-261`–`SPEC-266`)** — recorded accepted ADRs (incl. `D-21` maintainer approval & canonical old-to-new gate mapping), risks (`V-RSK-P45-01`–`V-RSK-P45-05`, `0` open `🔴` risks), and spec-index entries covering `#157`–`#162` (`T45-01`, `95450ac`).
- **Automated YAML literal-scalar & named-gate CI guards (`#159`, `#160`, `#162`, `SPEC-261`, `SPEC-262`)** — added `assert_mode_multiline_formatting` multi-line round-trip assertions (Standalone Ops table, Knowledge Capture `STEP 1`/`STEP 2` bullet lists, uncollapsed workflow headers, `whenToUse` trigger groups) in `scripts/tests/test_install_uninstall.sh` (`600L`, `76/76` assertions), and added a case-insensitive `\bgates?\s*[1-5]\b` guard across both `common_patterns` and `support_file_patterns` (`227/227` portable files) in `scripts/ci-lint.sh` (`579L`) Pass 5 (`T45-06`, `82956ae`).
- **Consumer migration note & re-install callout (`v1.39.0`, `#162`, `SPEC-266`)** — added `Upgrading to Named Confirmation Gates (v1.39.0)` in `docs/INSTALL.md` with the old-to-new gate mapping (`Gate 1`→`GATE-COMMIT` / `C-15`, `Gate 5`→`GATE-PUSH` / `C-19`, `Gate 2`→`GATE-PR` / `C-16`, `Gate 3`→`GATE-MERGE` / `C-17`, `Gate 4`→`GATE-RELEASE` / `C-18`) and paired re-install commands: macOS/Linux `./install.sh` (global) or `./install.sh --workspace <path>` (workspace); Windows PowerShell `.\install.ps1` (global) or `.\install.ps1 -Workspace <path>` (workspace) (`T45-07`, `b9b636c`).

### Changed
- **Constitution `v1.27` (`D-21`) & `rules/sdd-rules.md` named confirmation gates (`#162`, `SPEC-261`)** — updated `specs/constitution.md` (`949L`: `v1.27` header, §2.6, §7.7, §9.2 row `1.27`) and `rules/sdd-rules.md` (`155L`: `C-02`, `C-14`, `C-15`–`C-19`, `D-15`, keeping `C-03` untouched and all `95` rules Pass-4 compliant) to replace numbered confirmation gates (`Gate 1`–`Gate 5`) with action-named gates (`GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE`) while preserving rule IDs and append-only/frozen history (`T45-02`, `f99a971`).
- **`modes/sdd-assistant.yaml` literal `|-` block scalars & named gates (`#157`–`#162`, `SPEC-261`–`SPEC-265`)** — updated `modes/sdd-assistant.yaml` (`897L`, `+71/-72`): switched `whenToUse` and `customInstructions` from `>-` to `|-` (keeping `description: >-` folded), retained `sdd-plan` multi-persona `[delegated: sdd-spec-author (root specs/plan.md) / sdd-phase-planner (phase plan.md)]`, added cross-platform `branch` to `Runner Input Derivation` + Workflow 5 Stage 2 `phase-branch`, aligned Code Review STEP 3 to `blocking_findings`/`non_blocking_findings`, and converted all `51` numbered gate references + `1.`–`5.` list to unordered named gates (`T45-03`, `7860c32`).
- **Agent personas (`#158`, `#162`, `SPEC-261`, `SPEC-263`)** — updated `agent_personas/sdd-snapshot-agent.md` (`102L`: Option A least-privilege `[read, edit, skill]`, zero `execute`, caller-supplied `branch: "<current-branch>"` for `phase/*` Step 1.5, mandatory explicit `phase: "<NN>"` for `post-merge`/`chore/phase-<NN>-closeout`, deterministic Mode A JSON halt preserving the 7-key contract) and `agent_personas/git-workflows-runner.md` (`73L`: `GATE-COMMIT` / `GATE-PUSH`) (`T45-04`, `0400205`).
- **Skills named-gate & headless-input sync (`#158`, `#162`, `SPEC-261`, `SPEC-263`)** — updated `11` files across `5` skills (`sdd-rotate-phase/SKILL.md` `337L`, `git-workflows/{SKILL.md 328L, references/{pull-requests,branching,commits}.md}`, `task-merge/{SKILL.md 345L, README.md, references/merge-strategies.md, evals/evals.json}`, `release-publish/SKILL.md` `385L`, and `sdd-status/SKILL.md` `319L`) for headless `phase`/`branch` parity and named confirmation gates (`T45-05`, `9129c93`).
- **Governance, docs & `AGENTS.md` sync (`#162`, `SPEC-261`–`SPEC-266`)** — synchronized `12` files (`docs/ARCHITECTURE.md` `688L`, `docs/INSTALL.md` `666L`, `CONTRIBUTING.md` `142L`, `README.md` `223L`, all `6` scoped `AGENTS.md` files, `specs/plan.md` `Architecture Overview`, and `specs/spec-index.md` `v6.19` promoting `SPEC-261`–`SPEC-266` `6/6 Implemented`), with full CI green (`ci-lint.sh` Passes 1–5 `227/227`, `ci-validate.sh` `23/23`, `ci-validate-personas.sh` `17/17` + `19`, `ci-test.sh all`) and empty frozen-history diff vs `61ce4e3` (`T45-07` `b9b636c`, `T45-08` `dfd4741`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.39.0` and synchronized `metadata.version: "1.39.0"` across all `23` `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T45-09`).

### Fixed
- **Resolved all 6 GitHub issues (`#157`–`#162`, `0` open, `0` active status/`in-progress`)** — `#157` (`sdd-plan` multi-persona `[delegated: sdd-spec-author ... / sdd-phase-planner ...]`; `T45-03` `7860c32`), `#158` (`sdd-snapshot-agent` Option A least-privilege Step 1.5 `branch` inference + Mode A JSON halt + `sdd-rotate-phase` parity; `T45-03` `7860c32`, `T45-04` `0400205`, `T45-05` `9129c93`), `#159` (`modes/sdd-assistant.yaml` `customInstructions: |-` fixing collapsed tables/lists/headers + installer round-trip tests; `T45-03` `7860c32`, `T45-06` `82956ae`), `#160` (`modes/sdd-assistant.yaml` `whenToUse: |-` fixing collapsed trigger groups + installer round-trip tests; `T45-03` `7860c32`, `T45-06` `82956ae`), `#161` (Code Review STEP 3 aligned to `blocking_findings`/`non_blocking_findings`; `T45-03` `7860c32`), and `#162` (action-named confirmation gates across constitution `v1.27`, rules, mode, personas, skills, docs & `ci-lint.sh` Pass 5 `\bgates?\s*[1-5]\b` guard; `T45-02` `f99a971`, `T45-03` `7860c32`, `T45-04` `0400205`, `T45-05` `9129c93`, `T45-06` `82956ae`, `T45-07` `b9b636c`).

## [v1.38.0] - 2026-12-29

### Added
- **Phase 44 governance baseline (`DEC-P44-01`–`DEC-P44-06`, `RSK-P44-01`–`RSK-P44-05`, `SPEC-254`–`SPEC-260`)** — recorded accepted ADRs, risks (`V-RSK-P44-01`–`V-RSK-P44-05`, `0` open `🔴` risks), and spec-index entries covering `#138`–`#143` and `#146`–`#152` (`T44-01`, `c69ce13`).
- **Portable stdlib-only `issue_triage_summary.py` & offline unit tests (`#147`, `SPEC-254`)** — added executable `skills/gh-cli-workflows/scripts/issue_triage_summary.py` (`907L`: `--input`/`gh issue list`, `status:*`/`type:*` + legacy label bucketing, umbrella/blocker DAG & cycle exit `2`, Issue Form extraction + `unsafe_manual_review`, `D-24` budget projection, JSON/Markdown output), expanded `test_gh_scripts.sh` to `21/21` offline tests, and added `python3 -m py_compile` syntax validation in `scripts/ci-test.sh` (`T44-03`, `4109e5c`).
- **Automated `skills/*/evals/*.json` CI validation & 9 new eval scenarios (`#146`, `SPEC-260`)** — added stdlib Python JSON parse & schema validation across all `37/37` `skills/*/evals/*.json` files in `scripts/ci-test.sh` (`387L`), and added `9` PII-free, Pass-5-portable scenarios across `gh-cli-workflows` (+4), `git-workflows` (+2), `sdd-plan` (+1), `sdd-tasks` (+1), and `sdd-governance` (+1) (`T44-10`, `20c04eb`).

### Changed
- **Agent persona contracts (`#138`, `#140`, `#142`, `#150`, `#152`, `SPEC-254`–`SPEC-259`)** — updated `gh-workflows-runner.md` (`69L`: optional `milestone`, `updatedAt`, `issue_numbers`/`milestone` precedence, `status:*`/`type:*` + legacy label summarization), `sdd-phase-planner.md` (`84L`: incremental `Insert-Task` hand-off honoring `D-24`/`D-06`), and `task-reviewer.md` (`135L`: `,body` + read-only Dimension 1 closing-keyword audit) while preserving read-only boundaries and existing JSON schemas (`T44-02`, `65d6f6f`).
- **Unified `skills/gh-cli-workflows/` (`#138`–`#143`, `#147`–`#149`, `SPEC-254`–`SPEC-256`, `SPEC-258`)** — consolidated milestone ingestion, Issue Form extraction & sanitization, `status:*`/`type:*` + legacy label taxonomy, post-merge cleanup/close commands, reverse SDD-to-GitHub promotion, and `python3`/`py -3` `issue_triage_summary.py` usage in `references/issues.md` (`813L`), updated `templates/issue-remediation-plan.md` (`100L`), added `## Related Issues` to `templates/pr-body.md` (`47L`), and synced `SKILL.md` (`357L`) with paired Bash/PowerShell parity (`T44-04`, `3c3a72e`).
- **Harmonized PR closing keywords & review/merge loop (`#141`, `#148`, `#149`, `#152`, `SPEC-256`)** — added canonical `## Related Issues` policy (`Fixes`/`Closes`/`Refs` multi-task safety, non-default `--base` caveat, `C-04` lookup ladder, paired Bash/PowerShell `--body-file`) in `skills/git-workflows/` (`references/pull-requests.md` `736L`, `templates/pr-body.md` `36L`, `templates/pr-description.md` `112L`, `SKILL.md` `328L`); added read-only `,body` closing-keyword audit and `#149` pointer to `skills/task-review/` (`SKILL.md` `214L`, `review-checklist.md` `118L`, `review-report.md` `67L`); and added confirmation-gated post-merge reconciliation (`Linked Issues Reconciled`) to `skills/task-merge/` (`SKILL.md` `345L`, `merge-strategies.md` `118L`, `final-report.md` `73L`) (`T44-05` `3292cfa`, `T44-06` `73451bd`).
- **SDD lifecycle skills (`#138`, `#139`, `#142`, `#143`, `#149`–`#151`, `SPEC-255`, `SPEC-257`–`SPEC-259`)** — updated `sdd-plan` (`SKILL.md` `267L`: `D-24` line-budget formula, `(#<N>)` & `DEC-P<NN>-<XX>` links), `sdd-tasks` (`SKILL.md` `285L`: Workflow 2b `Insert-Task`, `# Manual:` mapping), `sdd-validation` (`SKILL.md` `261L`: 6-col `VR-VAL-05` `#<N>` & append-only `V<NN>-<max+1>`), `sdd-governance` (`SKILL.md` `254L`: `DEC-P<NN>-<XX>` seeding), `sdd-status` (`SKILL.md` `319L`: opt-in `--with-issues` 3-class drift audit keeping default offline), `sdd-rotate-phase` (`SKILL.md` `335L`: parent-side closeout audit, `Resolved Issues`, `#149` pointer), and `release-prepare` (`SKILL.md` `431L`: `D-25` Step 2 + optional closed-issue enrichment) (`T44-07` `991e78d`, `T44-08` `9b1af95`).
- **`modes/sdd-assistant.yaml` orchestration & `whenToUse` triggers (`#138`, `#140`, `#142`, `#143`, `#149`–`#151`, `SPEC-255`, `SPEC-257`–`SPEC-259`)** — expanded `modes/sdd-assistant.yaml` (`874L` → `898L`, `+34/-10`) with `"create a GitHub issue"` / `"label and assign issue"` `whenToUse` triggers, GitHub Issue-to-Plan Step 1 (`milestone`), Step 3b (`requirements.md` Mode 2 + `DEC-P<NN>-<XX>` via `sdd-spec-author` with `C-05`/`D-06`), Step 5b (`Insert-Task` via `sdd-phase-planner` → `sdd-spec-validator`), Step 6 (`status:*`/legacy fallback parent-only transitions), Workflow 5 Stage 1 (`--with-issues` parallel pairing keeping `sdd-spec-validator` offline), Stage 2 (`gh-workflows-runner` closeout audit), Completion (`#149` promotion pointer), and Standalone Ops note (`T44-09`, `5bca587`).
- **Governance, docs & `AGENTS.md` sync (`SPEC-254`–`SPEC-260`)** — synchronized `9` files (`AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/ARCHITECTURE.md`, `specs/plan.md` `Architecture Overview`, and `specs/spec-index.md` `v6.17`, `SPEC-254`–`SPEC-260` `7/7 Implemented`), audited `3` clean (`specs/AGENTS.md`, `rules/AGENTS.md`, `docs/INSTALL.md`), with `ci-lint.sh` Pass 5 passing across `227` portable files (`42` primary + `185` support) and `ci-test.sh all` green (`T44-11` `668c46d`, `T44-12` `0fece23`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.38.0` and synchronized `metadata.version: "1.38.0"` across all 23 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T44-13`).

### Fixed
- **Resolved all 13 GitHub issues (`#138`–`#143`, `#146`–`#152`, `0` open, `0` active status/`in-progress`)** — `#138` (milestone ingestion, umbrella vs. blocker DAG, `D-24` budget formula; `T44-02` `65d6f6f`, `T44-04` `3c3a72e`, `T44-07` `991e78d`, `T44-09` `5bca587`), `#139` (Issue Form extraction, sanitization, `# Manual:` mapping & 6-col `VR-VAL-05` `#<N>`; `T44-04` `3c3a72e`, `T44-07` `991e78d`), `#140` (`status:*`/`type:*` taxonomy, legacy fallback & parent-only mutations; `T44-02` `65d6f6f`, `T44-04` `3c3a72e`, `T44-09` `5bca587`), `#141` (harmonized `## Related Issues`, `Refs #<N>` safety, `--base` caveat & `--body-file` parity; `T44-04` `3c3a72e`, `T44-05` `3292cfa`), `#142` (incremental active-phase `Insert-Task` preserving `[x]` records + `V<NN>-<max+1>`; `T44-02` `65d6f6f`, `T44-04` `3c3a72e`, `T44-07` `991e78d`, `T44-09` `5bca587`), `#143` (`requirements.md` Mode 2 + opt-in `DEC-P<NN>-<XX>` ADR seeding; `T44-04` `3c3a72e`, `T44-07` `991e78d`, `T44-09` `5bca587`), `#146` (5-skill eval scenarios + automated `37`-file `ci-test.sh` JSON/schema validation; `T44-10` `20c04eb`), `#147` (stdlib-only `issue_triage_summary.py` + `21/21` offline tests + `py_compile`; `T44-03` `4109e5c`, `T44-04` `3c3a72e`), `#148` (confirmation-gated post-merge label cleanup & non-default `--base` close fallback; `T44-04` `3c3a72e`, `T44-06` `73451bd`), `#149` (reverse SDD-to-GitHub promotion recipe & pointers; `T44-04` `3c3a72e`, `T44-06` `73451bd`, `T44-08` `9b1af95`, `T44-09` `5bca587`), `#150` (opt-in `--with-issues` 3-class drift audit keeping `sdd-spec-validator` offline; `T44-02` `65d6f6f`, `T44-08` `9b1af95`, `T44-09` `5bca587`), `#151` (parent-side rotation closeout audit, `Resolved Issues`, & `release-prepare` `D-25` Step 2; `T44-08` `9b1af95`, `T44-09` `5bca587`), and `#152` (read-only PR `,body` closing-keyword & multi-task safety audit; `T44-02` `65d6f6f`, `T44-06` `73451bd`).

---

## [v1.37.0] - 2026-12-29

### Added
- **Phase 43 governance baseline (`DEC-P43-01`–`DEC-P43-06`, `RSK-P43-01`–`RSK-P43-05`, `SPEC-248`–`SPEC-253`)** — recorded accepted ADRs, risks (`V-RSK-P43-01`–`V-RSK-P43-05`, `0` open `🔴` risks), and spec-index entries covering `#124`–`#136` and post-Phase-42 contract alignment (`T43-01`, `4b6883b`).
- **Standalone Operations quick-dispatch table (`#128`, `SPEC-251`)** — added a compact 5-row `STANDALONE OPERATIONS (Quick Dispatch)` table in `modes/sdd-assistant.yaml` covering ad-hoc/phase commits, standalone PR review/merge, QA tooling, governance edits, and standalone release prep (`T43-05`, `931dab0`).
- **Pass-4-safe `rules/sdd-rules.md` prefix lookup table & conditional sub-headings (`#136`, `SPEC-248`)** — added a 4-row Markdown prefix lookup table, an OS-aware `D-08`/`D-09` vs. `D-01`/`D-02`/`D-05`/`D-19`/`D-20` boundary sentence, and 3 `###` conditional sub-headings while preserving all `95` rules (`50` always-on + `45` conditional) (`T43-02`, `743a1af`).

### Changed
- **Task Execution pipeline & bounded `C-20` alignment (`#124`, `#127`, `#132`, `#133`, `SPEC-248`, `SPEC-249`)** — aligned the bounded `C-20` small-edit clause (Stage 3 single-task `[x]` + dated `**Task record:**` sync) across `rules/sdd-rules.md` and `modes/sdd-assistant.yaml`; added `--no-pr`/`--base` Inputs, Stage 5 `diff_range` review, and deferred merge (`#127`); updated Stage 3 & Example 3 `git-workflows-runner` to `scope: "commit-lint"` with explicit `blocking_issues`/`FAIL` Gate 1 block (`#132`); and split Stage 2 & Example 3 to `run_full_suite: false` alongside `qa-runner-*` (`scope: "all"`) with `run_full_suite: true` fallback (`#133`) (`T43-02` `743a1af`, `T43-03` `966d6d8`).
- **Release Pipeline, Purpose wording, Knowledge Capture & Examples alignment (`#129`–`#131`, `#134`, `#135`, `SPEC-250`, `SPEC-251`)** — added explicit Knowledge Capture owners incl. `D-21` and OS-aware portable `sdd-rules.md` sync (`#129`), paired Release Stage 2/Example 4/Error Recovery Gate 5 (`C-19`) with Gate 3 (`C-17`) for `--strategy rebase` (`#130`), added optional `phase` input, active/frozen/no-`specs/` prerequisites, and conflict-free release/rotation orderings (`#131`), added an authoritative `Abbreviated walkthroughs` banner and updated Examples 1/2/4 (`#134`), and aligned Bootstrap (`audited by \`sdd-spec-validator\``) & Release (`five-stage pipeline`) Purpose wording (`#135`) (`T43-05`, `931dab0`).
- **Explicit `D-25` Step 1 `--phase <NN>` notes for non-phase branches (`#125`, `SPEC-252`)** — documented explicit `--phase <NN>` requirements for `chore/phase-<NN>-closeout` and `docs/phase-<NN>-plan` across `rules/sdd-rules.md`, `agent_personas/{sdd-snapshot-agent,sdd-spec-validator}.md`, and `skills/{sdd-rotate-phase,sdd-plan}/SKILL.md` (`329L`/`267L`) while keeping `^(feature/)?phase[-/]?0*([0-9]+)` unchanged in `task-review`/`task-merge` (`T43-02` `743a1af`, `T43-04` `a7c2c7f`, `T43-06` `918ccc9`).
- **Canonical numeric `T<NN>-<XX>` task-ID grammar across 22 runtime files (`#126`, `SPEC-252`)** — standardized `D-25` Step 1 and `D-03` (`T02-01`) in `rules/sdd-rules.md`, `whenToUse` (`T03-01`) in `modes/sdd-assistant.yaml`, `agent_personas/task-verifier.md`, and `19` files (`96` replacements + `3` grammar updates) across `skills/{git-workflows,sdd-status,task-implement,task-merge,task-review,task-verify}/` with zero remaining `t[0-9]+[a-z]-[0-9]+` hits and valid eval JSON (`T43-02` `743a1af`, `T43-03` `966d6d8`, `T43-04` `a7c2c7f`, `T43-07` `0523b01`).
- **Governance, docs & `AGENTS.md` sync (`SPEC-248`–`SPEC-253`)** — synchronized `9` files (`AGENTS.md`, `rules/AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/ARCHITECTURE.md`, `specs/plan.md` `Architecture Overview`, and `specs/spec-index.md` `v6.15`, `SPEC-248`–`SPEC-253` `6/6 Implemented`), audited `3` clean (`scripts/AGENTS.md`, `specs/AGENTS.md`, `docs/INSTALL.md`), with `ci-lint.sh` Pass 5 passing across `227` portable files (`42` primary + `185` support) and `ci-test.sh all` green (`T43-08` `574122d`, `T43-09` `6eb11af`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.37.0` and synchronized `metadata.version: "1.37.0"` across all 23 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T43-10`).

### Fixed
- **Resolved all 13 GitHub issues (`#124`–`#136`, `0` open, `0` `in-progress`)** — `#124` (bounded `C-20` small-edit clause parity across `rules/sdd-rules.md` and `modes/sdd-assistant.yaml`; `T43-02` `743a1af`, `T43-03` `966d6d8`), `#125` (`D-25` Step 1.5 explicit `--phase <NN>` notes for `chore/`/`docs/` branches without widening `task-review`/`task-merge` regex; `T43-02` `743a1af`, `T43-04` `a7c2c7f`, `T43-06` `918ccc9`), `#126` (22-file numeric `T<NN>-<XX>` task-ID & branch cleanup; `T43-02` `743a1af`, `T43-03` `966d6d8`, `T43-04` `a7c2c7f`, `T43-07` `0523b01`), `#127` (`--no-pr`/`--base` Inputs, Stage 5 `diff_range`, deferred merge; `T43-03` `966d6d8`), `#128` (5-row `STANDALONE OPERATIONS` table; `T43-05` `931dab0`), `#129` (Knowledge Capture owners, `D-21`, OS-aware portable `sdd-rules.md` sync; `T43-05` `931dab0`), `#130` (Release Stage 2 conditional Gate 5 `C-19` for `--strategy rebase`; `T43-05` `931dab0`), `#131` (Release optional `phase` input, active/frozen/no-`specs/` prerequisites & rotation orderings; `T43-05` `931dab0`), `#132` (Stage 3 `scope: "commit-lint"` & `blocking_issues`/`FAIL` Gate 1 block; `T43-03` `966d6d8`), `#133` (Stage 2 `run_full_suite: false` with `qa-runner-*` fallback; `T43-03` `966d6d8`), `#134` (`Abbreviated walkthroughs` banner & Examples 1/2/4 alignment; `T43-05` `931dab0`), `#135` (Bootstrap & Release Purpose wording; `T43-05` `931dab0`), and `#136` (`rules/sdd-rules.md` Pass-4-safe lookup table, boundary sentence & `###` sub-headings; `T43-02` `743a1af`).

---

## [v1.36.0] - 2026-12-29

### Added
- **Phase 42 governance baseline (`DEC-P42-01`–`DEC-P42-05`, `RSK-P42-01`–`RSK-P42-04`, `SPEC-243`–`SPEC-247`)** — recorded accepted ADRs, risks (`V-RSK-P42-01`–`V-RSK-P42-04`, `0` open `🔴` risks), and spec-index entries covering `#114`–`#120` and post-Phase-41 contract alignment (`T42-01`, `b0be49f`).
- **`clean_branches.sh` `D-22` fallback regression tests (`#117`, `SPEC-245`)** — expanded `skills/git-workflows/scripts/test_clean_branches.sh` to `14/14` assertions covering `origin/HEAD` → `trunk`, remote-only `origin/trunk`, unresolvable-base `exit 1` with `--base` hint, and `--dry-run` no-op behavior (`T42-04`, `e37fccb`).

### Changed
- **Optional `scaffold_next` & self-discovered `project context` (`#118`, `#120`, `SPEC-244`)** — added optional `scaffold_next` (boolean, default `false`, `full`/`post-merge` only, skipped with warning in `phase-branch`, no-overwrite guard, `files_written` reuse, no invented dates, `execute` omitted) to `agent_personas/sdd-snapshot-agent.md`, and marked `project context` optional/self-discovered (keeping `<VERSION>` required) in `agent_personas/release-qa-reviewer.md` (`T42-03`, `e0f538d`).
- **Dynamic `D-22` base-branch resolution across `pr-body.md` templates, `clean_branches.sh`, and `git-workflows-runner.md` (`#117`, `SPEC-245`)** — replaced `*(default: \`main\`)*` with `*(resolved per \`D-22\`)*` in both `skills/{git-workflows,gh-cli-workflows}/templates/pr-body.md`, implemented script-level `D-22` fallback in `skills/git-workflows/scripts/clean_branches.sh` (without parsing `specs/constitution.md`, preserving `set -euo pipefail` and `--dry-run`), and aligned `agent_personas/git-workflows-runner.md` (`T42-03` `e0f538d`, `T42-04` `e37fccb`).
- **Governance, docs & `AGENTS.md` sync (`SPEC-243`–`SPEC-247`)** — synchronized root/`skills/`/`agent_personas/`/`scripts/` `AGENTS.md`, `README.md`, `CONTRIBUTING.md`, `docs/ARCHITECTURE.md`, `specs/plan.md` (`Architecture Overview`), and `specs/spec-index.md` (`v6.13`, `SPEC-243`–`SPEC-247` `5/5 Implemented`), with `ci-lint.sh` Pass 5 passing across `227` portable files (`42` primary + `185` support) and `ci-test.sh all` green (`T42-06` `adc7b4c`, `T42-07` `2bfeeb2`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.36.0` and synchronized `metadata.version: "1.36.0"` across all 23 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T42-08`).

### Fixed
- **Resolved all 7 GitHub issues (`#114`–`#120`, `0` open, `0` `in-progress`)** — `#114` (removed stale `CHANGELOG.md` write references across `15` secondary-doc, template, reference, and eval files in `skills/sdd-rotate-phase/` and `skills/sdd-status/`, incl. both `evals/train.json` files, `commit-patterns.md:121`, and OS-aware read-only `troubleshooting.md` §9 while retaining the `rotation-checklist.md:181` guard; `T42-05` `54a7428`), `#115` (unified dimension 5 name to `"Architecture & Maintainability"` across `skills/task-review/{README.md,references/troubleshooting.md,evals/evals.json}`; `T42-04` `e37fccb`), `#116` (split `task-verifier` `overall_status` vs. `qa-runner-*` `blocking_issues` non-`null` / failing findings in `modes/sdd-assistant.yaml` Stage 2 and Completion Criteria with zero persona schema churn; `T42-02` `7f2f08d`), `#117` (eliminated hardcoded `default: main` in `pr-body.md` templates and `clean_branches.sh` with script-level `D-22` fallback and `git-workflows-runner.md` alignment; `T42-03` `e0f538d`, `T42-04` `e37fccb`), `#118` (`sdd-snapshot-agent.md` optional `scaffold_next` guardrails; `T42-03` `e0f538d`), `#119` (paired conditional Gate 5 `C-19` naming the personal branch for `--force-with-lease` with Gate 3 `C-17` for `--strategy rebase` in `modes/sdd-assistant.yaml` Stage 5 and Example 3; `T42-02` `7f2f08d`), and `#120` (optional/self-discovered `project context` in `release-qa-reviewer.md`; `T42-03` `e0f538d`).

---

## [v1.35.0] - 2026-12-29

### Added
- **Phase 41 governance baseline (`DEC-P41-01`–`DEC-P41-07`, `RSK-P41-01`–`RSK-P41-06`, `SPEC-233`–`SPEC-242`)** — recorded accepted ADRs, risks, and spec-index entries covering `#98`–`#110`, the GitHub Issue-to-Plan workflow, and runtime contract alignment.
- **GitHub Issue-to-Plan workflow & `gh-cli-workflows` enhancement (`SPEC-241`, `SPEC-242`)** — expanded `skills/gh-cli-workflows/` (`SKILL.md`, `references/issues.md`, portable `templates/issue-remediation-plan.md`, `README.md`, and `evals/evals.json` [+2 evals]) with OS-aware single/multi-issue reading, ambiguity classification, structured remediation plan generation, and explicit `in-progress` → close-with-SHA lifecycle guidance; extended `agent_personas/gh-workflows-runner.md` with optional `issue_numbers` and added the **GitHub Issue-to-Plan** workflow/option and triggers to `modes/sdd-assistant.yaml`.
- **Gate Pre-Approval Handoff, Runner Input Derivation & Headless Delegated Execution (`#101`, `#104`, `#108`, `SPEC-235`, `SPEC-236`)** — added single canonical DRY blocks in `modes/sdd-assistant.yaml` for Gates 1–5 exact-payload handoff (with invalidation), named runner inputs (`scope: "pre-merge"` / `"all"`, `run_full_suite: true`, JSON failure fields), and headless delegation; added compact Check-8-safe headless notes across all 10 delegated `skills/*/SKILL.md` files and uniform pre-approval bullets in parent-run skills.
- **5-input Code & Configuration Review & `D-06` concurrency guard (`#103`, `#107`, `SPEC-237`)** — extended `agent_personas/task-reviewer.md` and `skills/task-review/SKILL.md` with optional `paths` and `diff_range` (`scope.review_type: "task | phase | pr | diff | files"`, full-file and standalone no-`specs/` fallbacks), and added an OS-aware unmerged phase-branch concurrency pre-check in Task Planning with defense-in-depth `defer_root_edits` on `agent_personas/sdd-spec-author.md`.

### Changed
- **`S-20`–`S-24` conditional relocation, `Validation` block & `D-03`/`D-22` alignment (`#105`, `#109`, `SPEC-233`, `SPEC-234`)** — amended `specs/constitution.md` to `v1.26` (with `D-21` approval on `§7.6`) and updated `specs/requirements.md` and `rules/sdd-rules.md` preserving all `95` rule IDs in `- (Letter-##)` prefix format: relocated `S-20`–`S-24` under `## Skills-Repository Rules (Conditional)` (`50` always-on + `45` conditional), standardized `T-10` on `Validation block`, and aligned `D-03` to `D-22` without hardcoded `default: main`.
- **Lossless review verdicts & unified 5-dimension schema (`#102`, `SPEC-237`)** — unified all 5 dimension titles across `task-reviewer.md`, `task-review`, and `review-checklist.md`, enforced lossless verdict mapping (`"approve"` only when all 5 dimensions are `"pass"` with `blocking_findings: []`; `"comment"` never treated as approval), and kept one canonical mapping table in `skills/task-review/references/review-checklist.md` with DRY pointers.
- **All 5 `S-25` branch families & dynamic protected-branch checks (`#106`, `#110`, `SPEC-238`)** — generalized `git-workflows` Workflow 1 and `task-merge` to classify all 5 `S-25` branch families (non-task branches skip `tasks.md` while keeping commit/push/PR and review/confirmation gates; Workflow 2 remains ad-hoc no-PR), enforced `<resolved-base-branch> (D-22) ∪ {main, master, develop}` across `git-workflows`, `branching.md`, `task-merge`, `task-review`, and `git-workflows-runner.md`, and replaced stale `<base-branch>` summaries with DRY `D-22` pointers.
- **Caller-supplied `date`, single `CHANGELOG.md` writer & clean publish-only `release-publish` (`#98`, `#99`, `#100`, `SPEC-239`, `SPEC-240`)** — kept `execute` omitted on `sdd-spec-author` and `sdd-snapshot-agent` with parent-supplied `date` across spawns; removed `CHANGELOG.md` edits from `sdd-snapshot-agent`, `sdd-rotate-phase`, `sdd-status --sync`, and mode Example 5 so `release-prepare` remains sole writer; removed duplicate `VERSION`/`README.md` commits and `git commit --amend` from `release-publish/SKILL.md` in favor of OS-aware `Get-Content VERSION` / clean-tree verification and mode `release-qa-reviewer` delegation; made `README.md` `Current Version` optional in `release-prepare/SKILL.md`.
- **Task verification & implementation contract alignment (`#108`, `#109`, `SPEC-234`)** — standardized `Validation` block wording across `task-verify` and `task-implement`, aligned `agent_personas/task-verifier.md` `suggested_task_record` (dropping `"Verified "`), added DRY `D-25` Step 1.5, and qualified `task-implement` standalone usage.
- **Governance, docs & `AGENTS.md` sync (`SPEC-233`–`SPEC-242`)** — synchronized all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`v6.11`, `SPEC-233`–`SPEC-242` `10/10 Implemented`), with `ci-lint.sh` Pass 5 passing across `227` portable files (`42` primary + `185` support).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.35.0` and synchronized `metadata.version: "1.35.0"` across all 23 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh`.

### Fixed
- **Resolved all 13 GitHub issues (`#98`–`#110`)** — `#98` (caller-supplied `date` on `sdd-spec-author`/`sdd-snapshot-agent`), `#99` (strict single `CHANGELOG.md` writer), `#100` (publish-only `release-publish` with OS-aware verify & mode QA delegation), `#101` (single-prompt Gates 1–5 handoff), `#102` (lossless review verdict mapping & unified dimension names), `#103` (5-input Code & Config Review with `paths`/`diff_range`), `#104` (named runner inputs & valid scopes), `#105` (removed hardcoded `default: main`), `#106` (all 5 `S-25` branch families & dynamic protected branches), `#107` (`D-06` concurrent-phase root deferral & `defer_root_edits`), `#108` (DRY Headless Delegated Execution contract across 10 delegated skills), `#109` (`Validation` block, `task-verifier` `suggested_task_record`, `D-25` Step 1.5, conditional `S-20`–`S-24` relocation), and `#110` (DRY `D-22` summary pointers).

---

## [v1.34.0] - 2026-12-25

### Added
- **Phase 40 governance baseline (`DEC-P40-01`–`DEC-P40-06`, `RSK-P40-01`–`RSK-P40-05`, `SPEC-225`–`SPEC-232`)** — recorded accepted ADRs, risks, and spec-index entries covering `#86`–`#94`, DRY rule scoping, release portability, and single-owner stage contracts (`T40-01`, `ad4f40b`).
- **Pass 5 `rules/sdd-rules.md` guard & CI-wired branch-cleanup tests (`#91`, `#92`, `SPEC-231`)** — added `(?<!rules-sdd-assistant/)rules/sdd-rules\.md` checking (with `"source repository"` origin-note allowance) across all 3 Pass 5 asset classes (`226` files) in `scripts/ci-lint.sh`, and wired `skills/git-workflows/scripts/test_clean_branches.sh` (`10/10` assertions) into `scripts/ci-test.sh` (`T40-10`, `2e9f9d7`).
- **Optional Scripts & Consumer-Repo Fallbacks tables (`#88`, `SPEC-229`)** — added compact DRY OS-aware (Bash + PowerShell) fallback matrices in `skills/release-prepare/SKILL.md` and `skills/release-publish/SKILL.md` so consumer repositories without optional helper scripts complete releases cleanly (`T40-08`, `46acf21`).

### Changed
- **18-rule conditional relocation, `S-15` aggregator exception & canonical 5-step `D-22` (`#89`, `#91`, `SPEC-225`, `SPEC-226`)** — amended `specs/constitution.md` to `v1.25` (with `D-21` approval on `§7.6`) and updated `rules/sdd-rules.md` preserving all `95` rule IDs in `- (Letter-##)` prefix format: relocated all 18 source-repository rules under `## Skills-Repository Rules (Conditional)` (`55` always-on + `40` conditional), documented the `set -uo pipefail` aggregator exception plus PowerShell strict mode in `S-15`, and defined one canonical 5-step `<base-branch>` resolution ladder in `D-22` (explicit → PR `baseRefName` → constitution → `symbolic-ref`/defaults → halt/ask or block) with DRY pointers across `task-reviewer`, `release-preflight-checker`, `git-workflows`, `task-review`, and `task-merge` (`T40-02` `e2040a9`, `T40-03` `e33e2b2`, `T40-06` `2ed55f5`, `T40-07` `e8e8f3e`).
- **Allow-listed read-only `execute` on `sdd-spec-validator` (`#90`, `SPEC-227`)** — granted `execute` to `agent_personas/sdd-spec-validator.md` restricted to an explicit OS-aware read-only allow-list (Unix + PowerShell, with edits and mutating git commands forbidden), simplified all 6 `sdd-spec-validator` spawn blocks in `modes/sdd-assistant.yaml` (keeping `line_counts` optional), and added a no-`--sync` note in `skills/sdd-status/SKILL.md` (`T40-04` `f3edfac`, `T40-05` `41d6772`, `T40-09` `af1f5b0`).
- **Single-owner Stage 1 `CHANGELOG.md` & Stage 3 task `[x]` contracts (`#87`, `#93`, `SPEC-228`, `SPEC-230`)** — made Stage 1 (`release-prepare`) the sole `CHANGELOG.md` owner, converted `release-publish/SKILL.md` Steps A4 & B8 to post-publish verification and OS-aware artifact cleanup only (replacing duplicated changelog format prose with a DRY pointer), made `scripts/cleanup.sh` idempotent, and established the parent orchestrator in Stage 3 as sole owner of `[x]` + dated `**Task record:**` sync (explicit `C-20` exception on `sdd-tasks`, `task-implementer` leaving `update_task_checkbox` unset in Stage 1, `git-workflows` confirming `[x]`) (`T40-04` `f3edfac`, `T40-06` `2ed55f5`, `T40-07` `e8e8f3e`, `T40-08` `46acf21`, `T40-09` `af1f5b0`).
- **Repo-agnostic release formatting & dual-file `release-changelog-validator` (`#88`, `SPEC-229`)** — generalized `skills/release-prepare/references/changelog-format.md` to preserve each target project's `# Changelog` header, updated `agent_personas/release-changelog-validator.md` to validate both `RELEASE_NOTES.md` and `CHANGELOG.md` without the `"training knowledge"` fallback (using dual-OS path resolution + explicit inline checklist rules), and updated `release-publish/SKILL.md` `metadata.short_description` (`T40-05` `41d6772`, `T40-08` `46acf21`).
- **`S-25` branch-prefix scoping & strict-mode utility scripts (`#91`, `#94`, `SPEC-226`, `SPEC-232`)** — kept `S-25` minimal and added a `Scope` column (`SDD Pipeline (S-25)` vs. `Ad-hoc / Non-Pipeline`) plus `release/v<X.Y.Z>` and `chore/phase-<NN>-closeout` to `skills/git-workflows/references/branching.md`; upgraded `skills/git-workflows/scripts/{clean_branches,setup_hooks,validate_commit}.sh` to `set -euo pipefail` (`T40-07` `e8e8f3e`, `T40-09` `af1f5b0`).
- **Governance, docs & `AGENTS.md` sync (`SPEC-225`–`SPEC-232`)** — synchronized all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/requirements.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-225`–`SPEC-232` promoted to `Implemented`) (`T40-02` `e2040a9`, `T40-11` `79530bc`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.34.0` and synchronized `metadata.version: "1.34.0"` across all 23 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T40-13`).

### Fixed
- **Resolved all 9 GitHub issues (`#86`–`#94`, `0` open, `0` `in-progress`, citing resolving commit SHAs)** — `#86` (canonical Gate 5/`C-02` section in `task-merge/references/merge-strategies.md` removing the `--force` loophole + uniform guards and Evals 1 & 7), `#87` (Stage 1 single-owner `CHANGELOG.md` & idempotent `scripts/cleanup.sh`), `#88` (repo-agnostic release skills, `S-04` quoted three-part semver fix in `release-prepare/SKILL.md`, and dual-file `release-changelog-validator` without `"training knowledge"` fallback), `#89` (canonical 5-step `D-22` `<base-branch>` resolution & DRY pointers), `#90` (allow-listed OS-aware read-only `execute` on `sdd-spec-validator`), `#91` (18-rule conditional relocation, `S-15` aggregator exception, `set -euo pipefail` + `bad substitution` fix in `clean_branches.sh`, and CI-wired `test_clean_branches.sh`), `#92` (all 4 `rules/sdd-rules.md` paths → `.bob/rules-sdd-assistant/sdd-rules.md` + Pass 5 guard), `#93` (single-owner Stage 3 `[x]` + `**Task record:**` sync), and `#94` (`S-25` `Scope` column & prefix alignment in `branching.md`) (`T40-02` `e2040a9`, `T40-03` `e33e2b2`, `T40-04` `f3edfac`, `T40-05` `41d6772`, `T40-06` `2ed55f5`, `T40-07` `e8e8f3e`, `T40-08` `46acf21`, `T40-09` `af1f5b0`, `T40-10` `2e9f9d7`, `T40-12` `35f4254`).

---

## [v1.33.0] - 2026-12-25

### Added
- **Phase 39 governance baseline (`DEC-P39-01`–`DEC-P39-06`, `RSK-P39-01`–`RSK-P39-05`, `SPEC-217`–`SPEC-224`)** — recorded accepted ADRs, risks, and spec-index entries covering `#74`–`#82`, OS-aware command parity, and extended portability enforcement (`T39-01`, `5c43cdc`).
- **DRY Windows/PowerShell OS-awareness across all 4 runtime asset classes (`SPEC-222`, `DEC-P39-04`)** — paired Linux/macOS commands and `~/.bob/` paths with Windows/PowerShell equivalents (`Get-Date -Format yyyy-MM-dd`, `Measure-Object -Line`, `Select-String`, `Get-Content`, `py -3`/`python`, `New-TemporaryFile`/`Remove-Item`, Git Bash / `pwsh`, `$HOME\.bob\...`) across `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, `agent_personas/*.md`, and all 16 Unix-command `skills/*/SKILL.md` files (plus `task-{implement,merge,verify}/SKILL.md`), keeping every `SKILL.md <= 500` lines (`S-23`) (`T39-03` `43d599e`, `T39-05` `4c51742`, `T39-06` `25e9141`, `T39-07` `eef995c`, `T39-09` `e5d085f`).
- **Workspace installer global fallback rules & isolation tests (`#75`, `SPEC-218`, `DEC-P39-01`)** — updated `install.sh` (`--workspace`/`-w`) and `install.ps1` (`-Workspace`) to also populate `~/.bob/rules-sdd-assistant/sdd-rules.md` (`$HOME\.bob\rules-sdd-assistant\sdd-rules.md`) as global fallback unless `RULES_DIR` overrides it, while `--workspace --uninstall`/`-Workspace -Uninstall` preserves the shared global copy; added regression coverage in `scripts/tests/test_install_uninstall.sh` (`74/74` assertions) (`T39-04`, `08089ac`).
- **CI-wired dual-validator commit tests (`#80`, `SPEC-221`)** — expanded `skills/git-workflows/scripts/test_validate_commit.sh` (`24/24` assertions across both `validate_commit.sh` and `validate_commit.py`, covering extended allowed types and rejected types) and wired it plus `skills/git-workflows/scripts/*.sh` syntax checks into `scripts/ci-test.sh` (`T39-08` `c738de8`, `T39-10` `1e2820c`).

### Changed
- **`C-02` `--force-with-lease`, 11-type `S-26` & always-on `D-08` (`#77`, `#80`, `#81`, `SPEC-219`, `SPEC-220`, `SPEC-221`, `DEC-P39-01`, `DEC-P39-02`)** — amended `specs/constitution.md` to v1.24 (recording `D-21` approval for §7.7) and updated `rules/sdd-rules.md` preserving all `95` rule IDs in `- (Letter-##)` prefix format: permitted `--force-with-lease` on personal task/phase branches only after explicit Gate 5 (`C-19`) approval (never on `<base-branch>`), extended `S-26` to all 11 standard Conventional Commits types (`feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`), defined a single canonical Skills-Repository trigger excluding `.bob/`/`~/.bob/`/`$HOME\.bob\`, moved `D-08` next to `D-09` in always-on rules, and hardened `T-05`/`T-06` with `-not -path './.bob/*'` (`T39-02` `20c1c54`, `T39-03` `43d599e`).
- **Portable mode updates & caller-supplied `line_counts` (`#74`, `#75`, `#77`, `#79`, `#81`, `SPEC-217`, `SPEC-220`, `DEC-P39-02`)** — added a concise, repo-agnostic delegation-precedence sentence to `modes/sdd-assistant.yaml` `description:`, dual-OS global fallback paths, `C-02` alignment, source-repo trigger pointers, and caller-supplied `line_counts` handoff at all 6 `full`/`phase-only` `sdd-spec-validator` spawns (keeping `agent_personas/sdd-spec-validator.md` strictly `[read, skill]`) (`T39-05` `4c51742`, `T39-06` `25e9141`).
- **Unified QA runner script discovery (`#78`, `SPEC-220`, `DEC-P39-03`)** — standardized all 5 `agent_personas/qa-runner-{bash,go,python,rust,powershell}.md` personas on an identical `use_skill("qa-<lang>")` → `.bob/skills/...` → `~/.bob/skills/...` (`$HOME\.bob\skills\...`) → `skills/...` → `scripts/...` search order with Windows/PowerShell execution instructions (`T39-06`, `25e9141`).
- **Extended `scripts/ci-lint.sh` Pass 5 portability scan (`#76`, `#82`, `SPEC-223`, `DEC-P39-03`)** — expanded Pass 5 with 3-class scoping across `226` files (`42` primary runtime + `184` installed skill support files: `README.md`, `references/*.md`, `templates/*.md`, `evals/*.json`), blocking `"Phase 32+"`, `specs/root-files-conventions.md`, unguarded `agent_personas/`, and unguarded `this repository('s)? root` while allowing explicitly guarded source-repository origin notes and the `sdd-governance` `DEC-0*` exemption (`T39-10`, `1e2820c`).
- **Governance, docs & `AGENTS.md` sync (`SPEC-217`–`SPEC-224`)** — synchronized all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/requirements.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-217`–`SPEC-224` promoted to `Implemented`) (`T39-02` `20c1c54`, `T39-11` `020110e`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.33.0` and synchronized `metadata.version: "1.33.0"` across all 23 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T39-13`).

### Fixed
- **Resolved all 9 GitHub issues (`#74`–`#82`, `0` open, `0` `in-progress`, citing resolving commit SHAs)** — including removal of all `"Phase 32+"` wording across 13+ skill files and the `§2.6` leak in `skills/sdd-rotate-phase/templates/plan-snapshot.md` (`#76`), `--force-with-lease` alignment in `skills/task-merge/SKILL.md` and `skills/git-workflows/references/pull-requests.md` (`#77`), and `.bob/agents/` runtime references plus explicit source-repository labels across READMEs and references (`#82`) (`T39-05` `4c51742`, `T39-06` `25e9141`, `T39-07` `eef995c`, `T39-08` `c738de8`, `T39-09` `e5d085f`, `T39-12` `7b3a05d`).

---

## [v1.32.0] - 2026-12-25

### Added
- **Phase 38 governance baseline (`DEC-P38-01`–`DEC-P38-06`, `RSK-P38-01`–`RSK-P38-05`, `SPEC-210`–`SPEC-216`)** — recorded accepted ADRs (including the `#55` residual external Bob platform-prompt ADR stored strictly in `specs/decisions.md`), risks, and spec-index entries (`T38-01`, `854cb9b`).
- **Post-install portability invariant & `ci-lint.sh` Pass 5 (`DEC-P38-05`, `SPEC-215`)** — codified the portability invariant across all 4 installed runtime asset classes (`modes/`, `rules/`, `agent_personas/`, `skills/`) prohibiting repo-only references (`specs/root-files-conventions.md`, `phase-file-examples/`, `DEC-P*`, `specs/constitution.md §*`, bare `§2.6`/`§7.5`/`§7.6`, plus non-skill `docs/INSTALL.md`/`scripts/release.sh`), and added automated Pass 5 scanning across all `42` runtime assets in `scripts/ci-lint.sh` (`T38-02` `e936b8a`, `T38-09` `b78e72f`).
- **Canonical non-task branches & Shared Stage 0 (`#59`, `#60`, `#61`, `SPEC-212`, `DEC-P38-03`)** — extended `S-25` (referenced by `D-23`) in `rules/sdd-rules.md` with `docs/<slug>`, `chore/phase-<NN>-closeout`, and `release/v<X.Y.Z>`, and added a compact `Shared Stage 0 (Branch & Landing Policy — C-01, S-25, D-23)` block with 1-line landing pointers across Knowledge Capture and Workflows 1, 2, and 5 in `modes/sdd-assistant.yaml` (`T38-03` `6e68172`, `T38-06` `5901ffd`).
- **Optional `commit_message` input for `git-workflows-runner` (`#67`, `SPEC-213`)** — added optional `commit_message` input to `agent_personas/git-workflows-runner.md` to validate the proposed commit message prior to Gate 1 (falling back to `git log -1` only when omitted) (`T38-07`, `03cca35`).

### Changed
- **DRY mode consolidation & 3-tier + meta `AVAILABLE SKILLS` (`#55`, `#56`, `#57`, `#58`, `#65`, `#66`, `#70`, `SPEC-210`, `SPEC-211`, `DEC-P38-01`, `DEC-P38-02`)** — consolidated `modes/sdd-assistant.yaml` into single canonical `SUBAGENT DELEGATION — MANDATORY (C-20)` and `NORMATIVE RULES — MANDATORY LOADING (C-00)` blocks in `roleDefinition` (context-injection guard skipping redundant `read_file`, workspace-first → global fallback, public GitHub URL + install commands) with short pointers elsewhere, added a 2-line `C-20` fallback header and inline execution-tier tags for all 23 skills (`[parent]`, `[dual: <persona> / parent]`, `[delegated: <persona>]`, `[task-implementer / ad-hoc parent]`), switched `modes/sdd-assistant.yaml` and 8 affected skills to count-free `deterministic phase resolution (D-25)`, and replaced the duplicated Missing-`specs/` block in `modes/sdd-assistant.yaml` with a 1-line `D-25 Step 4` pointer (`T38-04` `856e7c9`, `T38-08` `13c6093`).
- **4-state `D-25` Step 4 & `chore/phase-<NN>-closeout` (`#58`, `#59`, `SPEC-210`, `SPEC-212`)** — defined the single canonical 4-state Missing-`specs/` precondition (uninitialized, constitution-only, phase-only, both present) retaining the 4 standalone/read-only exceptions in `rules/sdd-rules.md` (`T38-03`, `6e68172`), and standardized `--stage post-merge` closeout on `chore/phase-<NN>-closeout` cut from `<base-branch>` (landing via Gates 1/5/2/3, or direct push only with explicit `C-01` approval) across `modes/sdd-assistant.yaml`, `agent_personas/sdd-snapshot-agent.md`, and `skills/sdd-rotate-phase/SKILL.md` (`T38-06` `5901ffd`, `T38-07` `03cca35`, `T38-08` `13c6093`).
- **Task Execution gate ordering & repo-agnostic Two-Phase Release Pipeline (`#61`, `#62`, `#69`, `SPEC-212`, `SPEC-213`, `DEC-P38-03`)** — reordered Task Execution Workflow 3 Stages 3–4 and Example 3 to run `git-workflows-runner` (with `commit_message`) before Gate 1, enforce Gate 1 (`C-15`) → Gate 5 (`C-19`) → conditional `gh-workflows-runner` + Gate 2 (`C-16`, omitted when `--no-pr`), and re-open gates on post-gate failure (`T38-05`, `d730899`). Reordered Workflow 4 and Example 4 into a repo-agnostic 5-stage Two-Phase Release Pipeline (baseline preflight on `<base-branch>` → `release/v<X.Y.Z>` prep → land prep PR → final preflight + Gate 4 & Gate 5 → publish & QA) (`T38-06`, `5901ffd`), and updated `agent_personas/release-preflight-checker.md` to tolerate untracked `release-notes/RELEASE_NOTES.md` (`T38-07`, `03cca35`).
- **Universal `D-24` line-count ceiling & extended `ci-lint.sh` Pass 3 (`#63`, `SPEC-214`, `DEC-P38-04`)** — dropped hardcoded `Phase 32+` wording from `D-24` and reusable `skills/sdd-*/SKILL.md` so `wc -l <= 1000` applies universally to all active/new `specs/phases/phase-<NN>/{plan,tasks}.md` files (pre-existing `Status: 🔒 Frozen` phases exempt per maintainer Option 1), and extended `scripts/ci-lint.sh` Pass 3 to check `NN >= 32` and any non-`🔒 Frozen` phase spec (`T38-03` `6e68172`, `T38-08` `13c6093`, `T38-09` `b78e72f`).
- **Governance, docs & `AGENTS.md` sync (`SPEC-210`–`SPEC-216`)** — amended `specs/constitution.md` to v1.23 and updated `specs/requirements.md` (`T38-02`, `e936b8a`); synchronized all 6 `AGENTS.md` files (removing stale `phase-file-examples/` from `specs/AGENTS.md`), `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-210`–`SPEC-216` promoted to `Implemented`) (`T38-10`, `00d6747`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.32.0` and synchronized `metadata.version: "1.32.0"` across all 23 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T38-12`).

### Fixed
- **Resolved all 16 GitHub issues (`#55`–`#70`, `0` open, `0` `in-progress`, citing resolving commit SHAs)** — including `C-14` tool update removing non-existent `create_pull_request` across `rules/sdd-rules.md`, `modes/sdd-assistant.yaml`, and `skills/git-workflows/SKILL.md` (`#64`), and stale path fixes in `agent_personas/task-implementer.md` (`.bob/rules-sdd-assistant/sdd-rules.md`, `qa-go`/`qa-python`/`qa-rust`/`qa-bash`/`qa-powershell`, `.bob/agents/`, `D-08`/`D-09`, `#68`) (`T38-03` `6e68172`, `T38-04` `856e7c9`, `T38-07` `03cca35`, `T38-08` `13c6093`).
- **Post-install dead references removed across all 4 asset classes** — removed repo-only `specs/constitution.md §*`, `§2.6`/`§7.5`/`§7.6`, `DEC-P*`/`DEC-021`, `phase-file-examples/`, and `specs/root-files-conventions.md` citations from `modes/sdd-assistant.yaml`, `rules/sdd-rules.md`, `agent_personas/*.md`, and `skills/*/SKILL.md` (`T38-03` `6e68172`, `T38-04` `856e7c9`, `T38-07` `03cca35`, `T38-08` `13c6093`).

---

## [v1.31.0] - 2026-12-25

### Added
- **Surgical installer uninstall (`SPEC-208`, `SPEC-209`, `DEC-P37-05`)** — added `-u` / `--uninstall` in `install.sh` (`T37-08`, `469c56c`) and `[Alias("u")] [switch] $Uninstall` in `install.ps1` (`T37-09`, `1ed5fd6`) to cleanly and idempotently remove only `sdd-assistant-agent`-owned assets (23 bundled skills, 17 bundled personas, `rules-sdd-assistant/sdd-rules.md` plus empty dir cleanup, and only the `slug: sdd-assistant` entry in `custom_modes.yaml` with timestamped backup and YAML validation). Supports global and `--workspace`/`-w` (`-Workspace`) scopes, `--dry-run` (`-DryRun`), `--clean` (`-Clean`), env-var overrides, and offline/piped execution via embedded canonical asset lists.
- **Automated uninstall integration tests (`SPEC-209`)** — added `scripts/tests/test_install_uninstall.sh` (`54` assertions covering global, workspace, `--dry-run`, preservation of unrelated user assets, idempotency, and offline/piped runs), wired into `scripts/ci-test.sh` (`T37-10`, `7b59341`).
- **Phase 37 governance baseline (`DEC-P37-01`–`DEC-P37-06`, `RSK-P37-01`–`RSK-P37-05`, `SPEC-203`–`SPEC-209`)** — recorded Phase 37 ADRs, risks, and spec-index entries covering built-in `explore`/`general` subagents, canonical release notes path, conditional `Skills-Repository Rules` section, 3-step `<base-branch>` resolution, `D-25` Step 4 missing-`specs/` fallback, surgical uninstall, and `MINOR` release `v1.31.0` (`T37-01`, `c7a3e3d`).

### Changed
- **Built-in `explore` & `general` subagents and Check 4 allow-list (`#38`, `#39`, `SPEC-203`, `DEC-P37-01`)** — added IBM Bob built-in agents `explore` and `general` to `modes/sdd-assistant.yaml` `allowedSubagents:` (`19` total = `17` custom personas + `2` built-ins), allow-listed both built-ins in `scripts/ci-validate-personas.sh` Check 4 while keeping strict parity for custom personas, rewrote named workflow `spawn_subagent` calls and `C-20`/`T-07` to pass `name: "<persona>"`, and stated explicit delegation precedence overriding the generic "do it yourself" default (`T37-03`, `e3b8bdf`).
- **Conditional 5th `Skills-Repository Rules` section (`#45`, `#46`, `#48`, `#50`, `SPEC-206`, `SPEC-207`, `DEC-P37-03`, `DEC-P37-04`)** — reorganized `rules/sdd-rules.md` into 4 general SDD sections plus a conditional 5th `## Skills-Repository Rules` section (active only when `SKILL.md` files exist per `D-22`), preserving all `95` unchanged rule IDs in canonical `- (Letter-##)` prefix format and removing/generalizing undefined local references (`§3.1`, `Gate V-03`, `Workstream A/B`). Updated `D-09` installed paths (`#42`), amended `D-15` to require `none (<reason>)` when no commit SHA or PR URL exists (`#48`), defined canonical 3-step `<base-branch>` resolution in `D-22` (`#46`), and added Step 4 missing-`specs/` fallback to `D-25` with 4 standalone/read-only exceptions (`#50`) (`T37-07`, `0bc910c`).
- **Mode clarity, workflow-scope precedence & release alignment (`#41`, `#42`, `#43`, `#44`, `#46`, `#47`, `#49`, `#50`, `SPEC-205`, `SPEC-206`, `DEC-P37-02`)** — centralized canonical workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` lookup with global fallback and stop-and-install error (`#41`), replaced bare `rules/sdd-rules.md` / `agent_personas/` runtime references with installed `.bob/` paths (`#42`), standardized on `release-notes/RELEASE_NOTES.md` (`#43`), aligned `release-prepare` invocations with `SKILL.md` (`#44`), generalized Release Pipeline prerequisites to `<base-branch> (default: main)` (`#46`), named the 8 spec-authoring skills and grouped `AVAILABLE SKILLS` without hard-coded `(23)` (`#47`), added workflow-scope precedence with up-front stage announcement and optional/user-gated stage labels (`#49`), and added the missing-`specs/` precondition and standalone exceptions (`#50`) (`T37-05`, `5d0133e`).
- **Skill & persona path / base-branch updates (`#42`, `#46`, `SPEC-205`, `SPEC-206`)** — updated `skills/task-review/` and `agent_personas/task-reviewer.md` to reference installed `.bob/` rule paths (`#42`), and added optional `base_branch` input to `agent_personas/release-preflight-checker.md` (`#46`) (`T37-06`, `c0e1684`).
- **Governance, docs & `AGENTS.md` sync (`SPEC-203`–`SPEC-209`)** — amended `specs/constitution.md` to v1.22 and updated `specs/requirements.md` (`T37-02`, `f62d087`); synchronized all 6 `AGENTS.md` files, `README.md`, `CONTRIBUTING.md`, `docs/{INSTALL,ARCHITECTURE}.md`, `specs/plan.md`, and `specs/spec-index.md` (`SPEC-203`–`SPEC-209` → `Implemented`) (`T37-11`, `45e660e`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.31.0` and synchronized `metadata.version: "1.31.0"` across all 23 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T37-13`).

### Fixed
- **Resolved GitHub issues `#38`–`#50` (`13/13` closed with resolving commit SHAs)** — including `use_skill` tool-contract fix (`#40`, `SPEC-204`) replacing invalid `skill:`/`input:` object calls in `modes/sdd-assistant.yaml` with `skill_name: "<skill>"` and conversational prose parameters (`T37-04`, `43c4177`).
- **Post-clean empty directory removal in installers** — fixed empty `rules-sdd-assistant/` / legacy directory removal after `--clean` / `-Clean` paired with uninstall in `install.sh` and `install.ps1` (`T37-10`, `7b59341`).

---

## [v1.30.0] - 2026-12-24

### Added
- **`specs/decisions.md` (`DEC-P36-01`–`DEC-P36-06`)** — accepted ADRs covering workspace-scoped installation (`DEC-P36-01`), repository-wide Apache License 2.0 unification (`DEC-P36-02`), renaming and enhancing `skills/github-cli/` → `skills/gh-cli-workflows/` (`DEC-P36-03`), rebranding `SDD Workflower` → `SDD Assistant` (`DEC-P36-04`), propagating `--dry-run` in `scripts/release.sh` `run_sync` (`DEC-P36-05`), and publishing `MINOR` release `v1.30.0` (`DEC-P36-06`) (`T36-01`).
- **Workspace-scoped installation (`SPEC-195`)** — added `--workspace <path>` / `-w <path>` in `install.sh` and `-Workspace <path>` in `install.ps1` targeting `<ws>/.bob/{custom_modes.yaml,skills,agents,rules-sdd-assistant}` with mode-scoped rules (avoiding workspace-wide `.bob/rules/` leakage), workspace-first rule/agent resolution, explicit env-var override preservation (`SKILLS_DIR`, `AGENTS_DIR`, `RULES_DIR`, `MODES_DIR`), skipped `~/.bob` warnings in workspace mode, and workspace trust / `.gitignore` backup hygiene guidance (`T36-09`, `T36-10`).
- **Canonical root Apache License 2.0 (`SPEC-197`)** — added canonical Apache License 2.0 full text at repository root `LICENSE` (and a `## License` section in `README.md`), retaining `skills/skill-creator/LICENSE.txt` solely for Apache 2.0 §4(a) standalone packaging (`T36-02`, `T36-11`).
- **Enhanced `skills/gh-cli-workflows/` tooling (`SPEC-199`)** — brought `gh-cli-workflows` to structural and tooling parity with `skills/git-workflows/` by adding `references/releases.md` and `## Contents` TOCs across `references/`, 5 `templates/` (`pr-body.md`, `pr-review-comment.md`, `issue-bug.md`, `issue-feature.md`, `release-notes.md`), 4 `scripts/` (`check_gh_auth.sh`, `pr_status_summary.sh`, `test_gh_scripts.sh` with 13 offline unit tests wired into `scripts/ci-test.sh`, and `validate_skill.py`), `evals/{evals,train}.json`, and `eval-viewer/{generate_review.py,viewer.html}` (`T36-05`, `T36-08`).

### Changed
- **Upgrade & Migration (`--clean` / `-Clean`, `SPEC-196`) — upgrading from `v1.29.0`:** the repository has been renamed from `jflopez08/sdd-workflower-agent` to **`jflopez08/sdd-assistant-agent`**. Update any local git remotes or install URLs, then re-run the installer with `--clean` (macOS/Linux) or `-Clean` (Windows) to automatically remove legacy `github-cli`, `rules-sdd-workflower/`, and `sdd-workflower` mode entries:
  - Global (macOS/Linux): `bash install.sh --clean`
  - Workspace (macOS/Linux): `bash install.sh --workspace <path> --clean`
  - Global (Windows PowerShell): `.\install.ps1 -Clean`
  - Workspace (Windows PowerShell): `.\install.ps1 -Workspace <path> -Clean`
  - Removed legacy artifacts: `<bob-dir>/skills/github-cli/` (replaced by `gh-cli-workflows/`), `<bob-dir>/rules-sdd-workflower/` (replaced by `rules-sdd-assistant/`), and the legacy `slug: sdd-workflower` entry in `custom_modes.yaml` (replaced by `slug: sdd-assistant`).
- **`skills/github-cli/` → `skills/gh-cli-workflows/` rename & refactor (`SPEC-198`)** — renamed the skill directory and refactored `SKILL.md` (`343` lines, subagent-free, 4 structured workflows) and `README.md` (`127` lines) following `skills/git-workflows/`; migrated `agent_personas/gh-workflows-runner.md` (`use_skill("gh-cli-workflows")`, fixing `reference/` → `references/`) and 20 active `skills/` files with zero remaining `github-cli` hits (`T36-04`, `T36-06`).
- **`SDD Workflower` → `SDD Assistant` rebrand (`SPEC-200`)** — rebranded repository identity to **`SDD Assistant`** (`jflopez08/sdd-assistant-agent`), renamed `modes/sdd-workflower.yaml` → `modes/sdd-assistant.yaml` (`slug: sdd-assistant`, `name: 🌱 SDD Assistant`, workspace-first `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback `~/.bob/rules-sdd-assistant/sdd-rules.md`, `17/17` `allowedSubagents:` parity), rebranded `rules/sdd-rules.md` header/intro (`95` rules intact), updated `install.sh`/`install.ps1` defaults and `--clean`/`-Clean` migration (`SPEC-196`), and migrated `scripts/` (incl. `ci-validate-personas.sh` Check 4), `.github/workflows/{skill-lint,agent-persona-lint}.yml`, `templates/modes/mode-template.yaml.doc.md`, and active `skills/` references. Frozen historical phase snapshots (`phase-01`–`phase-35`) remain untouched (`T36-07`–`T36-10`).
- **Governance, docs & `AGENTS.md` sync (`SPEC-202`)** — amended `specs/constitution.md` to v1.21; synchronized `specs/requirements.md`, `specs/plan.md`, `specs/spec-index.md` (`SPEC-195`–`SPEC-202` → `Implemented`; `SPEC-022` → `gh-cli-workflows`), `specs/risk-register.md` (`RSK-P36-01`–`RSK-P36-06` mitigated), all 6 `AGENTS.md` files, `docs/{INSTALL,ARCHITECTURE}.md`, `README.md`, and `CONTRIBUTING.md` (`T36-03`, `T36-11`, `T36-13`).
- **`VERSION` & `skills/*/SKILL.md` (`SPEC-202`)** — bumped `VERSION` to `1.30.0` and synchronized `metadata.version: "1.30.0"` across all 23 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T36-14`).

### Removed
- **Duplicate license file (`SPEC-197`)** — removed `skills/subagent-creator/LICENSE.txt` (superseded by canonical root `LICENSE`; `skills/skill-creator/LICENSE.txt` retained for Apache 2.0 §4(a) standalone packaging) (`T36-02`).

### Fixed
- **`scripts/release.sh` `run_sync --dry-run` propagation (`SPEC-201`)** — fixed `run_sync` to pass `--dry-run` to `scripts/sync-skill-versions.sh` when `DRY_RUN=true`, preventing unintended dry-run mutations (Phase 35 Carryover #1) (`T36-08`).

---

## [v1.29.0] - 2026-12-24

### Added
- **`specs/decisions.md` (`DEC-P35-01`–`DEC-P35-06`)** — accepted ADRs splitting `task-merge` into read-only `task-review` and merge-only `task-merge` with lightweight pre-merge guardrails (`DEC-P35-01`), adding `skills/qa-bash/` and `skills/qa-powershell/` following `qa-{go,python,rust}` conventions (`DEC-P35-02`), adding read-only `qa-runner-bash.md` and `qa-runner-powershell.md` personas (`DEC-P35-03`), aligning default host/repo to `github.com/jflopez08/sdd-workflower-agent` with `scripts/release.sh --dry-run` (`DEC-P35-04`), promoting rules prefix, mode `allowedSubagents:` parity, and `install.ps1` `pwsh` AST checks into CI (`DEC-P35-05`), and publishing `MINOR` release `v1.29.0` (`DEC-P35-06`) (`T35-01`).
- **Read-only `skills/task-review/` (`SPEC-188`)** — extracted the 5-dimension PR/diff review, deterministic base-branch and Step 1.5 phase inference, phase-PR completion gate audit (`tasks.md`, `validation.md`, zero frozen-phase mutations), and structured verdict (`APPROVED` / `NEEDS CHANGES` / `BLOCKED`) into a standalone subagent-free skill (with migrated `references/review-checklist.md` and `templates/review-report.md`), paired 1:1 with `agent_personas/task-reviewer.md` (`T35-03`).
- **Bash & PowerShell QA skills (`SPEC-190`, `SPEC-191`)** — added `skills/qa-bash/` (`bash -n`, `shellcheck`, `shfmt`, `bats-core`) and `skills/qa-powershell/` (PowerShell AST parser, `PSScriptAnalyzer`, `Pester` v5, `pwsh` / Windows PowerShell 5.1+) mirroring `qa-{go,python,rust}` with `references/`, `templates/`, `scripts/{run_checks.sh,bootstrap_qa.sh,validate_skill.py}`, `evals/`, and graceful missing-tool reporting (`T35-05`, `T35-06`).
- **Companion Bash & PowerShell QA personas (`SPEC-190`, `SPEC-191`)** — added strictly read-only `agent_personas/qa-runner-bash.md` and `agent_personas/qa-runner-powershell.md` (`groups: read, execute, skill`) leveraging `qa-bash` and `qa-powershell` with structured JSON `## Output Constraints` (net bundle: **23 skills**, **17 agent personas**, **1 rule file** / **95 rules**) (`T35-07`, `T35-08`).
- **Promoted CI parity gates (`SPEC-193`)** — added Pass 4 canonical `- (Letter-##)` prefix & zero-trailing-suffix rules check in `scripts/ci-lint.sh`, Check 4 `modes/sdd-workflower.yaml` `allowedSubagents:` + `customInstructions` parity gate in `scripts/ci-validate-personas.sh`, `install.sh` syntax check plus conditional `pwsh` AST syntax check on `install.ps1` in `scripts/ci-test.sh`, unconditional `pwsh` AST syntax check in `.github/workflows/skill-lint.yml`, and expanded `paths:` triggers across `.github/workflows/skill-lint.yml` (`rules/**`, `modes/sdd-workflower.yaml`, `install.sh`, `install.ps1`) and `.github/workflows/agent-persona-lint.yml` (`modes/sdd-workflower.yaml`) (`T35-11`).
- **`scripts/release.sh` CLI flags (`SPEC-192`)** — added `--dry-run` (retaining `DRY_RUN=true` backward compatibility) and `-h`/`--help` usage flags with order-independent argument parsing (`T35-09`).

### Changed
- **Merge-only `skills/task-merge/` (`SPEC-189`)** — refactored `skills/task-merge/` to merge-only PR integration (`--strategy rebase|squash|merge`, `--base <branch>`, push, `gh pr merge --delete-branch`, local cleanup) without duplicating the 5-dimension diff review; added lightweight pre-merge guardrails (review-status prompt recommending `task-review`, `BLOCKED` verdict halt, and phase-PR `tasks.md`/`validation.md` gate check) (`T35-04`).
- **Aligned `agent_personas/task-reviewer.md` (`SPEC-188`)** — re-pointed the strictly read-only PR reviewer persona to `use_skill("task-review")` for clean 1:1 pairing (`T35-03`).
- **Public GitHub default alignment (`SPEC-192`)** — updated default remote host/repo across `scripts/release.sh` (`GH_HOST=github.com`), `install.sh`, `install.ps1`, `docs/INSTALL.md`, and `README.md` to `https://github.com/jflopez08/sdd-workflower-agent` with optional `GH_TOKEN` guidance while retaining `GH_HOST`, `REPO`, and `GH_TOKEN` overrides for GitHub Enterprise and private forks (`T35-09`, `T35-12`).
- **`modes/sdd-workflower.yaml` (`SPEC-194`)** — updated for **23 skills**, **17/17** `allowedSubagents:` parity, Bash/PowerShell QA runner wiring (`qa-bash`, `qa-powershell`, `qa-runner-bash`, `qa-runner-powershell`), and Stage 5 `task-review` → gate `C-17` → `task-merge` separation (`T35-10`).
- **Governance, docs & `AGENTS.md` sync (`SPEC-193`, `SPEC-194`)** — amended `specs/constitution.md` to v1.20 (23 skills, 17 personas, CI parity gates); synchronized `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `README.md`, `docs/INSTALL.md`, `docs/ARCHITECTURE.md`, `specs/spec-index.md` (`SPEC-188`–`SPEC-194` promoted to `Implemented`; `SPEC-022` updated to 23 managed skills), and `specs/risk-register.md` (`RSK-P35-01`–`RSK-P35-06` mitigated) (`T35-02`, `T35-12`, `T35-14`).
- **`VERSION` & `skills/*/SKILL.md` (`SPEC-194`)** — bumped `VERSION` to `1.29.0` and synchronized `metadata.version: "1.29.0"` across all 23 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T35-15`).

### Removed
- **Duplicated review assets in `skills/task-merge/` (`SPEC-188`, `SPEC-189`)** — removed `skills/task-merge/references/review-checklist.md` and `skills/task-merge/templates/review-report.md` (migrated to `skills/task-review/`) (`T35-03`, `T35-04`).

---

## [v1.28.0] - 2026-12-24

### Added
- **`specs/decisions.md` (`DEC-P34-01`–`DEC-P34-06`)** — accepted ADRs narrowing `sdd-phase-planner` to `create | update` (`DEC-P34-01`), merging `sdd-status-analyzer` into `sdd-spec-validator` with `scope: "status-only"` and Step 1.5 inference (`DEC-P34-02`), consolidating the 3 `release-preflight-*` personas into language-agnostic `release-preflight-checker` (`DEC-P34-03`), introducing `task-reviewer`, `task-verifier`, and `task-implementer` with least-privilege `groups:` (`DEC-P34-04`), adopting IBM Bob's native `allowedSubagents:` flat list and mandatory per-workflow subagent delegation in `modes/sdd-workflower.yaml` for `MINOR` release `v1.28.0` (`DEC-P34-05`), and consolidating non-critical mode rules into `rules/sdd-rules.md` in canonical `- (Letter-##)` prefix format (`DEC-P34-06`) (`T34-01`).
- **Consolidated `agent_personas/release-preflight-checker.md` (`SPEC-183`)** — replaces the 3 single-command `release-preflight-*` wrappers with one language-agnostic preflight persona accepting `version`, optional `scope` (`clean-tree | tag-check | test-suite | all`), and optional `test_command` with dynamic project test discovery per `D-22` (`T34-04`).
- **3 new task lifecycle personas (`SPEC-184`)** — added `agent_personas/task-reviewer.md` (read-only 5-dimension PR/diff reviewer aligned with `task-merge`; `groups: read, execute, skill`), `agent_personas/task-verifier.md` (language-agnostic task Verification block and test-suite runner aligned with `task-verify`; `groups: read, execute, skill`), and `agent_personas/task-implementer.md` (full single-task implementation persona aligned with `task-implement` with least-privilege `groups: read, edit, execute, mcp, skill, todo`, excluding `mode`, `subagent`, `subtask`, and `workflow`, and forbidding unconfirmed git commits, pushes, tags, or PR mutations; net bundle: **20 skills**, **15 personas**, **1 rule file**) (`T34-05`–`T34-07`).

### Changed
- **Upgrade Guide (`RSK-P34-01`) — upgrading from `v1.27.0`:** reinstall with `install.sh --clean` (macOS/Linux) or `install.ps1 -Clean` (Windows) to automatically remove all 4 retired agent personas, or remove them manually:
  - Installer cleanup: `./install.sh --clean` (macOS/Linux) or `.\install.ps1 -Clean` (Windows PowerShell)
  - Manual fallback (macOS/Linux): `rm -f ~/.bob/agents/sdd-status-analyzer.md ~/.bob/agents/release-preflight-clean-tree.md ~/.bob/agents/release-preflight-tag-check.md ~/.bob/agents/release-preflight-test-suite.md`
  - Manual fallback (Windows PowerShell): `Remove-Item -Force -ErrorAction SilentlyContinue "$env:USERPROFILE\.bob\agents\sdd-status-analyzer.md", "$env:USERPROFILE\.bob\agents\release-preflight-clean-tree.md", "$env:USERPROFILE\.bob\agents\release-preflight-tag-check.md", "$env:USERPROFILE\.bob\agents\release-preflight-test-suite.md"`
  - Retired personas (4): `~/.bob/agents/sdd-status-analyzer.md` (replaced by `sdd-spec-validator.md` with `scope: "status-only"`); `~/.bob/agents/release-preflight-{clean-tree,tag-check,test-suite}.md` (replaced by `release-preflight-checker.md`)
  - On Windows, replace `~/.bob/` with `%USERPROFILE%\.bob\`. Users upgrading from `v1.26.0` or earlier should also let `--clean` / `-Clean` remove the 7 Phase 33 retired artifacts and 4 Phase 32 retired skills.
- **SDD persona consolidation (`SPEC-182`)** — narrowed `agent_personas/sdd-phase-planner.md` to `create | update` for `plan.md`, `tasks.md`, and `validation.md` only (making `sdd-snapshot-agent.md` sole owner of phase closeout); merged `sdd-status-analyzer` into `agent_personas/sdd-spec-validator.md` with `scope: "status-only"`, Step 1.5 branch-name inference (`^(feature/)?phase[-/]?0*([0-9]+)`), and `tasks`/`in_progress_ids`/`next_pending_id` in `## Output Constraints` (`T34-03`).
- **`modes/sdd-workflower.yaml` upgrade (`SPEC-186`)** — replaced the prose `**SDD LIFECYCLE AGENT PERSONAS (15):**` block with IBM Bob's official `allowedSubagents:` flat multi-line YAML list (15/15 parity), adopted mandatory per-workflow subagent delegation (`C-20`) with the required opener (`Act as the <agent_persona_name> agent persona.`) across all defined workflows in `customInstructions` (keeping `skills/` subagent-free per `DEC-P31-01`), and trimmed inline rules to critical orchestrator rules only, deferring all 95 normative rules to `rules/sdd-rules.md` (`T34-09`).
- **Consolidated & prefix-formatted `rules/sdd-rules.md` (`SPEC-185`)** — absorbed non-critical mode rules by appending `C-20` and `D-24`–`D-26` without renumbering existing IDs (**95 rules** total: `C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`) and reformatted all 95 rule bullets to canonical leading-prefix format `- (Letter-##) <Rule-definition>` (zero trailing suffix IDs) (`T34-08`).
- **Installers, governance & documentation refresh (`SPEC-187`)** — updated `install.sh --clean` and `install.ps1 -Clean` to detect and remove the 4 retired personas with replacement hints; amended `specs/constitution.md` to v1.19 (§2.5, §7.6); refreshed `AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/spec-index.md` (`SPEC-182`–`SPEC-187` promoted to `Implemented`; `SPEC-026`, `SPEC-033`, `SPEC-147` marked `Superseded`), and `specs/risk-register.md` (`RSK-P34-01`–`RSK-P34-06` mitigated) (`T34-02`, `T34-08`–`T34-10`, `T34-12`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.28.0` and synchronized `metadata.version: "1.28.0"` across all 20 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T34-13`).

### Removed
- **4 retired agent personas (`SPEC-182`, `SPEC-183`)** — removed `agent_personas/sdd-status-analyzer.md` (merged into `sdd-spec-validator.md`) and `agent_personas/release-preflight-clean-tree.md`, `agent_personas/release-preflight-tag-check.md`, and `agent_personas/release-preflight-test-suite.md` (consolidated into `release-preflight-checker.md`; net bundle: 15 personas) (`T34-03`, `T34-04`).
- **Redundant inline mode sections (`SPEC-185`, `SPEC-186`)** — removed the prose `**SDD LIFECYCLE AGENT PERSONAS (15):**` inventory and duplicated non-critical operating/search rules from `modes/sdd-workflower.yaml` (superseded by `allowedSubagents:` and `rules/sdd-rules.md`) (`T34-09`).

---

## [v1.27.0] - 2026-12-24

### Added
- **`specs/decisions.md` (`DEC-P33-01`–`DEC-P33-06`)** — accepted ADRs adopting branch-per-phase execution with configurable `--base <branch>` and `--strategy rebase|squash|merge` (`DEC-P33-01`), Step 1.5 branch-name phase inference and two-stage `sdd-rotate-phase` closeout (`DEC-P33-02`), six conflict-avoidance guardrails with `git worktree` recipes (`DEC-P33-03`), consolidation of `rules/01-critical.md`–`04-documentation.md` into single `rules/sdd-rules.md` (`DEC-P33-04`), unification of `quick-commit`, `task-commit`, and `git-workflows` into `skills/git-workflows/` (`DEC-P33-05`), and `MINOR` release `v1.27.0` with `--clean` upgrade guidance (`DEC-P33-06`) (`T33-01`).
- **Branch-per-phase workflow (`SPEC-176`)** — supports `phase/<NN>-<slug>` and `feature/phase-<NN>` branches alongside per-task `feature/<task-id-lowercase>` branches, adding `--no-pr` intermediate commits, configurable `--base <branch>`, `--strategy rebase|squash|merge`, and a phase-completion PR gate across `skills/git-workflows/` and `skills/task-merge/` (`T33-04`, `T33-06`).
- **Branch-name phase inference & two-stage closeout (`SPEC-178`)** — added Step 1.5 branch-name inference using regex `^(feature/)?phase[-/]?0*([0-9]+)` and extended `skills/sdd-rotate-phase/` and `agent_personas/sdd-snapshot-agent.md` with `--stage phase-branch|post-merge|full` two-stage phase rotation (`T33-07`, `T33-08`).
- **Six conflict-avoidance guardrails & `git worktree` recipes (`SPEC-177`)** — documented disjoint ownership, phase-scoped IDs, shared-root-file deferral, periodic base sync, `merge`/`squash` for divergent phase PRs, and `git worktree` isolation across SDD lifecycle skills, `skills/git-workflows/references/branching.md`, and personas (`T33-04`, `T33-07`).

### Changed
- **Upgrade Guide (`RSK-P33-01`, `RSK-P33-02`) — upgrading from `v1.26.0`:** reinstall with `install.sh --clean` (macOS/Linux) or `install.ps1 -Clean` (Windows) to automatically remove all 7 retired artifacts (or remove them manually):
  - Retired rules (4): `~/.bob/rules/{01-critical.md,02-code-style.md,03-testing.md,04-documentation.md}` (replaced by `~/.bob/rules/sdd-rules.md`)
  - Retired skills (2): `~/.bob/skills/{quick-commit,task-commit}` (replaced by `~/.bob/skills/git-workflows/`)
  - Retired persona (1): `~/.bob/agents/quick-commit-agent.md` (replaced by `~/.bob/agents/git-workflows-runner.md`)
  - On Windows, replace `~/.bob/` with `%USERPROFILE%\.bob\`. Users upgrading from `v1.25.0` or earlier should also let `--clean` / `-Clean` remove the 4 Phase 32 retired skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-validate`).
- **Consolidated single `rules/sdd-rules.md` (`SPEC-179`)** — merged all 91 rules (`C-00`–`C-19`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-23`) into a single `rules/sdd-rules.md` file with intra-file precedence (`C-00`), amending `specs/constitution.md` §2.5 and updating `rules/AGENTS.md` (`T33-02`, `T33-03`).
- **Unified `skills/git-workflows/` (`SPEC-180`)** — absorbed `quick-commit` and `task-commit` into a single subagent-free `skills/git-workflows/` skill (Workflow 1: tracked task/phase commits & PRs; Workflow 2: ad-hoc commits), added `scripts/validate_commit.py` and `templates/{commit-message,pr-body}.md`, consolidated `references/`, and updated `agent_personas/git-workflows-runner.md` (bundle totals: **20 skills**, **15 personas**) (`T33-04`, `T33-05`).
- **Enhanced `skills/task-merge/`** — added `--base <branch>`, `--strategy rebase|squash|merge`, and phase-PR gate enforcement aligned with `specs/phases/phase-<NN>/validation.md` (`T33-06`).
- **`modes/sdd-workflower.yaml` & installers (`SPEC-181`)** — updated the custom mode for single `rules/sdd-rules.md`, 20 skills, and 15 personas; updated `install.sh --clean` and `install.ps1 -Clean` to detect and remove all 7 Phase 33 retired artifacts with replacement guidance (`T33-09`).
- **Governance & documentation refresh** — amended `specs/constitution.md` to v1.18 (§1.3, §1.4, §2.2, §2.5, §2.6, §6.3, §7.5, §7.6), refreshed `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/spec-index.md` (`SPEC-176`–`SPEC-181` promoted to `Implemented`; superseded specs marked), and `specs/risk-register.md` (`RSK-P33-01`–`RSK-P33-06` mitigated) (`T33-03`, `T33-10`, `T33-11`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.27.0` and synchronized `metadata.version: "1.27.0"` across all 20 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T33-13`).

### Removed
- **4 numbered rule files** — removed `rules/01-critical.md`, `rules/02-code-style.md`, `rules/03-testing.md`, and `rules/04-documentation.md` (consolidated into `rules/sdd-rules.md`) (`T33-02`).
- **2 retired git skills & 1 retired persona** — removed `skills/quick-commit/`, `skills/task-commit/`, and `agent_personas/quick-commit-agent.md` (consolidated into `skills/git-workflows/` and `agent_personas/git-workflows-runner.md`; net bundle: 20 skills, 15 personas) (`T33-05`).
- **Legacy `skills/git-workflows/reference/` directory** — replaced by canonical `skills/git-workflows/references/` during unification (`T33-04`).

### Fixed
- **Step 1.5 phase-branch regex slash separator** — fixed phase-branch inference regex across 23 files to allow slash separators (`^(feature/)?phase[-/]?0*([0-9]+)`) (`d391e76`).
- **Phase 32 installer carryover fixes (`SPEC-181`)** — ensured `install.sh` creates Python validation venvs with `--system-site-packages` and verifies `import yaml`; fixed `install.ps1` to invoke `$py.Source` rather than `$pyExe` (`T33-09`).
- **Constitution legacy-path cleanups** — fixed legacy `agents/` → `agent_personas/` in `specs/constitution.md` §1.4 and removed stale root `specs/tasks.md` reference in §2.5 (`T33-03`).

---

## [v1.26.0] - 2026-12-23

### Added
- **`specs/decisions.md` (`DEC-P32-01`–`DEC-P32-06`)** — accepted ADRs adopting the 8-skill SDD lifecycle and deprecation of 4 legacy skills (`DEC-P32-01`), permanent `specs/phases/phase-<NN>/` freeze-in-place layout and 3-step phase resolution (`DEC-P32-02`), `phase-file-examples/` canonical formatting standard (`DEC-P32-03`), mandatory ≤ 1,000-line ceiling on Phase 32+ `plan.md` and `tasks.md` (`DEC-P32-04`), SDD spec subagent persona architecture (`DEC-P32-05`), and `MINOR` release `v1.26.0` with `--clean` upgrade guidance (`DEC-P32-06`) (`T32-01`).
- **6 new subagent-free SDD skills (`skills/sdd-*`)** — added `sdd-constitution` (owns `specs/constitution.md`), `sdd-requirements` (owns `specs/requirements.md`), `sdd-plan` (owns living `specs/plan.md` roadmap and `specs/phases/phase-<NN>/plan.md`, absorbing `sdd-plan-next-phase` with the ≤ 1,000-line rule), `sdd-tasks` (owns `specs/phases/phase-<NN>/tasks.md`, absorbing `sdd-populate-tasks` with topological ordering, cycle detection, and the ≤ 1,000-line rule), `sdd-validation` (owns `specs/phases/phase-<NN>/validation.md` with `V<NN>-*` ↔ `EC-<NN>-*` ↔ `T<N>-*` gate mapping), and `sdd-governance` (owns `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md`); all pass `scripts/validate-skill.sh` Checks 1–10 (`T32-03`–`T32-08`).
- **3 new SDD spec custom-agent personas (`agent_personas/`)** — added `sdd-spec-author.md` (living specs), `sdd-phase-planner.md` (bounded `specs/phases/phase-<NN>/` authoring enforcing ≤ 1,000 lines), and `sdd-spec-validator.md` (read-only cross-doc and line-limit audits), bringing the bundle to 16 validated custom-agent personas (`scripts/ci-validate-personas.sh`) (`T32-02`).
- **CI ≤ 1,000-line phase-spec check (`scripts/ci-lint.sh` Pass 3)** — enforces `wc -l <= 1000` on `specs/phases/phase-<NN>/{plan,tasks}.md` for all phases `NN >= 32` while leaving frozen phases `phase-01`–`phase-31` immutable (`T32-14`).
- **`specs/phases/phase-32/`** — first permanent freeze-in-place phase directory (`plan.md`, `tasks.md`, `validation.md`) formatted after `phase-file-examples/` (`T32-01`–`T32-16`).

### Changed
- **Upgrade Note (`RSK-P32-01`) — upgrading from `v1.25.0`:** reinstall with `install.sh --clean` (macOS/Linux) or `install.ps1 -Clean` (Windows), or manually remove `~/.bob/skills/{sdd-docs,sdd-plan-next-phase,sdd-populate-tasks,sdd-validate}`, to avoid stale skill matches alongside the new 8-skill SDD lifecycle (`T32-13`, `T32-17`).
- **Consolidated `skills/sdd-status/` (absorbs `sdd-validate`)** — refactored as a read-only-by-default cross-document integrity auditor and progress reporter across all 5 core specs, governance docs, and the ≤ 1,000-line ceiling, with opt-in gated `--sync` checkpointing and refreshed subagent-free `evals/evals.json` (`T32-09`).
- **Freeze-in-place `skills/sdd-rotate-phase/`** — replaced copy-and-wipe and root `plan.md` trimming with in-place `Status: 🔵 Active` → `Status: 🔒 Frozen` metadata transitions, 7-section `notes.md` generation matching `phase-file-examples/notes.md`, roadmap/`README.md`/`CHANGELOG.md` updates, optional `phase-<NN+1>/` scaffolding, and refreshed subagent-free `evals/evals.json` (`T32-10`).
- **Permanent `specs/phases/phase-<NN>/` layout & deterministic 3-step phase resolution** — updated `task-implement`, `task-verify`, `task-commit`, `task-merge`, `sdd-status-analyzer.md`, and `sdd-snapshot-agent.md` to resolve active tasks via (1) explicit `--phase <NN>` or task-ID prefix `T<N>-XX`, (2) active status header scan under `specs/phases/phase-*/`, and (3) legacy root `specs/tasks.md` fallback with migration hint (`DEC-P32-02`); refreshed eval fixtures in `task-verify` and `task-implement` (`T32-02`, `T32-12`).
- **`modes/sdd-workflower.yaml` & installers** — updated the custom mode to orchestrate the 8-skill SDD lifecycle, register all 16 personas, and use permanent `specs/phases/phase-<NN>/` paths; verified `install.sh` and `install.ps1` `--clean` orphan reporting for the 4 retired skills (`T32-13`).
- **Governance & documentation refresh** — updated `specs/constitution.md` (v1.17: §2.6 permanent layout and ≤ 1,000-line rule, §2.2 dependency diagram, §7.5 22-skill list), `AGENTS.md`, scoped `AGENTS.md` files, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/spec-index.md` (`SPEC-169`–`SPEC-175` promoted to `Implemented`; retired legacy SDD specs marked `Superseded`), and `specs/risk-register.md` (`RSK-P32-01`–`RSK-P32-06` mitigated) (`T32-14`, `T32-16`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.26.0` and synchronized `metadata.version: "1.26.0"` across all 22 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T32-17`).

### Removed
- **4 legacy SDD skills** — removed `skills/sdd-docs/`, `skills/sdd-plan-next-phase/`, `skills/sdd-populate-tasks/`, and `skills/sdd-validate/` (replaced by the 8-skill SDD lifecycle; net bundle count: 22 skills) (`T32-11`).
- **Legacy root phase stubs & trimming guide** — retired root `specs/tasks.md` and `specs/validation.md` in favor of permanent `specs/phases/phase-<NN>/` paths, and removed obsolete `skills/sdd-rotate-phase/references/plan-md-trimming-guide.md` (`T32-10`, `T32-14`).

---

## [v1.25.0] - 2026-12-23

### Added
- **`specs/decisions.md` (`DEC-P31-01`–`DEC-P31-04`)** — accepted ADRs adopting a subagent-free skill architecture (`DEC-P31-01`), retiring `scripts/ci-validate-openers.sh` (`DEC-P31-02`), enforcing a uniform zero-exemption `spawn_subagent` prohibition across all 20 `SKILL.md` files (`DEC-P31-03`), and removing the `uses_subagents` inspection clause from `modes/sdd-workflower.yaml` while preserving mode-level awareness of `agent_personas/` (`DEC-P31-04`) (`T31-03`).
- **`specs/phases/phase-31/`** — frozen Phase 31 snapshot (`plan.md`, `tasks.md`, `validation.md`, `notes.md`) and `specs/phases/README.md` update (`T31-12`).

### Changed
- **Subagent-free skill architecture across all 20 `skills/` directories** — removed `metadata.uses_subagents`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, bold mandatory subagent-offload rows in `## ⚠️ Mandatory Rules`, and all `spawn_subagent` / subagent-persona delegation calls across all 20 `skills/*/SKILL.md` files, `skills/*/README.md`, and remaining `skills/*/references/*.md` files so every skill executes cleanly inline (max `SKILL.md` length: 428 lines — `github-cli`; `skills/subagent-creator/references/tooling-and-evals.md` retains Bob's built-in tool catalogue per `DEC-P31-03`) (`T31-04`–`T31-07`). Custom agents under `agent_personas/*.md` remain independently invocable and validated. **Upgrade cleanup (`R-34`):** users upgrading from `v1.24.0` or earlier should reinstall with `--clean` (or manually remove stale `references/subagent-guide.md` and `references/companion-skills.md` files from `~/.bob/skills/<skill>/references/`).
- **Subagent-free `templates/skills/`** — updated all 4 `SKILL*.md` templates and `.doc.md` guides, `skill-quality-checklist.md*`, `README.md`, `references/troubleshooting.md*`, and `references/cross-skill-map.md*` to remove `uses_subagents`, delegation sections, companion sections, and obsolete reference links (`T31-01`, `T31-02`).
- **`scripts/validate-skill.sh` (Checks 1–10)** — replaced legacy `uses_subagents` / `subagent-guide.md` / `## Subagent Delegation` checks with explicit forbid checks rejecting `metadata.uses_subagents`, `references/subagent-guide.md`, `references/companion-skills.md`, `## Subagent Delegation`, `## Companion Skills and Agent Personas`, `YOU MUST ALWAYS OFFLOAD AND DELEGATE`, and `spawn_subagent` uniformly across all 20 `SKILL.md` files with zero exemptions (`DEC-P31-03`); updated `.github/workflows/skill-lint.yml`, `scripts/ci-lint.sh`, `scripts/ci-validate.sh`, and `scripts/ci-test.sh` while keeping `scripts/ci-validate-personas.sh` intact (`T31-08`, `T31-09`).
- **`modes/sdd-workflower.yaml` (`DEC-P31-04`)** — removed the `uses_subagents` metadata inspection clause while preserving mode-level discovery and awareness of `agent_personas/` and `~/.bob/agents` (`T31-10`).
- **Governance & documentation refresh** — updated `specs/constitution.md` (v1.15), `AGENTS.md`, `skills/AGENTS.md`, `scripts/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `specs/requirements.md`, `specs/spec-index.md` (`SPEC-164`–`SPEC-168` promoted to `Implemented`; `SPEC-143`, `SPEC-144`, `SPEC-145`, `SPEC-154` marked `Superseded`), and `specs/risk-register.md` (`R-23` closed; `R-30`–`R-34` mitigated with `V-R30`–`V-R34` evidence) (`T31-10`, `T31-11`, `T31-12`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.25.0` and synchronized `metadata.version: "1.25.0"` across all 20 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T31-12`).

### Removed
- **Obsolete skill & template reference files** — deleted all 14 `skills/*/references/subagent-guide.md` files, all 20 `skills/*/references/companion-skills.md` files, and the 4 template counterparts under `templates/skills/references/` (`subagent-guide.md`, `subagent-guide.md.doc.md`, `companion-skills.md`, `companion-skills.md.doc.md`) (`T31-01`, `T31-04`).
- **`scripts/ci-validate-openers.sh`** — retired and deleted per `DEC-P31-02`, with invocation steps removed from `.github/workflows/skill-lint.yml` and documentation updated in `scripts/AGENTS.md` (`T31-08`, `T31-09`, `T31-10`).

---

## [v1.24.0] - 2026-12-23

### Added
- **`specs/decisions.md` (`DEC-P30-01`–`DEC-P30-03`)** — accepted ADRs standardizing `## Output Constraints` with backward-compatible warning for `## Canonical output schema`, relaxing the `description` colon check to valid YAML parsing (`yaml.safe_load`) with a soft warning only on unquoted single-line colons, and confirming `release-qa-reviewer.md` and `sdd-snapshot-agent.md` remain standalone without the `skill` group (`T30-03`, `T30-06`).
- **`scripts/tests/test_validate_agent.py`** — 21 unit tests covering valid minimal/full custom-agent frontmatter, `skill` group, MCP tool names when `mcp` is in `groups`, legacy `tools:` rejection, `browser` group rejection, inline YAML list rejection, `model:` rejection, `modelTier`/`maxTurns` validation, reserved names (`explore`, `general`), and `DEC-P30-01`/`DEC-P30-02` rules (`T30-09`).
- **`scripts/ci-validate-personas.sh`** — executable batch validator enforcing parity between `scripts/validate_agent.py` and `skills/subagent-creator/scripts/validate_agent.py`, schema validation across all 13 `agent_personas/*.md` files, and `use_skill(` ↔ `skill` group consistency; wired into `scripts/ci-test.sh` under `personas` and `all` (`T30-10`).
- **`.github/workflows/agent-persona-lint.yml`** — GitHub Actions PR workflow (`permissions: contents: read`) triggered on `pull_request` to `main` for `agent_personas/**`, `scripts/validate_agent.py`, `scripts/ci-validate-personas.sh`, `scripts/tests/test_validate_agent.py`, and `skills/subagent-creator/**` (plus `workflow_dispatch`), running `ci-validate-personas.sh` and `test_validate_agent.py` (`T30-11`).
- **`specs/phases/phase-30/`** — frozen Phase 30 snapshot (`plan.md`, `tasks.md`, `validation.md`, `notes.md`) and `specs/phases/README.md` update (`T30-14`).

### Changed
- **Renamed `skills/persona-creator/` → `skills/subagent-creator/` (Migration / Cleanup Note for Existing Users)** — moved the skill directory with git history preserved, updated internal identity (`name: subagent-creator`, `Subagent Creator`), and migrated all active references across `AGENTS.md`, scoped `AGENTS.md` files, `README.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`, `skills/skill-creator/`, `skills/sdd-plan-next-phase/`, `skills/sdd-rotate-phase/`, and `specs/` (`T30-01`, `T30-02`). **Upgrade cleanup (`R-28`):** existing users upgrading from `v1.23.0` or earlier without `--clean` may retain a stale `~/.bob/skills/persona-creator/` directory alongside `~/.bob/skills/subagent-creator/`; remove it manually with `rm -rf ~/.bob/skills/persona-creator` or reinstall with `--clean` to avoid duplicate skill matches.
- **Aligned `skills/subagent-creator/` with official IBM Bob custom-agent docs** — replaced `tools:` with `groups:` (all 10 valid groups: `read`, `edit`, `execute`, `mcp`, `skill`, `workflow`, `todo`, `subtask`, `subagent`, `mode`), removed undocumented `browser`, documented all 7 optional frontmatter fields (`name`, `description`, `groups`, `modelTier`, `maxTurns`, `allowTools`, `denyTools`), enforced strict multi-line YAML block lists, moved the full `core-concepts/tools` catalogue into `references/tooling-and-evals.md` to stay under the 500-line cap (`SKILL.md`: 455 lines), replaced legacy `new_task` references with `start_subtask`/`spawn_subagent`, updated `## Output Constraints` and runtime/invocation guidance, and aligned `scripts/` and `evals/` (`T30-04`, `T30-05`).
- **Migrated all 13 `agent_personas/*.md` files to official Bob custom-agent format** — replaced legacy `tools:` with multi-line `groups:`, applied least-privilege optional fields, standardized ending sections to `## Output Constraints`, removed stale `external-references/` paths, added `- skill` and explicit `use_skill("<skill-name>")` body guidance to all 7 skill-leveraging personas (`gh-workflows-runner`, `git-workflows-runner`, `go-qa-runner`, `python-qa-runner`, `quick-commit-agent`, `release-changelog-validator`, `rust-qa-runner`), and kept all 6 standalone personas minimal per `DEC-P30-03` (`T30-07`, `T30-08`).
- **Synchronized `scripts/validate_agent.py`** — achieved exact diff parity with `skills/subagent-creator/scripts/validate_agent.py`, enforcing legacy `tools:`/`model:`/`browser` rejection, raw-text inline YAML list detection (`groups`, `allowTools`, `denyTools`), `modelTier`/`maxTurns`/`allowTools`/`denyTools` validation (allowing MCP tools when `mcp` is in `groups`), reserved names (`explore`, `general`), and `DEC-P30-01`/`DEC-P30-02` rules (`T30-09`).
- **Governance & documentation refresh** — updated `specs/constitution.md` (v1.13), `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `scripts/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`, `specs/requirements.md` (`v1.24.0`), `specs/spec-index.md` (`SPEC-158`–`SPEC-163` promoted to `Implemented`), and `specs/risk-register.md` (`R-24`–`R-29` mitigated with `V-R24`–`V-R29` evidence) (`T30-12`, `T30-13`, `T30-14`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.24.0` and synchronized `metadata.version: "1.24.0"` across all 20 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T30-14`).

### Fixed
- **Legacy `persona-creator` and `external-references/` path drift** — eliminated all active `persona-creator` references outside historical snapshots/logs and removed stale `external-references/github-cli/SKILL.md` paths from `agent_personas/` (`T30-02`, `T30-07`).
- **Overly strict `description` colon and `allowTools`/`denyTools` checks** — relaxed `validate_agent.py` to accept valid YAML colons in quoted/block `description` values (warning only on unquoted single-line colons) and permit MCP server tool names when `mcp` is declared in `groups:` (`T30-05`, `T30-09`).

---

## [v1.23.0] - 2026-12-23

### Added
- **`specs/t29-01-skill-template-audit.md`** — exhaustive 20-skill audit against `templates/skills/` (`SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md`, `skill-quality-checklist.md`, and `templates/skills/references/*`) with confirmed adoption scope matrix (`T29-01`, `T29-02`).
- **`specs/decisions.md` (`DEC-P29-01`–`DEC-P29-03`)** — accepted ADRs resolving `quick-commit` delegation consistency, zero-exemption universal template adoption across all 20 skills, and flat `skills/<name>/` layout preservation (`T29-02`).
- **`## ⚠️ Mandatory Rules` and `## Subagent Delegation`** — canonical `Rule | ❌ Never do this` table (including mandatory `ask_followup_question`) across all 20 `skills/*/SKILL.md` files, plus bold mandatory `spawn_subagent` offload row and `## Subagent Delegation` contract across all 13 `uses_subagents: true` skills (`T29-03`, `T29-04`, `T29-05`).
- **18 new skill reference and README files** — authored 9 `references/troubleshooting.md`, 3 `references/companion-skills.md`, and 4 repo-adapted `references/file-output.md` guides (each with `## Contents`), plus `skills/persona-creator/README.md` and `skills/skill-creator/README.md` for 20/20 skill README parity (`T29-10`).
- **5 extracted prose reference files** — relocated verbose reference material from `rust-qa`, `skill-creator`, `persona-creator`, `python-qa`, and `go-qa` into linked `references/*.md` files (`T29-07`).
- **`scripts/validate-skill.sh` Checks 11–13** — enforced `## ⚠️ Mandatory Rules` + `ask_followup_question`, `## Subagent Delegation` / `spawn_subagent` consistency with `uses_subagents`, and `## Contents` TOCs across `references/*.md`; added `--dry-run` and conditional `--system-site-packages` PyYAML venv optimization across `validate-skill.sh`, `ci-lint.sh`, and `ci-validate.sh` (`T29-11`).
- **`specs/phases/phase-29/`** — frozen Phase 29 snapshot (`plan.md`, `tasks.md`, `validation.md`, `notes.md`) and `specs/phases/README.md` update (`T29-15`).

### Fixed
- **`skills/quick-commit/SKILL.md` & `references/subagent-guide.md`** — resolved `uses_subagents: true` / missing `spawn_subagent` mismatch per `DEC-P29-01` by integrating mandatory `quick-commit-agent` delegation and removing 6 `agent_personas/` path leaks (`T29-04`).
- **Reference TOC anchor integrity** — converted 10 `## Table of Contents` headings to `## Contents` and fixed 3 broken `#anchor` links (727/727 TOC anchors verified valid) (`T29-09`).
- **Companion table placement & portability** — resolved 9 broken `references/*.md` links in `github-cli`, moved `## Companion Skills and Agent Personas` to the bottom of `task-merge/SKILL.md`, and enforced zero tier-path or cross-directory links across all 20 skills (`T29-06`).

### Changed
- **Frontmatter, structure, and 500-line budget** — normalized frontmatter ordering, `## Operating Assumptions`, variant-specific sections (`SKILL.core.md` / `SKILL.specialized.md` / `SKILL.md`), and bottom `Companion Skills` tables across all 20 `SKILL.md` files; extracted excess prose across 5 skills (`rust-qa` 515→334L, `skill-creator` 504→329L, `persona-creator` 499→423L, `python-qa` 499→305L, `go-qa` 481→284L) so every `SKILL.md` is ≤ 500 lines (max 456L: `github-cli`) (`T29-06`, `T29-07`).
- **All 13 `references/subagent-guide.md` files** — aligned structure, persona-name-only inventories, mandatory `When to Spawn` guidance, and max-2-attempts failure fallbacks with `templates/skills/references/subagent-guide.md`; `ci-validate-openers.sh` passes 6/6 self-test and 14/14 guides (`T29-08`).
- **135/135 `references/*.md` `## Contents` TOCs** — updated 80 existing reference files (all 119 pre-existing plus 16 added in `T29-10`) so every reference guide carries a canonical `## Contents` TOC (`T29-09`, `T29-10`).
- **CI validation & workflow trigger** — upgraded `scripts/validate-skill.sh` Check 9 to hard-fail, replaced the hardcoded 17-skill list in `scripts/ci-validate.sh` with dynamic 20-skill discovery, and added `scripts/**` path trigger to `.github/workflows/skill-lint.yml` (`T29-11`, `T29-12`).
- **Governance & documentation refresh** — updated `specs/constitution.md` (v1.11), `skills/AGENT.md`, `AGENT.md`, `README.md`, `docs/ARCHITECTURE.md`, `specs/requirements.md` (`v1.23.0`), `specs/spec-index.md` (`SPEC-153`–`SPEC-157` Implemented), and `specs/risk-register.md` (`R-20`–`R-23` Mitigated) (`T29-13`, `T29-14`).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.23.0` and synchronized `metadata.version: "1.23.0"` across all 20 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh` (`T29-15`).

---

## [v1.22.2] - 2026-10-12

### Fixed
- **`modes/sdd-workflower.yaml`** — corrected rule file paths in operating rule 11 to the installed numbered filenames (`01-critical.md`, `02-code-style.md`, `03-testing.md`, `04-documentation.md`); the mode previously referenced unprefixed names that do not exist in `~/.bob/rules-sdd-workflower/` (`fix(modes)`, 2067a98).

### Changed
- **`VERSION`, `skills/*/SKILL.md`, `README.md`, `AGENT.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `install.sh`** — version references updated to 1.22.2 (`chore(release)`).
- **`specs/`** — `plan.md`, `requirements.md`, `validation.md`, `spec-index.md` (SPEC-150), `constitution.md` (v1.10), and `tasks.md` updated for the v1.22.2 patch release; `rules/AGENT.md` now notes that new rule files must be registered in the mode YAML.

---

## [v1.22.1] - 2026-10-07

### Fixed
- **`skills/sdd-populate-tasks/SKILL.md`** — removed incorrect 500-line limit constraint on `tasks.md`; the line cap applies only to `SKILL.md` files, not to generated task lists (`fix(sdd-populate-tasks)`, 0ce2675).
- **`install.sh`** — use literal block style for multi-line strings in YAML merge step to prevent truncation or encoding errors during mode installation (`fix(installer)`, 1e0abf2).
- **`install.sh`** — support stdin pipe execution (`curl … | bash`) and auto-resolve latest GitHub release when no explicit version is passed (`fix(installer)`, 837a7d4).
- **`install.sh`** — use a temporary virtual environment for `pyyaml` import in the mode install step; cleans up the venv automatically after use (`fix(install)`, 837a7d4 / 903ce9d).

### Changed
- **`docs/INSTALL.md`** — updated all macOS/Linux installation examples to use `export GH_TOKEN=…` syntax for consistency with shell best practices (`docs(install)`, b9c592b).

### Removed
- **`specs/new-skill-candidates.md`** — candidate skills backlog document removed; content is no longer maintained as an active spec artifact.
- **`external-references/`** — external reference directory and all contents removed; no longer part of the repository layout.

---

## [1.22.0] - 2026-10-06

### Added
- **`specs/phases/phase-28/`** — Phase 28 snapshot: `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.
- **`uses_subagents` metadata boolean** — added native YAML boolean to frontmatter `metadata` in all 17 `SKILL.md` files.
- **`scripts/ci-validate-openers.sh`** — CI opener validation script ensuring `subagent-guide.md` files follow canonical `**Act as the <agent_persona> agent persona ... **` opener convention.
- **Skill `README.md` files** — created comprehensive `README.md` files for all 12 skills previously missing one (`git-workflows`, `go-qa`, `quick-commit`, `release-prepare`, `release-publish`, `rust-qa`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`, `task-merge`).
- **Scoped `AGENT.md` files** — generated 6 scoped `AGENT.md` files across repository roots and subdirectories.
- **Mode Enhancements** — added **SDD LIFECYCLE AGENT PERSONAS** section and subagent opener requirements to `modes/sdd-workflower.yaml`. Clarified agent persona resolution path (`~/.bob/agents` / `$HOME\.bob\agents`) and `uses_subagents` checks.

### Changed
- **Rule File Ordering** — renamed rule files in `rules/` with zero-padded numeric prefixes (`01-critical.md`, `02-code-style.md`, `03-testing.md`, `04-documentation.md`) and documented naming conventions across `specs/constitution.md`, `docs/ARCHITECTURE.md`, and `README.md`.
- **Normalized Companion Skills References** — cleaned Companion Skills tables across all 17 `SKILL.md` files to plain skill names.
- **Installer Redesign** — redesigned `install.sh` and `install.ps1` with dynamic skill discovery, YAML merge for modes, and `--version`, `--help`, `--dry-run`, and `--clean` flags.
- **Validation Scripts** — updated `scripts/validate-skill.sh` to enforce `uses_subagents` boolean presence and type.
- **Synchronized version** — all 17 `SKILL.md` files updated to `metadata.version: "1.22.0"`.

---

## [1.21.0] - 2026-10-05

### Added
- **`specs/phases/phase-27/`** — Phase 27 snapshot: `plan.md`, `tasks.md`, and `validation.md`.
- **Per-skill `subagent-guide.md` files** — created for `sdd-populate-tasks`, `release-publish`, `go-qa`, `rust-qa`, `python-qa`, `task-verify`, and `sdd-validate`; updated existing guides for `quick-commit`, `release-prepare`, `sdd-docs`, `sdd-rotate-phase`, and `sdd-status` to use the canonical `**Act as the <agent_persona> agent persona ... **` opener.
- **Per-skill `companion-skills.md` files** — created for `go-qa`, `rust-qa`, `python-qa`, `release-prepare`, `release-publish`, `git-workflows`, and `quick-commit`.

### Changed
- **Agent persona file extension migration** — all 10 files in `agent_personas/` renamed from `.yaml` to `.md` (`gh-workflows-runner.md`, `git-workflows-runner.md`, `go-qa-runner.md`, `python-qa-runner.md`, `quick-commit-agent.md`, `release-changelog-validator.md`, `release-qa-reviewer.md`, `rust-qa-runner.md`, `sdd-snapshot-agent.md`, `sdd-status-analyzer.md`). DEC-045 recorded.
- **`scripts/validate_agent.py`** — updated to accept `.md` as a valid persona file extension.
- **`README.md`** — all 10 agent-persona links updated from `.yaml` to `.md` targets.
- **`specs/spec-index.md`** and **`specs/tasks.md`** — persona path references updated to `agent_personas/*.md` convention.
- **`specs/decisions.md`** — forward-instruction `.yaml` references updated; historical decision records preserved.
- **All 17 `SKILL.md` files** — audited and normalized: detailed persona-usage instructions relocated to `subagent-guide.md`; canonical `## Companion Skills and Agent Personas` section with three required subsections (`### Companion Skills`, `### Delegatable Agent Personas`, `### Subagent Usage Patterns`) added or normalized across all skills.
- **`companion-skills.md` files** — all existing 10 files inspected; mixed subagent content removed where present.
- **`specs/plan.md`** Phase 27 status updated to `✅ Complete`.
- All `SKILL.md` files synchronized to `metadata.version: "1.21.0"` via `scripts/sync-skill-versions.sh`.

---

## [1.20.0] - 2026-11-01

### Added
- **`rules/`** — root rules directory containing 4 topic-based rule files (`critical.md`, `code-style.md`, `testing.md`, `documentation.md`) establishing actionable, objectively testable operational constraints for Bob.
- **`modes/sdd-workflower.yaml` tool groups** — appended full 10-item `groups:` list matching Bob's custom mode schema (`read`, `edit`, `browser`, `execute`, `mcp`, `skill`, `todo`, `subtask`, `subagent`, `mode`).
- **Structured SDD workflow definitions** — integrated 5 core SDD workflow blocks into `modes/sdd-workflower.yaml` (SDD Documentation & Setup, Task Planning & Population, Task Execution Pipeline, Release Pipeline, Phase Cadence & Rotation).
- **`specs/constitution.md` §2.4** — added mandatory Architecture Documentation Maintenance governance rule.
- **`specs/decisions.md`** — DEC-044 recorded for repository identity and terminology alignment.

### Changed
- **Repository bundle identity alignment** — standardized identity as **sdd-workflower agent for Bob** (bundle of custom mode, skills collection, and agent personas) across `README.md`, `docs/INSTALL.md`, `install.sh`, `install.ps1`, and active specifications.
- **Custom mode scope generalization** — updated `modes/sdd-workflower.yaml` identity to project-neutral orchestrator and replaced hardcoded path/toolchain assumptions with dynamic specification context derivation.
- **`docs/ARCHITECTURE.md`** — removed stale references to deleted skills (`task-run`, `release-run`) and updated pipeline descriptions to reflect mode-level orchestration.
- **Installation guides and scripts** — synchronized version examples and pinned version targets to `v1.20.0`.
- All `SKILL.md` files synchronized to `metadata.version: "1.20.0"` via `scripts/sync-skill-versions.sh`.

---

## [v1.19.0] - 2026-10-01

### Added
- **`docs/ARCHITECTURE.md`** — complete repository architecture reference covering all 17 skills, 10 agent personas, the `sdd-workflower` mode, workflow diagrams, and the post-Phase-25 directory layout.
- **`modes/sdd-workflower.yaml`** — new Bob mode that orchestrates the end-to-end SDD task pipeline (implement → verify → commit → PR) and release pipeline (prepare → publish), superseding the deprecated `task-run` and `release-run` skills.
- **`agent_personas/`** — directory renamed from `agents/`; all 10 persona YAML files moved and all references updated. DEC-042 recorded.
- **`skills/`** — root skills directory consolidating all 17 skill directories; no skill directories remain at repository root. All install scripts, CI scripts, GitHub Actions workflows, and documentation updated to use `skills/` prefix.
- **`specs/phases/phase-25/`** — Phase 25 snapshot: `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.

### Changed
- **Repository renamed** from `sdd-workflow` to `sdd-workflower-agent` on GitHub; local remote updated; all active file references updated (README.md, CONTRIBUTING.md, docs/INSTALL.md, install.sh, install.ps1, specs/\*, .github/workflows/\*). DEC-041 recorded.
- **`install.sh`** — updated to source skills from `skills/<name>/` and agent personas from `agent_personas/`.
- **`install.ps1`** — updated to source skills from `skills/<name>/` and agent personas from `agent_personas/`.
- **`scripts/ci-lint.sh`**, **`scripts/ci-validate.sh`**, **`scripts/sync-skill-versions.sh`** — updated for `skills/` layout.
- **`.github/workflows/skill-lint.yml`**, **`.github/workflows/release.yml`** — updated for `skills/` layout.
- **`specs/plan.md`** Architecture Overview — updated to reflect post-Phase-25 layout (`skills/`, `agent_personas/`, `modes/`); deprecated skills noted.
- **`specs/spec-index.md`** — SPEC-008 (`task-run`) and SPEC-011 (`release-run`) marked Removed.
- **`specs/constitution.md`** — managed-directories list and `agent_personas/` references updated.
- **`specs/decisions.md`** — DEC-041, DEC-042, DEC-043 recorded.
- All SKILL.md files bumped to `metadata.version: "1.19.0"`.

### Removed
- **`skills/task-run/`** — deprecated and removed; orchestration superseded by `sdd-workflower` mode. DEC-043 recorded.
- **`skills/release-run/`** — deprecated and removed; orchestration superseded by `sdd-workflower` mode. DEC-043 recorded.

### Migration Notes

> **Repository rename:** The repository is now `sdd-workflower-agent`. Update any local remotes:
> ```bash
> git remote set-url origin git@github.ibm.com:jfls/sdd-workflower-agent.git
> ```

> **`agents/` → `agent_personas/`:** The install scripts copy agent personas to `~/.bob/agents/` (unchanged). Only the in-repo source directory was renamed. Users with local scripts referencing `agents/` in the repo path must update to `agent_personas/`.

> **`skills/` consolidation:** Skills are now installed from `skills/<name>/SKILL.md`. The install target (`~/.bob/skills/<name>/`) is unchanged.

> **`task-run` and `release-run` removal:** These skills are no longer shipped. Use the `sdd-workflower` mode in Bob instead. The mode provides equivalent `task-run` and `release-run` pipelines via `modes/sdd-workflower.yaml`. Individual step skills (`task-implement`, `task-verify`, `task-commit`, `release-prepare`, `release-publish`) remain available.

---

## [v1.18.6] - 2026-09-22

### Added
- **`sdd-rotate-phase/SKILL.md`** — renamed from `rotate-phase-sdd` and rewritten to v1.18.6 with a **Companion Skills** section and expanded reference sections.
- **`sdd-rotate-phase/references/companion-skills.md`**, **`rotation-checklist.md`**, **`troubleshooting.md`**, and **`plan-md-trimming-guide.md`** — workflow guidance, rotation checklist, troubleshooting, and plan trimming references.
- **`sdd-rotate-phase/templates/rotation-commit-message.md`**, **`phase-snapshot-manifest.md`**, and **`plan-snapshot.md`** — reusable templates for rotation commits, snapshot manifests, and canonical plan snapshots.
- **`sdd-rotate-phase/evals/evals.json`** — 6 execution-quality validation prompts; **`train.json`** — trigger-training set with at least 20 entries.
- **`sdd-rotate-phase/eval-viewer/`** and **`sdd-rotate-phase/scripts/validate_skill.py`** — local eval review and per-skill eval validation infrastructure.
- **`specs/phases/phase-24/`** — Phase 24 snapshot: `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.

### Changed
- **`rotate-phase-sdd/` → `sdd-rotate-phase/`** — directory renamed to follow the `<domain>-<verb>` naming convention established in DEC-039.
- **`scripts/ci-validate.sh`** — updated to reference `sdd-rotate-phase` in the skill eval validation loop.
- **`specs/spec-index.md`** — SPEC-125 through SPEC-129 registered and marked Implemented for Phase 24 deliverables; SPEC-002 description corrected to reflect the `sdd-rotate-phase` rename.
- **`specs/decisions.md`** — DEC-039 records the `rotate-phase-sdd → sdd-rotate-phase` rename rationale; DEC-040 records the `sdd-rotate-phase` persona reuse evaluation; T24-18 marked N/A because no new persona is warranted.

---

## [v1.18.5] - 2026-09-18

### Added
- **`sdd-status/SKILL.md`** — renamed from `status-sdd` and bumped to v1.18.5 with a **Companion Skills** section listing `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- **`sdd-status/references/companion-skills.md`**, **`status-commit-guide.md`**, and **`troubleshooting.md`** — workflow guidance, commit conventions, and troubleshooting references for `sdd-status`.
- **`sdd-status/templates/status-commit-message.md`** and **`status-report.md`** — reusable templates for structured status commit messages and status report output.
- **`sdd-status/evals/evals.json`** — 6 execution-quality validation prompts; **`train.json`** — trigger-training set with at least 20 entries.
- **`sdd-status/eval-viewer/`** and **`sdd-status/scripts/validate_skill.py`** — local eval review and per-skill eval validation infrastructure.
- **`specs/phases/phase-23/`** — Phase 23 snapshot: `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.

### Changed
- **`status-sdd/` → `sdd-status/`** — directory renamed to follow the `<domain>-<verb>` naming convention established in DEC-037.
- **`scripts/ci-validate.sh`** — updated to reference `sdd-status` in the skill eval validation loop.
- **`specs/spec-index.md`** — SPEC-120 through SPEC-124 registered and marked Implemented for Phase 23 deliverables; SPEC-003 description corrected to reflect the `sdd-status` rename.
- **`specs/decisions.md`** — DEC-037 records the `status-sdd → sdd-status` rename rationale; DEC-038 records the `sdd-status` persona reuse evaluation; T23-16 marked N/A because no new persona is warranted.

---

## [v1.18.4] - 2026-09-15

### Added
- **`sdd-validate/SKILL.md`** — rewritten to v1.18.4 with a **Companion Skills** section for `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`.
- **`sdd-validate/references/companion-skills.md`**, **`validation-rules.md`**, and **`troubleshooting.md`** — validation workflow guidance and troubleshooting references.
- **`sdd-validate/templates/validation-report.md`** and **`fix-checklist.md`** — reusable validation reporting and remediation templates.
- **`sdd-validate/evals/evals.json`** — 6 execution-quality validation prompts; **`train.json`** — trigger-training set with at least 20 entries.
- **`sdd-validate/eval-viewer/`** and **`sdd-validate/scripts/validate_skill.py`** — local eval review and per-skill eval validation infrastructure.
- **`specs/phases/phase-22/`** — Phase 22 snapshot: `plan.md`, `tasks.md`, `validation.md`, and `notes.md`.

### Changed
- **`scripts/ci-validate.sh`** — includes `sdd-validate` in the skill eval validation loop.
- **`specs/spec-index.md`** — SPEC-115 through SPEC-119 registered and marked Implemented for Phase 22 deliverables.
- **`specs/decisions.md`** — DEC-036 records the `sdd-validate` persona reuse decision; T22-15 marked N/A because no new persona is warranted.

## [v1.18.3] - 2025-09-14

### Added
- **`sdd-populate-tasks/SKILL.md`** — rewritten to v1.18.3; **Companion Skills** section added listing `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`; **Task Ordering Rule** section added enforcing dependency-order (leveled-BFS) for all generated task lists; frontmatter `version` updated to `"1.18.3"` (T21-13).
- **`sdd-populate-tasks/references/task-ordering-guide.md`** — authoritative guide to the dependency-order algorithm for task generation: deliverable-to-task mapping, explicit dependency edges, topological sort, and worked examples (T21-01).
- **`sdd-populate-tasks/references/companion-skills.md`** — concise catalogue of four companion skills and personas relevant to populate-tasks workflows, with invocation patterns (T21-02).
- **`sdd-populate-tasks/references/troubleshooting.md`** — troubleshooting reference covering common populate-tasks failure modes: missing plan.md, circular dependencies, ordering violations, eval failures (T21-03).
- **`sdd-populate-tasks/templates/task-block.md`** — annotated task-block template with dependency-order annotation showing expected field layout and inline guidance (T21-04).
- **`sdd-populate-tasks/templates/tasks-populated.md`** — full example of a populated `tasks.md` output demonstrating correct dependency-ordered task index and task block structure (T21-05).
- **`sdd-populate-tasks/evals/train.json`** — trigger-training eval set (≥ 20 entries) (T21-06).
- **`sdd-populate-tasks/eval-viewer/`** — local eval result viewer added for `sdd-populate-tasks` (T21-07).
- **`sdd-populate-tasks/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `sdd-populate-tasks` (T21-08).
- **`sdd-populate-tasks/evals/evals.json`** — 6 execution-quality eval prompts covering the full `sdd-populate-tasks` pipeline (T21-14).
- **`specs/phases/phase-21/`** — Phase 21 snapshot: `plan.md`, `tasks.md`, `validation.md`, `notes.md` (T21-18).

### Changed
- **`scripts/ci-validate.sh`** — `sdd-populate-tasks` added to the skill eval validation loop so it participates in the CI eval gate (T21-16).
- **`specs/spec-index.md`** — SPEC-110 through SPEC-114 registered and marked Implemented covering Phase 21 deliverables (T21-17).
- **`specs/decisions.md`** — DEC-035 (`sdd-populate-tasks` persona reuse evaluation) recorded; T21-15 marked N/A per No-go verdict (T21-10, T21-11).

---

## [v1.18.2] - 2025-07-14

### Added
- **`sdd-plan-next-phase/SKILL.md`** — rewritten to align with companion-skill pattern; **Companion Skills** section added listing `git-workflows`, `github-cli`, `git-workflows-runner`, and `gh-workflows-runner`; frontmatter `version` updated to `"1.18.2"` (T20-13).
- **`sdd-plan-next-phase/references/companion-skills.md`** — concise catalogue of companion skills and personas relevant to plan-next-phase workflows, with invocation patterns (T20-01).
- **`sdd-plan-next-phase/references/phase-structure-guide.md`** — authoritative guide to the required phase section structure in `plan.md`: mandatory headings, what belongs in each, common omissions, and quality checklist (T20-02).
- **`sdd-plan-next-phase/references/troubleshooting.md`** — troubleshooting reference covering common failures: plan.md not found, exit criteria incomplete, deferred tasks missing, version conflicts (T20-03).
- **`sdd-plan-next-phase/templates/phase-section.md`** — annotated template for a complete `plan.md` phase section with all required headings and inline guidance (T20-04).
- **`sdd-plan-next-phase/templates/exit-criteria-checklist.md`** — template for the Exit Criteria block with checkbox format, traceability to deliverables, and merge-readiness gates (T20-05).
- **`sdd-plan-next-phase/evals/train.json`** — trigger-training eval set (≥ 20 entries) (T20-06).
- **`sdd-plan-next-phase/eval-viewer/`** — local eval result viewer added for `sdd-plan-next-phase` (T20-07).
- **`sdd-plan-next-phase/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `sdd-plan-next-phase` (T20-08).
- **`sdd-plan-next-phase/evals/evals.json`** — 6 execution-quality eval prompts covering the full `sdd-plan-next-phase` pipeline (T20-14).
- **`specs/phases/phase-20/`** — Phase 20 snapshot: `plan.md`, `tasks.md`, `validation.md`, `notes.md` (T20-18).

### Changed
- **`scripts/ci-validate.sh`** — `sdd-plan-next-phase` added to the skill eval validation loop so it participates in the CI eval gate (T20-16).
- **`specs/spec-index.md`** — SPEC-105 through SPEC-109 registered and marked Implemented covering Phase 20 deliverables (T20-17).
- **`specs/decisions.md`** — DEC-034 (`sdd-plan-next-phase` persona reuse evaluation) recorded; T20-15 marked N/A per No-go verdict (T20-10, T20-11).

---

## [v1.18.1] - 2026-09-11

### Added
- **`sdd-docs/SKILL.md`** — rewritten to ≤500 lines; simplified and restructured to align with companion-skill pattern; frontmatter `version` updated to `"1.18.1"` (T19-13).
- **`sdd-docs/references/task-ordering-guide.md`** — reference guide for leveled-BFS dependency sort when sequencing task lists (T19-01).
- **`sdd-docs/references/companion-skills.md`** — catalogue of companion skills across the SDD skill suite with invocation triggers (T19-02).
- **`sdd-docs/references/troubleshooting.md`** — troubleshooting reference covering 5 common SDD failure modes (T19-03).
- **`sdd-docs/templates/tasks-ordered.md`** — dependency-ordered task template using leveled-BFS ordering (T19-04).
- **`sdd-docs/templates/phase-notes.md`** — end-of-phase retrospective template for capturing what went well, blockers, and carryover items (T19-05).
- **`sdd-docs/evals/train.json`** — trigger-training eval set (≥ 20 entries) (T19-06).
- **`sdd-docs/eval-viewer/`** — local eval result viewer added for `sdd-docs` (T19-07).
- **`sdd-docs/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `sdd-docs` (T19-08).
- **`sdd-docs/evals/evals.json`** — 6 execution-quality eval prompts covering the full `sdd-docs` pipeline (T19-14).
- **`specs/phases/phase-19/`** — Phase 19 snapshot: `plan.md`, `tasks.md`, `validation.md`, `notes.md` (T19-18).

### Changed
- **`scripts/ci-validate.sh`** — `sdd-docs` added to the skill eval validation loop so it participates in the CI eval gate (T19-16).
- **`specs/spec-index.md`** — SPEC-100 through SPEC-104 registered and marked Implemented covering Phase 19 deliverables (T19-17).
- **`specs/decisions.md`** — DEC-033 (`sdd-docs` persona reuse evaluation) recorded; T19-15 marked N/A per No-go verdict (T19-10, T19-11).

---

## [v1.18.0] - 2026-09-10

### Added
- **`task-verify/SKILL.md`** — rewritten to ≤500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.18.0"` (T18-13).
- **`task-verify/references/toolchain-detection.md`** — heuristics for identifying project test toolchains (Go, Rust, Python, JS/TS, Makefile, scripts) with fallback and ambiguity rules (T18-01).
- **`task-verify/references/parallel-verification.md`** — strategy and dispatch patterns for parallel subagent verification and fail-fast result aggregation (T18-02).
- **`task-verify/references/companion-skills.md`** — catalogue of seven companion skills and four runner personas with invocation triggers (T18-03).
- **`task-verify/references/troubleshooting.md`** — failure-recovery guidance covering six common verification failure patterns (T18-04).
- **`task-verify/templates/verification-report.md`** — standard markdown report template for summarizing task verification outcomes (T18-05).
- **`task-verify/evals/evals.json`** — 6 execution-quality eval prompts covering the full `task-verify` pipeline (T18-14).
- **`task-verify/evals/train.json`** — trigger-training eval set (≥ 20 entries) (T18-06).
- **`task-verify/eval-viewer/`** — local eval result viewer copied for `task-verify` (T18-07).
- **`task-verify/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `task-verify` (T18-08).
- **`specs/phases/phase-18/`** — Phase 18 snapshot: `plan.md`, `tasks.md`, `validation.md`, `notes.md` (T18-18).

### Changed
- **`scripts/ci-validate.sh`** — `task-verify` added to the skill eval validation loop so it participates in the CI eval gate (T18-16).
- **`specs/spec-index.md`** — SPEC-095 through SPEC-099 registered and marked Implemented covering Phase 18 deliverables (T18-17).
- **`specs/decisions.md`** — DEC-032 (`task-verify` persona reuse evaluation) recorded; T18-15 marked N/A (T18-10, T18-11).

---

## [v1.17.0] - 2026-09-10

### Added
- **`task-implement/SKILL.md`** — rewritten to ≤500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.17.0"` (T17-14).
- **`task-implement/references/implementation-guide.md`** — tool-selection guide covering `apply_diff` vs `search_and_replace` vs `write_file`, minimal-change discipline, and deviation reporting (T17-01).
- **`task-implement/references/dependency-checking.md`** — guidance for evaluating task Dependencies fields, detecting incomplete predecessors, and escalation paths (T17-02).
- **`task-implement/references/companion-skills.md`** — catalogue of seven companion skills with invocation patterns for each implementation phase (T17-03).
- **`task-implement/references/troubleshooting.md`** — failure-recovery guidance covering five common failure patterns (T17-04).
- **`task-implement/templates/todo-list.md`** — annotated example of a task todo list with `[-]`/`[x]` conventions and inline transition guidance (T17-05).
- **`task-implement/templates/completion-report.md`** — template for the Step 6 completion report covering files, verification output, deviations, and next step (T17-11).
- **`task-implement/evals/evals.json`** — 6 execution-quality eval prompts covering the full `task-implement` pipeline (T17-15).
- **`task-implement/evals/train.json`** — trigger-training eval set (≥ 20 entries) (T17-06).
- **`task-implement/eval-viewer/`** — local eval result viewer copied for `task-implement` (T17-07).
- **`task-implement/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `task-implement` (T17-08).
- **`specs/phases/phase-17/`** — Phase 17 snapshot: `plan.md`, `tasks.md`, `validation.md`, `notes.md` (T17-19).

### Changed
- **`scripts/ci-validate.sh`** — `task-implement` added to the skill eval validation loop so it participates in the CI eval gate (T17-17).
- **`specs/spec-index.md`** — SPEC-090 through SPEC-094 registered and marked Implemented covering Phase 17 deliverables (T17-18).
- **`specs/decisions.md`** — DEC-031 (`task-implement` persona reuse evaluation) recorded; T17-16 marked N/A (T17-12).

---

## [v1.16.0] - 2026-09-08

### Added
- **`task-commit/SKILL.md`** — rewritten to ≤500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.16.0"` (T16-14).
- **`task-commit/references/commit-message-guide.md`** — conventional commit format reference, type taxonomy, scope guidelines, and subject-line rules (T16-01).
- **`task-commit/references/pr-creation-guide.md`** — PR body structure, base branch detection, and tool usage reference (T16-02).
- **`task-commit/references/companion-skills.md`** — concise catalogue of companion skills with invocation patterns (T16-03).
- **`task-commit/references/troubleshooting.md`** — failure-recovery guidance covering 4 common failure patterns (T16-04).
- **`task-commit/templates/pr-body.md`** — template for the pull request body with all required fields (T16-05).
- **`task-commit/templates/commit-message.md`** — annotated commit message template aligned with conventional commits (T16-11).
- **`task-commit/evals/evals.json`** — 6 execution-quality eval prompts covering the full `task-commit` pipeline (T16-15).
- **`task-commit/evals/train.json`** — trigger-training eval set (≥ 20 entries) (T16-06).
- **`task-commit/eval-viewer/`** — local eval result viewer updated for `task-commit` (T16-07).
- **`task-commit/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `task-commit` (T16-08).

### Changed
- **`scripts/ci-validate.sh`** — `task-commit` added to the skill eval validation loop so it participates in the CI eval gate (T16-17).
- **`specs/spec-index.md`** — SPEC-085 through SPEC-089 registered and marked Implemented covering Phase 16 deliverables (T16-18).
- **`specs/decisions.md`** — DEC-030 (`task-commit` persona reuse evaluation) recorded (T16-12).

---

## [v1.15.0] - 2026-09-07

### Added
- **`task-merge/SKILL.md`** — rewritten to ≤500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.15.0"` (T15-01).
- **`task-merge/references/companion-skills.md`** — cross-references to `task-implement`, `task-verify`, `task-commit`, and `task-run` companion skills (T15-03).
- **`task-merge/references/merge-strategies.md`** — merge strategy guidance covering rebase, squash, and merge-commit approaches (T15-04).
- **`task-merge/references/review-checklist.md`** — PR review checklist reference for quality, security, and architectural alignment checks (T15-05).
- **`task-merge/references/troubleshooting.md`** — failure-recovery guidance covering 6 common failure patterns (T15-06).
- **`task-merge/templates/review-report.md`** — reusable template for the per-PR review report (T15-07).
- **`task-merge/templates/final-report.md`** — reusable template for the final merge completion report (T15-08).
- **`task-merge/evals/evals.json`** — 6 execution-quality eval prompts covering the full `task-merge` pipeline (T15-10).
- **`task-merge/evals/train.json`** — 30 trigger-training entries for `task-merge` skill activation (T15-10).
- **`task-merge/eval-viewer/`** — local eval result viewer with path references updated for `task-merge/evals/` (T15-12).
- **`task-merge/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `task-merge` (T15-13).

### Changed
- **`scripts/ci-validate.sh`** — `task-merge` added to the skill eval validation loop so it participates in the CI eval gate (T15-16).
- **`specs/spec-index.md`** — SPEC-080 through SPEC-084 registered and marked Implemented covering Phase 15 deliverables: `task-merge` SKILL.md rewrite, reference files, templates, eval infrastructure, and per-skill validation (T15-17).
- **`specs/decisions.md`** — DEC-029 (`task-merge` persona reuse evaluation: existing agent personas provide sufficient focused delegation) recorded (T15-09).
- **`specs/validation.md`** — Phase 15 validation gates documented (T15-18).
- **`specs/tasks.md`** and **`specs/validation.md`** — rotated to Phase 16 stubs; Phase 15 tasks archived to `specs/phases/phase-15/` (T15-20).
- **`specs/phases/README.md`** — Phase 15 marked Frozen in the phase history table (T15-20).

### Fixed
- **`task-merge/SKILL.md`** — guard added to local branch delete step to check branch existence before deletion, preventing errors on already-deleted branches (T15-02).

### Removed
- **`scripts/__pycache__/`** — stale Python bytecode artefact removed from repository; `__pycache__/` added to `.gitignore` to prevent recurrence.

---

## [v1.14.0] - 2026-09-04

### Added
- **`task-run/SKILL.md`** — rewritten end-to-end task pipeline skill with confirmation pause between implementation and publishing phases; frontmatter `version` bumped to `"1.14.0"` (T14-01).
- **`task-run/references/pipeline-overview.md`** — documents the full implement → verify → confirm → commit + PR pipeline (T14-02).
- **`task-run/references/companion-skills.md`** — cross-references to `task-implement`, `task-verify`, `task-commit`, and `task-merge` companion skills (T14-03).
- **`task-run/references/verification-guide.md`** — verification guidance covering lint, test, typecheck, and build checks (T14-04).
- **`task-run/references/troubleshooting.md`** — failure-recovery guidance for common pipeline failure modes (T14-05).
- **`task-run/templates/confirmation-pause.md`** — reusable template for the confirmation gate between implementation and publishing (T14-06).
- **`task-run/templates/final-report.md`** — reusable template for the final task completion report (T14-07).
- **`task-run/evals/evals.json`** — 6 execution-quality eval prompts covering the full `task-run` pipeline (T14-08).
- **`task-run/evals/train.json`** — 30 trigger-training entries for `task-run` skill activation (T14-08).
- **`task-run/eval-viewer/`** — local eval result viewer with path references updated for `task-run/evals/` (T14-10).
- **`task-run/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `task-run` (T14-11).

### Changed
- **`scripts/ci-validate.sh`** — `task-run` added to the skill eval validation loop so it participates in the CI eval gate (T14-14).
- **`specs/spec-index.md`** — SPEC-075 through SPEC-079 registered covering Phase 14 deliverables: `task-run` SKILL.md rewrite, reference files, templates, eval infrastructure, and per-skill validation (T14-15).
- **`specs/decisions.md`** — DEC-028 (`task-run` persona reuse evaluation: T14-09 marked not applicable; existing agent personas provide sufficient focused delegation) recorded (T14-16).
- **`specs/validation.md`** — Phase 14 validation gates documented (T14-17).
- **`specs/tasks.md`** and **`specs/validation.md`** — rotated to Phase 15 stubs; Phase 14 tasks archived to `specs/phases/phase-14/` (T14-19).

---

## [v1.13.0] - 2026-09-03

### Added
- **`git-workflows/SKILL.md`** — rewritten to ≤ 500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.13.0"` (T13-01).
- **`git-workflows/reference/branching.md`** — branching strategies, naming conventions, branch lifecycle, and merge vs rebase guidance (T13-02).
- **`git-workflows/reference/commits.md`** — Conventional Commits specification, commit hygiene rules, interactive rebase patterns, and signing conventions (T13-03).
- **`git-workflows/reference/pull-requests.md`** — PR lifecycle, review etiquette, description templates, merge strategy selection, and CI gate requirements (T13-04).
- **`git-workflows/reference/troubleshooting.md`** — common Git failure modes with diagnosis steps and recovery commands (T13-05).
- **`git-workflows/templates/commit-message.txt`**, **`git-workflows/templates/pr-description.md`**, **`git-workflows/templates/.gitmessage`** — reusable commit message and PR description templates (T13-06).
- **`git-workflows/scripts/setup_hooks.sh`** — idempotent Git hook installer; backs up existing hooks before overwriting; supports `--dry-run` and `--force` flags (T13-07).
- **`git-workflows/scripts/validate_commit.sh`** — Conventional Commits linter for commit-msg hook; supports `--advisory` flag to warn without blocking (T13-08).
- **`git-workflows/scripts/clean_branches.sh`** — prunes merged local and remote branches with dry-run and force modes (T13-09).
- **`agents/git-workflows-runner.yaml`** — headless `git-workflows-runner` agent persona for local Git operations; hard boundary excludes all GitHub-remote tools (T13-10, DEC-025).
- **`agents/gh-workflows-runner.yaml`** — headless `gh-workflows-runner` agent persona for GitHub remote operations (PR creation, review, merge, release); local Git tools excluded (T13-11, DEC-025).
- **`git-workflows/evals/evals.json`** — 6 execution-quality eval prompts covering branching strategy, Conventional Commits, PR lifecycle, rebase, hook setup, and branch cleanup (T13-12).
- **`git-workflows/evals/train.json`** — ≥ 20 trigger-training entries for `git-workflows` skill activation (T13-12).
- **`git-workflows/eval-viewer/`** — interactive eval result viewer copied from `scripts/eval-viewer/` with path references updated for `git-workflows/evals/` (T13-13).
- **`git-workflows/scripts/validate_skill.py`** — per-skill validation wrapper; validates `evals.json` and `train.json` for `git-workflows` (T13-13).

### Changed
- **`quick-commit/SKILL.md`** — cross-references added to `git-workflows` shared assets (commit templates, hook scripts) replacing duplicated inline content (T13-14).
- **`quick-commit/templates/commit-message.md`** — updated to reference `git-workflows/templates/commit-message.txt` as canonical upstream source (T13-16).
- **`quick-commit/references/subagent-guide.md`** — updated with E1/E2 agent delegation patterns using `git-workflows-runner` and `gh-workflows-runner` (T13-17).
- **`quick-commit/scripts/validate_commit.py`** — aligned with `git-workflows/scripts/validate_commit.sh`: same Conventional Commits rules, same `--advisory` flag, same exit code contract (T13-15).
- **`scripts/ci-validate.sh`** — `git-workflows` added to the skill eval validation loop (T13-13).
- **`specs/spec-index.md`** — SPEC-068 through SPEC-076 registered covering Phase 13 deliverables: `git-workflows` SKILL.md rewrite, reference files, templates, scripts, agent personas, and eval infrastructure (T13-18).
- **`specs/decisions.md`** — DEC-025 (`git-workflows` local-vs-remote agent boundary) recorded (T13-18).
- **`specs/risk-register.md`** — R-17 (hook file overwrite), R-18 (`validate_commit.sh` blocking non-CC commits), and R-19 (Python/shell validator divergence) recorded with mitigations (T13-18).
- **`specs/validation.md`** — Phase 13 validation gates documented (T13-18).
- **`specs/tasks.md`** and **`specs/validation.md`** — rotated to Phase 14 stubs; Phase 13 tasks archived to `specs/phases/phase-13/` (T13-19).

---

## [v1.12.0] - 2026-09-03

### Added
- **`python-qa/SKILL.md`** — rewritten to ≤ 500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.12.0"` (T12-01).
- **`python-qa/references/testing-patterns.md`** — parametrized tests, fixture scopes, mock patterns (unittest.mock, pytest-mock), async testing with anyio/asyncio, and snapshot testing patterns with annotated examples (T12-02).
- **`python-qa/references/linting-config.md`** — full `ruff.toml` and `mypy.ini` configuration reference with rule category explanations and known false-positive suppression patterns (T12-03).
- **`python-qa/references/ci-templates.md`** — GitHub Actions and GitLab CI templates for `pytest`, `ruff check`, `ruff format --check`, and `mypy`; includes matrix strategy examples for multiple Python versions (T12-04).
- **`python-qa/references/type-annotation-guide.md`** — common annotation patterns, Protocol usage, TypeVar, overload, and `typing_extensions` backward-compat guide (T12-05).
- **`python-qa/templates/test_module.py`** — annotated pytest test file with `@pytest.mark.parametrize`, fixtures, `unittest.mock`/`pytest-mock`, and `pytest.raises` examples (T12-06).
- **`python-qa/templates/ruff.toml`** — opinionated ruff configuration with commented rationale for each enabled rule set (T12-07).
- **`python-qa/templates/mypy.ini`** — strict mypy configuration with common per-module overrides for third-party libraries lacking stubs (T12-08).
- **`python-qa/templates/pre-commit-config.yaml`** — pre-commit config combining ruff, mypy, and pytest hooks for local dev enforcement (T12-09).
- **`python-qa/scripts/bootstrap_qa.sh`** — idempotent setup script installing ruff, mypy, and pytest; writes template configs if absent; installs pre-commit hooks; respects `VIRTUAL_ENV`, `--dry-run`, `--force`, and `--venv` flags (T12-10).
- **`python-qa/scripts/run_checks.sh`** — runs `ruff check`, `ruff format --check`, `mypy`, and `pytest --tb=short`; outputs `[PASS]`/`[FAIL]` per-check summary; supports `--scope unit|lint|types|all` and `--project-dir` flags (T12-11).
- **`agents/python-qa-runner.yaml`** — headless `python-qa-runner` agent persona: accepts a Python project root and scope, runs `run_checks.sh`, and returns a structured report covering test results, ruff findings, type errors, format issues, coverage, and blocking issues (T12-12, DEC-024).
- **`python-qa/evals/evals.json`** — 6 execution-quality eval prompts covering pytest fixtures and parametrize, ruff setup, mypy type hints, pre-commit hooks, type error interpretation, and parametrized edge-case testing (T12-13).
- **`python-qa/evals/train.json`** — ≥ 20 trigger-training entries for `python-qa` skill activation (T12-14).
- **`python-qa/eval-viewer/`** — interactive eval result viewer copied from `scripts/eval-viewer/` with path references updated for `python-qa/evals/` (T12-15).
- **`python-qa/scripts/validate_skill.py`** — per-skill validation wrapper matching the project-wide pattern; uses stdlib only; validates `evals.json` and `train.json` for `python-qa` (T12-16).

### Changed
- **`scripts/ci-validate.sh`** — `python-qa` added to the skill eval validation loop so it participates in the CI eval gate (T12-17).
- **`specs/spec-index.md`** — SPEC-063 through SPEC-067 registered covering Phase 12 deliverables: `python-qa` SKILL.md rewrite, reference files, templates, scripts, and the `python-qa-runner` agent (T12-18).
- **`specs/decisions.md`** — DEC-024 (`python-qa-runner` disposition: Python) recorded (T12-18).
- **`specs/risk-register.md`** — R-15 (venv path conflict) and R-16 (ruff target-version compat) recorded with mitigations (T12-18).
- **`specs/validation.md`** — Phase 12 validation gates documented (T12-18).
- **`specs/tasks.md`** and **`specs/validation.md`** — rotated to Phase 13 stubs; Phase 12 tasks archived to `specs/phases/phase-12/` (T12-19).

---

## [v1.11.0] - 2026-09-03

### Added
- **`rust-qa/SKILL.md`** — rewritten to ≤ 500 lines; heavy reference content extracted to companion files; frontmatter `version` bumped to `"1.11.0"` (T11-01).
- **`rust-qa/references/testing-patterns.md`** — unit, integration, doc, async, mocking, and property-based test patterns with annotated examples (T11-02).
- **`rust-qa/references/linting-config.md`** — full `clippy.toml` and `rustfmt.toml` configuration reference with rationale and known false-positive workarounds (T11-03).
- **`rust-qa/references/ci-templates.md`** — GitHub Actions and GitLab CI YAML snippets for `cargo test`, `cargo clippy`, `cargo fmt --check`, and Criterion benchmark runs (T11-04).
- **`rust-qa/references/unsafe-guidelines.md`** — when `unsafe` is justified, required `// SAFETY:` comment conventions, ownership invariant documentation, and audit checklist (T11-05).
- **`rust-qa/templates/unit_test.rs`** — annotated unit test scaffold with AAA pattern and `#[cfg(test)]` block (T11-06).
- **`rust-qa/templates/clippy.toml`** — opinionated Clippy configuration with commented rationale for each lint (T11-07).
- **`rust-qa/templates/rustfmt.toml`** — opinionated rustfmt configuration with commented rationale (T11-08).
- **`rust-qa/templates/criterion_bench.rs`** — Criterion benchmark scaffold with `black_box` and throughput measurement (T11-09).
- **`rust-qa/scripts/bootstrap_qa.sh`** — idempotent setup script that installs `clippy` and `rustfmt` via `rustup`, writes template configs if absent, and configures pre-commit hooks; supports `--dry-run`, `--force`, and `--workspace` flags (T11-10).
- **`rust-qa/scripts/run_checks.sh`** — runs `cargo fmt --check`, `cargo clippy -D warnings`, `cargo test`, and optional `cargo tarpaulin`; outputs `[PASS]`/`[FAIL]` per-check summary; supports `--scope unit|clippy|all` and `--coverage` flags (T11-11).
- **`agents/rust-qa-runner.yaml`** — headless `rust-qa-runner` agent persona: accepts a Rust workspace path and scope, runs `run_checks.sh`, and returns a structured report covering test results, clippy findings, format issues, coverage, unsafe usage, and blocking issues (T11-12, DEC-023).
- **`rust-qa/evals/evals.json`** — 6 execution-quality eval prompts covering AAA unit tests, Clippy config, Criterion benchmarks, proptest property-based tests, pre-commit hooks, and clippy warning remediation (T11-13).
- **`rust-qa/evals/train.json`** — ≥ 20 trigger-training entries for `rust-qa` skill activation (T11-14).
- **`rust-qa/eval-viewer/`** — interactive eval result viewer copied from `scripts/eval-viewer/` with path references updated for `rust-qa/evals/` (T11-15).
- **`rust-qa/scripts/validate_skill.py`** — per-skill validation wrapper matching the project-wide pattern; validates `evals.json` and `train.json` for `rust-qa` (T11-16).

### Changed
- **`scripts/ci-validate.sh`** — `rust-qa` added to the skill eval validation loop so it participates in the CI eval gate (T11-17).
- **`specs/spec-index.md`** — SPEC-058 through SPEC-062 registered covering Phase 11 deliverables: `rust-qa` SKILL.md rewrite, reference files, templates, scripts, and the `rust-qa-runner` agent (T11-18).
- **`specs/decisions.md`** — DEC-023 (`rust-qa-runner` disposition: Rust) recorded (T11-18).
- **`specs/risk-register.md`** — R-13 and R-14 recorded with mitigations (T11-18).
- **`specs/validation.md`** — Phase 11 validation gates documented (T11-18).
- **`specs/tasks.md`** and **`specs/validation.md`** — rotated to Phase 12 stubs; Phase 11 tasks archived to `specs/phases/phase-11/` (T11-18).

---

## [v1.10.0] - 2026-09-02

### Added
- `go-qa` skill: idempotent `bootstrap_qa.sh` QA environment setup script (`go-qa/bootstrap_qa.sh`)
- `go-qa` skill: `run_checks.sh` QA check runner script (`go-qa/run_checks.sh`)
- `go-qa` skill: `templates/Makefile` with standard Go QA targets (`go-qa/templates/Makefile`)
- `go-qa` skill: annotated `.golangci.yml` linter configuration template (`go-qa/templates/.golangci.yml`)
- `go-qa` skill: table-driven test scaffold template (`go-qa/templates/`)
- `go-qa` skill: `evals.json` with 6 execution-quality evaluation prompts (`go-qa/evals.json`)
- `go-qa` skill: trigger-training eval set (`go-qa/train.json`)
- `go-qa` skill: `eval-viewer` UI copied into `go-qa/eval-viewer/`
- `go-qa` skill: per-skill `validate_skill.py` validation script (`go-qa/validate_skill.py`)
- `agents`: `go-qa-runner` headless QA agent definition (`agents/go-qa-runner`)
- `ci`: `go-qa` validation step added to `ci-validate.sh` structure checks
- `docs`: SDD specs and spec-index updated for Phase 10 (T10-16)
- `docs`: `github-cli` external references added to `plan.md`
- `go-qa` references: `ci-templates.md` for GitHub Actions and GitLab CI (`go-qa/references/ci-templates.md`)
- `go-qa` references: `linting-config.md` with annotated `.golangci.yml` (`go-qa/references/linting-config.md`)
- `go-qa` references: `testing-patterns.md` for table-driven test patterns (`go-qa/references/testing-patterns.md`)

### Changed
- `go-qa` skill: rewrote `SKILL.md` to ≤500 lines, bumped internal version to v1.10.0

---

## [v1.9.0] - 2026-08-31

### Added
- **`quick-commit/SKILL.md`** — full rewrite to support any branch with dynamic branch auto-detection (`git branch --show-current`) and an advisory confirmation gate for protected branch patterns (`main`, `master`, `develop`) (T9-01, DEC-021).
- **`quick-commit/references/branch-strategy.md`** — documents safe-to-push-direct vs. PR-required branch patterns; explains the advisory-warning design from DEC-021; clarifies that remote branch protection is the authoritative gate (T9-02).
- **`quick-commit/references/conventional-commits.md`** — complete conventional commit type/scope reference, breaking-change syntax, multi-line body rules, and 10 annotated examples (T9-03).
- **`quick-commit/references/subagent-guide.md`** — delegation contract for `quick-commit-agent`: when to spawn, context to pass, expected output schema (T9-06).
- **`quick-commit/templates/commit-message.md`** — fill-in-the-blank commit message template with inline field annotations and pointer to the full conventional-commits reference (T9-04).
- **`quick-commit/scripts/validate_commit.py`** — cross-platform stdlib-only conventional commit message validator; exits non-zero on type/length violations; advisory-only for unknown scopes (T9-05, SPEC-050, R-08).
- **`quick-commit/scripts/validate_skill.py`** — per-skill validation wrapper matching the project-wide pattern; validates evals.json and train.json for `quick-commit` (T9-10).
- **`quick-commit/evals/evals.json`** — 6 execution-quality eval prompts covering feature-branch happy path, main-branch advisory, advisory decline, validation failure, non-fast-forward push rejection, and partial staging (T9-07).
- **`quick-commit/evals/train.json`** — 20+ trigger-training entries covering direct invocations and task-adjacent phrasings for `quick-commit` activation (T9-08).
- **`quick-commit/eval-viewer/`** — interactive eval result viewer copied from `scripts/eval-viewer/` with path references updated for `quick-commit/evals/` (T9-09).
- **`agents/quick-commit-agent.yaml`** — headless `quick-commit-agent` persona: accepts branch, staged file list, and change summary; generates a conventional commit message; runs `git commit` and `git push`; returns a structured result; refuses main/master pushes unless `confirmed_main_push: true` is set (T9-06, SPEC-051, DEC-022).

### Changed
- **`scripts/ci-validate.sh`** — `quick-commit` added to the skill eval validation loop so it participates in the CI eval gate (T9-11).
- **`specs/spec-index.md`** — SPEC-048–SPEC-052 registered covering the `quick-commit` rewrite, reference files, templates, `validate_commit.py`, `quick-commit-agent`, and eval infrastructure (T9-12).
- **`specs/decisions.md`** — DEC-021 (advisory warning design for protected branches) and DEC-022 (`quick-commit-agent` disposition: Go) recorded (T9-12).
- **`specs/risk-register.md`** — R-08 (scope validation advisory-only) and R-09 (protected-branch advisory vs. hard-stop) recorded with mitigations verified (T9-12).
- **`install.sh`** and **`install.ps1`** — `quick-commit` eval infrastructure files added to both install scripts so the full skill bundle is included in fresh installs and upgrades (T9-11).

---

## [v1.8.0] - 2026-08-31

### Added
- **`agents/release-changelog-validator.yaml`** — subagent persona for validating `RELEASE_NOTES.md` format against `changelog-format.md`; activated by `release-prepare` (T8-02).
- **`agents/release-qa-reviewer.yaml`** — subagent persona for post-publish QA checks (tag visible on GitHub, `CHANGELOG.md` updated, install scripts reference new version); activated by `release-run` (T8-02).
- **`release-prepare/references/subagent-guide.md`** — delegation contract for `release-changelog-validator`: when to spawn, context to pass, expected output schema (T8-02).
- **`release-run/references/subagent-guide.md`** — delegation contract for `release-qa-reviewer`: when to spawn, context to pass, expected output schema (T8-02).
- **`sdd-populate-tasks/SKILL.md`** — new skill that reads a completed `## Phase N` section from `specs/plan.md` and generates a fully populated `specs/tasks.md` task list with IDs, steps, validation blocks, expected file changes, and dependency fields (T8-04).
- **`sdd-populate-tasks/references/quick-reference.md`** — decomposition algorithm reference for the `sdd-populate-tasks` skill (T8-05).
- **`sdd-populate-tasks/evals/evals.json`** — 6 execution-quality eval prompts covering the full `sdd-populate-tasks` workflow (T8-06).
- **`sdd-populate-tasks/evals/train.json`** — trigger-training eval set for `sdd-populate-tasks` skill activation (T8-07).
- **`specs/phases/phase-06/`** — restored missing Phase 6 snapshot (originally produced at the v1.6.0 tag) (T8-00 / chore).

### Changed
- **`install.sh`** and **`install.ps1`** — `sdd-populate-tasks` added to both install scripts so the skill is included in fresh installs and upgrades (T8-08).
- **`docs/INSTALL.md`** — skill count and skill table updated to include `sdd-populate-tasks` (T8-09).
- **`specs/decisions.md`** — DEC-020 disposition table added recording Go verdicts for `release-changelog-validator` and `release-qa-reviewer`, and Deferred for `release-notes-formatter`, with supporting evidence from Phase 7 eval runs (T8-01).
- **`specs/new-skill-candidates.md`** — Phase 8 re-evaluation results recorded for `sdd-eval-runner` (Deferred), `sdd-review-pr` (Deferred), and `sdd-risk-update` (Deferred); evidence notes added for all three (T8-10–T8-13).
- **`specs/spec-index.md`** — SPEC-043–SPEC-047 registered covering Phase 8 deliverables: `sdd-populate-tasks` skill, persona agents, `release-prepare` and `release-run` subagent guides, and Phase 8 candidate re-evaluations (T8-14).

---

## [v1.7.0] - 2026-08-28

### Added
- **`release-prepare/references/changelog-format.md`** — canonical Keep a Changelog format reference, used by `validate-changelog.sh` and as an authoritative guide for release notes authors (T7-01).
- **`scripts/validate-changelog.sh`** — validates `release-notes/RELEASE_NOTES.md` for correct Keep a Changelog structure before prepending to `CHANGELOG.md`; called automatically by `cleanup.sh` (T7-02).
- **`release-prepare/evals/evals.json`** — 6 execution-quality eval prompts covering the full release-prepare workflow (T7-05).
- **`release-prepare/evals/train.json`** — trigger-training eval set for release-prepare skill activation (T7-06).
- **`release-publish/evals/evals.json`** — 6 execution-quality eval prompts covering the full release-publish workflow (T7-07).
- **`release-publish/evals/train.json`** — trigger-training eval set for release-publish skill activation (T7-08).
- **`release-run/evals/evals.json`** — 6 execution-quality eval prompts covering the full release-run orchestration workflow (T7-09).
- **`release-run/evals/train.json`** — trigger-training eval set for release-run skill activation (T7-10).
- **`*/eval-viewer/`** — interactive eval result viewer added to all three release skill directories (`release-prepare/`, `release-publish/`, `release-run/`) (T7-11).
- **`*/scripts/validate_skill.py`** — skill validation script added to all three release skill directories (T7-12).
- **`release-prepare/references/testing-workflow.md`** — eval testing workflow reference for release-prepare (T7-14).
- **`release-prepare/references/eval-schemas.md`** — eval schema reference for release-prepare (T7-15).
- **`release-publish/references/testing-workflow.md`** — eval testing workflow reference for release-publish (T7-16).
- **`release-publish/references/eval-schemas.md`** — eval schema reference for release-publish (T7-17).
- **`release-run/references/testing-workflow.md`** — eval testing workflow reference for release-run (T7-18).
- **`release-run/references/eval-schemas.md`** — eval schema reference for release-run (T7-19).
- **`specs/spec-index.md`** — SPEC-038–SPEC-042 registered covering eval infrastructure and CHANGELOG format enforcement (T7-20).

### Changed
- **`scripts/cleanup.sh`** — now calls `validate-changelog.sh` as a pre-flight check before prepending `release-notes/RELEASE_NOTES.md` to `CHANGELOG.md`; aborts with a non-zero exit code if validation fails (T7-03).
- **`release-prepare/SKILL.md`** — `## Format Requirements` section added documenting the mandatory Keep a Changelog structure, valid section headings, and linking to `changelog-format.md` (T7-04).
- **`scripts/ci-validate.sh`** — structure validation extended to cover all three release skill directories (`release-prepare/`, `release-publish/`, `release-run/`), including their `evals/`, `eval-viewer/`, and `scripts/` sub-directories (T7-13).

---

## [v1.6.0] - 2026-08-28

### Added
- **`release-prepare/references/script-reference.md`** — catalogs all 8 `scripts/` scripts with usage, arguments, environment variables, exit codes, pipeline execution order, a script-presence matrix for 5 project types, and `VERSION`/`release-notes/` conventions (T6-01).
- **`release-publish/references/script-reference.md`** — documents the Path A / Path B execution-path decision tree, per-script interfaces for `release.sh`, `cleanup.sh`, `ci-validate.sh`, and `sync-skill-versions.sh`, and a project-type adaptation table; explicitly records that `cleanup.sh` does not remove `dist/` or `release/` in this repo (T6-04).
- **`release-publish/references/install-script-guide.md`** — documents both canonical installer patterns (binary model and file/skill model) with configurable variable tables, placement rules, per-project-type adaptation table, and a "when no install scripts exist" section (T6-05).
- **`release-run/references/script-reference.md`** — documents the orchestration model, Phase 0 detection commands (including `install.sh`/`install.ps1` presence checks), subagent context templates for Phase 1 (prepare) and Phase 2 (publish), a project-type detection rules table covering all five project types, and a script quick-reference table (T6-07).
- **`release-prepare/references/project-detection.md`** — restored reference doc for project-type detection logic (T6-03).

### Changed
- **`release-prepare/SKILL.md`** — Step 0 rewritten with a first-match project detection algorithm that assigns `PROJECT_TYPE` (`skill-repo` / `go` / `node` / `python` / `docs-only`) and carries it through Steps 3, 6, 7, and 8 where behavior differs by project type; `## References` section added linking `project-detection.md` and `script-reference.md` (T6-03).
- **`release-publish/SKILL.md`** — Path B build fallback replaced with a project-type adaptive table covering Binary (Go/Rust/C), Python, Node.js, and Docs/Skill repos; Install Script Awareness section rewritten to detect `install.sh`/`install.ps1`, distinguish binary vs. file/skill patterns, verify archive naming alignment, and suggest creation from template when absent; broken `specs/release-scripts-conventions.md` reference removed; `## References` section added (T6-05, T6-06).
- **`release-run/SKILL.md`** — Phase 0 expanded with project-type detection (SKILL.md glob, `go.mod`, `package.json`, `pyproject.toml`) and install script presence check; "Record for subagents" block added to assemble full context in Phase 0 and pass it verbatim to Phase 1 and Phase 2 subagent messages; `## References` section added (T6-08).
- **`specs/`** — Phase 6 tasks and roadmap populated; Phase 5 snapshot rotated to `specs/phases/phase-05/`; Phase 6 validation gates V6-01–V6-35 set to ✅ PASS; Phase 6 snapshot committed to `specs/phases/phase-06/` (T6-09, T6-10).

---

## [v1.5.0] - 2026-08-27

### Added
- **`sdd-validate/SKILL.md`** — new skill that validates all SDD documents in a `specs/` folder against the structural rules in `specs/constitution.md`; reports gaps, missing required sections, and policy violations (`sdd-validate/`, T5-01).
- **`sdd-validate/references/quick-reference.md`** — validation checklist reference for the `sdd-validate` skill (`sdd-validate/references/`, T5-01).
- **`sdd-plan-next-phase/SKILL.md`** — new skill that guides drafting the next phase section in `specs/plan.md` based on current phase exit status from `specs/tasks.md` and `specs/validation.md` (`sdd-plan-next-phase/`, T5-02).
- **`sdd-plan-next-phase/references/quick-reference.md`** — phase-planning checklist reference for the `sdd-plan-next-phase` skill (`sdd-plan-next-phase/references/`, T5-02).
- **`specs/new-skill-candidates.md`** — gap analysis document identifying new skill candidates from Phase 4 survey (pre-cursor to T5-01/T5-02).

### Changed
- **`rotate-phase-sdd/SKILL.md`** — activated `spawn_subagent` call delegating parallel snapshot file creation to the `sdd-snapshot-agent` persona; replaced placeholder stub with production-ready subagent invocation including inline source content, variable table, post-call verification block, and JSON output schema (`rotate-phase-sdd/`, T5-03).
- **`agents/sdd-snapshot-agent.yaml`** — updated agent definition to clarify Mode A (`spawn_subagent`) vs Mode B (interactive) and align return schema to match the activated skill call (`agents/`, T5-03).
- **`rotate-phase-sdd/references/subagent-guide.md`** — updated to document the activated `spawn_subagent` call for snapshot delegation (`rotate-phase-sdd/references/`, T5-03).
- **`status-sdd/SKILL.md`** — activated `spawn_subagent` call delegating large task list progress analysis to the `sdd-status-analyzer` persona; replaced placeholder stub with production-ready call including explicit persona reference and JSON array + plain-text summary output contract (`status-sdd/`, T5-04).
- **`agents/sdd-status-analyzer.yaml`** — updated agent definition to clarify Mode A (`spawn_subagent`) vs Mode B (interactive) and align return schema (`agents/`, T5-04).
- **`status-sdd/references/subagent-guide.md`** — updated to document the activated `spawn_subagent` call for status analysis delegation (`status-sdd/references/`, T5-04).
- **`install.sh`** — added `sdd-validate` and `sdd-plan-next-phase` to the skills array, bringing the total managed skill count to 19 (`install.sh`, T5-05).
- **`install.ps1`** — added `sdd-validate` and `sdd-plan-next-phase` to the skills array (`install.ps1`, T5-05).
- **`docs/INSTALL.md`** — updated skills table and count to reflect 19 managed skills (`docs/INSTALL.md`, T5-05).
- **`specs/`** — updated for Phase 5 close: `plan.md` advances Phase 5 to Active and marks exit criteria met, `validation.md` gates V5-01 through V5-05 set to PASS, `spec-index.md` promotes SPEC-032 and SPEC-033 to Implemented, `decisions.md` adds DEC-017 (subagent delegation strategy) and DEC-018 (scope boundaries for new skills), Phase 4 snapshot archived to `specs/phases/phase-04/` (`specs/`, T5-06–T5-08).

---

## [v1.4.0] - 2026-08-27

### Added
- **`sdd-docs/evals/evals.json`** — 6 execution-quality eval prompts for the `sdd-docs` skill (T4-01).
- **`sdd-docs/evals/train.json`** — 24-entry trigger-training eval set for the `sdd-docs` skill (T4-02).
- **`rotate-phase-sdd/evals/evals.json`** — 6 execution-quality eval prompts for the `rotate-phase-sdd` skill (T4-03).
- **`rotate-phase-sdd/evals/train.json`** — trigger-training eval set for the `rotate-phase-sdd` skill (T4-04).
- **`status-sdd/evals/evals.json`** — execution-quality eval prompts for the `status-sdd` skill (T4-05).
- **`status-sdd/evals/train.json`** — trigger-training eval set for the `status-sdd` skill (T4-06).
- **`scripts/grade-skill-evals.py`** — deterministic grader producing `grading.json` output for all three SDD skill eval sets (T4-07).
- **`scripts/validate-skill.sh`** — skill directory validator enforcing required file structure and SKILL.md metadata rules (T4-08).
- **`.github/workflows/skill-eval.yml`** — GitHub Actions workflow running SKILL.md eval validation on pull requests (T4-09).
- **`sdd-docs/references/testing-workflow.md`** — eval-loop reference document for the `sdd-docs` skill (T4-11).
- **`sdd-docs/references/eval-schemas.md`** — `evals.json` and `train.json` schema reference for the `sdd-docs` skill (T4-12).
- **`rotate-phase-sdd/references/testing-workflow.md`** — eval-loop reference document for the `rotate-phase-sdd` skill (T4-13).
- **`rotate-phase-sdd/references/eval-schemas.md`** — eval schema reference for the `rotate-phase-sdd` skill (T4-14).
- **`status-sdd/references/testing-workflow.md`** — eval-loop reference document for the `status-sdd` skill (T4-15).
- **`status-sdd/references/eval-schemas.md`** — eval schema reference for the `status-sdd` skill (T4-16).
- **`scripts/validate_skill.py` (per-skill wrappers)** — Python validation wrappers for all three SDD skills (T4-17).
- **`scripts/eval-viewer/generate_review.py` and `viewer.html`** — eval review viewer for inspecting grading output (T4-18).

### Changed
- **`scripts/ci-validate.sh`** — updated to call `validate-skill.sh` for each skill directory (T4-10).
- **`specs/`** — updated for Phase 4 close: `spec-index.md` (SPEC-028+), `decisions.md` (DEC-015+), and Phase 3 snapshot in `specs/phases/phase-03/` (T4-19, T4-20, T4-21).

---

## [v1.3.0] - 2026-08-26

### Added
- **`scripts/cleanup.sh`** — post-release cleanup script to prepend release notes to `CHANGELOG.md` (T3-01).
- **`scripts/ci-validate.sh`** — metadata linter for all skill and persona directories (T3-02).
- **`scripts/release.sh`** — composable release runner extracted from `ci-release.sh` (T3-03).
- **`scripts/ci-test.sh`** — CI test runner script for the test suite (T3-04).
- **`sdd-docs/` core and supplemental templates** — core templates (plan.md, requirements.md, tasks.md, validation.md, decisions.md) and reference guides (T3-08, T3-09, T3-10).
- **`rotate-phase-sdd/` and `status-sdd/` templates and references** — template stubs, references, and `notes.md.template` for phase transitions and updates (T3-11, T3-12, T3-13).
- **`agents/sdd-snapshot-agent.yaml`** — subagent persona for automating phase snapshots (T3-14).
- **`agents/sdd-status-analyzer.yaml`** — subagent persona for automating status analysis (T3-15).

### Changed
- **`sdd-docs/SKILL.md`** — rewritten with companion skill links, explicit validation gates, and subagent guidelines (T3-05).
- **`rotate-phase-sdd/SKILL.md`** — rewritten with companion skill links, explicit validation gates, and subagent guidelines (T3-06).
- **`status-sdd/SKILL.md`** — rewritten with companion skill links, explicit validation gates, and subagent guidelines (T3-07).
- **`specs/` SDD documentation** — updated specification files, created `specs/phases/phase-02/` snapshot, and updated decisions/index (T3-16, T3-17, T3-18).
- **Installer configurations** — removed `release-notes` from the managed installer list in `install.sh` and `install.ps1`.

---

## [v1.2.0] - 2025-08-14

### Added

- **`scripts/ci-lint.sh`** — standalone skill metadata linter for local and CI environments. Validates required frontmatter fields and YAML syntax across all skills using a temporary pyyaml virtual environment. (T2-01)
- **`scripts/ci-release.sh`** — release pipeline orchestrator supporting dry runs, preflight checks, metadata linting, version synchronization, tag creation, push, and GitHub release generation. (T2-02)
- **`.github/workflows/skill-lint.yml`** — GitHub Actions workflow running `scripts/ci-lint.sh` on pull requests to `main`. (T2-03)
- **`.github/workflows/release.yml`** — GitHub Actions workflow triggering on `v*` tags to automate GitHub release publication. (T2-04)
- **`install.sh`** — one-command installer for macOS and Linux supporting automatic version resolution, directory overrides, PAT/GH_TOKEN authentication, and clean idempotent installation of all 17 skills. (T2-05)
- **`install.ps1`** — PowerShell installer for Windows (PowerShell 5.1+) mirroring `install.sh` functionality and directory structures. (T2-06)
- **`docs/INSTALL.md`** — comprehensive user installation guide covering prerequisites, quick start, version pinning, authentication, upgrade, uninstall, and troubleshooting. (T2-07)
- **`specs/phases/phase-02/`** — phase snapshot containing `plan.md`, `tasks.md`, `validation.md`, and `notes.md` documenting Phase 2 completion and lessons learned. (T2-10)

### Changed

- **`VERSION`** — updated from `1.1.0` to `1.2.0`. (T2-11)
- **All `SKILL.md` files** — synchronized `metadata.version` to `1.2.0` across all 17 managed skills via `scripts/sync-skill-versions.sh`. (T2-11)
- **`specs/plan.md`**, **`specs/requirements.md`**, **`specs/tasks.md`**, **`specs/validation.md`** — updated for Phase 2 scope, deliverables, and validation criteria. (T2-08, T2-09)
- **`install.ps1`** — hardened Windows environment-variable handling; corrected `GH_HOST` default and added `GH_TOKEN` auth support.
- **`docs/INSTALL.md`** — expanded PAT permissions table, dual token options (fine-grained vs classic), and operational tips.

---

## [v1.1.0] - 2025-08-13

### Added

- **`scripts/sync-skill-versions.sh`** — portable shell script that reads the root `VERSION`
  file and patches `metadata.version` in every `SKILL.md`. Supports `--dry-run` mode;
  prints `Updated`/`Skipped` per file; idempotent; exits non-zero on a missing `VERSION`
  file or invalid post-patch YAML. (`scripts/sync-skill-versions.sh`, T1-14)
- **`specs/requirements.md`** — normative requirements for skill metadata completeness and
  version synchronisation. (`specs/requirements.md`, T1-21)
- **`specs/plan.md`** — phase roadmap and workstream breakdown. (`specs/plan.md`, T1-21)
- **`specs/tasks.md`** — task tracking file with per-task verification blocks and a
  completion gate. (`specs/tasks.md`, T1-21)
- **`specs/validation.md`** — validation criteria linked to each requirement.
  (`specs/validation.md`, T1-21)
- **`specs/constitution.md`** — governing conventions for skill metadata, project layout,
  and versioning. (`specs/constitution.md`, T1-21)
- **`specs/decisions.md`** — architecture decision log (DEC-*). (`specs/decisions.md`, T1-21)
- **`specs/risk-register.md`** — risk register (R-*). (`specs/risk-register.md`, T1-21)
- **`specs/spec-index.md`** — cross-reference index of all spec documents.
  (`specs/spec-index.md`, T1-21)
- **`specs/phases/README.md`** — phase lifecycle and snapshot instructions.
  (`specs/phases/README.md`, T1-21)
- **`specs/phases/phase-01/`** — verbatim Phase 1 snapshot of all spec documents at phase
  close. (`specs/phases/phase-01/`, T1-22)

### Changed

- **Metadata audit** — all 16 `SKILL.md` files audited for required frontmatter fields
  (`name`, `description`, `metadata.author`, `metadata.version`, `metadata.display_name`,
  `metadata.short_description`, `metadata.iconName`, `metadata.example_prompts`); every
  file passed with no patches required. YAML validity confirmed via `pyyaml`. (T1-01 → T1-12)
- **All `SKILL.md` `metadata.version` fields** updated from `1.0.0` to `1.1.0` via
  `scripts/sync-skill-versions.sh`; idempotency verified. (`*/SKILL.md`, T1-16)
- **`release-publish/SKILL.md`** — added `sync-skill-versions.sh` invocation step after
  the `VERSION` file is written and before the git tag push, so every release automatically
  stamps all skills with the correct version. (`release-publish/SKILL.md`, T1-18)
- **`release-run/SKILL.md`** — Phase 2 pipeline description updated to document the new
  sync step. (`release-run/SKILL.md`, T1-19)
- **`VERSION`** bumped from `1.0.0` to `1.1.0`. (`VERSION`, T1-22)

---

## [v1.0.0] - 2026-08-13

### Added
- Initial release of the SDD Workflow skill set (16 skills)
- `sdd-docs` — Bootstrap and maintain the `specs/` folder with 5 core SDD documents plus optional governance docs (decisions.md, risk-register.md, spec-index.md)
- `rotate-phase-sdd` — Complete a phase, snapshot artifacts into `specs/phases/phase-XX/`, and prepare for the next phase
- `status-sdd` — Sync `specs/tasks.md`, update `CHANGELOG.md`, and commit progress
- `task-implement` — Execute tasks from `specs/tasks.md` step-by-step with todo tracking
- `task-verify` — Run task verification blocks and the full test suite to catch regressions
- `task-commit` — Stage, write conventional commit, push, and open a PR on a feature branch
- `task-merge` — Review PR across 5 quality dimensions and rebase-merge into main
- `task-run` — Orchestrate the full implement → verify → confirm → commit + PR pipeline
- `release-prepare` — Analyze git history, propose version bump, draft `release-notes/RELEASE_NOTES.md`
- `release-publish` — Full release pipeline using `scripts/build-release.sh` when available
- `release-run` — End-to-end release orchestration with a review pause between prepare and publish
- `git-workflows` — Git operations with safe defaults (branching, commits, rebase, conflict resolution)
- `gh-workflows` — GitHub CLI operations (PRs, issues, releases, GitHub Actions)
- `go-qa` — Go quality assurance (go test, golangci-lint, gofmt, benchmarks)
- `python-qa` — Python quality assurance (pytest, ruff, mypy/pyright, fixtures)
- `rust-qa` — Rust quality assurance (cargo test, clippy, rustfmt, criterion)
- `specs/` folder with 5 normative specification documents governing skill conventions, project layout, root files, and release script standards

---
