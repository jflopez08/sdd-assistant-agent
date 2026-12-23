# Phase 29 Notes — Skill Template Audit, Mandatory Rules Standardization & Template Alignment

> Snapshot created at phase close: 2026-12-23.

## Summary

Phase 29 audited all 20 skills under `skills/` against the canonical templates in `templates/skills/`, established zero-exemption universal skill standards (`## ⚠️ Mandatory Rules`, `ask_followup_question`, `## Subagent Delegation` for `uses_subagents: true` skills, `## Operating Assumptions`, bottom-placed `## Companion Skills and Agent Personas`, ≤ 500-line `SKILL.md` budget, skill `README.md`, and `references/*.md` `## Contents` TOCs), aligned all 13 `references/subagent-guide.md` files, extended local and CI validation (`scripts/validate-skill.sh` Checks 1–13, dynamic 20-skill discovery in `scripts/ci-validate.sh`, and `scripts/**` trigger in `.github/workflows/skill-lint.yml`), refreshed governance and repository documentation, and prepared release `v1.23.0`. The phase comprised 15 tasks (`T29-01` through `T29-15`) across 7 workstreams (A through G).

## Key Deliverables

- **Workstream A — Full Skill-vs-Template Audit & Gap Matrix (`T29-01`, `T29-02`):** Authored `specs/t29-01-skill-template-audit.md` auditing all 20 skills across mandatory rules, `spawn_subagent` usage, frontmatter, structure, line budget, `README.md`, and `references/*.md`. Recorded `DEC-P29-01` through `DEC-P29-03` in `specs/decisions.md` and locked the 20-skill Confirmed Adoption Scope matrix before editing any skill files.
- **Workstream B — Mandatory Rules & Subagent Delegation Standardization (`T29-03`, `T29-04`, `T29-05`):** Added canonical `## ⚠️ Mandatory Rules` tables (including mandatory `ask_followup_question`) across all 20 `skills/*/SKILL.md` files. Added bold mandatory `spawn_subagent` offload rows and `## Subagent Delegation` sections (inline prohibition, canonical call block, persona check, verification, single re-delegation, max-2-attempts fallback) across all 13 `uses_subagents: true` skills. Resolved the `quick-commit` mismatch per `DEC-P29-01` by delegating to `quick-commit-agent` and removing 6 `agent_personas/` path leaks from its `subagent-guide.md`. Verified all 7 `uses_subagents: false` skills contain zero `spawn_subagent` calls in their `SKILL.md` bodies and state `N/A — this skill runs entirely in the main context.`
- **Workstream C — `SKILL.md` Structure, Frontmatter & Line-Budget Alignment (`T29-06`, `T29-07`):** Normalized frontmatter field order, `## Operating Assumptions`, variant-specific sections (`SKILL.core.md` for 12 pipeline skills, `SKILL.specialized.md` for 5 specialist skills, `SKILL.md` base for 3 skills), bottom-placed `## Companion Skills and Agent Personas` (moved from top in `task-merge/SKILL.md`), and portability (zero `skills/core/` or `skills/specialized/` paths, zero cross-skill relative links, resolved 9 broken `references/*.md` links in `github-cli`). Extracted verbose prose into 5 new `references/*.md` files across `rust-qa` (515→334L), `skill-creator` (504→329L), `persona-creator` (499→423L), `python-qa` (499→305L), and `go-qa` (481→284L); every `SKILL.md` now sits at ≤ 500 lines (max 456L: `github-cli`).
- **Workstream D — `references/` & Skill Directory Structure Alignment (`T29-08`, `T29-09`, `T29-10`):** Aligned all 13 active `references/subagent-guide.md` files with `templates/skills/references/subagent-guide.md` (persona-name-only inventories, mandatory `When to Spawn` wording, max-2-attempts failure fallbacks, intact canonical openers). Updated 80 existing `references/*.md` files (converting 10 `## Table of Contents` headings and fixing 3 broken `#anchor` links) so all 119 pre-existing files plus 16 new reference guides achieve 135/135 `## Contents` TOC coverage (727/727 TOC `#anchor` links verified valid in `T29-09`). Authored 18 new files in `T29-10`: 9 `references/troubleshooting.md`, 3 `references/companion-skills.md`, 4 repo-adapted `references/file-output.md`, and 2 skill READMEs (`skills/persona-creator/README.md`, `skills/skill-creator/README.md`).
- **Workstream E — Validation & CI Alignment (`T29-11`, `T29-12`):** Extended `scripts/validate-skill.sh` with Checks 11–13 (`## ⚠️ Mandatory Rules` + `ask_followup_question`, `## Subagent Delegation` / `spawn_subagent` parity with `uses_subagents`, and `## Contents` TOCs across `references/*.md`) and upgraded Check 9 to hard-fail. Added `--dry-run` and conditional `--system-site-packages` PyYAML venv optimization across `validate-skill.sh`, `ci-lint.sh`, and `ci-validate.sh`. Replaced the hardcoded 17-skill list in `scripts/ci-validate.sh` with dynamic 20-skill discovery. Added `scripts/**` path trigger to `.github/workflows/skill-lint.yml`. Verified `ci-lint.sh` (20/20), `ci-validate.sh` (20/20), `ci-validate-openers.sh` (6/6 self-test, 14/14 guides), `ci-test.sh` (20/20 + 11/11 syntax), `validate-skill.sh` (20/20; 4/4 negative fixtures exit 1), and `validate_agent.py` (13/13).
- **Workstream F — Documentation & Governance Refresh (`T29-13`, `T29-14`):** Updated `specs/constitution.md` (v1.11) and `skills/AGENT.md` to codify `templates/skills/` flat-layout adaptation, `## ⚠️ Mandatory Rules`, `## Subagent Delegation`, `README.md`, and `## Contents` TOCs. Refreshed `README.md`, `AGENT.md`, `docs/ARCHITECTURE.md` (removing stale `external-references/` and `new-skill-candidates.md` references), `specs/requirements.md` (`v1.23.0`), `specs/spec-index.md` (`SPEC-153`–`SPEC-157` promoted to `Implemented`), and `specs/risk-register.md` (`R-20`–`R-23` mitigated with `V-R20`–`V-R23` evidence).
- **Workstream G — Release Rotation for `1.23.0` (`T29-15`):** Bumped `VERSION` to `1.23.0`, synchronized all 20 `skills/*/SKILL.md` files via `scripts/sync-skill-versions.sh`, updated and validated `release-notes/RELEASE_NOTES.md` and `CHANGELOG.md`, marked Phase 29 `✅ Complete` across `specs/plan.md`, `specs/tasks.md`, and `specs/validation.md`, archived frozen snapshot to `specs/phases/phase-29/`, and updated `specs/phases/README.md`. Local annotated tag `v1.23.0` is prepared with the `T29-15` commit; GitHub Actions `release.yml` publishes on tag push post-merge.

## Decisions Recorded

- **`DEC-P29-01`** — Kept `uses_subagents: true` in `skills/quick-commit/SKILL.md`, added mandatory `spawn_subagent` delegation to `quick-commit-agent`, and removed 6 `agent_personas/` file path leaks from `skills/quick-commit/references/subagent-guide.md`.
- **`DEC-P29-02`** — Applied universal template invariants across all 20 skills with **zero per-skill exemptions** in `scripts/validate-skill.sh`; assigned template variants (12 `SKILL.core.md`, 5 `SKILL.specialized.md`, 3 `SKILL.md` base); scoped `references/file-output.md` to 4 artifact-writing skills (`sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `release-prepare`); deferred duplicate `skills/git-workflows/reference/` cleanup.
- **`DEC-P29-03`** — Preserved the flat `skills/<name>/` directory layout across the repository (no migration to `skills/core/` or `skills/specialized/`) and left `templates/skills/` unmodified in Phase 29 to preserve upstream provenance.

## Deviations

- **Pre-existing `SKILL.md` counts vs. Phase 29 baseline:** Between `T29-01` planning and `T29-07` execution, adding required sections pushed `rust-qa` (515L) and `skill-creator` (504L) briefly over 500 lines and `persona-creator`/`python-qa` to 499L; `T29-07` extracted verbose prose across 5 skills (`rust-qa`, `skill-creator`, `persona-creator`, `python-qa`, `go-qa`) to restore generous headroom below 500 lines.
- **Line-count bump from `T29-10` intro links:** Adding 3 relative reference links to `skills/github-cli/SKILL.md` raised its final count from 453L (recorded in `T29-07`) to 456L — still well within the 500-line cap.
- **Duplicate `skills/git-workflows/reference/` directory:** Intentionally left untouched in Phase 29 per `DEC-P29-02` to avoid breaking unverified external references.
- **No planned tasks were dropped:** All 15 tasks (`T29-01` through `T29-15`) completed successfully.

## Lessons Learned

### What Went Well

- Running `T29-01` and locking `DEC-P29-01`–`DEC-P29-03` in `T29-02` before editing any `skills/` files prevented mid-flight scope churn and enabled zero-exemption enforcement in `scripts/validate-skill.sh`.
- Extracting verbose prose into linked `references/*.md` files kept `SKILL.md` bodies concise and scannable while preserving complete procedural and schema fidelity.
- Adding `--system-site-packages` conditional PyYAML venv handling and dynamic 20-skill discovery in `ci-validate.sh` eliminated hardcoded skill-list drift and sped up local/CI validation runs.
- Adding `scripts/**` to `.github/workflows/skill-lint.yml` ensures future validator changes cannot merge untested.

### What Could Improve

- Earlier automated heading-anchor verification would have caught the 3 broken `#anchor` links and 10 non-canonical `## Table of Contents` headings prior to `T29-09`.
- Legacy per-skill validator scripts (`skills/*/scripts/validate_skill.py`) drift silently when the repository root validator evolves; consolidating or fixing them eliminates confusion when running validators directly inside a skill directory.

### Technical Insights

- Treating `templates/skills/` variants as structural blueprints while strictly preserving flat `skills/<name>/` paths gives full template conformance without breaking installers, user invocations, or external links.
- Enforcing `uses_subagents` parity against the actual `SKILL.md` body (`## Subagent Delegation` + `spawn_subagent` presence vs. absence) prevents subtle contract drift like the `quick-commit` mismatch from reappearing.

## Metrics

- Tasks completed: 15 (`T29-01` through `T29-15`)
- Workstreams: 7 (A, B, C, D, E, F, G)
- Skills: 20 (all synchronized to `metadata.version: "1.23.0"`; 13 `uses_subagents: true`, 7 `uses_subagents: false`; 20/20 have `README.md`; max `SKILL.md` length 456 lines)
- Agent personas: 13 (`validate_agent.py` 13/13 pass; `agent_personas/AGENT.md` accounts for the 14th Markdown file in `agent_personas/`)
- Reference files: 135 total across `skills/*/references/*.md` (135/135 carry `## Contents`; 13/13 active `subagent-guide.md` aligned; 14/14 guides pass `ci-validate-openers.sh`)
- New files in `T29-07` & `T29-10`: 5 extracted reference files + 18 new reference/README files (9 `troubleshooting.md`, 3 `companion-skills.md`, 4 `file-output.md`, 2 `README.md`)
- Validation checks: `scripts/validate-skill.sh` Checks 1–13 (20/20 pass, 4/4 negative fixtures exit 1); `ci-lint.sh` 20/20; `ci-validate.sh` 20/20 dynamic; `ci-validate-openers.sh` 6/6 self-test + 14/14 guides; `ci-test.sh` 20/20 + 11/11 syntax
- Decisions recorded: 3 (`DEC-P29-01`, `DEC-P29-02`, `DEC-P29-03`)
- Specs promoted to `Implemented`: `SPEC-153` through `SPEC-157`
- Risks mitigated: `R-20` through `R-23` (with `V-R20`–`V-R23` evidence)

## Follow-ups for Phase 30

- **Fix pre-existing `REPO_ROOT = SKILL_ROOT.parent` bug in 17 legacy `skills/*/scripts/validate_skill.py` wrappers:** All 17 legacy wrappers resolve `REPO_ROOT` one level too shallow (`skills/` instead of the repository root), causing path-resolution errors when invoked standalone; either fix the path calculation to `SKILL_ROOT.parent.parent` or delegate cleanly to `scripts/validate-skill.sh`.
- **Clean up deferred duplicate `skills/git-workflows/reference/` directory (singular):** Verify no external references or links still depend on the singular path, then merge any unique content into `skills/git-workflows/references/` and remove the duplicate directory (`DEC-P29-02`).
- **`templates/skills/` upstream wording cleanup:** Evaluate replacing upstream `support-troubleshooter-agent`, tiered `skills/<tier>/<name>/` wording, and support-domain examples in `templates/skills/` with `sdd-workflower-agent` flat-layout conventions (`DEC-P29-03`).
- Consider formalizing a registry or index document for custom modes similar to `specs/spec-index.md`, and evaluating automated CI freshness checks for scoped `AGENT.md` files (carried forward from Phase 28).
