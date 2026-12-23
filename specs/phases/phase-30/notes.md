# Phase 30 Notes — `persona-creator` → `subagent-creator` Rename, Bob Custom Agent Alignment & Persona CI Validation

> Snapshot created at phase close: 2026-12-23.

## Summary

Phase 30 renamed `skills/persona-creator/` to `skills/subagent-creator/` and migrated all active repository references, aligned `skills/subagent-creator/` (`SKILL.md`, `README.md`, `references/`, `scripts/`, `evals/`) with the official IBM Bob custom-agent documentation (`groups:` with all 10 valid tool groups, all 7 optional frontmatter fields, strict multi-line YAML block lists, full `core-concepts/tools` catalogue, `## Output Constraints`, and runtime/invocation behavior), migrated all 13 `agent_personas/*.md` files to the official Bob format (adding `skill` and explicit `use_skill("<skill-name>")` body guidance to all 7 skill-leveraging personas and keeping the 6 standalone personas minimal per `DEC-P30-03`), synchronized `scripts/validate_agent.py` with 21 unit tests and `scripts/ci-validate-personas.sh` (wired into `scripts/ci-test.sh`), added `.github/workflows/agent-persona-lint.yml`, refreshed governance and repository documentation, and prepared release `v1.24.0`. The phase comprised 14 tasks (`T30-01` through `T30-14`) across 6 workstreams (A through F).

## Key Deliverables

- **Workstream A — Rename `skills/persona-creator` → `skills/subagent-creator` & Reference Migration (`T30-01`, `T30-02`):** Renamed `skills/persona-creator/` to `skills/subagent-creator/` with git history preserved (`git mv`), updated internal skill identity (`name: subagent-creator`, `Subagent Creator`), self-references, scripts, and eval fixtures, and migrated all active repository references across root/scoped `AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`, `skills/skill-creator/`, `skills/sdd-plan-next-phase/`, `skills/sdd-rotate-phase/`, and `specs/` while leaving frozen historical snapshots and release logs untouched.
- **Workstream B — Enhance & Align `skills/subagent-creator` with Official Bob Documentation (`T30-03`, `T30-04`, `T30-05`):** Recorded `DEC-P30-01` (`## Output Constraints` standard with backward-compatible warning for `## Canonical output schema`) and `DEC-P30-02` (relax `description` colon rule to valid YAML parsing via `yaml.safe_load` with a soft warning only on raw unquoted single-line colons). Updated `SKILL.md` (455L ≤ 500L), `README.md`, and `references/*.md` to replace `tools:` with `groups:` (all 10 valid groups; removed undocumented `browser`), document all 7 optional frontmatter fields (`name`, `description`, `groups`, `modelTier`, `maxTurns`, `allowTools`, `denyTools`), enforce multi-line YAML block lists, place the complete `core-concepts/tools` catalogue in `references/tooling-and-evals.md`, replace legacy `new_task` references with `start_subtask`/`spawn_subagent`, and document runtime/invocation behavior (`@agent:<name>`, mode restrictions, precedence, workspace trust, reserved names `explore`/`general`, `Settings → Agents`). Updated `init_agent.py`, `validate_agent.py`, `grade_run.py`, `evals/evals.json`, and `evals/train.json`.
- **Workstream C — Update All 13 `agent_personas/*.md` Files & Clarify Skill Usage (`T30-06`, `T30-07`, `T30-08`):** Audited `release-qa-reviewer.md` and `sdd-snapshot-agent.md` against their calling skills and recorded `DEC-P30-03` confirming both remain standalone (no `skill` group). Migrated all 7 skill-leveraging personas (`gh-workflows-runner`, `git-workflows-runner`, `go-qa-runner`, `python-qa-runner`, `quick-commit-agent`, `release-changelog-validator`, `rust-qa-runner`) to multi-line `groups:` including `- skill`, explicit `use_skill("<skill-name>")` body guidance, zero `external-references/` paths, and `## Output Constraints`. Migrated all 6 standalone personas (`release-preflight-clean-tree`, `release-preflight-tag-check`, `release-preflight-test-suite`, `release-qa-reviewer`, `sdd-snapshot-agent`, `sdd-status-analyzer`) to multi-line `groups:`, least-privilege fields, and `## Output Constraints`.
- **Workstream D — Update `scripts/` & Add `.github/workflows/` Agent Persona Validation Workflow (`T30-09`, `T30-10`, `T30-11`):** Synchronized `scripts/validate_agent.py` identically with `skills/subagent-creator/scripts/validate_agent.py`, added 21 unit tests in `scripts/tests/test_validate_agent.py`, created executable `scripts/ci-validate-personas.sh` (parity check, schema validation 13/13, `use_skill(` ↔ `skill` group consistency 13/13) and wired it into `scripts/ci-test.sh` (`personas` and `all` targets), and added `.github/workflows/agent-persona-lint.yml` (`permissions: contents: read`, triggered on `pull_request` to `main` and `workflow_dispatch`).
- **Workstream E — Documentation & Governance Refresh (`T30-12`, `T30-13`):** Updated `specs/constitution.md` (v1.13), `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, and `scripts/AGENTS.md` to codify `subagent-creator`, the official Bob custom-agent schema, and `scripts/ci-validate-personas.sh`. Refreshed `README.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`, `specs/requirements.md` (`v1.24.0`), `specs/spec-index.md` (`SPEC-158`–`SPEC-163` promoted to `Implemented`), and `specs/risk-register.md` (`R-24`–`R-27`, `R-29` mitigated; `R-28` closed in `T30-14`).
- **Workstream F — Pull Request, Release Rotation & `v1.24.0` Tag (`T30-14`):** Bumped `VERSION` to `1.24.0`, synchronized all 20 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh`, updated and validated `release-notes/RELEASE_NOTES.md` and `CHANGELOG.md` (including explicit `~/.bob/skills/persona-creator` cleanup note per `R-28`), marked `R-28` mitigated (`V-R28` PASS), marked Phase 30 `✅ Complete` across `specs/plan.md`, `specs/tasks.md`, and `specs/validation.md`, archived frozen snapshot to `specs/phases/phase-30/`, and updated `specs/phases/README.md`. Phase 30 PR opening, CI verification (`skill-lint.yml`, `agent-persona-lint.yml`), merge to `main`, annotated tag `v1.24.0`, and `.github/workflows/release.yml` publication follow orchestrator handoff.

## Decisions Recorded

- **`DEC-P30-01`** — Standardized on `## Output Constraints` as the canonical final section heading in custom-agent prompts so IBM Bob's `Settings → Agents` editor preserves it; `validate_agent.py` emits a soft deprecation warning (not a hard error) when only legacy `## Canonical output schema` is present.
- **`DEC-P30-02`** — Relaxed the legacy hard error on any `:` in `description` in `validate_agent.py`; rely on `yaml.safe_load` for validity and emit a soft warning only when a raw single-line unquoted `description:` contains a colon after the key separator.
- **`DEC-P30-03`** — Kept `agent_personas/release-qa-reviewer.md` (`read`, `execute`) and `agent_personas/sdd-snapshot-agent.md` (`read`, `edit`) standalone without the `skill` group or `use_skill(...)` instructions because both operate solely on inline caller context and self-contained commands/writes.

## Deviations

- **`specs/constitution.md` version bumped to `1.13` (vs. `1.12` noted in `T30-12` text):** Reflects the actual prior constitution version on disk (`1.12`) when `T30-12` ran.
- **Pre-merge handoff for PR/tag steps in `T30-14`:** Matching the Phase 29 precedent, local release preparation, snapshot archival, and the full validation sweep are completed prior to committing and opening the PR; remote PR merge, `v1.24.0` tag push, and `.github/workflows/release.yml` publication are executed by the parent orchestrator / CI post-handoff.
- **No planned tasks were dropped:** All 14 tasks (`T30-01` through `T30-14`) completed their local execution scopes cleanly.

## Lessons Learned

### What Went Well

- Locking `DEC-P30-01` and `DEC-P30-02` early (`T30-03`) and `DEC-P30-03` before migrating personas (`T30-06`) prevented rework across `subagent-creator`, all 13 personas, and `validate_agent.py`.
- Enforcing raw-text block-list detection in `validate_agent.py` closes the subtle runtime pitfall where inline YAML lists (`groups: [read]`) parse validly under `yaml.safe_load` yet are silently ignored by IBM Bob.
- Keeping the exhaustive `core-concepts/tools` catalogue in `references/tooling-and-evals.md` preserved generous line-budget headroom in `skills/subagent-creator/SKILL.md` (455L ≤ 500L).
- Adding a `diff` parity check between `scripts/validate_agent.py` and `skills/subagent-creator/scripts/validate_agent.py` inside `scripts/ci-validate-personas.sh` guarantees CI and bundled skill validation never drift silently.

### What Could Improve

- A small number of legacy wording remnants (`## Canonical output schema` inside `skills/subagent-creator/references/schemas.md` eval example lines and minor description JSON wording in two release personas) survived initial migration sweeps — targeted follow-up grep checks on eval/schema fixture files catch these earlier.
- Confirming whether a persona (`release-qa-reviewer.md`) is actively invoked by its nominal calling skill (`release-publish`) should happen alongside persona audits so unused or unwired personas are tracked explicitly.

### Technical Insights

- Official IBM Bob custom-agent YAML requires strict multi-line block lists (`- item` per line) for `groups`, `allowTools`, and `denyTools`; inline arrays pass standard YAML parsers and must be checked against raw frontmatter text.
- Allowing custom/MCP tool names in `allowTools`/`denyTools` only when `mcp` is present in `groups:` preserves strict built-in tool validation without breaking dynamic MCP server integrations.

## Metrics

- Tasks completed: 14 (`T30-01` through `T30-14`)
- Workstreams: 6 (A, B, C, D, E, F)
- Skills: 20 (all synchronized to `metadata.version: "1.24.0"`; 20/20 have `README.md`; max `SKILL.md` length 456 lines — `github-cli`; `subagent-creator` 455 lines)
- Reference files: 135 across `skills/*/references/*.md`
- Agent personas: 13 (`agent_personas/*.md`, excluding `AGENTS.md` which is the 14th Markdown file): 7 skill-leveraging (`skill` group + `use_skill(...)`), 6 standalone; 13/13 pass `scripts/ci-validate-personas.sh` with 0 legacy `tools:` keys and 0 `external-references/` paths
- Unit tests: 21/21 pass in `scripts/tests/test_validate_agent.py`
- CI workflows: added `.github/workflows/agent-persona-lint.yml` (alongside existing `skill-lint.yml` and `release.yml`)
- Decisions recorded: 3 (`DEC-P30-01`, `DEC-P30-02`, `DEC-P30-03`)
- Specs promoted to `Implemented`: `SPEC-158` through `SPEC-163`
- Risks mitigated: `R-24` through `R-29` (with `V-R24`–`V-R29` evidence)

## Follow-ups for Phase 31

- **Minor wording cleanup in release persona descriptions:** Review and tighten the JSON wording in `agent_personas/release-qa-reviewer.md` and `agent_personas/release-changelog-validator.md` `description:` fields for clarity.
- **Update legacy example heading in `skills/subagent-creator/references/schemas.md`:** Update lines 117 and 119 from `## Canonical output schema` to `## Output Constraints` so eval fixture examples match `DEC-P30-01`.
- **Evaluate wiring `release-qa-reviewer` into `skills/release-publish`:** `DEC-P30-03` noted that `skills/release-publish/SKILL.md` and its `references/subagent-guide.md` currently only spawn the three `release-preflight-*` personas; decide whether `release-publish` should spawn `release-qa-reviewer` for post-publish verification or document it as standalone/manual.
- **Carried forward from Phase 29 (as still applicable):** Verify legacy `skills/*/scripts/validate_skill.py` `REPO_ROOT` resolution, evaluate deferred `skills/git-workflows/reference/` (singular) cleanup, evaluate `templates/skills/` upstream wording cleanup, and consider a custom-mode registry index plus automated CI freshness checks for scoped `AGENTS.md` files.
