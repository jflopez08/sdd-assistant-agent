# sdd-assistant Agent for Bob — Repository Root

This file describes the **sdd-assistant** repository to any agent (Bob, subagents, or CI
orchestrators) working here. Read this before touching any file.

## Repository Identity

**Name:** sdd-assistant-agent (`jflopez08/sdd-assistant-agent`)  
**Purpose:** A coherent bundle of a custom Bob mode, a skills collection, and agent personas
delivering a complete spec-driven development (SDD) workflow — from project initialisation and
phase management through task execution, QA, and release automation.  
**License:** Apache License 2.0 (see [`LICENSE`](LICENSE); `skills/skill-creator/LICENSE.txt`
is retained for Apache 2.0 §4(a) standalone packaging, and `skills/subagent-creator/LICENSE.txt`
was removed).  
**Version source:** [`VERSION`](VERSION) (plain semver, no `v` prefix, e.g. `1.29.0`).

## Top-Level Entry Points

| Path | What it is |
|------|-----------|
| `README.md` | Human-readable overview; skill inventory, installation quick start, and license |
| `CONTRIBUTING.md` | Version policy, licensing guidance, and release checklist |
| `CHANGELOG.md` | Keep a Changelog format; updated on every release |
| `LICENSE` | Canonical Apache License 2.0 full text covering the repository |
| `VERSION` | Single source of truth for the current version |
| `install.sh` | End-user installer for macOS/Linux (global or `--workspace` / `-w` with global `sdd-rules.md` fallback unless `RULES_DIR` overrides, `--clean` migration, surgical `--uninstall` / `-u` keeping sibling workspaces intact) |
| `install.ps1` | End-user installer for Windows (global or `-Workspace` with global `sdd-rules.md` fallback unless `RULES_DIR` overrides, `-Clean` migration, surgical `-Uninstall` / `-u` keeping sibling workspaces intact) |
| `modes/sdd-assistant.yaml` | Custom Bob mode definition (**897 lines**; literal `|-` YAML block scalars for `whenToUse`/`customInstructions`; DRY consolidated `SUBAGENT DELEGATION` with bounded `C-20` small-edit clause, `NORMATIVE RULES`, **Gate Pre-Approval Handoff** for named gates `GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE`, **Runner Input Derivation** incl. `branch` for headless Step 1.5 inference, **Headless Delegated Execution**, compact 5-row `STANDALONE OPERATIONS` quick-dispatch table + concise GitHub issue ops note, and authoritative `Abbreviated walkthroughs` banner + Examples 1/2/4; `"create a GitHub issue"` / `"label and assign issue"` `whenToUse` triggers; caller-supplied `date` across `9/9` `sdd-spec-author`/`sdd-snapshot-agent` spawns; OS-aware `D-06` concurrency pre-check in Task Planning; zero hardcoded `default: main` in Release Pipeline; 5-input Code Review (`blocking_findings`/`non_blocking_findings`) & lossless verdict translation; **GitHub Issue-to-Plan** workflow incl. Step 1 `milestone`, Step 3b `requirements.md` Mode 2 + opt-in `DEC-P<NN>-<XX>` via `sdd-spec-author` (`C-05`/`D-06`), Step 5b active-phase `Insert-Task` via `sdd-phase-planner` → `sdd-spec-validator`, & Step 6 `status:*`/legacy fallback parent-only transition; Bootstrap `sdd-spec-validator` audit & five-stage Release Pipeline Purpose wording; optional `phase` + active/frozen/no-`specs/` prerequisites & conflict-free release/rotation orderings; Workflow 5 Stage 1 `--with-issues` parallel pairing keeping `sdd-spec-validator` offline, Stage 2 parent-side `gh-workflows-runner` closeout audit, & Completion `#149` promotion pointer; Knowledge Capture owners incl. `D-21` & OS-aware portable `sdd-rules.md` sync; inline 3-tier + meta `AVAILABLE SKILLS` across 23 skills incl. `sdd-plan` multi-persona `[delegated: sdd-spec-author (root specs/plan.md) / sdd-phase-planner (phase plan.md)]`; `sdd-tasks` Stage 3 parent `[x]` `C-20` exception; simplified `sdd-spec-validator` spawns; Task Execution `--no-pr`/`--base` Inputs + Stage 5 `diff_range`/deferred merge, Stage 2 `run_full_suite: false` with `qa-runner-*` fallback, Stage 3 `scope: "commit-lint"` + `blocking_issues`/`FAIL` `GATE-COMMIT` block, split `task-verifier` (`overall_status`) vs. `qa-runner-*` (`blocking_issues` non-`null`) fail-fast criteria, numeric `T03-01`, & conditional `GATE-PUSH` (`C-19`) paired with `GATE-MERGE` (`C-17`) for `--strategy rebase`; Shared Stage 0 + Two-Phase Release Pipeline with sole Stage 1 `CHANGELOG.md` writer, Stage 2 conditional `GATE-PUSH` (`C-19`) for `--strategy rebase`, & Stage 4 verify-only/cleanup; `allowedSubagents:` 19 entries = 17 custom + `explore`/`general`; `use_skill(skill_name: ...)` contract; workspace-first rule/agent resolution; DRY cross-platform Linux/macOS + Windows/PowerShell parity) |

## Key Directories

| Directory | Contents |
|-----------|---------|
| `skills/` | 23 skill directories, each with a `SKILL.md` |
| `templates/` | Canonical authoring templates (`templates/skills/`, `templates/modes/`) |
| `agent_personas/` | 17 agent persona Markdown files |
| `rules/` | 1 consolidated rule file (`sdd-rules.md` — **155 lines**, 95 rules in `- (Letter-##)` prefix format with Pass-4-safe 4-row header lookup table: 50 always-on across 4 general SDD sections incl. `S-25`–`S-27`/`S-30` & `D-08` + 45 conditional across 3 `###` sub-headings in `Skills-Repository Rules (Conditional)` incl. `S-20`–`S-24` with advisory `S-22`) |
| `specs/` | SDD specification documents (constitution, plan, tasks, validation, decisions …) |
| `scripts/` | Release automation and CI helpers |
| `docs/` | User-facing reference docs (`INSTALL.md`, `ARCHITECTURE.md`) |
| `modes/` | Custom Bob mode YAML |
| `release-notes/` | Ephemeral release notes (`RELEASE_NOTES.md`); not kept long-term |
| `.github/workflows/` | GitHub Actions CI/CD workflows |

## Conventions an Agent Must Know

- **Version management:** All `SKILL.md` `metadata.version` fields must match `VERSION`
  exactly. Use `scripts/sync-skill-versions.sh` to propagate a version bump.
- **Commit style:** All 11 standard Conventional Commits types per `S-26` (`feat`, `fix`, `docs`,
  `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`).
  Branch naming (`S-25` / `D-23`): `feature/<task-id-lowercase>` for per-task PRs,
  `phase/<NN>-<slug>` / `feature/phase-<NN>` for branch-per-phase PRs (supports `--no-pr`
  intermediate commits, configurable `--base <branch>`, `--strategy rebase|squash|merge`, and
  Step 1.5 branch-name inference via `^(feature/)?phase[-/]?0*([0-9]+)`), and canonical
  non-task branches: `docs/<slug>` (spec/docs/bootstrap/knowledge capture),
  `chore/phase-<NN>-closeout` (post-merge closeout), and `release/v<X.Y.Z>` (release
  preparation). On concurrent phase branches, follow the conflict-avoidance guardrails
  (disjoint ownership, phase-scoped IDs, shared-root-file deferral, periodic base sync,
  `merge`/`squash` for divergent phase PRs, `git worktree` isolation) and use two-stage
  `sdd-rotate-phase --stage phase-branch|post-merge`.
- **No direct pushes to `main` (or `<base-branch>`) & force-push rule (`C-02`):** All changes
  go through a PR unless the user explicitly approves a direct push (SDD doc-only commits
  only). `--force` / `-f` is forbidden; `--force-with-lease` is permitted only on personal
  task/phase branches after explicit `GATE-PUSH` (`C-19`) approval naming the branch (never on
  `<base-branch>`).
- **Spec authority:** `specs/constitution.md` is the normative policy document. When any rule
  here conflicts with `constitution.md`, `constitution.md` wins.
- **Critical rules & prefix format:** `rules/sdd-rules.md` (**155 lines**) consolidates all **95 normative
  rules** in canonical leading-prefix bullet format (`- (Letter-##) <Rule-definition>`, zero
  trailing suffix IDs, with a Pass-4-safe 4-row Markdown prefix lookup table in the header) —
  **50 always-on** across 4 general SDD sections (**Critical Rules (Highest Precedence)**
  `C-00`–`C-20` incl. bounded `C-20` small-edit clause, Code Style `S-25`–`S-27`/`S-30` incl.
  11-type `S-26`, Testing `T-07`–`T-10` with `Validation block` in `T-10`, and Documentation &
  Process `D-03`/`D-04`/`D-06`–`D-18`/`D-21`–`D-26` incl. `D-03` `(resolved per D-22)` /
  `T02-01` and always-on `D-08` next to `D-09`) plus **45 conditional** rules organized under
  3 `###` sub-headings in the 5th **`## Skills-Repository Rules (Conditional)`** section (single
  canonical trigger excluding `.bob/`, `~/.bob/`, `$HOME\.bob\`, OS-aware `D-08`/`D-09` vs.
  `D-01`/`D-02`/`D-05`/`D-19`/`D-20` boundary sentence, incl. relocated `S-20`–`S-24` keeping
  `S-22` advisory, `S-15` `set -euo pipefail` with `set -uo pipefail` aggregator exception +
  PowerShell strict mode, and `T-05`/`T-06` excluding `./.bob/*`).
  Task IDs use canonical zero-padded numeric `T<NN>-<XX>` grammar across all runtime assets.
  Critical Rules override all other sections on conflict (`C-00`). `C-02` allows
  `--force-with-lease` only on personal task/phase branches after `GATE-PUSH` (`C-19`) approval
  naming the branch, `C-14` opens PRs via `git-workflows` / `gh pr create` after `GATE-PR` (`C-16`),
  `D-22` defines the single canonical **5-step `<base-branch>` resolution ladder** (explicit →
  PR `baseRefName` → `specs/constitution.md` → `symbolic-ref`/`origin/main`/`origin/master`/local
  `main`/`master` → halt & ask or `comment`/`blocked` in read-only subagents), `D-15` requires
  `none (<reason>)` when no commit SHA or PR URL exists, `D-24` enforces a universal
  `<= 1,000`-line ceiling on all active/new `specs/phases/phase-<NN>/{plan,tasks}.md`
  (pre-existing `Status: 🔒 Frozen` phases exempt), `D-25` Step 1.5 requires explicit
  `--phase <NN>` for `chore/phase-<NN>-closeout` and `docs/phase-<NN>-plan`, and `D-25` Step 4
  defines the 4-state missing-`specs/` precondition (uninitialized, constitution-only,
  phase-only, both present) with 4 standalone/read-only exceptions. DRY cross-platform
  Linux/macOS + Windows/PowerShell command/path parity applies across `rules/`, `modes/`,
  `agent_personas/`, and `skills/`.
- **Custom mode & `allowedSubagents:` delegation:** `modes/sdd-assistant.yaml` (**897 lines**, literal `|-` YAML block scalars for `whenToUse`/`customInstructions`)
  keeps only critical orchestrator rules inline, DRYly consolidates `NORMATIVE RULES` (skipping
  redundant `read_file` if already injected as a project rule, loading workspace-first
  `.bob/rules-sdd-assistant/sdd-rules.md` with global fallback
  `~/.bob/rules-sdd-assistant/sdd-rules.md`, failing with actionable install commands if
  absent from both), `SUBAGENT DELEGATION` (`C-20`, with bounded small-edit inline clause),
  **Gate Pre-Approval Handoff** (named gates `GATE-COMMIT`, `GATE-PUSH`, `GATE-PR`, `GATE-MERGE`, `GATE-RELEASE` exact payload + invalidation), **Runner Input
  Derivation** (explicit named inputs incl. `branch` for headless Step 1.5 inference, `scope: "pre-merge"`/`"all"`, `run_full_suite: true`,
  JSON failure fields), **Headless Delegated Execution**, compact 5-row `STANDALONE OPERATIONS`
  quick-dispatch table (plus concise GitHub issue ops note), `"create a GitHub issue"` /
  `"label and assign issue"` `whenToUse` triggers, explicit Knowledge Capture owners (incl.
  `D-21` & OS-aware portable `sdd-rules.md` sync), optional `phase` input + active/frozen/no-`specs/`
  prerequisites & conflict-free release/rotation orderings, and authoritative `Abbreviated walkthroughs`
  banner + Examples 1/2/4; tags all 23 `AVAILABLE SKILLS` inline across 3 execution tiers + meta
  tier (incl. `sdd-plan` multi-persona `[delegated: sdd-spec-author (root specs/plan.md) / sdd-phase-planner (phase plan.md)]`, with explicit `C-20` Stage 3 parent inline exception on `sdd-tasks` as sole owner of
  `[x]` + dated `**Task record:**`), supplies caller `date` across `9/9`
  `sdd-spec-author`/`sdd-snapshot-agent` spawns, runs an OS-aware `D-06` concurrency pre-check
  in Task Planning, simplifies all 6 `sdd-spec-validator` spawns (no mandatory
  `wc -l`/`Measure-Object -Line` pre-computation), pairs Shared Stage 0 with 1-line landing
  pointers, supports 5-input Code Review (`blocking_findings`/`non_blocking_findings`) with lossless verdict translation, includes the
  **GitHub Issue-to-Plan** workflow/triggers (Step 1 `milestone`, Step 3b `requirements.md` Mode 2
  + opt-in `DEC-P<NN>-<XX>` via `sdd-spec-author` with `C-05`/`D-06`, Step 5b active-phase
  `Insert-Task` via `sdd-phase-planner` → `sdd-spec-validator`, Step 6 `status:*`/legacy fallback
  parent-only), updates Workflow 5 (Stage 1 `--with-issues` parallel pairing keeping
  `sdd-spec-validator` offline, Stage 2 parent-side `gh-workflows-runner` closeout audit, Completion
  `#149` promotion pointer), updates Bootstrap (`audited by sdd-spec-validator`) & Release
  (`five-stage pipeline`) Purpose wording, orders Task Execution (`--no-pr`/`--base`
  Inputs, numeric `T03-01`, Stage 2 `run_full_suite: false` with `qa-runner-*` `scope: "all"` /
  `run_full_suite: true` fallback, Stage 3 `scope: "commit-lint"` + `blocking_issues`/`FAIL`
  `GATE-COMMIT` block before `GATE-COMMIT` → `GATE-PUSH` → conditional `GATE-PR` `--no-pr`, Stage 5 `diff_range` /
  deferred merge), and defines a repo-agnostic Two-Phase Release Pipeline (zero hardcoded
  `default: main`; Stage 1 `release-prepare` + dual-file `release-changelog-validator` as sole
  `CHANGELOG.md` writer; Stage 2 conditional `GATE-PUSH` `C-19` paired with `GATE-MERGE` `C-17` for
  `--strategy rebase`; Stage 4 `release-publish` verify-only OS-aware checks, post-publish QA
  delegation, and artifact cleanup only). It resolves agents workspace-first from `.bob/agents/`
  with global fallback `~/.bob/agents/`, declares **19 entries** in IBM Bob's native
  `allowedSubagents:` flat multi-line YAML block-list (`17` custom personas from
  `agent_personas/` + `2` built-in Bob agents `explore` and `general` for ad-hoc/exploration
  delegation only; enforced by `ci-validate-personas.sh` Check 4), uses
  `use_skill(skill_name: "<skill>")` with prose parameters, and enforces mandatory per-workflow
  subagent delegation (`C-20`) passing `name: "<persona>"` with the required opener (`Act as
  the <agent_persona_name> agent persona.`) and precedence over generic inline defaults.
- **SKILL.md edits:** Read the file first; use `apply_diff` for targeted patches; never
  rewrite the full body without explicit user instruction.
- **Managed skill directories:** Modifications to the 23 managed skill directories listed in
  `specs/constitution.md §7.5` require activating the `skill-creator` skill first (except when
  editing `skills/skill-creator/` itself — loop-prevention exception; validate directly with
  `scripts/validate-skill.sh skills/skill-creator`).
- **Agent persona edits:** Modifications to `agent_personas/` (custom-agent Markdown `.md`
  files with YAML frontmatter) require activating the `subagent-creator` skill first (see
  `specs/constitution.md §7.6`) and passing `scripts/ci-validate-personas.sh`.

## Primary Workflow Scripts

| Script | Purpose |
|--------|---------|
| `scripts/sync-skill-versions.sh` | Patch `metadata.version` in all SKILL.md files |
| `scripts/validate-skill.sh` | Validate a single skill directory (Checks 1–10) |
| `scripts/validate_agent.py` | Validate an agent persona Markdown file (official Bob schema) |
| `scripts/ci-validate-personas.sh` | Validate all agent personas (parity, Bob schema, `skill` group, `modes/sdd-assistant.yaml` `allowedSubagents:` parity Check 4 allow-listing built-in `explore` and `general`) |
| `scripts/ci-lint.sh` | Lint `SKILL.md` (Passes 1–2), universal active/new-phase line cap (Pass 3), `rules/sdd-rules.md` prefix format (Pass 4), and 3-class post-install portability across 227 files incl. unguarded `rules/sdd-rules.md` & `\bgates?\s*[1-5]\b` guard (Pass 5: 42 primary runtime + 185 skill support, incl. `skills/gh-cli-workflows/templates/issue-remediation-plan.md`) |
| `scripts/ci-test.sh` | CI test runner (`validate` incl. `gh-cli-workflows` + `test_gh_scripts.sh` `21/21`, automated `37`-file `skills/*/evals/*.json` JSON/schema validation, `git-workflows/scripts/test_validate_commit.sh` `24/24`, `git-workflows/scripts/test_clean_branches.sh` `14/14`, and `scripts/tests/test_install_uninstall.sh` `76/76` incl. multi-line round-trip tests, `personas`, `syntax` incl. `install.sh`, `test_install_uninstall.sh`, `skills/{gh-cli-workflows,git-workflows}/scripts/*.sh`, `python3 -m py_compile` on `skills/gh-cli-workflows/scripts/issue_triage_summary.py`, and conditional `pwsh` AST check on `install.ps1`) |
| `scripts/ci-validate.sh` | Full CI validation suite |
| `scripts/release.sh` | End-to-end release automation (supports `--dry-run` with `run_sync --dry-run` propagation; defaults to `GH_HOST=github.com`) |

## AGENTS.md Update Policy

Whenever a structural change to this repository is merged — adding, removing, or renaming a
skill directory, agent persona, rule file, or top-level entry point — the relevant scoped
`AGENTS.md` file(s) must be updated in the **same PR** as the structural change. See
`specs/constitution.md §9` for the governance rule.
