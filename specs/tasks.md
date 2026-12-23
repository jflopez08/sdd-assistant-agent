# Current Tasks — SDD Workflow Skills

**Phase:** 29 — Skill Template Audit, Mandatory Rules Standardization & Template Alignment

**Version:** v1.22.2 → v1.23.0

**Target Release:** `v1.23.0`

**Status:** 🔵 In Progress

---

> **Lifecycle notice**
>
> At Phase 29 close, this file will be snapshotted to
> `specs/phases/phase-29/tasks.md` before root rotation.
>
> **Phase 28 tasks** are archived in [`specs/phases/phase-28/tasks.md`](phases/phase-28/tasks.md).

---

## Phase 29 — Skill Template Audit, Mandatory Rules Standardization & Template Alignment

### Overview

Phase 29 audits all 20 skills in `skills/` against the canonical skill templates in `templates/skills/` (`SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md`, `skill-quality-checklist.md`, and `templates/skills/references/*`), highlights and confirms which skills benefit from full vs. targeted template adoption before modifying any skill files, standardizes `## ⚠️ Mandatory Rules` (including `ask_followup_question` and the bold mandatory `spawn_subagent` offload row) and `## Subagent Delegation` across `skills/*/SKILL.md`, aligns frontmatter ordering, section structure, portability, and the ≤ 500-line `SKILL.md` budget, brings `skills/*/references/` (`subagent-guide.md`, `companion-skills.md`, `troubleshooting.md`, `file-output.md`, and `## Contents` TOCs) and missing skill `README.md` files up to template standards, verifies and aligns local/CI skill validation scripts, refreshes governance and repository documentation for the 20-skill inventory, and cuts release `v1.23.0`.

**Workstreams:**
- **A**: Full Skill-vs-Template Audit & Gap Matrix — 2 tasks
- **B**: Mandatory Rules & Subagent Delegation Standardization (`SKILL.md`) — 3 tasks
- **C**: `SKILL.md` Structure, Frontmatter & Line-Budget Alignment — 2 tasks
- **D**: `references/` & Skill Directory Structure Alignment — 3 tasks
- **E**: Validation & CI Alignment — 2 tasks
- **F**: Documentation & Governance Refresh — 2 tasks
- **G**: Release Rotation for `1.23.0` — 1 task

### Task Index

Tasks are ordered strictly to align with the alphabetical workstream order defined in the phase specifications of `specs/plan.md` while preserving topological dependency ordering (no prerequisite appears after a dependent task).

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T29-01 | Audit all 20 skills against `templates/skills/` and author `specs/t29-01-skill-template-audit.md` | A | — | [x] |
| T29-02 | Resolve Phase 29 audit decisions (`DEC-NEEDED-P29-01`–`03`) and confirm per-skill adoption scope | A | T29-01 | [x] |
| T29-03 | Add `## ⚠️ Mandatory Rules` and `## Subagent Delegation` to SDD lifecycle & release skills | B | T29-02 | [x] |
| T29-04 | Add `## ⚠️ Mandatory Rules` and `## Subagent Delegation` to QA, `task-verify`, and `quick-commit` skills | B | T29-02 | [x] |
| T29-05 | Add `## ⚠️ Mandatory Rules` and verify main-context subagent posture across `uses_subagents: false` skills | B | T29-02 | [x] |
| T29-06 | Align frontmatter order, body sections, bottom `Companion Skills`, and portability across confirmed `SKILL.md` files | C | T29-03, T29-04, T29-05 | [x] |
| T29-07 | Extract excess prose to `references/` for near-cap `SKILL.md` files to enforce ≤ 500-line budget | C | T29-06 | [x] |
| T29-08 | Align all 13 `references/subagent-guide.md` files with `templates/skills/references/subagent-guide.md` | D | T29-03, T29-04 | [x] |
| T29-09 | Add `## Contents` tables of contents across `skills/*/references/*.md` and verify anchor integrity | D | T29-07, T29-08 | [x] |
| T29-10 | Author missing `references/` docs (`troubleshooting.md`, `companion-skills.md`, `file-output.md`) and skill `README.md` files | D | T29-02, T29-07 | [x] |
| T29-11 | Extend `scripts/validate-skill.sh` / `scripts/ci-lint.sh` for Phase 29 template invariants | E | T29-09, T29-10 | [x] |
| T29-12 | Run full validation and CI suite across all 20 skills and record results in `specs/validation.md` | E | T29-11 | [ ] |
| T29-13 | Codify mandatory rules, subagent delegation, and `references/` `## Contents` standards in `specs/constitution.md` and `skills/AGENT.md` | F | T29-11 | [x] |
| T29-14 | Refresh `README.md`, `docs/ARCHITECTURE.md`, `specs/requirements.md`, and `specs/spec-index.md` for post-Phase-29 state | F | T29-12, T29-13 | [ ] |
| T29-15 | Snapshot Phase 29 and release `v1.23.0` | G | T29-12, T29-14 | [ ] |

---

## Detailed Task Specifications

### Workstream A — Full Skill-vs-Template Audit & Gap Matrix

---

#### T29-01 — Audit all 20 skills against `templates/skills/` and author `specs/t29-01-skill-template-audit.md`

- **Task ID:** `T29-01`
- **Workstream:** A (Full Skill-vs-Template Audit & Gap Matrix)
- **Dependencies:** None
- **Files:** `specs/t29-01-skill-template-audit.md` (create), `skills/*/SKILL.md` (read-only), `skills/*/references/*` (read-only), `templates/skills/*` (read-only)
- **Goal:** Perform an exhaustive, evidence-backed audit of all 20 skills in `skills/` against `templates/skills/` (`SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md`, `skill-quality-checklist.md`, and `templates/skills/references/*`), highlighting which skills benefit from following the templates' format, file structure, and contents — with dedicated focus on mandatory rules (`## ⚠️ Mandatory Rules`, `ask_followup_question`, `spawn_subagent`, and `## Subagent Delegation`).

**Steps:**
1. Inspect every template file and companion `.doc.md` file in `templates/skills/` and `templates/skills/references/` to establish the exact rubric.
2. Inspect all 20 skill directories under `skills/` (`git-workflows`, `github-cli`, `go-qa`, `persona-creator`, `python-qa`, `quick-commit`, `release-prepare`, `release-publish`, `rust-qa`, `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`, `skill-creator`, `task-commit`, `task-implement`, `task-merge`, `task-verify`).
3. Build the **Mandatory Rules & `spawn_subagent` Compliance Matrix** documenting for each of the 20 skills:
   - Current `uses_subagents` frontmatter value (`true` / `false`).
   - Presence of `## ⚠️ Mandatory Rules` two-column table (`Yes` / `No` / `Ad-hoc`).
   - Presence of mandatory `ask_followup_question` rule (`Yes` / `No`).
   - Presence of bold mandatory `spawn_subagent` offload row (`Yes` / `No` / `N/A`).
   - Presence of dedicated `## Subagent Delegation` section (`Yes` / `No` / `N/A`).
   - Actual `spawn_subagent` usage in `SKILL.md` body vs. `uses_subagents` declaration (highlighting the `quick-commit` mismatch).
4. Build the **Format, File Structure & `references/` Gap Matrix** documenting for each skill:
   - Recommended template variant (`SKILL.md` base, `SKILL.core.md`, `SKILL.specialized.md`, or `SKILL.minimal.md` adapted to flat `skills/<name>/`).
   - Frontmatter field order, `## Operating Assumptions`, bottom-placed `## Companion Skills and Agent Personas`, portability compliance, and current `SKILL.md` line count vs. the 500-line cap.
   - Presence of `README.md`, `references/subagent-guide.md`, `references/companion-skills.md`, `references/troubleshooting.md`, `references/file-output.md` (where applicable), and `## Contents` TOCs across `references/*.md`.
5. Classify each skill by template adoption benefit (**High Benefit**, **Medium Benefit**, **Low Benefit**, or **Targeted / Exempt with rationale**) and write the complete report to `specs/t29-01-skill-template-audit.md` without modifying any files under `skills/`.

**Verification:**
- `test -s specs/t29-01-skill-template-audit.md` exits 0.
- `for d in skills/*/; do grep -q "$(basename "$d")" specs/t29-01-skill-template-audit.md || echo "MISSING: $d"; done` returns no output (all 20 skills audited).
- `git diff --name-only skills/` returns no output (no skill files modified during audit).

---

#### T29-02 — Resolve Phase 29 audit decisions (`DEC-NEEDED-P29-01`–`03`) and confirm per-skill adoption scope

- **Task ID:** `T29-02`
- **Workstream:** A (Full Skill-vs-Template Audit & Gap Matrix)
- **Dependencies:** T29-01
- **Files:** `specs/t29-01-skill-template-audit.md` (update), `specs/decisions.md` (append `DEC-P29-01`–`DEC-P29-03`)
- **Goal:** Present the `T29-01` audit findings for confirmation, resolve the three open discrepancies from `specs/plan.md` (`DEC-NEEDED-P29-01` through `DEC-NEEDED-P29-03`), record durable ADR entries in `specs/decisions.md`, and lock the confirmed per-skill change scope before modifying any skill files in Workstreams B–D.

**Steps:**
1. Review the `T29-01` audit summary and confirm per-skill scope (full template alignment vs. targeted alignment vs. documented exemption).
2. Resolve **DEC-NEEDED-P29-01** (`quick-commit` declares `uses_subagents: true` with `references/subagent-guide.md` but omits `spawn_subagent` in `SKILL.md` body — default: add mandatory `spawn_subagent` delegation using `quick-commit-agent`).
3. Resolve **DEC-NEEDED-P29-02** (adoption scope for external-origin / near-500-line skills `persona-creator` [498 lines], `skill-creator` [483 lines], and `github-cli` [401 lines]).
4. Resolve **DEC-NEEDED-P29-03** (`templates/skills/` upstream `support-troubleshooter-agent` and `skills/<tier>/<name>/` wording — default: keep flat `skills/<name>/` in this repository and leave `templates/skills/` untouched in Phase 29 or track a follow-up).
5. Append `DEC-P29-01`, `DEC-P29-02`, and `DEC-P29-03` to `specs/decisions.md` and record the confirmed adoption matrix in `specs/t29-01-skill-template-audit.md`.

**Verification:**
- `grep -c "DEC-P29-0[123]" specs/decisions.md` outputs at least `3`.
- `specs/t29-01-skill-template-audit.md` contains an explicit **Confirmed Adoption Scope** table covering all 20 skills.

---

### Workstream B — Mandatory Rules & Subagent Delegation Standardization (`SKILL.md`)

---

#### T29-03 — Add `## ⚠️ Mandatory Rules` and `## Subagent Delegation` to SDD lifecycle & release skills

- **Task ID:** `T29-03`
- **Workstream:** B (Mandatory Rules & Subagent Delegation Standardization (`SKILL.md`))
- **Dependencies:** T29-02
- **Files:** `skills/sdd-docs/SKILL.md`, `skills/sdd-plan-next-phase/SKILL.md`, `skills/sdd-populate-tasks/SKILL.md`, `skills/sdd-rotate-phase/SKILL.md`, `skills/sdd-status/SKILL.md`, `skills/sdd-validate/SKILL.md`, `skills/release-prepare/SKILL.md`, `skills/release-publish/SKILL.md`
- **Goal:** Standardize the canonical `## ⚠️ Mandatory Rules` table (`ask_followup_question` row + bold mandatory `spawn_subagent` offload row + skill-specific invariants) and the `## Subagent Delegation` section across all 8 SDD lifecycle and release skills (`uses_subagents: true`).

**Steps:**
1. Activate the `skill-creator` skill before modifying any `SKILL.md` (constitution §7.5 requirement).
2. For each of the 8 skills (as confirmed in `T29-02`), add `## ⚠️ Mandatory Rules` with the `Rule | ❌ Never do this` table containing:
   - Row 1: mandatory `ask_followup_question` rule.
   - Row 2: bold mandatory `spawn_subagent` offload row naming the skill's delegatable agent persona(s) from `references/subagent-guide.md`.
   - Additional rows preserving existing non-negotiable rules (such as `sdd-rotate-phase`'s mandatory `specs/` file placement rule).
3. Add the canonical `## Subagent Delegation` section from `templates/skills/SKILL.md` specifying: inline-execution prohibition when input is valid and persona is installed, canonical `spawn_subagent` call block (`Act as the <persona-name> agent persona.`), persona existence check, output verification, single re-delegation on malformed output, and max-2-attempts failure fallback.
4. Ensure `sdd-validate/SKILL.md` `### Subagent Usage Patterns` aligns consistently with its `uses_subagents: true` posture and `## Subagent Delegation` contract.

**Verification:**
- `for s in sdd-docs sdd-plan-next-phase sdd-populate-tasks sdd-rotate-phase sdd-status sdd-validate release-prepare release-publish; do grep -q "## ⚠️ Mandatory Rules" "skills/$s/SKILL.md" && grep -q "ask_followup_question" "skills/$s/SKILL.md" && grep -q "## Subagent Delegation" "skills/$s/SKILL.md" && grep -q "YOU MUST ALWAYS OFFLOAD AND DELEGATE" "skills/$s/SKILL.md" || echo "FAIL: $s"; done` returns no output.

---

#### T29-04 — Add `## ⚠️ Mandatory Rules` and `## Subagent Delegation` to QA, `task-verify`, and `quick-commit` skills

- **Task ID:** `T29-04`
- **Workstream:** B (Mandatory Rules & Subagent Delegation Standardization (`SKILL.md`))
- **Dependencies:** T29-02
- **Files:** `skills/go-qa/SKILL.md`, `skills/python-qa/SKILL.md`, `skills/rust-qa/SKILL.md`, `skills/task-verify/SKILL.md`, `skills/quick-commit/SKILL.md`
- **Goal:** Standardize `## ⚠️ Mandatory Rules` and `## Subagent Delegation` across the remaining 5 `uses_subagents: true` skills (`go-qa`, `python-qa`, `rust-qa`, `task-verify`, `quick-commit`), resolving the `quick-commit` `uses_subagents` / `spawn_subagent` discrepancy per `DEC-P29-01`.

**Steps:**
1. Activate the `skill-creator` skill before modifying any `SKILL.md` (constitution §7.5 requirement).
2. Add `## ⚠️ Mandatory Rules` (`ask_followup_question` row + bold mandatory `spawn_subagent` offload row + language/workflow safety rules) to `go-qa`, `python-qa`, `rust-qa`, `task-verify`, and `quick-commit`.
3. Add the canonical `## Subagent Delegation` section referencing `go-qa-runner`, `python-qa-runner`, `rust-qa-runner`, the `task-verify` delegated QA/git runners, and `quick-commit-agent` respectively.
4. For `skills/quick-commit/SKILL.md`, integrate explicit `spawn_subagent` delegation to `quick-commit-agent` (or apply the `DEC-P29-01` resolution) so frontmatter `uses_subagents`, `SKILL.md` body, and `references/subagent-guide.md` are 100% consistent.

**Verification:**
- `for s in go-qa python-qa rust-qa task-verify quick-commit; do grep -q "## ⚠️ Mandatory Rules" "skills/$s/SKILL.md" && grep -q "ask_followup_question" "skills/$s/SKILL.md" || echo "FAIL: $s"; done` returns no output.
- All skills declaring `uses_subagents: true` across the entire `skills/` directory contain `## Subagent Delegation`, `YOU MUST ALWAYS OFFLOAD AND DELEGATE`, and `spawn_subagent`.

---

#### T29-05 — Add `## ⚠️ Mandatory Rules` and verify main-context subagent posture across `uses_subagents: false` skills

- **Task ID:** `T29-05`
- **Workstream:** B (Mandatory Rules & Subagent Delegation Standardization (`SKILL.md`))
- **Dependencies:** T29-02
- **Files:** `skills/git-workflows/SKILL.md`, `skills/github-cli/SKILL.md`, `skills/persona-creator/SKILL.md`, `skills/skill-creator/SKILL.md`, `skills/task-commit/SKILL.md`, `skills/task-implement/SKILL.md`, `skills/task-merge/SKILL.md`
- **Goal:** Add the canonical `## ⚠️ Mandatory Rules` table (with `ask_followup_question` and skill-specific constraints, without the subagent offload row) to all confirmed `uses_subagents: false` skills and verify each declares `N/A — this skill runs entirely in the main context.` with zero `spawn_subagent` calls in the `SKILL.md` body.

**Steps:**
1. Activate the `skill-creator` skill before modifying any `SKILL.md` (constitution §7.5 requirement).
2. For each confirmed `uses_subagents: false` skill (per `T29-02` / `DEC-P29-02`), add `## ⚠️ Mandatory Rules` with the mandatory `ask_followup_question` first row and domain-specific safety rows (e.g., destructive Git operation guards in `git-workflows`, review-gate enforcement in `task-merge`, loop prevention in `skill-creator`).
3. Ensure no `## Subagent Delegation` section or `spawn_subagent` invocation appears in any `uses_subagents: false` `SKILL.md` body, and ensure `### Subagent Usage Patterns` states `N/A — this skill runs entirely in the main context.`

**Verification:**
- For every confirmed `uses_subagents: false` skill: `grep -q "## ⚠️ Mandatory Rules"` and `grep -q "ask_followup_question"` succeed.
- Consistency loop across all `uses_subagents: false` skills finds zero occurrences of `## Subagent Delegation` or `spawn_subagent` in the `SKILL.md` body.

---

### Workstream C — `SKILL.md` Structure, Frontmatter & Line-Budget Alignment

---

#### T29-06 — Align frontmatter order, body sections, bottom `Companion Skills`, and portability across confirmed `SKILL.md` files

- **Task ID:** `T29-06`
- **Workstream:** C (`SKILL.md` Structure, Frontmatter & Line-Budget Alignment)
- **Dependencies:** T29-03, T29-04, T29-05
- **Files:** All confirmed `skills/*/SKILL.md` files
- **Goal:** Bring frontmatter field order, top intro links, orientation/assumptions sections, bottom-placed `## Companion Skills and Agent Personas`, fenced code-block language tags, and portability compliance in every confirmed `SKILL.md` into alignment with `templates/skills/` and `templates/skills/skill-quality-checklist.md`.

**Steps:**
1. Activate the `skill-creator` skill before modifying any `SKILL.md` (constitution §7.5 requirement).
2. Verify and normalize frontmatter across all 20 `SKILL.md` files: exact field order `name` → `description` → `metadata` (`author`, `version`, `display_name`, `short_description`, `iconName`, `example_prompts`, `uses_subagents`), `author: "Product Excellence Office"`, quoted semver `version`, and 3–5 `example_prompts`.
3. Add or normalize `## Operating Assumptions` and variant-specific sections (`## Position in the Workflow` / `## Hand-off` or `## Use When` / `## Do Not Use When` / `## Routed From`) for skills confirmed in `T29-02`.
4. Move `## Companion Skills and Agent Personas` in `skills/task-merge/SKILL.md` from the top of the body to the bottom, and add normalized `## Companion Skills and Agent Personas` sections (plain skill names only — no Markdown links or inline-code backticks in table cells) to `github-cli`, `persona-creator`, and `skill-creator` where confirmed.
5. Audit all fenced code blocks for language identifiers and verify portability (no absolute machine paths, no `skills/core/` or `skills/specialized/` tier paths, no links outside the skill's own directory).

**Verification:**
- `grep -rn "skills/core/\|skills/specialized/" skills/*/SKILL.md` returns no output.
- `grep -n "\[.*\](.*SKILL\.md)" skills/*/SKILL.md` returns no output.
- `grep -n "| \`[a-z-]*\` |" skills/*/SKILL.md` returns no output.
- All 20 `SKILL.md` frontmatter blocks parse cleanly with `yaml.safe_load`.

---

#### T29-07 — Extract excess prose to `references/` for near-cap `SKILL.md` files to enforce ≤ 500-line budget

- **Task ID:** `T29-07`
- **Workstream:** C (`SKILL.md` Structure, Frontmatter & Line-Budget Alignment)
- **Dependencies:** T29-06
- **Files:** `skills/persona-creator/SKILL.md`, `skills/skill-creator/SKILL.md`, `skills/rust-qa/SKILL.md`, `skills/python-qa/SKILL.md`, `skills/go-qa/SKILL.md`, `skills/github-cli/SKILL.md`, and corresponding `skills/*/references/*.md` files
- **Goal:** Ensure every `SKILL.md` in `skills/` stays at or below the 500-line cap after adding `## ⚠️ Mandatory Rules`, `## Subagent Delegation`, and structural sections by extracting verbose inline examples, configuration blocks, or reference tables into linked `references/` files.

**Steps:**
1. Activate the `skill-creator` skill before modifying any `SKILL.md` (constitution §7.5 requirement).
2. Measure line counts across all 20 `skills/*/SKILL.md` files (`wc -l skills/*/SKILL.md`).
3. For any skill exceeding 500 lines (or within tight headroom where prose extraction was confirmed in `T29-02`, notably `persona-creator`, `skill-creator`, `rust-qa`, `python-qa`, `go-qa`), move detailed reference material into well-named `references/*.md` files and link them cleanly using relative paths (`references/<file>.md`).
4. Confirm zero behavioral instructions or required schemas are lost during extraction and all relative links resolve on disk.

**Verification:**
- `for f in skills/*/SKILL.md; do l=$(wc -l < "$f"); [ "$l" -le 500 ] || echo "OVER 500 ($l): $f"; done` returns no output.
- Every relative `references/...` link in `skills/*/SKILL.md` points to an existing file inside that skill's `references/` directory.

---

### Workstream D — `references/` & Skill Directory Structure Alignment

---

#### T29-08 — Align all 13 `references/subagent-guide.md` files with `templates/skills/references/subagent-guide.md`

- **Task ID:** `T29-08`
- **Workstream:** D (`references/` & Skill Directory Structure Alignment)
- **Dependencies:** T29-03, T29-04
- **Files:** `references/subagent-guide.md` across all 13 `uses_subagents: true` skills (`go-qa`, `python-qa`, `quick-commit`, `release-prepare`, `release-publish`, `rust-qa`, `sdd-docs`, `sdd-plan-next-phase`, `sdd-populate-tasks`, `sdd-rotate-phase`, `sdd-status`, `sdd-validate`, `task-verify`)
- **Goal:** Upgrade all 13 active `references/subagent-guide.md` files to match the structure and mandatory delegation semantics of `templates/skills/references/subagent-guide.md` while preserving canonical opener compliance.

**Steps:**
1. For each of the 13 `references/subagent-guide.md` files, align structure with `templates/skills/references/subagent-guide.md`:
   - `## Contents` TOC linking to every top-level section.
   - `## Persona inventory` table referencing only personas spawned by that skill, **by persona name only** (no `agent_personas/` file paths or absolute paths).
   - `## Required opener format` and `## Validation` sections (adapted cleanly without tiered `skills/<tier>/` paths).
   - Per-persona sections containing `### When to Spawn` with mandatory delegation wording (`Delegation is mandatory: ALWAYS spawn this persona through \`spawn_subagent\`...`) and max-2-attempts failure-fallback rules, `### Call Pattern` opening with `**Act as the <persona-name> agent persona.**`, variables/verification, and failure modes.
2. Verify any `Not applicable` stub `subagent-guide.md` files in `uses_subagents: false` skills remain skipped cleanly by `scripts/ci-validate-openers.sh`.
3. Run `bash scripts/ci-validate-openers.sh --self-test && bash scripts/ci-validate-openers.sh` after editing to verify zero opener regressions.

**Verification:**
- `bash scripts/ci-validate-openers.sh --self-test` exits 0.
- `bash scripts/ci-validate-openers.sh` exits 0 across the entire repository.
- All 13 `uses_subagents: true` `references/subagent-guide.md` files contain `## Contents`, `## Persona inventory`, `## Required opener format`, and mandatory `When to Spawn` guidance.

---

#### T29-09 — Add `## Contents` tables of contents across `skills/*/references/*.md` and verify anchor integrity

- **Task ID:** `T29-09`
- **Workstream:** D (`references/` & Skill Directory Structure Alignment)
- **Dependencies:** T29-07, T29-08
- **Files:** `skills/*/references/*.md` across all confirmed skills
- **Goal:** Add a valid `## Contents` table of contents section to every `references/*.md` file in confirmed skills (excluding `Not applicable` one-line stubs if exempted) per `templates/skills/skill-quality-checklist.md` §8, ensuring every TOC anchor matches an actual heading in the file.

**Steps:**
1. Scan `skills/*/references/*.md` to list all reference Markdown files lacking a `^## Contents` heading.
2. Insert a `## Contents` bullet list near the top of each file (immediately following the H1 intro paragraph) generated from the file's actual `##` headings.
3. Run an automated anchor verification check confirming every `(#anchor)` link in `## Contents` resolves to a normalized heading in the same file.

**Verification:**
- For all non-stub `references/*.md` files in confirmed skills: `grep -L "^## Contents"` returns no output.
- Anchor-integrity check across `skills/*/references/*.md` reports zero broken `#anchor` links.

---

#### T29-10 — Author missing `references/` docs (`troubleshooting.md`, `companion-skills.md`, `file-output.md`) and skill `README.md` files

- **Task ID:** `T29-10`
- **Workstream:** D (`references/` & Skill Directory Structure Alignment)
- **Dependencies:** T29-02, T29-07
- **Files:** Missing `skills/*/references/troubleshooting.md`, `skills/*/references/companion-skills.md`, and `skills/*/references/file-output.md` files (for skills confirmed in `T29-02`), plus `skills/persona-creator/README.md` and `skills/skill-creator/README.md` (create)
- **Goal:** Complete the directory structure of confirmed skills by authoring missing template-standard reference documents (each including `## Contents`) and creating `README.md` files for `persona-creator` and `skill-creator`.

**Steps:**
1. Using `templates/skills/references/troubleshooting.md` (Symptom / Diagnosis / Remediation pattern), author `references/troubleshooting.md` for confirmed skills lacking one (`go-qa`, `python-qa`, `rust-qa`, `quick-commit`, `release-prepare`, `release-publish`, and confirmed new skills).
2. Using `templates/skills/references/companion-skills.md`, author `references/companion-skills.md` for confirmed new skills lacking one (`github-cli`, `persona-creator`, `skill-creator`).
3. Using `templates/skills/references/file-output.md`, author `references/file-output.md` for skills confirmed in `T29-02` where persistent file-output rules add clear value.
4. Author `skills/persona-creator/README.md` and `skills/skill-creator/README.md` following `skills/sdd-docs/README.md` (H1, what it does, how to invoke, example output, workflow/structure, companion skills, subagent usage consistent with `uses_subagents: false`, see-also link to `SKILL.md`).
5. Ensure every new `references/*.md` file includes a valid `## Contents` section and is linked from its parent `SKILL.md`.

**Verification:**
- `for d in skills/*/; do [ -f "${d}README.md" ] || echo "MISSING README: $d"; done` returns no output (all 20 skills have `README.md`).
- Every new `references/*.md` file contains `^## Contents` and zero unreplaced `<placeholder>` tokens.

---

### Workstream E — Validation & CI Alignment

---

#### T29-11 — Extend `scripts/validate-skill.sh` / `scripts/ci-lint.sh` for Phase 29 template invariants

- **Task ID:** `T29-11`
- **Workstream:** E (Validation & CI Alignment)
- **Dependencies:** T29-09, T29-10
- **Files:** `scripts/validate-skill.sh`, `scripts/ci-lint.sh`
- **Goal:** Update local and CI skill validation scripts so Phase 29 template standards remain continuously enforced on future pull requests without breaking any exemptions documented in `T29-02`.

**Steps:**
1. Inspect `scripts/validate-skill.sh` and `scripts/ci-lint.sh` to review existing frontmatter, line-count, `uses_subagents`, and opener checks.
2. Add checks enforcing:
   - Presence of `## ⚠️ Mandatory Rules` and `ask_followup_question` in `SKILL.md` (respecting any explicit `DEC-P29-02` exemptions if applicable).
   - When `uses_subagents: true`: presence of `## Subagent Delegation` and `spawn_subagent` in `SKILL.md` body (preventing future mismatches like `quick-commit`).
   - When `uses_subagents: false`: absence of `## Subagent Delegation` and `spawn_subagent` in `SKILL.md` body.
   - Presence of `## Contents` in non-stub `references/*.md` files (excluding `references/README.md` if exempted).
3. Test negative cases (missing `## ⚠️ Mandatory Rules`, `uses_subagents: true` without `spawn_subagent` in body, missing `## Contents`) to confirm non-zero exit / actionable failure messages.

**Verification:**
- `for d in skills/*/; do bash scripts/validate-skill.sh "$d" || exit 1; done` exits 0 across all 20 skills.
- Negative test cases trigger clear, actionable failure output and non-zero exit codes.

---

#### T29-12 — Run full validation and CI suite across all 20 skills and record results in `specs/validation.md`

- **Task ID:** `T29-12`
- **Workstream:** E (Validation & CI Alignment)
- **Dependencies:** T29-11
- **Files:** `specs/validation.md` (update gate results), `.github/workflows/skill-lint.yml` (verify or update if needed)
- **Goal:** Execute every repository lint, skill validation, agent validation, and opener self-test/sweep script end-to-end across all 20 skills, confirm `.github/workflows/skill-lint.yml` parity, and record gate evidence in `specs/validation.md`.

**Steps:**
1. Run `bash scripts/ci-lint.sh`.
2. Run `bash scripts/ci-validate.sh`.
3. Run `bash scripts/ci-validate-openers.sh --self-test && bash scripts/ci-validate-openers.sh`.
4. Run `for d in skills/*/; do bash scripts/validate-skill.sh "$d"; done`.
5. Confirm `.github/workflows/skill-lint.yml` invokes all updated validation checks cleanly.
6. Record pass/fail status and command evidence for Workstreams A–E gates in `specs/validation.md`.

**Verification:**
- `bash scripts/ci-lint.sh && bash scripts/ci-validate.sh && bash scripts/ci-validate-openers.sh --self-test && bash scripts/ci-validate-openers.sh` exits 0 with zero errors.
- `specs/validation.md` records passing evidence for all Workstream A–E validation gates.

---

### Workstream F — Documentation & Governance Refresh

---

#### T29-13 — Codify mandatory rules, subagent delegation, and `references/` `## Contents` standards in `specs/constitution.md` and `skills/AGENT.md`

- **Task ID:** `T29-13`
- **Workstream:** F (Documentation & Governance Refresh)
- **Dependencies:** T29-11
- **Files:** `specs/constitution.md`, `skills/AGENT.md`
- **Goal:** Codify the `templates/skills/` authoring standard — `## ⚠️ Mandatory Rules` (`ask_followup_question` + bold `spawn_subagent` offload row), `## Subagent Delegation` for `uses_subagents: true` skills, flat `skills/<name>/` directory convention, and `## Contents` TOCs in `references/*.md` — in `specs/constitution.md` and `skills/AGENT.md`.

**Steps:**
1. Update `specs/constitution.md` (§1.1 / skill authoring rules) to document the mandatory rules table requirement, `## Subagent Delegation` requirement when `uses_subagents: true`, `references/` `## Contents` TOC rule, and reference to `templates/skills/` as the canonical scaffold and checklist directory.
2. Update `skills/AGENT.md` to reflect the 20-skill inventory, `templates/skills/` usage (`skill-quality-checklist.md` review gate), mandatory rules contract, and updated `scripts/validate-skill.sh` checks without duplicating `constitution.md` verbatim.

**Verification:**
- `specs/constitution.md` documents `## ⚠️ Mandatory Rules`, `## Subagent Delegation`, `references/` `## Contents`, and `templates/skills/`.
- `skills/AGENT.md` accurately lists all 20 skills and updated validation rules without verbatim duplication of `specs/constitution.md`.

---

#### T29-14 — Refresh `README.md`, `docs/ARCHITECTURE.md`, `specs/requirements.md`, and `specs/spec-index.md` for post-Phase-29 state

- **Task ID:** `T29-14`
- **Workstream:** F (Documentation & Governance Refresh)
- **Dependencies:** T29-12, T29-13
- **Files:** `README.md`, `docs/ARCHITECTURE.md`, `specs/requirements.md`, `specs/spec-index.md`, `specs/risk-register.md`
- **Goal:** Synchronize repository-facing documentation and SDD tracking documents with the post-Phase-29 20-skill inventory, `templates/skills/` authoring workflow, implemented `SPEC-153`–`SPEC-157` entries, and mitigated Phase 29 risks.

**Steps:**
1. Update `README.md` to list all 20 skills, mention `templates/skills/` authoring templates and mandatory subagent delegation rules, and reflect target version `1.23.0`.
2. Update `docs/ARCHITECTURE.md` `skills/` tree and component tables to include `github-cli`, `persona-creator`, `skill-creator`, `templates/skills/`, and `templates/modes/`.
3. Update `specs/requirements.md` operational status table to `v1.23.0` (20 validated, template-aligned skills).
4. Promote `SPEC-153` through `SPEC-157` in `specs/spec-index.md` from `Planned` to `Implemented` and add version history entry.
5. Update `R-20` through `R-23` in `specs/risk-register.md` with final mitigation status and validation evidence.

**Verification:**
- `README.md` and `docs/ARCHITECTURE.md` list all 20 skills in `skills/` and reference `templates/skills/`.
- `specs/spec-index.md` shows `SPEC-153`–`SPEC-157` as `Implemented`.
- `specs/risk-register.md` records delivery evidence for `V-R20`–`V-R23`.

---

### Workstream G — Release Rotation for `1.23.0`

*(Executed last — all other workstreams must be complete)*

---

#### T29-15 — Snapshot Phase 29 and release `v1.23.0`

- **Task ID:** `T29-15`
- **Workstream:** G (Release Rotation for `1.23.0`)
- **Dependencies:** T29-12, T29-14
- **Files:** `specs/phases/phase-29/` (create `plan.md`, `tasks.md`, `validation.md`, `notes.md`), `specs/phases/README.md`, `specs/plan.md`, `specs/tasks.md`, `specs/validation.md`, `VERSION`, `skills/*/SKILL.md`, `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`, `README.md`
- **Goal:** Complete Phase 29 snapshot and release rotation for `v1.23.0`: verify all gates pass, archive frozen Phase 29 specs to `specs/phases/phase-29/`, mark Phase 29 `✅ Complete`, bump `VERSION` to `1.23.0`, sync all 20 `SKILL.md` versions, update `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, tag `v1.23.0`, and publish the GitHub release.

**Steps:**
1. Confirm all Phase 29 exit criteria in `specs/plan.md` are satisfied (`bash scripts/ci-lint.sh && bash scripts/ci-validate.sh && bash scripts/ci-validate-openers.sh --self-test && bash scripts/ci-validate-openers.sh` all exit 0).
2. Bump `VERSION` to `1.23.0` and run `bash scripts/sync-skill-versions.sh` to sync `metadata.version: "1.23.0"` across all 20 `skills/*/SKILL.md` files.
3. Update `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` with Phase 29 entries and run `bash scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`.
4. Create `specs/phases/phase-29/` containing frozen `plan.md`, `tasks.md`, `validation.md`, and `notes.md` (with all checkboxes `[x]` and status `✅ Complete`), and add Phase 29 to `specs/phases/README.md`.
5. Update root `specs/plan.md` Phase 29 status to `✅ Complete`.
6. Commit release changes, create annotated Git tag `v1.23.0`, push to remote, and publish the GitHub release for `v1.23.0`.

**Verification:**
- `test -d specs/phases/phase-29` and all four snapshot files (`plan.md`, `tasks.md`, `validation.md`, `notes.md`) exist.
- `grep -r -- "- \[ \]" specs/phases/phase-29/` returns no matches (all checkboxes are `[x]`).
- `cat VERSION` outputs `1.23.0` and `grep -L 'version: "1.23.0"' skills/*/SKILL.md` returns no output.
- `bash scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md` exits 0.
- Git tag `v1.23.0` is published and GitHub release is visible.

---

> ⚠️ **Mandatory skill consultation rules — applies to ALL phases including Phase 29**
>
> These rules are codified in [`constitution.md §7.5`](constitution.md) and
> [`§7.6`](constitution.md) and enforced at PR review time (§6.2 checklist):
>
> 1. **Before modifying any `SKILL.md`:** You MUST activate the `skill-creator` skill.
>    Do not write or edit frontmatter or instructions without `skill-creator` active.
> 2. **Before authoring any agent persona (`agent_personas/*.md`):** You MUST activate the
>    `persona-creator` skill. Follow its structured process: identity design, tool selection,
>    output schema, behavioral constraints.
>
> *Violating these rules violates project constitution and will block PR approval.*
