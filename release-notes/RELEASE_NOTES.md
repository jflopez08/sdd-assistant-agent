## [v1.28.0] - 2026-12-24

### Added
- **`specs/decisions.md` (`DEC-P34-01`–`DEC-P34-06`)** — accepted ADRs narrowing `sdd-phase-planner` to `create | update` (`DEC-P34-01`), merging `sdd-status-analyzer` into `sdd-spec-validator` with `scope: "status-only"` and Step 1.5 inference (`DEC-P34-02`), consolidating the 3 `release-preflight-*` personas into language-agnostic `release-preflight-checker` (`DEC-P34-03`), introducing `task-reviewer`, `task-verifier`, and `task-implementer` with least-privilege `groups:` (`DEC-P34-04`), adopting IBM Bob's native `allowedSubagents:` flat list and mandatory per-workflow subagent delegation in `modes/sdd-workflower.yaml` for `MINOR` release `v1.28.0` (`DEC-P34-05`), and consolidating non-critical mode rules into `rules/sdd-rules.md` in canonical `- (Letter-##)` prefix format (`DEC-P34-06`).
- **Consolidated `agent_personas/release-preflight-checker.md` (`SPEC-183`)** — replaces the 3 single-command `release-preflight-*` wrappers with one language-agnostic preflight persona accepting `version`, optional `scope` (`clean-tree | tag-check | test-suite | all`), and optional `test_command` with dynamic project test discovery per `D-22`.
- **3 new task lifecycle personas (`SPEC-184`)** — added `agent_personas/task-reviewer.md` (strictly read-only 5-dimension PR/diff reviewer aligned with `task-merge`; `groups: read, execute, skill`), `agent_personas/task-verifier.md` (language-agnostic task Verification block and test-suite runner aligned with `task-verify`; `groups: read, execute, skill`), and `agent_personas/task-implementer.md` (full single-task implementation persona aligned with `task-implement` with least-privilege `groups: read, edit, execute, mcp, skill, todo`, explicitly excluding `mode`, `subagent`, `subtask`, and `workflow`, and forbidding unconfirmed git commits, pushes, tags, or PR mutations). Net repository totals remain **20 skills**, **15 agent personas**, and **1 rule file**.

### Changed
- **Upgrade Guide (`RSK-P34-01`) — REQUIRED action when upgrading from `v1.27.0`:** run the installer with `--clean` (macOS/Linux) or `-Clean` (Windows) to remove all 4 retired agent personas and prevent stale subagent listings from shadowing the consolidated personas:
  ```bash
  # macOS / Linux
  ./install.sh --clean
  ```
  ```powershell
  # Windows (PowerShell)
  .\install.ps1 -Clean
  ```
  **Manual fallback (if upgrading without `--clean` / `-Clean`):**
  ```bash
  # macOS / Linux
  rm -f ~/.bob/agents/sdd-status-analyzer.md \
        ~/.bob/agents/release-preflight-clean-tree.md \
        ~/.bob/agents/release-preflight-tag-check.md \
        ~/.bob/agents/release-preflight-test-suite.md
  ```
  ```powershell
  # Windows (PowerShell)
  Remove-Item -Force -ErrorAction SilentlyContinue `
    "$env:USERPROFILE\.bob\agents\sdd-status-analyzer.md", `
    "$env:USERPROFILE\.bob\agents\release-preflight-clean-tree.md", `
    "$env:USERPROFILE\.bob\agents\release-preflight-tag-check.md", `
    "$env:USERPROFILE\.bob\agents\release-preflight-test-suite.md"
  ```
  **Retired personas removed by `--clean` / `-Clean` (4 total):**
  - `~/.bob/agents/sdd-status-analyzer.md` → replaced by `~/.bob/agents/sdd-spec-validator.md` (`scope: "status-only"`)
  - `~/.bob/agents/release-preflight-clean-tree.md`, `release-preflight-tag-check.md`, `release-preflight-test-suite.md` → replaced by `~/.bob/agents/release-preflight-checker.md`
  - Note: on Windows, paths live under `%USERPROFILE%\.bob\`. Upgrades from `v1.26.0` or earlier also remove the 7 Phase 33 retired artifacts and 4 Phase 32 retired skills.
- **SDD persona consolidation (`SPEC-182`)** — narrowed `agent_personas/sdd-phase-planner.md` to `create | update` for `plan.md`, `tasks.md`, and `validation.md` only (making `sdd-snapshot-agent.md` the sole owner of phase closeout and `notes.md`); merged `sdd-status-analyzer` into `agent_personas/sdd-spec-validator.md` by adding `scope: "status-only"`, Step 1.5 branch-name phase inference (`^(feature/)?phase[-/]?0*([0-9]+)`), and `tasks`/`in_progress_ids`/`next_pending_id` fields in `## Output Constraints`.
- **`modes/sdd-workflower.yaml` upgrade (`SPEC-186`)** — replaced the prose `**SDD LIFECYCLE AGENT PERSONAS (15):**` list with IBM Bob's official mode-level `allowedSubagents:` flat multi-line YAML block-list (15/15 exact parity with `agent_personas/`), adopted mandatory per-workflow subagent delegation (`C-20`) with the required opener (`Act as the <agent_persona_name> agent persona.`) across all defined workflows in `customInstructions` (keeping `skills/` subagent-free per `DEC-P31-01`), and trimmed inline mode rules to the most critical orchestrator rules only, deferring all 95 normative rules to `rules/sdd-rules.md`.
- **Consolidated & prefix-formatted `rules/sdd-rules.md` (`SPEC-185`)** — absorbed non-critical rules from `modes/sdd-workflower.yaml` by appending `C-20` and `D-24`–`D-26` without renumbering any existing rule ID (**95 rules** total: `C-00`–`C-20`, `S-01`–`S-33`, `T-01`–`T-15`, `D-01`–`D-26`), and reformatted 100% of rule bullets to canonical leading-prefix format `- (Letter-##) <Rule-definition>` (zero trailing suffix IDs).
- **Installers, governance & documentation refresh (`SPEC-187`)** — updated `install.sh --clean` and `install.ps1 -Clean` for the 4 retired personas with replacement hints; amended `specs/constitution.md` to v1.19 (§2.5, §7.6); refreshed `AGENTS.md`, `agent_personas/AGENTS.md`, `rules/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `docs/INSTALL.md`, `specs/spec-index.md` (`SPEC-182`–`SPEC-187` implemented; `SPEC-026`, `SPEC-033`, `SPEC-147` marked `Superseded`), and `specs/risk-register.md` (`RSK-P34-01`–`RSK-P34-06` mitigated).
- **`VERSION` & `skills/*/SKILL.md`** — bumped `VERSION` to `1.28.0` and synchronized `metadata.version: "1.28.0"` across all 20 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh`.

### Removed
- **4 retired agent personas (`SPEC-182`, `SPEC-183`)** — removed `agent_personas/sdd-status-analyzer.md` (merged into `sdd-spec-validator.md`) and `agent_personas/release-preflight-clean-tree.md`, `agent_personas/release-preflight-tag-check.md`, and `agent_personas/release-preflight-test-suite.md` (consolidated into `release-preflight-checker.md`; net bundle remains 15 personas).
- **Redundant inline mode sections (`SPEC-185`, `SPEC-186`)** — removed the prose `**SDD LIFECYCLE AGENT PERSONAS (15):**` inventory and duplicated non-critical operating/search rules from `modes/sdd-workflower.yaml` (superseded by `allowedSubagents:` and `rules/sdd-rules.md`).
