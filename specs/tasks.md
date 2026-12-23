# Current Tasks — SDD Workflow Skills

**Phase:** 30 — `persona-creator` → `subagent-creator` Rename, Bob Custom Agent Alignment & Persona CI Validation

**Version:** v1.23.0 → v1.24.0

**Target Release:** `v1.24.0`

**Status:** ✅ Complete

---

> **Lifecycle notice**
>
> At Phase 30 close, this file will be snapshotted to
> `specs/phases/phase-30/tasks.md` before root rotation.
>
> **Phase 29 tasks** are archived in [`specs/phases/phase-29/tasks.md`](phases/phase-29/tasks.md).

---

## Phase 30 — `persona-creator` → `subagent-creator` Rename, Bob Custom Agent Alignment & Persona CI Validation

### Overview

Phase 30 renames `skills/persona-creator/` to `skills/subagent-creator/` and migrates all active repository references, aligns the skill (`SKILL.md`, `references/`, `scripts/`, `evals/`, and `README.md`) with the official IBM Bob custom-agent documentation (`groups:` with all 10 valid tool groups, all 7 optional frontmatter fields, strict multi-line YAML lists, full `core-concepts/tools` catalogue for `allowTools`/`denyTools`, `## Output Constraints`, and runtime/invocation behavior), migrates all 13 `agent_personas/*.md` files to the official Bob format while adding `skill` to `groups:` and clarifying `use_skill("<skill-name>")` for every skill-leveraging persona, updates `scripts/validate_agent.py` and adds `scripts/ci-validate-personas.sh` plus `.github/workflows/agent-persona-lint.yml` for automated PR validation, refreshes repository documentation and governance, and cuts release `v1.24.0`.

**Workstreams:**
- **A**: Rename `skills/persona-creator` → `skills/subagent-creator` & Reference Migration — 2 tasks
- **B**: Enhance & Align `skills/subagent-creator` with Official Bob Documentation — 3 tasks
- **C**: Update All 13 `agent_personas/*.md` Files & Clarify Skill Usage — 3 tasks
- **D**: Update `scripts/` & Add `.github/workflows/` Agent Persona Validation Workflow — 3 tasks
- **E**: Documentation & Governance Refresh — 2 tasks
- **F**: Pull Request, Release Rotation & `v1.24.0` Tag — 1 task

### Task Index

Tasks are ordered strictly to align with the alphabetical workstream order defined in the Phase 30 specification of `specs/plan.md` while preserving topological dependency ordering (no prerequisite appears after a dependent task).

| Task ID | Title | Workstream | Deps | Status |
|---------|-------|------------|------|--------|
| T30-01 | Rename `skills/persona-creator/` to `skills/subagent-creator/` and update internal skill identity | A | — | [x] |
| T30-02 | Migrate all active repository references from `persona-creator` to `subagent-creator` | A | T30-01 | [x] |
| T30-03 | Resolve Phase 30 schema & validator decisions (`DEC-NEEDED-P30-01`–`02`) in `specs/decisions.md` | B | T30-01 | [x] |
| T30-04 | Align `skills/subagent-creator` (`SKILL.md`, `README.md`, `references/*.md`) with official IBM Bob docs | B | T30-03 | [x] |
| T30-05 | Update `skills/subagent-creator/scripts/` and `evals/` for the official Bob custom-agent schema | B | T30-04 | [x] |
| T30-06 | Resolve `DEC-NEEDED-P30-03` (skill usage in `release-qa-reviewer.md` and `sdd-snapshot-agent.md`) | C | T30-04 | [x] |
| T30-07 | Migrate the 7 skill-leveraging `agent_personas/*.md` files to `groups:` with `skill` and explicit `use_skill(...)` body guidance | C | T30-05, T30-06 | [x] |
| T30-08 | Migrate the 6 remaining `agent_personas/*.md` files to `groups:`, least-privilege fields, and `## Output Constraints` | C | T30-05, T30-06 | [x] |
| T30-09 | Update `scripts/validate_agent.py` (parity with `subagent-creator`) and add unit tests in `scripts/tests/test_validate_agent.py` | D | T30-05 | [x] |
| T30-10 | Create `scripts/ci-validate-personas.sh` and wire it into `scripts/ci-test.sh` | D | T30-09 | [x] |
| T30-11 | Add `.github/workflows/agent-persona-lint.yml` and run full local validation across all 13 personas and 20 skills | D | T30-07, T30-08, T30-10 | [x] |
| T30-12 | Update `specs/constitution.md` and scoped `AGENTS.md` files for `subagent-creator` and Bob custom-agent schema | E | T30-02, T30-07, T30-08, T30-10 | [x] |
| T30-13 | Refresh `README.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`, `specs/requirements.md`, `specs/spec-index.md`, and `specs/risk-register.md` | E | T30-11, T30-12 | [x] |
| T30-14 | Snapshot Phase 30, open/verify/merge PR, and release `v1.24.0` | F | T30-11, T30-13 | [x] |

---

## Detailed Task Specifications

### Workstream A — Rename `skills/persona-creator` → `skills/subagent-creator` & Reference Migration

---

#### T30-01 — Rename `skills/persona-creator/` to `skills/subagent-creator/` and update internal skill identity

- **Task ID:** `T30-01`
- **Workstream:** A (Rename `skills/persona-creator` → `skills/subagent-creator` & Reference Migration)
- **Dependencies:** None
- **Files:** `skills/persona-creator/**` (renamed via `git mv`), `skills/subagent-creator/SKILL.md` (modified), `skills/subagent-creator/README.md` (modified), `skills/subagent-creator/references/*.md` (modified), `skills/subagent-creator/evals/evals.json` (modified), `skills/subagent-creator/evals/train.json` (modified), `skills/subagent-creator/scripts/*.py` (modified)
- **Goal:** Rename the skill directory from `skills/persona-creator/` to `skills/subagent-creator/` and update all internal identity fields, display names, self-references, script paths, and eval fixtures.

**Steps:**
1. Activate `skill-creator` via `use_skill("skill-creator")` before modifying managed skill files (per `specs/constitution.md` §7.5).
2. Rename the directory with git history preserved: `git mv skills/persona-creator skills/subagent-creator`.
3. Update `skills/subagent-creator/SKILL.md` frontmatter (`name: subagent-creator`, `metadata.display_name: Subagent Creator`, updated `description`, `short_description`, and `example_prompts`) and replace internal `persona-creator` self-references (`use_skill("subagent-creator")`, script paths, and eval commands).
4. Update `skills/subagent-creator/README.md`, `skills/subagent-creator/references/*.md`, `skills/subagent-creator/evals/evals.json`, `skills/subagent-creator/evals/train.json`, and `skills/subagent-creator/scripts/*.py` (`grade_run.py`, `init_agent.py`, `validate_agent.py`, `__init__.py`) to reference `subagent-creator`.
5. Run `./scripts/validate-skill.sh skills/subagent-creator` to confirm the renamed skill remains structurally valid before Workstream B enhancements.

**Verification:**
```bash
test -d skills/subagent-creator && test ! -d skills/persona-creator && echo "DIR OK"
grep -rn "persona-creator" skills/subagent-creator/
# Expected: DIR OK and no output from grep
./scripts/validate-skill.sh skills/subagent-creator
# Expected: exit 0
```

**Gate:** `skills/persona-creator/` is renamed to `skills/subagent-creator/` with zero internal `persona-creator` references and `scripts/validate-skill.sh skills/subagent-creator` exits 0.

---

#### T30-02 — Migrate all active repository references from `persona-creator` to `subagent-creator`

- **Task ID:** `T30-02`
- **Workstream:** A (Rename `skills/persona-creator` → `skills/subagent-creator` & Reference Migration)
- **Dependencies:** T30-01
- **Files:** `AGENTS.md` (modified), `skills/AGENTS.md` (modified), `agent_personas/AGENTS.md` (modified), `README.md` (modified), `docs/ARCHITECTURE.md` (modified), `rules/04-documentation.md` (modified), `skills/skill-creator/SKILL.md` (modified), `skills/skill-creator/README.md` (modified), `skills/skill-creator/references/companion-skills.md` (modified), `skills/sdd-plan-next-phase/references/phase-structure-guide.md` (modified), `skills/sdd-rotate-phase/templates/plan-snapshot.md` (modified), `specs/constitution.md` (modified), `specs/requirements.md` (modified), `specs/risk-register.md` (modified), `specs/spec-index.md` (modified)
- **Goal:** Replace every active repository reference to `persona-creator` with `subagent-creator` while leaving frozen historical snapshots (`specs/phases/**`), `CHANGELOG.md`, `specs/decisions.md`, and `specs/plan.md` history untouched (per `ASSUMPTION-P30-04`).

**Steps:**
1. Search all active files outside `.git/`, `specs/phases/`, `CHANGELOG.md`, `specs/decisions.md`, `specs/plan.md`, and `release-notes/RELEASE_NOTES.md` for `persona-creator`.
2. Update references in `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `README.md`, `docs/ARCHITECTURE.md`, and `rules/04-documentation.md`.
3. Update references in `skills/skill-creator/` (`SKILL.md`, `README.md`, `references/companion-skills.md` — using the loop-prevention exception in `constitution.md` §7.5), `skills/sdd-plan-next-phase/references/phase-structure-guide.md`, and `skills/sdd-rotate-phase/templates/plan-snapshot.md` (activating `skill-creator` per §7.5 before editing managed skills).
4. Update active references in `specs/constitution.md` (§7.5 managed skill list and §7.6 subagent authoring gate), `specs/requirements.md`, `specs/risk-register.md` (active guidance, preserving historical risk text where appropriate), and `specs/spec-index.md` (`SPEC-023`, `SPEC-152`).
5. Run the repo-wide grep check and `./scripts/validate-skill.sh` on all modified skills.

**Verification:**
```bash
grep -rn "persona-creator" \
  --exclude-dir=.git --exclude-dir=phases \
  --exclude="CHANGELOG.md" --exclude="decisions.md" --exclude="plan.md" --exclude="RELEASE_NOTES.md" .
# Expected: no output in active skill/rule/doc/script files
./scripts/validate-skill.sh skills/skill-creator && \
  ./scripts/validate-skill.sh skills/sdd-plan-next-phase && \
  ./scripts/validate-skill.sh skills/sdd-rotate-phase
# Expected: exit 0 for all three skills
```

**Gate:** Zero active repository files reference `persona-creator`, and all touched skills pass `scripts/validate-skill.sh`.

---

### Workstream B — Enhance & Align `skills/subagent-creator` with Official Bob Documentation

---

#### T30-03 — Resolve Phase 30 schema & validator decisions (`DEC-NEEDED-P30-01`–`02`) in `specs/decisions.md`

- **Task ID:** `T30-03`
- **Workstream:** B (Enhance & Align `skills/subagent-creator` with Official Bob Documentation)
- **Dependencies:** T30-01
- **Files:** `specs/decisions.md` (modified — append `DEC-P30-01`, `DEC-P30-02`)
- **Goal:** Resolve the two schema and validator discrepancies identified in `specs/plan.md` (`DEC-NEEDED-P30-01` and `DEC-NEEDED-P30-02`) before locking the `subagent-creator` specification and `validate_agent.py` rules.

**Steps:**
1. Resolve **DEC-NEEDED-P30-01 (`## Output Constraints` vs. `## Canonical output schema`)**: decide whether to standardize on `## Output Constraints` at the end of every persona prompt (recommended default — embedding structured JSON contracts inside it so Bob's `Settings → Agents` editor preserves the section) while allowing `validate_agent.py` to recognize `## Output Constraints` (and optionally warn/accept `## Canonical output schema` for compatibility).
2. Resolve **DEC-NEEDED-P30-02 (`description` colon rule in `validate_agent.py`)**: decide whether to relax the current hard error on any `:` in `description` to valid YAML parsing via `yaml.safe_load` while still warning on unquoted colons that could break naive parsers.
3. Append durable ADR entries `DEC-P30-01` and `DEC-P30-02` to `specs/decisions.md` documenting context, decision, rationale, and consequences.

**Verification:**
```bash
test "$(grep -c 'DEC-P30-0[12]' specs/decisions.md)" -ge 2 && echo "ADRS OK"
# Expected: ADRS OK
```

**Gate:** Both `DEC-P30-01` and `DEC-P30-02` are recorded in `specs/decisions.md`, locking the output-section and `description` validation rules for Workstreams B, C, and D.

---

#### T30-04 — Align `skills/subagent-creator` (`SKILL.md`, `README.md`, `references/*.md`) with official IBM Bob docs

- **Task ID:** `T30-04`
- **Workstream:** B (Enhance & Align `skills/subagent-creator` with Official Bob Documentation)
- **Dependencies:** T30-03
- **Files:** `skills/subagent-creator/SKILL.md` (modified), `skills/subagent-creator/README.md` (modified), `skills/subagent-creator/references/tooling-and-evals.md` (modified), `skills/subagent-creator/references/persona-design-patterns.md` (modified), `skills/subagent-creator/references/platform-bob-orchestrator.md` (modified), `skills/subagent-creator/references/platform-bob-fallback.md` (modified), `skills/subagent-creator/references/testing-workflow.md` (modified), `skills/subagent-creator/references/troubleshooting.md` (modified)
- **Goal:** Bring `skills/subagent-creator` documentation and references into full alignment with official IBM Bob custom-agent, tools, and custom-modes documentation while keeping `SKILL.md` ≤ 500 lines.

**Steps:**
1. Activate `skill-creator` via `use_skill("skill-creator")` (per `specs/constitution.md` §7.5).
2. Update `skills/subagent-creator/SKILL.md` and `references/tooling-and-evals.md` to replace `tools:` with `groups:` everywhere, remove undocumented `browser`, and document all **7 optional frontmatter fields** (`name`, `description`, `groups`, `modelTier` [`fast` | `premium` | `ultra`; note Bob rejects `model`], `maxTurns` [integer > 0], `allowTools`, `denyTools`) plus the mandatory **multi-line YAML block-list** rule (inline arrays like `groups: [read]` are ignored by Bob).
3. Document all **10 valid `groups` values** (`read`, `edit`, `execute`, `mcp`, `skill`, `workflow`, `todo`, `subtask`, `subagent`, `mode`) and the complete **individual Bob tools catalogue** from `core-concepts/tools` (`read_file`, `glob`, `grep`, `list_files`, `GetSymbolsOverview`, `FindSymbol`, `FindReferencingSymbols`, `postprocess_file`, `write_file`, `apply_diff`, `insert_content`, `search_and_replace`, `execute_command`, `spawn_subagent`, `start_subtask`, `switch_mode`, `use_skill`, `start_workflow`, `update_todo_list`, `ask_followup_question`, and MCP server tools) in `references/tooling-and-evals.md` so `SKILL.md` stays concise (≤ 500 lines, mitigating `R-27`).
4. Update `SKILL.md` and `references/persona-design-patterns.md` to document `## Output Constraints` (per `DEC-P30-01`), direct `@agent:<name>` and parallel chat invocation, mode restrictions (`Agent` vs `Plan`/`Ask` vs Custom modes `allowedSubagents`), workspace-over-global precedence, workspace trust, reserved built-in names (`explore`, `general`), `Settings → Agents` management, and desktop/VS Code vs. CLI availability.
5. Replace legacy `new_task` references in `references/platform-bob-orchestrator.md`, `references/platform-bob-fallback.md`, and `references/testing-workflow.md` with `start_subtask` / `spawn_subagent`.
6. Update `skills/subagent-creator/README.md` and `references/troubleshooting.md` (covering inline-list pitfall, `model` vs `modelTier`, and `tools` vs `groups`), verify `## Contents` TOCs across all `references/*.md`, and validate with `scripts/validate-skill.sh`.

**Verification:**
```bash
./scripts/validate-skill.sh skills/subagent-creator
test "$(wc -l < skills/subagent-creator/SKILL.md)" -le 500 && echo "LINE BUDGET OK"
grep -rn "browser" skills/subagent-creator/SKILL.md skills/subagent-creator/references/tooling-and-evals.md
grep -rn "new_task" skills/subagent-creator/references/platform-bob-orchestrator.md skills/subagent-creator/references/platform-bob-fallback.md skills/subagent-creator/references/testing-workflow.md
# Expected: validate-skill exits 0, LINE BUDGET OK, and no matches from either grep
```

**Gate:** `skills/subagent-creator/` matches official Bob custom-agent documentation, has zero `browser` tool-group or `new_task` references, stays ≤ 500 lines, and passes `scripts/validate-skill.sh`.

---

#### T30-05 — Update `skills/subagent-creator/scripts/` and `evals/` for the official Bob custom-agent schema

- **Task ID:** `T30-05`
- **Workstream:** B (Enhance & Align `skills/subagent-creator` with Official Bob Documentation)
- **Dependencies:** T30-04
- **Files:** `skills/subagent-creator/scripts/init_agent.py` (modified), `skills/subagent-creator/scripts/validate_agent.py` (modified), `skills/subagent-creator/scripts/grade_run.py` (modified), `skills/subagent-creator/evals/evals.json` (modified), `skills/subagent-creator/evals/train.json` (modified)
- **Goal:** Update the bundled scaffolding, validation, grading scripts, and eval suites in `skills/subagent-creator/` to enforce and test the full official Bob custom-agent schema.

**Steps:**
1. Update `skills/subagent-creator/scripts/init_agent.py` to scaffold multi-line `groups:`, optional commented `modelTier`, `maxTurns`, `allowTools`, `denyTools`, and `## Output Constraints` (per `DEC-P30-01`).
2. Update `skills/subagent-creator/scripts/validate_agent.py` to:
   - Reject legacy `tools:` with a clear migration error pointing to `groups:`.
   - Validate `groups:` against all 10 official Bob tool groups (rejecting `browser` and unknown groups).
   - Detect and reject inline YAML list syntax (`groups: [...]`, `allowTools: [...]`, `denyTools: [...]`) in raw frontmatter text.
   - Validate `modelTier` (`fast` | `premium` | `ultra`, hard-error on `model:`), `maxTurns` (integer > 0), `allowTools`/`denyTools` (multi-line lists of strings; validate built-in tool names against `core-concepts/tools`, permit MCP server tools when `mcp` is in `groups` per `ASSUMPTION-P30-02`), and reserved built-in names (`explore`, `general`).
   - Apply `DEC-P30-01` (`## Output Constraints`) and `DEC-P30-02` (`description` colon rule).
3. Update `skills/subagent-creator/scripts/grade_run.py` to grade against the updated frontmatter and body schema.
4. Update `skills/subagent-creator/evals/evals.json` and `skills/subagent-creator/evals/train.json` to test `groups`, `modelTier`, `maxTurns`, `allowTools`, `denyTools`, `skill` group usage, and `subagent-creator` trigger phrases.
5. Verify Python syntax and JSON validity across all modified scripts and eval files.

**Verification:**
```bash
python3 -m py_compile skills/subagent-creator/scripts/init_agent.py \
  skills/subagent-creator/scripts/validate_agent.py \
  skills/subagent-creator/scripts/grade_run.py
python3 -c 'import json; json.load(open("skills/subagent-creator/evals/evals.json")); json.load(open("skills/subagent-creator/evals/train.json")); print("JSON OK")'
grep -rn "browser" skills/subagent-creator/scripts/
# Expected: py_compile exits 0, JSON OK, and no browser listed as a valid group
```

**Gate:** `skills/subagent-creator/scripts/` and `evals/` compile cleanly, enforce the official Bob custom-agent schema, and pass `scripts/validate-skill.sh skills/subagent-creator`.

---

### Workstream C — Update All 13 `agent_personas/*.md` Files & Clarify Skill Usage

---

#### T30-06 — Resolve `DEC-NEEDED-P30-03` (skill usage in `release-qa-reviewer.md` and `sdd-snapshot-agent.md`)

- **Task ID:** `T30-06`
- **Workstream:** C (Update All 13 `agent_personas/*.md` Files & Clarify Skill Usage)
- **Dependencies:** T30-04
- **Files:** `specs/decisions.md` (modified — append `DEC-P30-03`), `agent_personas/release-qa-reviewer.md` (read-only), `agent_personas/sdd-snapshot-agent.md` (read-only)
- **Goal:** Inspect `release-qa-reviewer.md` and `sdd-snapshot-agent.md` alongside their calling skills (`release-publish`, `sdd-rotate-phase`) to confirm whether each should remain standalone or add `skill` to `groups:` and invoke a skill, recording `DEC-P30-03` in `specs/decisions.md`.

**Steps:**
1. Read `agent_personas/release-qa-reviewer.md`, `skills/release-publish/SKILL.md`, `agent_personas/sdd-snapshot-agent.md`, and `skills/sdd-rotate-phase/SKILL.md` (including `templates/`).
2. Determine whether `release-qa-reviewer.md` leverages `release-publish` or `github-cli` skills, and whether `sdd-snapshot-agent.md` leverages `sdd-rotate-phase` templates/rules.
3. Record `DEC-P30-03` in `specs/decisions.md` with the confirmed `groups:` and skill-invocation disposition for both personas.

**Verification:**
```bash
grep -q "DEC-P30-03" specs/decisions.md && echo "DEC-P30-03 OK"
# Expected: DEC-P30-03 OK
```

**Gate:** `DEC-P30-03` is recorded in `specs/decisions.md`, establishing the authoritative `groups:` and skill-usage disposition for `release-qa-reviewer.md` and `sdd-snapshot-agent.md`.

---

#### T30-07 — Migrate the 7 skill-leveraging `agent_personas/*.md` files to `groups:` with `skill` and explicit `use_skill(...)` body guidance

- **Task ID:** `T30-07`
- **Workstream:** C (Update All 13 `agent_personas/*.md` Files & Clarify Skill Usage)
- **Dependencies:** T30-05, T30-06
- **Files:** `agent_personas/gh-workflows-runner.md` (modified), `agent_personas/git-workflows-runner.md` (modified), `agent_personas/go-qa-runner.md` (modified), `agent_personas/python-qa-runner.md` (modified), `agent_personas/quick-commit-agent.md` (modified), `agent_personas/release-changelog-validator.md` (modified), `agent_personas/rust-qa-runner.md` (modified)
- **Goal:** Migrate all 7 skill-leveraging agent personas to the official Bob custom-agent format (`groups:` with multi-line YAML lists including `skill`), clarify explicit `use_skill("<skill-name>")` invocation in each body, remove stale `external-references/` paths, and align `## Output Constraints`.

**Steps:**
1. Activate `subagent-creator` via `use_skill("subagent-creator")` before editing `agent_personas/` (per `specs/constitution.md` §7.6).
2. For each of the 7 personas, replace `tools:` with multi-line `groups:` including `- skill` and evaluate optional least-privilege fields (`modelTier`, `maxTurns`, `allowTools`, `denyTools`):
   - `gh-workflows-runner.md` → `read`, `execute`, `skill`; invoke `use_skill("github-cli")` and remove stale `external-references/github-cli/SKILL.md` path.
   - `git-workflows-runner.md` → `read`, `execute`, `skill`; invoke `use_skill("git-workflows")` for commit/branch scripts & rules.
   - `go-qa-runner.md` → `read`, `execute`, `skill`; invoke `use_skill("go-qa")` for Go QA script & check rules.
   - `python-qa-runner.md` → `read`, `execute`, `skill`; invoke `use_skill("python-qa")` for Python QA script & check rules.
   - `quick-commit-agent.md` → `execute`, `skill`; invoke `use_skill("quick-commit")` for commit validation & push rules.
   - `release-changelog-validator.md` → `read`, `skill`; invoke `use_skill("release-prepare")` for `changelog-format.md` rules.
   - `rust-qa-runner.md` → `read`, `execute`, `skill`; invoke `use_skill("rust-qa")` for Rust QA script & check rules.
3. Ensure every file ends with a clear `## Output Constraints` section preserving its structured JSON contract (per `DEC-P30-01`).
4. Validate all 7 updated personas using `skills/subagent-creator/scripts/validate_agent.py` inside a temporary `pyyaml` venv.

**Verification:**
```bash
grep -rn "^tools:" agent_personas/gh-workflows-runner.md agent_personas/git-workflows-runner.md \
  agent_personas/go-qa-runner.md agent_personas/python-qa-runner.md \
  agent_personas/quick-commit-agent.md agent_personas/release-changelog-validator.md \
  agent_personas/rust-qa-runner.md
grep -rn "external-references/" agent_personas/*.md
# Expected: no output from either grep
VENV_DIR=$(mktemp -d)
python3 -m venv --system-site-packages "$VENV_DIR"
"$VENV_DIR/bin/python3" -c "import yaml" 2>/dev/null || "$VENV_DIR/bin/pip" install --quiet pyyaml
for p in gh-workflows-runner git-workflows-runner go-qa-runner python-qa-runner quick-commit-agent release-changelog-validator rust-qa-runner; do
  "$VENV_DIR/bin/python3" skills/subagent-creator/scripts/validate_agent.py "agent_personas/${p}.md" || exit 1
  grep -q 'use_skill(' "agent_personas/${p}.md" || exit 1
done
rm -rf "$VENV_DIR" && echo "7 SKILL PERSONAS OK"
```

**Gate:** All 7 skill-leveraging personas declare multi-line `groups:` including `skill`, explicitly instruct `use_skill("<skill-name>")`, contain zero `external-references/` paths, include `## Output Constraints`, and pass `validate_agent.py`.

---

#### T30-08 — Migrate the 6 remaining `agent_personas/*.md` files to `groups:`, least-privilege fields, and `## Output Constraints`

- **Task ID:** `T30-08`
- **Workstream:** C (Update All 13 `agent_personas/*.md` Files & Clarify Skill Usage)
- **Dependencies:** T30-05, T30-06
- **Files:** `agent_personas/release-preflight-clean-tree.md` (modified), `agent_personas/release-preflight-tag-check.md` (modified), `agent_personas/release-preflight-test-suite.md` (modified), `agent_personas/release-qa-reviewer.md` (modified), `agent_personas/sdd-snapshot-agent.md` (modified), `agent_personas/sdd-status-analyzer.md` (modified)
- **Goal:** Migrate the remaining 6 personas in `agent_personas/` to the official Bob custom-agent format (`groups:` with multi-line YAML lists, `DEC-P30-03` skill disposition, appropriate optional fields, and `## Output Constraints`).

**Steps:**
1. Activate `subagent-creator` via `use_skill("subagent-creator")` before editing `agent_personas/` (per `specs/constitution.md` §7.6).
2. Migrate the 4 confirmed standalone personas to multi-line `groups:` and evaluate least-privilege optional fields:
   - `release-preflight-clean-tree.md` → `execute`
   - `release-preflight-tag-check.md` → `execute`
   - `release-preflight-test-suite.md` → `read`, `execute`
   - `sdd-status-analyzer.md` → `read`
3. Migrate `release-qa-reviewer.md` (`read`, `execute` [+ `skill` per `DEC-P30-03`]) and `sdd-snapshot-agent.md` (`read`, `edit` [+ `skill` per `DEC-P30-03`]), adding explicit `use_skill(...)` body guidance if `skill` is included.
4. Ensure every file includes `## Output Constraints` preserving its structured JSON contract (per `DEC-P30-01`).
5. Validate all 13 personas under `agent_personas/*.md` (excluding `AGENTS.md`) via `skills/subagent-creator/scripts/validate_agent.py`.

**Verification:**
```bash
grep -rn "^tools:" agent_personas/*.md
# Expected: no output
VENV_DIR=$(mktemp -d)
python3 -m venv --system-site-packages "$VENV_DIR"
"$VENV_DIR/bin/python3" -c "import yaml" 2>/dev/null || "$VENV_DIR/bin/pip" install --quiet pyyaml
for p in agent_personas/*.md; do
  [ "$(basename "$p")" = "AGENTS.md" ] && continue
  "$VENV_DIR/bin/python3" skills/subagent-creator/scripts/validate_agent.py "$p" || exit 1
done
rm -rf "$VENV_DIR" && echo "ALL 13 PERSONAS OK"
```

**Gate:** All 13 `agent_personas/*.md` files conform to the official Bob custom-agent format and pass `validate_agent.py` with zero legacy `tools:` keys.

---

### Workstream D — Update `scripts/` & Add `.github/workflows/` Agent Persona Validation Workflow

---

#### T30-09 — Update `scripts/validate_agent.py` (parity with `subagent-creator`) and add unit tests in `scripts/tests/test_validate_agent.py`

- **Task ID:** `T30-09`
- **Workstream:** D (Update `scripts/` & Add `.github/workflows/` Agent Persona Validation Workflow)
- **Dependencies:** T30-05
- **Files:** `scripts/validate_agent.py` (modified), `scripts/tests/test_validate_agent.py` (new file)
- **Goal:** Synchronize `scripts/validate_agent.py` with `skills/subagent-creator/scripts/validate_agent.py` and add comprehensive unit tests covering every Bob custom-agent schema rule and negative case.

**Steps:**
1. Synchronize `scripts/validate_agent.py` with `skills/subagent-creator/scripts/validate_agent.py` so both copies enforce identical rules (`ASSUMPTION-P30-01`, mitigating `R-26`):
   - Reject legacy `tools:` key with actionable migration message.
   - Enforce the 10 valid `groups:` values (reject `browser` and unknown groups).
   - Detect and reject inline YAML lists (`groups: [...]`, `allowTools: [...]`, `denyTools: [...]`) in raw frontmatter text (mitigating `R-25`).
   - Validate `modelTier` (`fast` | `premium` | `ultra`; hard-error on `model:`), `maxTurns` (integer > 0), `allowTools`/`denyTools` (built-in tools from `core-concepts/tools`; allow MCP tools when `mcp` in `groups` per `R-29`), and reserved names (`explore`, `general`).
   - Apply `DEC-P30-01` and `DEC-P30-02`.
2. Create `scripts/tests/test_validate_agent.py` using `unittest` covering positive fixtures (valid minimal and full frontmatter, `skill` group, MCP tools in `allowTools` with `mcp` group) and negative fixtures (legacy `tools:`, `browser` group, inline YAML lists, `model:` instead of `modelTier`, invalid `modelTier`, non-positive `maxTurns`, reserved names `explore`/`general`, unknown non-MCP tools).
3. Run the unit test suite inside a temporary `pyyaml` venv and verify diff parity between `scripts/validate_agent.py` and `skills/subagent-creator/scripts/validate_agent.py`.

**Verification:**
```bash
diff -u scripts/validate_agent.py skills/subagent-creator/scripts/validate_agent.py && echo "PARITY OK"
VENV_DIR=$(mktemp -d)
python3 -m venv --system-site-packages "$VENV_DIR"
"$VENV_DIR/bin/python3" -c "import yaml" 2>/dev/null || "$VENV_DIR/bin/pip" install --quiet pyyaml
"$VENV_DIR/bin/python3" -m unittest discover -s scripts/tests -p "test_validate_agent.py" -v
rm -rf "$VENV_DIR"
# Expected: PARITY OK and all unit tests PASS
```

**Gate:** `scripts/validate_agent.py` matches `skills/subagent-creator/scripts/validate_agent.py` exactly and all unit tests in `scripts/tests/test_validate_agent.py` pass.

---

#### T30-10 — Create `scripts/ci-validate-personas.sh` and wire it into `scripts/ci-test.sh`

- **Task ID:** `T30-10`
- **Workstream:** D (Update `scripts/` & Add `.github/workflows/` Agent Persona Validation Workflow)
- **Dependencies:** T30-09
- **Files:** `scripts/ci-validate-personas.sh` (new file), `scripts/ci-test.sh` (modified)
- **Goal:** Provide a single-command batch validation script for all `agent_personas/*.md` files (including `use_skill(...)` ↔ `skill` group consistency and validator parity check) and integrate it into `scripts/ci-test.sh`.

**Steps:**
1. Create `scripts/ci-validate-personas.sh` following `specs/constitution.md` §1.2 (`#!/usr/bin/env bash`, `set -euo pipefail`, `chmod +x`, stderr for errors, documented exit codes) and §3.3 (temporary `pyyaml` venv cleaned up on exit via `trap`).
2. In `scripts/ci-validate-personas.sh`:
   - Validate every `agent_personas/*.md` file (excluding `AGENTS.md`) via `scripts/validate_agent.py`.
   - Verify that every persona referencing `use_skill(` in its body declares `skill` in its frontmatter `groups:`.
   - Verify `scripts/validate_agent.py` parity with `skills/subagent-creator/scripts/validate_agent.py`.
3. Wire `scripts/ci-validate-personas.sh` (and `test_validate_agent.py`) into `scripts/ci-test.sh` under a `personas` target and include it in the `all` target.
4. Check `bash -n scripts/ci-validate-personas.sh` and `bash -n scripts/ci-test.sh`.

**Verification:**
```bash
test -x scripts/ci-validate-personas.sh && bash -n scripts/ci-validate-personas.sh && bash -n scripts/ci-test.sh
./scripts/ci-validate-personas.sh
# Expected: exit 0 across all 13 personas
```

**Gate:** `scripts/ci-validate-personas.sh` is executable, syntax-clean, wired into `scripts/ci-test.sh`, and exits 0.

---

#### T30-11 — Add `.github/workflows/agent-persona-lint.yml` and run full local validation across all 13 personas and 20 skills

- **Task ID:** `T30-11`
- **Workstream:** D (Update `scripts/` & Add `.github/workflows/` Agent Persona Validation Workflow)
- **Dependencies:** T30-07, T30-08, T30-10
- **Files:** `.github/workflows/agent-persona-lint.yml` (new file), `specs/validation.md` (modified — record evidence)
- **Goal:** Add an automated GitHub Actions PR lint workflow for `agent_personas/*.md` and execute the complete local validation suite across all 13 personas and 20 skills, recording evidence in `specs/validation.md`.

**Steps:**
1. Create `.github/workflows/agent-persona-lint.yml` with `permissions: contents: read`, triggered on `pull_request` to `main` for paths `agent_personas/**`, `scripts/validate_agent.py`, `scripts/ci-validate-personas.sh`, `scripts/tests/test_validate_agent.py`, and `skills/subagent-creator/**` (plus `workflow_dispatch`).
2. Configure the workflow job to set up Python 3, run `./scripts/ci-validate-personas.sh`, and run `scripts/tests/test_validate_agent.py`.
3. Validate the workflow YAML syntax using a temporary `pyyaml` venv.
4. Run the full local validation suite:
   - `./scripts/ci-validate-personas.sh`
   - `./scripts/ci-test.sh all`
   - `./scripts/ci-lint.sh`
   - `./scripts/ci-validate.sh`
   - `./scripts/ci-validate-openers.sh --self-test && ./scripts/ci-validate-openers.sh`
   - `./scripts/validate-skill.sh` on all 20 `skills/*/` directories
5. Record the verified command outputs in `specs/validation.md`.

**Verification:**
```bash
test -f .github/workflows/agent-persona-lint.yml
./scripts/ci-validate-personas.sh && \
  ./scripts/ci-lint.sh && \
  ./scripts/ci-validate.sh && \
  ./scripts/ci-validate-openers.sh --self-test && \
  ./scripts/ci-validate-openers.sh && \
  ./scripts/ci-test.sh all
for d in skills/*/; do ./scripts/validate-skill.sh "$d" || exit 1; done && echo "ALL 20 SKILLS + 13 PERSONAS OK"
```

**Gate:** `.github/workflows/agent-persona-lint.yml` is valid YAML, and all local validation/CI scripts pass with exit 0 across all 20 skills and 13 personas.

---

### Workstream E — Documentation & Governance Refresh

---

#### T30-12 — Update `specs/constitution.md` and scoped `AGENTS.md` files for `subagent-creator` and Bob custom-agent schema

- **Task ID:** `T30-12`
- **Workstream:** E (Documentation & Governance Refresh)
- **Dependencies:** T30-02, T30-07, T30-08, T30-10
- **Files:** `specs/constitution.md` (modified), `AGENTS.md` (modified), `skills/AGENTS.md` (modified), `agent_personas/AGENTS.md` (modified), `scripts/AGENTS.md` (modified)
- **Goal:** Codify the `subagent-creator` rename, official Bob custom-agent frontmatter schema (`groups:`, optional fields, multi-line lists, `skill` group requirement), and new persona CI scripts in `specs/constitution.md` and all affected scoped `AGENTS.md` files (per `constitution.md` §9).

**Steps:**
1. Update `specs/constitution.md` (bumping version to `1.12 (Phase 30 — v1.24.0)`):
   - §2.3 Module Boundaries: ensure `agent_personas/` describes Markdown (`.md`) custom-agent files rather than legacy YAML files.
   - §7.5 managed skill list: confirm `subagent-creator` replaces `persona-creator` (20 skills).
   - §7.6 subagent authoring gate: require `use_skill("subagent-creator")` before modifying `agent_personas/` and codify the official Bob custom-agent schema (`groups:`, 10 valid groups, optional `modelTier`/`maxTurns`/`allowTools`/`denyTools`, multi-line YAML lists, `skill` group + `use_skill(...)` body guidance for skill-leveraging personas, `## Output Constraints`).
2. Update `AGENTS.md` (root): add `scripts/ci-validate-personas.sh` to Primary Workflow Scripts and confirm `subagent-creator` in conventions.
3. Update `skills/AGENTS.md`: ensure `subagent-creator` replaces `persona-creator` in the 20-skill inventory.
4. Update `agent_personas/AGENTS.md`: replace `tools:` example with multi-line `groups:` + optional `modelTier`/`maxTurns`/`allowTools`/`denyTools`, update activation rule to `use_skill("subagent-creator")`, and document the `skill` group + `use_skill(...)` requirement.
5. Update `scripts/AGENTS.md`: document the updated `validate_agent.py` rules, `scripts/tests/test_validate_agent.py`, and `scripts/ci-validate-personas.sh`.

**Verification:**
```bash
grep -q "subagent-creator" specs/constitution.md AGENTS.md skills/AGENTS.md agent_personas/AGENTS.md
grep -q "ci-validate-personas.sh" AGENTS.md scripts/AGENTS.md
grep -q "groups:" agent_personas/AGENTS.md && ! grep -q "^tools:" agent_personas/AGENTS.md
# Expected: exit 0 for all checks
```

**Gate:** `specs/constitution.md` and all 4 affected `AGENTS.md` files accurately codify `subagent-creator`, the official Bob custom-agent schema, and `scripts/ci-validate-personas.sh`.

---

#### T30-13 — Refresh `README.md`, `docs/ARCHITECTURE.md`, `rules/04-documentation.md`, `specs/requirements.md`, `specs/spec-index.md`, and `specs/risk-register.md`

- **Task ID:** `T30-13`
- **Workstream:** E (Documentation & Governance Refresh)
- **Dependencies:** T30-11, T30-12
- **Files:** `README.md` (modified), `docs/ARCHITECTURE.md` (modified), `rules/04-documentation.md` (modified), `specs/requirements.md` (modified), `specs/spec-index.md` (modified), `specs/risk-register.md` (modified)
- **Goal:** Refresh all user-facing documentation, architecture diagrams/tables, rule files, and SDD governance documents to reflect the completed Phase 30 (`v1.24.0`) state.

**Steps:**
1. Update `README.md`: update skill inventory (`subagent-creator`), GitHub Actions workflow list (`.github/workflows/agent-persona-lint.yml`), and target version `1.24.0`.
2. Update `docs/ARCHITECTURE.md`: update `skills/` tree (`subagent-creator`), `scripts/` (`ci-validate-personas.sh`, `validate_agent.py`), `.github/workflows/` (`agent-persona-lint.yml`), and the custom-agent frontmatter contract (`groups:` + optional fields).
3. Verify `rules/04-documentation.md` has zero `persona-creator` references and reflects `subagent-creator`.
4. Update `specs/requirements.md`: mark Phase 30 custom-agent schema alignment and automated persona CI lint as resolved for `v1.24.0`, and confirm `subagent-creator` in the 20-skill inventory.
5. Update `specs/spec-index.md`: promote `SPEC-158`–`SPEC-163` from `Planned` to `Implemented` for Phase 30 (`v1.24.0`) and append a Phase 30 close entry to Version History.
6. Update `specs/risk-register.md`: mark `R-24`–`R-29` as `🟢 Mitigated` (or `🟡 Monitored` where appropriate) and record final verification evidence in `V-R24`–`V-R29`.

**Verification:**
```bash
grep -q "subagent-creator" README.md docs/ARCHITECTURE.md specs/requirements.md specs/spec-index.md
grep -q "agent-persona-lint.yml" README.md docs/ARCHITECTURE.md
grep -q "SPEC-163" specs/spec-index.md && grep -q "V-R29" specs/risk-register.md
# Expected: exit 0 for all checks
```

**Gate:** All user-facing docs, architecture docs, rules, and SDD governance indexes are synchronized for `v1.24.0` with zero stale `persona-creator` references.

---

### Workstream F — Pull Request, Release Rotation & `v1.24.0` Tag

---

#### T30-14 — Snapshot Phase 30, open/verify/merge PR, and release `v1.24.0`

- **Task ID:** `T30-14`
- **Workstream:** F (Pull Request, Release Rotation & `v1.24.0` Tag)
- **Dependencies:** T30-11, T30-13
- **Files:** `VERSION` (modified), `skills/*/SKILL.md` (20 files modified via `sync-skill-versions.sh`), `CHANGELOG.md` (modified), `release-notes/RELEASE_NOTES.md` (modified), `specs/plan.md` (modified), `specs/tasks.md` (modified), `specs/validation.md` (modified), `specs/phases/phase-30/plan.md` (new file), `specs/phases/phase-30/tasks.md` (new file), `specs/phases/phase-30/validation.md` (new file), `specs/phases/phase-30/notes.md` (new file), `specs/phases/README.md` (modified)
- **Goal:** Execute the final validation sweep, bump the repository to `1.24.0`, snapshot Phase 30, merge the Phase 30 PR after all CI checks pass, and publish the `v1.24.0` tag and GitHub release.

**Steps:**
1. Run the complete local validation suite (`ci-lint.sh`, `ci-validate.sh`, `ci-validate-personas.sh`, `ci-validate-openers.sh --self-test && ci-validate-openers.sh`, `ci-test.sh all`, and `validate-skill.sh` across all 20 skills).
2. Bump `VERSION` to `1.24.0` and run `./scripts/sync-skill-versions.sh` to synchronize `metadata.version: "1.24.0"` across all 20 `SKILL.md` files.
3. Update `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md` with Phase 30 (`v1.24.0`) entries — including a migration/cleanup note for existing users who still have `~/.bob/skills/persona-creator/` installed (`R-28`), and validate via `./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md`.
4. Mark all Phase 30 tasks `[x]` in `specs/tasks.md`, all gates `[x]` in `specs/validation.md`, and Phase 30 status `✅ Complete` in `specs/plan.md`; create the frozen snapshot `specs/phases/phase-30/` (`plan.md`, `tasks.md`, `validation.md`, `notes.md`) and update `specs/phases/README.md`.
5. Push the Phase 30 branch, open a Pull Request targeting `main`, and verify all GitHub Actions workflows (`skill-lint.yml` and `agent-persona-lint.yml`) pass green on the PR.
6. Merge the PR to `main`, create and push annotated tag `v1.24.0` on `main`, and verify `.github/workflows/release.yml` publishes the GitHub release for `v1.24.0`.

**Verification:**
```bash
test "$(cat VERSION)" = "1.24.0" && echo "VERSION OK"
test -z "$(grep -L 'version: "1.24.0"' skills/*/SKILL.md)" && echo "20/20 SYNCED"
./scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md CHANGELOG.md
test -d specs/phases/phase-30 && test -z "$(grep -r -- '- \[ \]' specs/phases/phase-30/)" && echo "SNAPSHOT OK"
# Manual: verify PR merged to main, CI workflows green, and v1.24.0 GitHub release published
```

**Gate:** `VERSION` is `1.24.0`, all 20 skills are synced, `specs/phases/phase-30/` is snapshotted with zero unchecked boxes, the Phase 30 PR is merged with green CI, and `v1.24.0` is tagged and published.
