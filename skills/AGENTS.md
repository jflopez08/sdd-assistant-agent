# sdd-assistant — Skills Directory

Companion orientation for agents working in `skills/`. Read this before creating, modifying,
or reviewing any skill. Normative rules live in
[`specs/constitution.md`](../specs/constitution.md) (§1.1, §1.3, §7.5), Phase 29 layout
decisions (`DEC-P29-02` universal invariants, `DEC-P29-03`), and Phase 31 subagent-free
decisions (`DEC-P31-01`, `DEC-P31-03` in [`specs/decisions.md`](../specs/decisions.md)).

## Directory Purpose

Each subdirectory in `skills/` holds a self-contained Bob skill (`SKILL.md`, `README.md`, and
`references/`). Skills live in a flat `skills/<skill-name>/` layout and never import or depend
on one another at runtime.

## Current Skill Inventory (23 skills)

| Directory | Skill Name | Category |
|-----------|-----------|----------|
| `gh-cli-workflows/` | gh-cli-workflows | Version Control (unified `references/issues.md`, single/multi-issue & milestone reading, ambiguity triage, portable `templates/issue-remediation-plan.md` & `templates/pr-body.md`, `status:*`/`type:*` + legacy labels, `in-progress` → close-with-SHA lifecycle, stdlib-only `scripts/issue_triage_summary.py` `907` lines via `python3`/`py -3` & `test_gh_scripts.sh` `21/21` offline tests, `5` `example_prompts`, headless `gh-workflows-runner` note; references `.bob/rules-sdd-assistant/sdd-rules.md`) |
| `git-workflows/` | git-workflows | Version Control (all-5 `S-25` Workflow 1 classification, dynamic protected branches, `GATE-COMMIT`/`GATE-PUSH`/`GATE-PR` handoff, count-free `D-25`, numeric `T<NN>-<XX>`, `C-14` via `git-workflows` / `gh pr create` after `GATE-PR` (`C-16`), `.bob/rules-sdd-assistant/sdd-rules.md`, Step 2 `[x]` confirmation, `branching.md` `Scope` column + `(resolved per D-22)` + `release/v<X.Y.Z>`/`chore/phase-<NN>-closeout`, harmonized `## Related Issues` / `C-04` lookup ladder / Bash+PowerShell `--body-file`, `D-22` `pr-body.md`, 11-type `S-26`, `set -euo pipefail` scripts incl. `clean_branches.sh` script-level `D-22` fallback + `test_validate_commit.sh` & `test_clean_branches.sh` `14/14`) |
| `qa-bash/` | qa-bash | Language QA |
| `qa-go/` | qa-go | Language QA |
| `qa-powershell/` | qa-powershell | Language QA |
| `qa-python/` | qa-python | Language QA |
| `qa-rust/` | qa-rust | Language QA |
| `release-prepare/` | release-prepare | Release (sole `CHANGELOG.md` writer + `release-notes/RELEASE_NOTES.md`, optional `README.md` `Current Version` row when present, `D-25` Step 2 + closed-issue enrichment, DRY Optional Scripts & Fallbacks table, `S-04` 3-part quoted semver) |
| `release-publish/` | release-publish | Release (verify-only OS-aware `VERSION & Clean-Tree Verification`, zero `git commit`/`--amend`, mode delegation to `release-preflight-checker`/`release-qa-reviewer`, `GATE-RELEASE`/`GATE-PUSH` handoff & OS-aware artifact cleanup via `rm -rf` / `Remove-Item`) |
| `sdd-constitution/` | sdd-constitution | SDD Lifecycle (Check-8-safe headless note, `D-25` Step 1.5) |
| `sdd-governance/` | sdd-governance | SDD Lifecycle (`DEC-P<NN>-<XX>` seeding, Check-8-safe headless note, `D-25` Step 1.5) |
| `sdd-plan/` | sdd-plan | SDD Lifecycle (`D-24` line-budget formula, `(#<N>)` & `DEC-P<NN>-<XX>` links, Check-8-safe headless note, `D-25` Step 1 explicit `--phase <NN>` note & Step 1.5) |
| `sdd-requirements/` | sdd-requirements | SDD Lifecycle (Check-8-safe headless note, `D-25` Step 1.5) |
| `sdd-rotate-phase/` | sdd-rotate-phase | SDD Lifecycle (`chore/phase-<NN>-closeout` post-merge, closeout audit, `Resolved Issues`, `#149` pointer, zero `CHANGELOG.md` writes, Step 7.2 `parent-only`, universal `D-24` line cap, `D-25` Step 1 explicit `--phase <NN>` note, headless `phase`/`branch` input sync with `sdd-snapshot-agent` Option A, Check-8-safe headless note) |
| `sdd-status/` | sdd-status | SDD Lifecycle (aligned with `sdd-spec-validator` allow-listed OS-aware checks, `--with-issues` 3-class drift audit, zero `CHANGELOG.md` writes, `--sync` `GATE-COMMIT`/`GATE-PUSH` handoff, numeric `T<NN>-<XX>`, Check-8-safe headless note) |
| `sdd-tasks/` | sdd-tasks | SDD Lifecycle (aligned with Stage 3 parent `[x]` ownership, Workflow 2b `Insert-Task`, `# Manual:` mapping, `Validation block`, Check-8-safe headless note, `D-25` Step 1.5) |
| `sdd-validation/` | sdd-validation | SDD Lifecycle (6-col `VR-VAL-05` `#<N>`, `V<NN>-<max+1>`, Check-8-safe headless note, `D-25` Step 1.5) |
| `skill-creator/` | skill-creator | Authoring |
| `subagent-creator/` | subagent-creator | Authoring |
| `task-implement/` | task-implement | Task Execution (standalone qualifier, numeric `T<NN>-<XX>`, Check-8-safe headless note, `D-25` Step 1.5) |
| `task-merge/` | task-merge | Task Execution (merge-only with non-task `S-25` classification, accepted mapped verdicts, dynamic protected branches, confirmation-gated post-merge reconciliation, `GATE-MERGE`/`GATE-PUSH` handoff, DRY `D-22` pointer, preserved branch regex & numeric `T<NN>-<XX>`; canonical `C-02`/`GATE-PUSH` (`C-19`) policy in `references/merge-strategies.md` + uniform guards & Evals 1 & 7) |
| `task-review/` | task-review | Task Execution (read-only unified 5-dimension PR/diff review incl. `"Architecture & Maintainability"`, closing-keyword audit + `#149` pointer, lossless 4-row verdict table, `--paths`/`--diff`, dynamic protected branches, DRY `D-22` pointer, preserved branch regex & numeric `T<NN>-<XX>`, Check-8-safe headless note; against `.bob/rules-sdd-assistant/sdd-rules.md` / `~/.bob/rules-sdd-assistant/sdd-rules.md`) |
| `task-verify/` | task-verify | Task Execution (`Validation block`, numeric `T<NN>-<XX>`, Check-8-safe headless note, `D-25` Step 1.5) |

## Authoring Templates (`templates/skills/`)

Start new skills or structural updates from `templates/skills/`, adapted to this repo's flat
`skills/<skill-name>/` layout (do not create `skills/core/` or `skills/specialized/` folders;
do not copy `*.doc.md` authoring aids into skill directories):

- `SKILL.md` — base scaffold with frontmatter and full section layout.
- `SKILL.core.md` — pipeline variant adding `## Position in the Workflow` and `## Hand-off`.
- `SKILL.specialized.md` — specialist variant adding `## Use When`, `## Do Not Use When`, and
  `## Routed From`.
- `SKILL.minimal.md` — concise variant for short, self-contained skills.
- `skill-quality-checklist.md` — PR review gate run in-place (never committed inside a skill).

## Structural Summary

See `specs/constitution.md` §1.1 and §1.3 for full requirements. Key checkpoints:

- **Frontmatter:** Exact required key order (`name`, `description`, `metadata.*`),
  single-line inline `description` and `short_description` values (`DEC-047`),
  `author: "Product Excellence Office"`, quoted semver `version`, and 3–5 `example_prompts`.
  Optional fields (`argument-hint`, `user-invocable`, `disable-model-invocation`) appear
  strictly after `example_prompts`.
- **`## ⚠️ Mandatory Rules`:** Two-column table (`Rule | ❌ Never do this`) with
  `ask_followup_question` required for every skill.
- **Subagent-free contract (zero exemptions across all 23 skills — `DEC-P31-01`, `DEC-P31-03`):**
  - Every skill executes inline as a self-contained procedural workflow; brief inline
    cross-references to sibling skills are allowed where helpful, and standalone custom agents
    remain under `agent_personas/`.
  - **Forbidden:** `metadata.uses_subagents`, `references/subagent-guide.md`,
    `references/companion-skills.md`, `## Subagent Delegation`,
    `## Companion Skills and Agent Personas`, `YOU MUST ALWAYS OFFLOAD AND DELEGATE`, and
    `spawn_subagent` in `SKILL.md` bodies.
  - `skills/subagent-creator/references/tooling-and-evals.md` retains Bob's built-in tool
    catalogue (including `spawn_subagent`).
- **Required sections & files:** `## Operating Assumptions`, `## ⚠️ Mandatory Rules`, a
  skill `README.md`, a `references/` subdirectory, and a `## Contents` TOC heading in every
  non-stub `references/*.md` file (standalone `Not applicable` stubs excluded).

## Validation

Validate a single skill directory with `scripts/validate-skill.sh` (`--dry-run` is supported):

```bash
./scripts/validate-skill.sh skills/<skill-name>
./scripts/validate-skill.sh --dry-run skills/<skill-name>
```

`scripts/validate-skill.sh` runs **Checks 1–10**: (1) `SKILL.md` existence, (2) YAML parsing,
(3) required metadata fields and optional-field ordering after `example_prompts`,
(4) `≤ 500`-line limit, (5) `references/` subdirectory and `README.md` existence, (6) absence
of `metadata.uses_subagents`, (7) absence of `references/subagent-guide.md` and
`references/companion-skills.md`, (8) absence of legacy delegation/companion phrases
(`## Subagent Delegation`, `## Companion Skills and Agent Personas`,
`YOU MUST ALWAYS OFFLOAD AND DELEGATE`, `spawn_subagent`) in `SKILL.md` bodies,
(9) `## ⚠️ Mandatory Rules` and `ask_followup_question`, and (10) `## Contents` TOC headings
in non-stub `references/*.md` files.

Repo-wide CI scripts:

- `scripts/ci-validate.sh` — validates all skills across the repository.
- `scripts/ci-lint.sh` — lints `SKILL.md` metadata/structure (Passes 1–2), enforces the universal ≤ 1,000-line cap on `NN >= 32` and non-frozen `specs/phases/phase-<NN>/{plan,tasks}.md` (Pass 3), checks `rules/sdd-rules.md` prefix format with zero stray numbered rule files (Pass 4), and enforces 3-class post-install portability & `\bgates?\s*[1-5]\b` guard across **227 files** (Pass 5: `42` primary runtime assets + `185` skill support files `README.md`, `references/*.md`, `templates/*.md`, `evals/*.json`, incl. `skills/gh-cli-workflows/templates/issue-remediation-plan.md`).

## Managed Skill Directories

All 23 directories in `skills/` are **managed** — activate `skill-creator` before modifying
them (see `specs/constitution.md` §7.5):

```
gh-cli-workflows/  git-workflows/     qa-bash/            qa-go/
qa-powershell/     qa-python/         qa-rust/            release-prepare/
release-publish/   sdd-constitution/  sdd-governance/     sdd-plan/
sdd-requirements/  sdd-rotate-phase/  sdd-status/         sdd-tasks/
sdd-validation/    skill-creator/     subagent-creator/   task-implement/
task-merge/        task-review/       task-verify/
```

**Loop-prevention exception:** Do not invoke `skill-creator` when editing
`skills/skill-creator/` itself — apply direct manual edits, then run
`./scripts/validate-skill.sh skills/skill-creator`.

## Key Constraints

- Keep each `SKILL.md` at **≤ 500 lines**; move excess prose to `references/`.
- Match `name` to the containing directory name (kebab-case) and avoid directory renames
  without an explicit task and companion reference updates.
- Use relative paths or `~` conventions only (no absolute paths in skill bodies).
- **Post-install portability (`ci-lint.sh` Pass 5):** Keep every `SKILL.md` and skill
  support file (`README.md`, `references/*.md`, `templates/*.md`, `evals/*.json`)
  self-contained for consumer repos — do not cite repo-only files or IDs
  (`specs/root-files-conventions.md`, `phase-file-examples/`, `DEC-P*`, `DEC-0*` [exempt only
  for illustrative ADR examples in `sdd-governance/SKILL.md`], `specs/constitution.md §*`, bare
  `§2.6`/`§7.5`/`§7.6`, `"Phase 32+"`, unguarded `agent_personas/`, unguarded
  `rules/sdd-rules.md`, or unguarded `"this repository('s)? root"` — label source-repo context
  explicitly when needed). Use count-free `deterministic phase resolution (D-25)`, universal
  `D-24` `<= 1,000`-line wording, `C-02` (`--force-with-lease` only after `GATE-PUSH` (`C-19`)),
  `C-14` (`git-workflows` / `gh pr create` after `GATE-PR` (`C-16`)), and DRY Linux/macOS +
  Windows/PowerShell command/path parity.
- No cross-skill runtime imports; soft documentation references by skill name are allowed.
- **Licensing:** The repository is licensed under Apache License 2.0 (root [`LICENSE`](../LICENSE)).
  `skills/skill-creator/LICENSE.txt` is retained for Apache 2.0 §4(a) standalone packaging;
  `skills/subagent-creator/LICENSE.txt` was removed. Do not add duplicate per-skill license
  files without a governance decision.
- **`gh-cli-workflows` companion layout:** Mirrors `skills/git-workflows/` with `SKILL.md`,
  `README.md`, TOC-compliant `references/` (incl. `references/issues.md`, `references/releases.md`),
  `templates/` (incl. portable `templates/issue-remediation-plan.md`, `templates/pr-body.md`),
  `scripts/` (incl. stdlib-only executable `issue_triage_summary.py`, `907` lines, `python3` / `py -3`,
  plus `test_gh_scripts.sh` `21/21` offline tests run by `scripts/ci-test.sh`), `evals/` (9 new eval
  scenarios added across 5 `evals/evals.json` suites, `#146`; `37` eval JSON files validated by
  `scripts/ci-test.sh`), and `eval-viewer/`.

## AGENTS.md Update Policy

When a skill directory is added, removed, or renamed, update this file in the **same PR** as
the structural change (see `specs/constitution.md` §9.3).
