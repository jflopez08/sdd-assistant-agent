# Current Tasks — support-troubleshooter Agent for Bob

**Phase:** 15 — Authoring Templates, Reference-File Structure, and Release 1.14.0

**Version:** 1.13.0 → 1.14.0

**Target Release:** `v1.14.0`

**Status:** ✅ Complete — all Phase 15 tasks done; `v1.14.0` published

---

> **Lifecycle notice**
>
> **At Phase 15 close:** This file will be snapshotted verbatim to
> `specs/phases/phase-15/tasks.md` before any changes are made to the root file.
>
> **Prior phase tasks** are archived in:
> - [`specs/phases/phase-01/tasks.md`](phases/phase-01/tasks.md) — Phase 01 (Foundation and Release 1.0.0)
> - [`specs/phases/phase-02/tasks.md`](phases/phase-02/tasks.md) — Phase 02 (Persona Migration, Governance and Release 1.1.0)
> - [`specs/phases/phase-03/tasks.md`](phases/phase-03/tasks.md) — Phase 03 (Skill Template Hardening and Release 1.2.0)
> - [`specs/phases/phase-04/tasks.md`](phases/phase-04/tasks.md) — Phase 04 (Installer Scripts and Documentation and Release 1.3.0)
> - [`specs/phases/phase-05/tasks.md`](phases/phase-05/tasks.md) — Phase 05 (atlassian-support-investigator Enhancement and Release 1.4.0)
> - [`specs/phases/phase-06/tasks.md`](phases/phase-06/tasks.md) — Phase 06 (support-local-codebase-search Rename, Generalization, and Release 1.5.0)
> - [`specs/phases/phase-07/tasks.md`](phases/phase-07/tasks.md) — Phase 07 (support-ibm-knowledge-search Creation and Release 1.6.0)
> - [`specs/phases/phase-08/tasks.md`](phases/phase-08/tasks.md) — Phase 08 (support-web-knowledge-search Creation and Legacy Cleanup and Release 1.7.0)
> - [`specs/phases/phase-09/tasks.md`](phases/phase-09/tasks.md) — Phase 09 (support-public-sf-response-writer Rename, Generalization, HTML Template Migration, and Release 1.8.0)
> - [`specs/phases/phase-10/tasks.md`](phases/phase-10/tasks.md) — Phase 10 (support-technote-writer Rename, Generalization, HTML Template Migration, OS-Aware Workflow, and Release 1.9.0)
> - [`specs/phases/phase-11/tasks.md`](phases/phase-11/tasks.md) — Phase 11 (qradar-thread-dump-investigator Rename, Enrichment, and Release 1.10.0)
> - [`specs/phases/phase-12/tasks.md`](phases/phase-12/tasks.md) — Phase 12 (support-research-unifier Creation and Release 1.11.0)
> - [`specs/phases/phase-13/tasks.md`](phases/phase-13/tasks.md) — Phase 13 (support-internal-sf-ps-writer Creation, Companion Skills Alignment, and Release 1.12.0)
> - [`specs/phases/phase-14/tasks.md`](phases/phase-14/tasks.md) — Phase 14 (Output Location and File-Name Standard for Four Core Skills and Release 1.13.0)
>
> Do not modify files under `specs/phases/` unless the maintainer explicitly approves a controlled correction.

---

## Phase 15 — Authoring Templates, Reference-File Structure, and Release 1.14.0

### Overview

Phase 15 aligns the authoring templates with the nine live skills and gives every reference file one
navigation standard. Goal 1 makes subagent delegation a mandatory, conditional rule in the four skill
templates under `templates/skills/`: when `uses_subagents` is `true`, the skill MUST ALWAYS OFFLOAD AND
DELEGATE the designated work through `spawn_subagent`, with inline execution only as a reported failure
fallback. The frontmatter default `uses_subagents: false` stays in all four variants, and
`support-research-unifier` remains the recorded opt-out. Goal 2 adds a standard `## Contents` section
(anchor links to every `##` heading, closed by one `---`) to the reference templates under
`templates/skills/references/`, their `.doc.md` files, the quality checklist, and the templates README.

Goal 3 applies the Goal 2 standard to the 31 non-compliant reference files across the nine live skills in
`skills/`, by insertion of the `## Contents` block and its `---` separator only, with one recorded
exception (`DEC-15-03`, the unresolved `#hand-off-digest-1` entry in
`skills/core/support-research-unifier/references/examples.md`). Goal 4 enhances
`templates/modes/mode-template.yaml` by additions only (zero deleted lines against baseline `895ca4d`),
abstracting generic confirmation-gate, subagent-delegation, timestamp, persona-inventory, and
orchestrator patterns from the read-only `external-references/sdd-workflower.yaml`, adds
`templates/modes/mode-template.yaml.doc.md`, and updates `templates/modes/README.md`.

The phase also re-runs the baseline inventories, updates the structural documents in the same PRs as the
changes they describe, records `DEC-15-01` to `DEC-15-13` and the `RSK-P15-*` risks, validates the result
with the Contents audit, template dry runs, mode-template checks, an installer dry run, and a
frozen-history check, and publishes Git tag and GHE release `v1.14.0` (MINOR). No skill or persona is
added, renamed, or removed (nine skills, eight personas), no `SKILL.md` body, persona, script, installer,
or constitution text changes, and no skill runtime behavior or output format changes; the only
`SKILL.md` edit is the `metadata.version` value in T15-12.

**Workstreams:**
- **A — Architecture and Structural Documentation Updates:** 3 tasks (T15-01 to T15-03)
- **B — Decision Records and Maintainer Decisions:** 3 tasks (T15-04 to T15-06)
- **C — Mode Template Enhancement:** 4 tasks (T15-07 to T15-10)
- **D — Release Preparation and Publication (v1.14.0):** 8 tasks (T15-11 to T15-18)
- **E — Skill Reference Files Contents Alignment:** 10 tasks (T15-19 to T15-28)
- **F — Skill Template Updates:** 4 tasks (T15-29 to T15-32)
- **G — Validation and Quality Gates:** 7 tasks (T15-33 to T15-39)

### Task Index

Tasks are ordered strictly by dependency tier (Tier 0 first, then ascending; ties sorted by task ID).
No task references a dependency that appears later in this table. The task bodies below are grouped by
workstream (A to G, the alphabetical presentation order of `specs/plan.md`) for readability; the
execution order is the order of this index. Every task starts as `[ ]`; the Done cell and the task's
own checkbox change to `[x]` only after the task's implementation and Validation block pass
(rule C-12).

| Task ID | Title | Workstream | Dependencies | Done |
|---------|-------|------------|--------------|------|
| T15-01 | Re-run the `contents_audit` and old-path inventories, with the nine-skill matrix | A | — | [x] |
| T15-04 | Resolve maintainer decisions D1 to D13 | B | — | [x] |
| T15-05 | Record `DEC-15-01` to `DEC-15-13` in `specs/decisions.md` | B | T15-01, T15-04 | [x] |
| T15-06 | Add the `RSK-P15-*` risks to `specs/risk-register.md` | B | T15-04 | [x] |
| T15-02 | Ship the interim structural documentation update with the first template PR | A | T15-05 | [x] |
| T15-07 | Record the mode template enhancement plan and baseline metrics | C | T15-05 | [x] |
| T15-29 | Update the four SKILL templates with conditional mandatory subagent rules | F | T15-05 | [x] |
| T15-30 | Update the template guidance and quality checklists | F | T15-05 | [x] |
| T15-31 | Update the reference templates with `## Contents` | F | T15-05 | [x] |
| T15-08 | Enhance `templates/modes/mode-template.yaml` by additions only | C | T15-05, T15-07 | [x] |
| T15-19 | Align `support-atlassian-investigator` references with `## Contents` | E | T15-05, T15-31 | [x] |
| T15-20 | Align `support-ibm-knowledge-search` references with `## Contents` | E | T15-05, T15-31 | [x] |
| T15-21 | Align `support-internal-sf-ps-writer` references with `## Contents` | E | T15-05, T15-31 | [x] |
| T15-22 | Align `support-local-codebase-search` references with `## Contents` | E | T15-05, T15-31 | [x] |
| T15-23 | Align `support-public-sf-response-writer` references with `## Contents` | E | T15-05, T15-31 | [x] |
| T15-24 | Align `support-research-unifier` references with `## Contents` and fix the anchor | E | T15-05, T15-31 | [x] |
| T15-25 | Align `support-technote-writer` references with `## Contents` | E | T15-05, T15-31 | [x] |
| T15-26 | Align `support-web-knowledge-search` references with `## Contents` | E | T15-05, T15-31 | [x] |
| T15-27 | Align `qradar-thread-dump-investigator` references with `## Contents` | E | T15-05, T15-31 | [x] |
| T15-32 | Run the skill template dry runs and the validation check | F | T15-29, T15-30, T15-31 | [x] |
| T15-09 | Create `templates/modes/mode-template.yaml.doc.md` | C | T15-08 | [x] |
| T15-28 | Cross-verify the reference-file alignment across `skills/` | E | T15-19, T15-20, T15-21, T15-22, T15-23, T15-24, T15-25, T15-26, T15-27 | [x] |
| T15-10 | Update `templates/modes/README.md` | C | T15-08, T15-09 | [x] |
| T15-37 | Run the quality checklist regression across all nine skills | G | T15-28, T15-29, T15-30 | [x] |
| T15-03 | Final pass over the structural documentation | A | T15-02, T15-10, T15-28, T15-29, T15-30, T15-31 | [x] |
| T15-33 | Run the skill, persona, and CI validation scripts | G | T15-10, T15-28, T15-31 | [x] |
| T15-34 | Run the Contents audit and the change-scope checks | G | T15-10, T15-28, T15-29, T15-30, T15-31 | [x] |
| T15-36 | Validate the mode template (YAML parse, structure, token scan) | G | T15-10 | [x] |
| T15-35 | Run the template grep checks for Goals 1 and 2 | G | T15-03, T15-29, T15-30, T15-31 | [x] |
| T15-38 | Run the additive-only, installer dry-run, and frozen-history checks | G | T15-03, T15-10, T15-28, T15-31 | [x] |
| T15-39 | Record the pre-tag gates `V15-01` to `V15-21` in `specs/validation.md` | G | T15-03, T15-05, T15-06, T15-32, T15-33, T15-34, T15-35, T15-36, T15-37, T15-38 | [x] |
| T15-11 | Confirm every carrying PR and the pre-tag gates are merged to `main` | D | T15-39 | [x] |
| T15-12 | Bump `VERSION` and sync all `metadata.version` fields to `1.14.0` | D | T15-11 | [x] |
| T15-13 | Write release notes and CHANGELOG entry for v1.14.0 | D | T15-12 | [x] |
| T15-14 | Run the pre-release audit and the `release.sh --dry-run` rehearsal | D | T15-13 | [x] |
| T15-15 | Open the release PR | D | T15-14 | [x] |
| T15-16 | Merge the release PR and create the annotated tag `v1.14.0` | D | T15-15 | [x] |
| T15-17 | Push the tag and publish the GHE release `v1.14.0` | D | T15-16 | [x] |
| T15-18 | Close out Phase 15 gates and status after publication | D | T15-17 | [x] |

**Workstream legend:**
- **A** — Architecture and Structural Documentation Updates
- **B** — Decision Records and Maintainer Decisions
- **C** — Mode Template Enhancement
- **D** — Release Preparation and Publication (v1.14.0)
- **E** — Skill Reference Files Contents Alignment
- **F** — Skill Template Updates
- **G** — Validation and Quality Gates

**Parallel opportunities (from `specs/plan.md`):**
- T15-01 and T15-04 can start together.
- T15-05 and T15-06 can run in parallel once T15-04 completes (T15-05 also waits for T15-01).
- T15-07, T15-29, T15-30, and T15-31 can run in parallel after T15-05 (T15-08 and T15-09 also run beside
  T15-29, T15-30, and T15-31 once their own dependencies are met), one branch per task.
- T15-19 to T15-27 can run in parallel, one branch per skill directory, after T15-05 and T15-31.
- T15-09 and T15-10 can run in parallel with the reference-file tasks; T15-10 can run beside T15-31.
- T15-02 can run beside T15-08 (it is authored inside the first template PR, T15-29 or T15-31).
- T15-33, T15-34, T15-35, and T15-36 can run in parallel; T15-37 and T15-38 can run in parallel.
  Independent suites run as parallel subagents with `name: "general"` (rule T-07) and are collected
  before continuing (T-09).
- T15-11 to T15-18 (Workstream D) are strictly sequential and have no parallel task.

**Conventions that apply to every task:**
- Branch per task: `feature/<task-id-lowercase>` (for example `feature/t15-01`). Planning-only spec
  commits (such as this task population) may use a descriptive `feature/` branch
  (`feature/phase-15-tasks`). T15-12, T15-13, and T15-14 are prepared on the single release branch
  `feature/t15-15`, the branch named by the plan for the release PR that T15-15 opens. T15-12, T15-13,
  T15-14, and T15-15 are committed on `feature/t15-15`, the branch of the release PR, as a recorded
  exception to S-25 (`feature/<task-id-lowercase>`); the branch is not renamed.
- **PR grouping** (one task, one PR, each with its own gates; confirmed when each branch is opened):
  1. *Planning population* (this file on `feature/phase-15-tasks`): doc-only, merged before T15-01 starts.
  2. *Inventory and decision records* (T15-01, T15-04): task records only; they are committed with the
     next Phase 15 PR. *Decision and risk records* (T15-05, T15-06): doc-only PR(s). A `docs(specs):`
     status-line PR for earlier records exists only if the maintainer accepts D13 and needs maintainer
     approval (rule D-21).
  3. *Skill templates* (T15-29, T15-30) and *reference templates* (T15-31): one PR per task. The interim
     documentation update T15-02 is authored last and ships as the closing step of the FIRST template PR
     (T15-29 or T15-31, whichever merges first), because a structural document must describe files that
     exist in its own PR (`AGENTS.md` update policy, `specs/constitution.md` §9, D-01, D-02); the other
     template task re-checks `docs/ARCHITECTURE.md` and `templates/skills/README.md` before its own
     merge. T15-29 and T15-31 do not depend on T15-02.
  4. *Mode template* (T15-08, T15-09, T15-10): one PR per task. T15-07 edits no file under `templates/`;
     its record is committed with the T15-08 PR.
  5. *Reference-file alignment* (T15-19 to T15-27): one PR per skill directory. T15-28 is a verification
     record only and is committed with the next Phase 15 PR.
  6. *Structural documentation final pass* (T15-03): its own PR.
  7. *Pre-tag evidence* (T15-32 to T15-39, the evidence that T15-11 confirms merged): carries
     `specs/validation.md` and task records only; the Workstream G tasks (T15-33 to T15-39) change no
     other repository file. T15-39 marks the pre-tag gates; T15-11 opens no PR.
  8. *Release* (T15-12 to T15-15): version bump, release notes, and changelog in one PR from
     `feature/t15-15`, commit message `chore(release): bump VERSION to 1.14.0`. T15-16 merges it and
     creates the tag locally; T15-17 pushes the tag and publishes the GHE release; neither opens a PR.
  9. *Doc-only close-out* (T15-18) follows publication and is its own PR.
- **Task record.** Wherever a task says "record" a finding or evidence, add a line
  `**Task record:** <finding>` directly below that task's **Gate** line in this file. It is committed
  with the PR that carries the task. Gate evidence in `specs/validation.md` is labelled "cited" or
  "re-run".
- **Clean-tree checks ignore `specs/tasks.md`.** Checkbox and task-record updates in this file are
  expected while a pipeline runs, so every clean-tree command in this phase is
  `git status --short -- . ':(exclude)specs/tasks.md'`. The checkbox updates are committed with the
  next PR, or by T15-18.
- **Diff checks against the baseline include uncommitted work.** A template, skill, mode, or spec diff
  against `895ca4d` is written `git diff 895ca4d -- <paths>` (working tree against the baseline), not
  `895ca4d..HEAD`, so edits that are not yet committed are still seen. Add
  `git status --short -- <paths>` to catch new untracked files. Checks that assert "no change" for one
  workstream use the merge base with `main` (`git merge-base HEAD main`), not `895ca4d`, because other
  workstreams merge independently.
- **Baseline refs.** The template, skill, mode, and spec diff checks use baseline `895ca4d`
  (`895ca4d60fceadca41120b25b650c6b932817876`, the commit that added
  `phase-planning-prompts/phase-15-prompt.md`). The frozen-history check alone uses `7c2a62a`
  (`7c2a62a17fcdfa24d05f37f97b124cda47330d26`, the commit before the prompt was added): against
  `895ca4d` it would print nothing, against `7c2a62a` it prints exactly
  `A	phase-planning-prompts/phase-15-prompt.md`. T15-01 records `git rev-parse` of both. This task
  population was written on `feature/phase-15-tasks` at HEAD `74ac92d`; `VERSION` is `1.13.0`; the
  latest tag is `v1.13.0`; the target is `1.14.0` and tag `v1.14.0`, with no intermediate or later tag.
- **Post-publication gates.** `V15-22` to `V15-24` need the version bump, release notes, tag, or GHE
  release. T15-39 marks the 21 pre-tag gates (`V15-01` to `V15-21`) and the tag is created only after
  they have passed (rule D-07); T15-12, T15-13, and T15-17 produce the evidence for `V15-22`, `V15-23`,
  and `V15-24`; T15-18 marks `V15-22` to `V15-24` after publication. Gate rows are worded "has passed"
  and evidence commands use the bracket form `"✅ PAS[S]"` so that a gate row never matches its own
  evidence command; gate status is marked only after the evidence command has run.
- **Changelog heading format.** The repository heading format is `## [v1.14.0]`.
- **Strict Additive Change rule (Goal 3, Workstream E).** Each reference-file edit inserts the
  `## Contents` block and its `---` separator only; no existing line, heading, table, code block, or
  example is modified, reworded, reformatted, or renamed. Use `insert_content` or `apply_diff`; never
  `write_file` on an existing reference file. The one exception is `DEC-15-03`: in
  `skills/core/support-research-unifier/references/examples.md`, the entry `#hand-off-digest-1` becomes
  `#hand-off-digest` (one deleted and one added line, `1	1`), kept only if the maintainer's T15-04
  answer is "fix". Every other edited file shows zero deletions in
  `git diff --numstat 895ca4d -- 'skills/*/*/references/*.md'`.
- **`## Contents` standard (`DEC-15-07`).** Heading `## Contents` after the intro (and after the intro's
  own `---` where one exists) and before the first other `##` heading; a bulleted list of anchor links to
  every `##` heading that follows (`###` entries optional); exactly one `---` after the list; GitHub slug
  anchors (underscores kept, an em dash gives a double hyphen, backticks stripped, `-1` suffix for
  duplicates, headings inside code fences ignored). The `contents_audit` function documented in the
  "Planning Inspection Findings" of `specs/plan.md` is the authority; target `files=59 non-compliant=0`.
  Gate and evidence text uses `non-compliant=0`, not the literal `NON-COMPLIANT`.
- **`contents_audit` is a shell function, not an installed command.** Every task that runs it first
  defines it in the current shell by pasting the function from "Planning Inspection Findings" in
  `specs/plan.md` (it needs only `git` and `python3`, no `pyyaml`) and runs it from the repository root.
  The function is never saved into the repository.
- **Mode template is additive only (Goal 4, Workstream C).** `templates/modes/mode-template.yaml` receives
  insertions only (`insert_content` or `apply_diff`, never a rewrite, from the bottom of the file upward).
  Zero baseline lines are deleted, modified, reordered, renumbered, or re-indented, and the final line
  `- mode` stays last, unmodified, with no trailing newline. BOTH checks must pass after every batch: the
  raw check (`git diff --numstat 895ca4d -- templates/modes/mode-template.yaml`, deletions column `0`) and
  the parsed ordered-subsequence check of Workstream G step 6. Because `whenToUse` and `customInstructions`
  are folded `>-` scalars, new text next to a same-indent baseline line is separated from it by one blank
  line. The `STEP 2` defect is recorded as a follow-up and not repaired.
- **SKILL.md invariant.** No `SKILL.md` body or line count changes in this phase. The zero-change check
  `git diff 895ca4d -- skills/*/*/SKILL.md` is empty until T15-12; after T15-12 the only change in the nine
  files is the `metadata.version` value, a separate change that does not contradict the Workstream E rule.
- **`uses_subagents` default.** All four SKILL templates keep `uses_subagents: false` in the frontmatter.
  For a `false` skill the author deletes the pre-written conditional blocks and their comments entirely,
  because check 9 of `scripts/validate-skill.sh` greps the whole body for the literal `spawn_subagent`.
  `support-research-unifier` stays `uses_subagents: false` and its baseline WARN is unchanged.
- Project Rule D-08: activate `skill-creator` (`use_skill`) before touching any file under a managed
  skill directory under `skills/` (T15-19 to T15-27, one activation per task, not batched across skill
  directories), and before the version sync in T15-12 (constitution §7.5). Files under `templates/` are
  not a managed skill directory.
- Project Rule D-09: activate `persona-creator` before editing any file in `agent_personas/`
  (constitution §7.6). No file in `agent_personas/` changes in Phase 15 (plan Non-Goals).
- Python tools that need `pyyaml` run in a throwaway venv (`mktemp -d`) removed afterwards
  (Constitution §3.3):

  ```bash
  VENV_DIR=$(mktemp -d); python3 -m venv "$VENV_DIR"
  "$VENV_DIR/bin/pip" install --quiet pyyaml
  # ... run commands with "$VENV_DIR/bin/python3" ...
  rm -rf "$VENV_DIR"
  ```

- `specs/phases/`, `phase-planning-prompts/`, and `external-references/` are read-only frozen history.
  The only addition is `phase-planning-prompts/phase-15-prompt.md`; `external-references/sdd-workflower.yaml`
  is a read-only source. The `specs/phases/phase-15/` snapshot is created later by `sdd-rotate-phase` and
  is outside the check. The check is
  `git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references`.
- Always run `date +%Y-%m-%d` before writing any content that includes a date (rule C-05), including
  the T15-04 answer log and the T15-13 release notes and changelog entry.
- Confirmation gates C-15 to C-19 apply to every commit, push, PR, merge, tag, and release.
  `scripts/release.sh` bundles several steps without per-step confirmation and is used only as a
  `--dry-run` rehearsal. Any step that writes outside the repository (the T15-32 dry-run scaffolds and the
  T15-38 installer dry run, both under `mktemp -d`) carries its own C-03 confirmation, and its cleanup is
  recorded.
- **No change** to any `SKILL.md` body, any persona, any script or installer, any Companion Skills table,
  `modes/support-troubleshooter.yaml` (stays an empty placeholder), or `specs/constitution.md` (unless
  T15-01 finds a contradicting line, which routes a `docs(specs):` amendment through maintainer approval,
  rule D-21), and no change to skill runtime behavior or output format (plan Non-Goals). No new, renamed,
  or removed skill or persona. No cross-skill runtime dependency is introduced.

---

## Workstream A — Architecture and Structural Documentation Updates

### T15-01 — Re-run the `contents_audit` and old-path inventories, with the nine-skill matrix

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Re-run the planning inspections against the working tree and record the full results, so that T15-04 (decisions D1 to D13) and T15-05 (supersession scope of D13) start from a verified inventory.

**Expected changes:**
- Finding recorded in the task record; no repository file

**Dependencies:** None

**Implementation Steps:**
1. Run `git rev-parse 895ca4d` and `git rev-parse 7c2a62a` and record both full SHAs (planning values `895ca4d60fceadca41120b25b650c6b932817876` and `7c2a62a17fcdfa24d05f37f97b124cda47330d26`), plus `git rev-parse --short HEAD` as the inventory baseline.
2. Define `contents_audit` from "Planning Inspection Findings" in `specs/plan.md` (shell function only, nothing saved in the repository) and run it over `skills/*/*/references/` and `templates/skills/references/`; record the full output, the confirmed list of 31 non-compliant skill reference files, the one deviation in `skills/core/support-research-unifier/references/examples.md`, and the summary `files=59 non-compliant=36`.
3. Run the repository-wide "subagents are optional" search (tracked files, excluding `specs/phases/`, `phase-planning-prompts/`, and `external-references/`) for `uses_subagents: false`, `runs entirely in the main context`, `if uses_subagents`, `Required if`, `Optional` (in `templates/skills/README.md`), `do it inline`, and `if the skill delegates`; classify every hit as template (change), skill (unchanged), tooling (unchanged), or history (unchanged), and confirm that the set of template hits equals the file list planned in Workstream F.
4. Run `grep -n -i "uses_subagents" templates/skills/*.doc.md` and record a change or keep decision per hit; search `specs/decisions.md` for records that say subagents are optional and record the exact list or "none".
5. Read `install.sh`, `install.ps1`, `scripts/*`, `scripts/tests/`, and `scripts/AGENTS.md` and record that none installs, copies, or reads `templates/` and none rejects a `## Contents` section.
6. Record the four template `SKILL*.md` line counts (baseline 212, 185, 195, 77), the `skills/*/SKILL.md` count (9), and the mode template baseline from `895ca4d` (734 lines, 733 newline characters, SHA-256 `23a4ee0983e2827ffb26eaed5528f29b39ec4298e88d7742e4d023dc62f44281`, 99 distinct tokens on 108 lines, dummy-token YAML parse result using the throwaway venv pattern of constitution §3.3).
7. Build the nine-skill matrix (`uses_subagents`, "Subagent Delegation" line range, bold Mandatory Rules row line, reference-file count, count lacking Contents), including the finding that seven skills carry the bold row and `support-internal-sf-ps-writer` has a plain row.
8. Add the findings as a `**Task record:**` line below this task's Gate; this task is read-only, so no `skill-creator` or `persona-creator` activation is needed.

**Validation:**
```bash
# Both baseline commits resolve to the planning SHAs
git rev-parse 895ca4d 7c2a62a
# Expected: 895ca4d60fceadca41120b25b650c6b932817876 and 7c2a62a17fcdfa24d05f37f97b124cda47330d26

# Contents audit over skills/ and templates/skills/references/ (function body copied from specs/plan.md)
eval "$(awk '/^contents_audit\(\) \{/{f=1} f{print} f&&/^\}/{exit}' specs/plan.md)"
contents_audit | tail -1
# Expected: Audit summary: files=59 non-compliant=36

# "Subagents are optional" search, hits grouped per file for classification
git grep -n -E "uses_subagents: false|runs entirely in the main context|if .?uses_subagents|Required if" -- . ':!specs/phases' ':!phase-planning-prompts' ':!external-references' ':!skills/*/*/SKILL.md' | cut -d: -f1 | sort | uniq -c
# Expected: hits only in the four templates/skills/SKILL*.md files and their .doc.md files, skill-quality-checklist.md, templates/skills/README.md, scripts/validate-skill.sh, AGENTS.md, skills/AGENTS.md, docs/ARCHITECTURE.md, CHANGELOG.md, and specs/ files

grep -n "Optional" templates/skills/README.md
# Expected: the tier-table rows; the references/subagent-guide.md row is the one to change

git grep -n -i -E "do it inline|if the skill delegates" -- . ':!specs' ':!phase-planning-prompts' ':!external-references'
# Expected: templates/skills/SKILL.md.doc.md and templates/skills/references/subagent-guide.md only

grep -n -i "uses_subagents" templates/skills/*.doc.md | wc -l
# Expected: a count to classify hit by hit (19 at planning time)

grep -n -i -E "subagents? (are|is) optional|optional subagent" specs/decisions.md
# Expected: no output (record "none"; the DEC-15-13 planning result)

# Nothing in the installers or scripts reads templates/ or rejects a Contents section
grep -rnE "templates|Contents" install.sh install.ps1 scripts
# Expected: no output

# Template and skill counts
wc -l templates/skills/SKILL.md templates/skills/SKILL.core.md templates/skills/SKILL.specialized.md templates/skills/SKILL.minimal.md
find skills -name SKILL.md | wc -l
# Expected: 212, 185, 195, 77 lines at baseline; 9 SKILL.md files

# Mode template baseline from 895ca4d
git show 895ca4d:templates/modes/mode-template.yaml | awk 'END{print NR}'
git show 895ca4d:templates/modes/mode-template.yaml | wc -l
git show 895ca4d:templates/modes/mode-template.yaml | shasum -a 256
git show 895ca4d:templates/modes/mode-template.yaml | grep -o '{{[A-Z0-9_]*}}' | sort -u | wc -l
git show 895ca4d:templates/modes/mode-template.yaml | grep -c '{{'
# Expected: 734, 733, 23a4ee0983e2827ffb26eaed5528f29b39ec4298e88d7742e4d023dc62f44281, 99, 108

# Dummy-token YAML parse in a throwaway venv (constitution section 3.3)
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR"
"$VENV_DIR/bin/pip" install --quiet pyyaml
git show 895ca4d:templates/modes/mode-template.yaml | sed 's/{{[A-Z0-9_]*}}/DUMMY/g' | "$VENV_DIR/bin/python3" -c 'import sys,yaml; d=yaml.safe_load(sys.stdin); print(sorted(d["customModes"][0]))'
rm -rf "$VENV_DIR"
# Expected: seven keys: customInstructions, description, groups, name, roleDefinition, slug, whenToUse

# Nine-skill matrix inputs
grep -n "^  uses_subagents" skills/*/*/SKILL.md
grep -n "^## Subagent Delegation" skills/*/*/SKILL.md
grep -nE "^\| \*\*YOU MUST ALWAYS" skills/*/*/SKILL.md | cut -d: -f1,2
git ls-files 'skills/*/*/references/*.md' | wc -l
# Expected: 8 true and 1 false (support-research-unifier); 8 sections; 7 bold rows (support-internal-sf-ps-writer has a plain row at line 67); 54 reference files

# Task is read-only: clean tree
git status --short -- . ":(exclude)specs/tasks.md"
# Expected: no output
```

**Gate:** The Contents audit (`files=59 non-compliant=36`), the classified "subagents are optional" hit list, the script and installer confirmation, the baseline hashes and counts, and the nine-skill matrix are recorded in a `**Task record:**` line, and the set of template hits equals the file list planned in Workstream F.
**Task record:** Baseline commits resolved to `895ca4d60fceadca41120b25b650c6b932817876` (`895ca4d`) and `7c2a62a17fcdfa24d05f37f97b124cda47330d26` (`7c2a62a`); inventory baseline HEAD is `2102bcb`. Re-running `contents_audit` produced `files=59 non-compliant=36` (31 missing Contents in skills reference files, 1 anchor deviation `#hand-off-digest-1` in `skills/core/support-research-unifier/references/examples.md`, 4 missing Contents in `templates/skills/references/`). Repository-wide "subagents are optional" search classified: template hits (`templates/skills/SKILL.md`, `SKILL.core.md`, `SKILL.specialized.md`, `SKILL.minimal.md`, their four `.doc.md` companions, `README.md`, `skill-quality-checklist.md`, `references/subagent-guide.md` — exact match to Workstream F planned files); skill hits (`skills/AGENTS.md` unchanged); tooling hits (`scripts/validate-skill.sh` unchanged); history/specs hits (unchanged). Classification of 19 `uses_subagents` hits in `templates/skills/*.doc.md` confirmed; search in `specs/decisions.md` returned "none". Search in `install.sh`, `install.ps1`, `scripts/*`, `scripts/tests/`, `scripts/AGENTS.md` confirmed 0 hits for `templates` or `Contents`. Line counts confirmed: `SKILL.md` (212), `SKILL.core.md` (185), `SKILL.specialized.md` (195), `SKILL.minimal.md` (77); 9 live `SKILL.md` files; mode template baseline `895ca4d:templates/modes/mode-template.yaml` (734 lines, 733 newlines, SHA-256 `23a4ee0983e2827ffb26eaed5528f29b39ec4298e88d7742e4d023dc62f44281`, 99 distinct tokens on 108 lines, dummy-token parse verified valid with 7 expected keys). Nine-skill matrix re-verified: 8 `uses_subagents: true` (with `## Subagent Delegation` sections) and 1 `false` (`support-research-unifier` with N/A line); 7 bold Mandatory Rules rows and 1 plain row (`support-internal-sf-ps-writer` line 67); 54 total reference files (31 lacking Contents + 1 unifier deviation).

---

### T15-02 — Ship the interim structural documentation update with the first template PR

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Update `docs/ARCHITECTURE.md` and `templates/skills/README.md` to the Phase 15 template state, shipped as the closing step of the first template PR so the documents describe files that exist in that PR.

**Expected changes:**
- `docs/ARCHITECTURE.md` (modified)
- `templates/skills/README.md` (modified)
- Other structural documents only if the T15-01 search shows a hit (`README.md`, `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `docs/INSTALL.md`)

**Dependencies:** T15-05 (decisions recorded). It is not a prerequisite of T15-29 or T15-31; it ships as the closing step of the first template PR (T15-29 or T15-31, whichever merges first).

**Implementation Steps:**
1. Run `grep -n -i -E "uses_subagents|Optional|mode-template|Structural templates" docs/ARCHITECTURE.md templates/skills/README.md` and list every old statement before the first edit.
2. Read `DEC-15-01`, `DEC-15-02`, `DEC-15-07`, and `DEC-15-09` in `specs/decisions.md` and take the standard `## Contents` sentence and the D9 answer from them; reuse the sentence verbatim in Workstream F.
3. In `docs/ARCHITECTURE.md`, anchor by text in the `templates/` tree (baseline lines 117 to 140): review the heading comment "Structural templates for skills"; update the `mode-template.yaml` comment only if it no longer describes the enhanced file; add a `mode-template.yaml.doc.md` entry under `templates/modes/` if `DEC-15-09` accepts it; add no entry for reference templates.
4. In `templates/skills/README.md`, change the minimal-tier cell of the `references/subagent-guide.md` row of the tier table (baseline line 37) so it no longer implies that delegation is optional for a skill that sets `uses_subagents: true`; keep the tier legend, the other "Optional" cells, and state the `## Contents` rule once in the reference-file table.
5. Confirm with `grep` that `README.md`, `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, and `docs/INSTALL.md` need no edit; the unifier statements in `AGENTS.md` line 33 and `skills/AGENTS.md` lines 89 and 90 stay true.
6. Author this change last in the PR of whichever of T15-29 and T15-31 merges first, and record which PR carries it; the other template task re-checks the documents before its own merge.
7. Re-run the step 1 search and confirm that the documents name only files that exist in the PR; neither file is in a managed skill or persona directory, so no `skill-creator` or `persona-creator` activation is needed.

**Validation:**
```bash
# The subagent-guide row no longer shows Optional in the minimal-tier cell
grep -n '^| `references/subagent-guide.md`' templates/skills/README.md | grep -c "Optional"
# Expected: 0

# The other Optional cells stay
grep -c "Optional" templates/skills/README.md
# Expected: a count lower than the baseline 7 by exactly the one changed cell

# The Contents rule is stated once
grep -c "## Contents" templates/skills/README.md
# Expected: 1

# Every mode-template file named in the architecture tree exists
grep -o "mode-template[A-Za-z.]*" docs/ARCHITECTURE.md | sort -u | while read f; do test -f "templates/modes/$f" && echo "OK $f" || echo "MISSING $f"; done
# Expected: no MISSING line

# No count changed
find skills -name SKILL.md | wc -l; find agent_personas -name '*.md' -not -name AGENTS.md | wc -l
# Expected: 9 and 8

# Documents that need no edit are unchanged against the planning baseline
git diff --stat 895ca4d -- README.md AGENTS.md skills/AGENTS.md agent_personas/AGENTS.md docs/INSTALL.md specs/constitution.md
# Expected: no output (unless the T15-01 search found a hit)

# Clean tree after the commit
git status --short -- . ":(exclude)specs/tasks.md"
# Expected: no output
```

**Gate:** `docs/ARCHITECTURE.md` describes the `templates/modes/` contents as they exist after the PR and names no removed or renamed file, `templates/skills/README.md` no longer implies that subagent delegation is optional for a skill that sets `uses_subagents: true` and states the `## Contents` rule once, and the skill and persona counts are still nine and eight.

**Task record:** Changed `templates/skills/README.md` (minimal-tier cell of the `references/subagent-guide.md` row now "Required if `uses_subagents: true`"; one `## Contents` rule sentence added above the reference-file table) and `docs/ARCHITECTURE.md` (templates tree comment now "Structural templates for skills and modes"). The `mode-template.yaml.doc.md` entry is not added because the file does not exist yet (T15-09). No other structural document needed an edit. Interim update authored on `feature/t15-02`, ahead of the first template PR (T15-29 or T15-31), which must re-check both documents before its own merge. Validation: subagent-guide Optional count 0; README Optional count 6 (baseline 7); `## Contents` count 1; no MISSING mode-template file; 9 skills and 8 personas; no diff in untouched documents against `895ca4d`.

---

### T15-03 — Final pass over the structural documentation

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Re-check every structural document against the finished templates, reference files, and mode template, confirm that no count changed, and confirm that only the planned documents changed in this workstream (`V15-01`).

**Expected changes:**
- `docs/ARCHITECTURE.md`, `templates/skills/README.md`, `templates/modes/README.md` (modified only where the re-check finds a gap)
- `README.md`, `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `docs/INSTALL.md` (modified only where the re-check finds a gap)
- `specs/constitution.md` (unchanged unless the re-check finds a contradicting line and the maintainer approves an amendment)

**Dependencies:** T15-02, T15-10, T15-28, T15-29, T15-30, T15-31

**Implementation Steps:**
1. Re-run the "subagents are optional" search of T15-01 and confirm that every remaining hit is in the expected-exception list (skills, `scripts/validate-skill.sh`, `CHANGELOG.md` history, `specs/decisions.md`, `specs/plan.md`, `specs/risk-register.md`, and the `AGENTS.md` and `ARCHITECTURE.md` statements about the unifier) or in a file edited by Workstream F.
2. Re-run `contents_audit` over `skills/*/*/references/` and `templates/skills/references/` and confirm `files=59 non-compliant=0`.
3. Confirm that no count changed: `find skills -name SKILL.md | wc -l` equals 9 and `find agent_personas -name '*.md' -not -name AGENTS.md | wc -l` equals 8.
4. Confirm that the distinct token count, the line count, and the file list stated in `templates/modes/README.md`, `docs/ARCHITECTURE.md`, and `templates/modes/mode-template.yaml.doc.md` agree with `templates/modes/mode-template.yaml` and `ls templates/modes/`, and compare the wording of the `## Contents` rule across `templates/skills/README.md`, the `.doc.md` files, the checklist, and the templates.
5. Confirm that `specs/constitution.md` is unchanged; if a contradicting line appears, stop and route a `docs(specs):` amendment through maintainer approval (rule D-21, constitution §9) and record the next version and the §9.3 history row.
6. Confirm with `git diff --stat "$(git merge-base HEAD main)"` (the merge base with `main`, not `895ca4d`) that only the planned documents changed in this workstream, and confirm the frozen-history boundary against `7c2a62a`.
7. Patch any document gap found (these are documents outside managed skill and persona directories, so no `skill-creator` or `persona-creator` activation is needed) and record the final-pass report, listing every document changed and every document checked and left unchanged, as a `**Task record:**` line below this task's Gate.
8. Record the evidence for `V15-01`; the gate row in `specs/validation.md` is marked only by T15-39 after execution.

**Validation:**
```bash
# Remaining "subagents are optional" hits are all expected exceptions or Workstream F files
git grep -n -E "uses_subagents: false|runs entirely in the main context|if .?uses_subagents|Required if" -- . ':!specs/phases' ':!phase-planning-prompts' ':!external-references' ':!skills/*/*/SKILL.md' | grep -vE '^(templates/skills/|scripts/validate-skill\.sh|CHANGELOG\.md|AGENTS\.md|skills/AGENTS\.md|docs/ARCHITECTURE\.md|specs/(decisions|plan|risk-register|tasks|validation)\.md):'
# Expected: no output

# The Contents audit passes over all 59 reference files (function body copied from specs/plan.md)
eval "$(awk '/^contents_audit\(\) \{/{f=1} f{print} f&&/^\}/{exit}' specs/plan.md)"
contents_audit | tail -1
# Expected: Audit summary: files=59 non-compliant=0

# The subagent-guide row is not Optional for a delegating skill
grep -n '^| `references/subagent-guide.md`' templates/skills/README.md | grep -c "Optional"
# Expected: 0

# Counts unchanged
find skills -name SKILL.md | wc -l; find agent_personas -name '*.md' -not -name AGENTS.md | wc -l
# Expected: 9 and 8

# Mode template token count, line count, and file list agree across the documents
grep -o '{{[A-Z_0-9]*}}' templates/modes/mode-template.yaml | sort -u | wc -l
grep -c '{{' templates/modes/mode-template.yaml
awk 'END{print NR}' templates/modes/mode-template.yaml
grep -n "distinct tokens" templates/modes/README.md
grep -n "mode-template" docs/ARCHITECTURE.md templates/modes/README.md
ls templates/modes/
# Expected: the counts printed first equal the counts stated in the README and .doc.md; every named file appears in ls

# Constitution and entry-point documents unchanged against the planning baseline
git diff --stat 895ca4d -- specs/constitution.md README.md AGENTS.md skills/AGENTS.md agent_personas/AGENTS.md docs/INSTALL.md install.sh install.ps1 scripts
# Expected: no output (unless an approved amendment or documented edit exists)

# Only the planned documents changed in this workstream
git diff --name-only "$(git merge-base HEAD main)" -- docs README.md AGENTS.md skills/AGENTS.md agent_personas/AGENTS.md templates/skills/README.md templates/modes/README.md specs/constitution.md
# Expected: only docs/ARCHITECTURE.md, templates/skills/README.md, and templates/modes/README.md

# Frozen history boundary (baseline 7c2a62a, the commit before the prompt was added)
git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references
# Expected: only A	phase-planning-prompts/phase-15-prompt.md

# Gate row of V15-01 is not marked by this task (T15-39 marks it)
grep -E "^\| V15-01 " specs/validation.md | grep -c "✅ PAS[S]"
# Expected: 0

# Clean tree after the commit
git status --short -- . ":(exclude)specs/tasks.md"
# Expected: no output
```

**Gate:** `docs/ARCHITECTURE.md`, `templates/skills/README.md`, and `templates/modes/README.md` reflect the Phase 15 standards with matching token count, line count, and file list, the Contents audit prints `non-compliant=0`, the counts are still nine skills and eight personas, `specs/constitution.md` is unchanged (or amended through an approved `docs(specs):` PR), and only the planned documents changed.

**Task record:** Date `2026-12-04` (obtained via `date +%Y-%m-%d`). Final pass authored on `feature/t15-03` from `main` at `5c46911`; the re-check found no gap, so no structural document was patched and the only file changed is `specs/tasks.md` (this record and the two checkboxes). Evidence for `V15-01` (the gate row in `specs/validation.md` is marked only by T15-39; its count of `✅ PASS` marks is 0):
- **Documents changed:** none by this task. **Documents checked and left unchanged:** `docs/ARCHITECTURE.md`, `templates/skills/README.md`, `templates/modes/README.md`, `README.md`, `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `docs/INSTALL.md`, `specs/constitution.md`.
- **"Subagents are optional" search:** every remaining hit is under `templates/skills/` (Workstream F files) or is the single `Required if \`uses_subagents: true\`` cell of the `references/subagent-guide.md` row; no hit outside the expected-exception list. Subagent-guide `Optional` count: 0.
- **Contents audit:** `Audit summary: files=59 non-compliant=0`.
- **Counts:** 9 `SKILL.md` files and 8 personas (excluding `AGENTS.md`).
- **Mode template agreement:** `mode-template.yaml` has 123 distinct tokens, 135 lines containing `{{`, `awk` line count 910 (`wc -l` prints 909: no trailing newline). `templates/modes/README.md` states "123 distinct tokens on 910 lines" and "`wc -l` prints 909"; `mode-template.yaml.doc.md` states 909 newline characters (910 lines) and 123 distinct tokens. `ls templates/modes/` lists `README.md`, `mode-template.yaml`, `mode-template.yaml.doc.md`, and `docs/ARCHITECTURE.md` names the same two template files. Every file under `templates/` is named in `docs/ARCHITECTURE.md`.
- **`## Contents` rule wording:** consistent across `templates/skills/README.md` (line 135, `DEC-15-02`, `DEC-15-07`), `skill-quality-checklist.md` (section 8, `DEC-15-07`), the `references/*.md.doc.md` files, and the reference templates (each opens with a `## Contents` section).
- **Constitution and entry points:** `git diff --stat 895ca4d` over `specs/constitution.md`, `README.md`, `AGENTS.md`, `skills/AGENTS.md`, `agent_personas/AGENTS.md`, `docs/INSTALL.md`, `install.sh`, `install.ps1`, `scripts` prints nothing. Against `895ca4d` only `docs/ARCHITECTURE.md`, `templates/modes/README.md`, and `templates/skills/README.md` differ among the structural documents (the planned set).
- **Merge-base check:** `git diff --name-only "$(git merge-base HEAD main)"` over the structural documents prints nothing, because all Workstream A, C, and F documentation changes are already merged to `main`; the planned set is therefore a superset of the empty result.
- **Frozen history:** `git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references` prints only `A	phase-planning-prompts/phase-15-prompt.md`.

---

## Workstream B — Decision Records and Maintainer Decisions

### T15-04 — Resolve maintainer decisions D1 to D13

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Collect a maintainer answer for every open decision (D6 to D13) and the D3 sub-question before authoring starts, and confirm D1 to D5 as resolved, so Workstreams C, E, and F never start on an open decision.

**Expected changes:**
- Finding recorded in the task record; no repository file

**Dependencies:** None

**Implementation Steps:**
1. Run `date +%Y-%m-%d` for the answer date (C-05), then read the "Maintainer Decisions Required (before implementation)" table in `specs/plan.md` (D1 to D13 with options and recommendations) and, for questions that depend on inventory results, the T15-01 record (T15-01 runs beside this task; wait for its result where needed).
2. Through `ask_followup_question`, offer first "accept all recommendations, list exceptions". If the maintainer accepts, ask only the listed exceptions, one decision per turn; otherwise ask each open decision (D6 to D13) in turn with the recommendation as the first option.
3. Confirm D1 to D5 as resolved by the planning prompt without asking them, except the D3 sub-question, which is always asked: "Keep the one-line anchor fix in `support-research-unifier/references/examples.md`? The prompt's Goal 3 says deviations are 'listed and fixed' but its Non-Goals say 'no link repair'. Options: fix (recommended) or record as follow-up." The answer is "fix" only if the maintainer says so.
4. Present D13 together with the `DEC-14-09` precedent (`DEC-14-09` rejected "Superseded in part" status lines on `DEC-12-09` to keep the register immutable), and D10 and D11 together with the insertion-point table of Workstream C in `specs/plan.md`. Present each decision with the options and recommendation of the plan:
   - D1 (resolved, `DEC-15-01`): mandatory subagent delegation in the skill templates when `uses_subagents` is `true`, in the wording the live skills use; fixed requirement.
   - D2 (resolved, `DEC-15-02`): `## Contents` in every reference template and every skills reference file; fixed requirement.
   - D3 (resolved, `DEC-15-03`): Goal 3 covers all non-compliant reference files in `skills/` with the confirmed list recorded, plus the one deviation fix in `support-research-unifier/references/examples.md` (`#hand-off-digest-1` to `#hand-off-digest`) as an explicit exception to "additions only"; fixed requirement; the sub-question of step 3 is asked.
   - D4 (resolved, `DEC-15-04`): `templates/modes/mode-template.yaml` enhanced by additions only, zero deletions; fixed requirement.
   - D5 (resolved, `DEC-15-05`): `uses_subagents: false` stays the frontmatter default in all four SKILL templates with a conditional mandatory body; fixed requirement.
   - D6 (`DEC-15-06`): placement and wording in the SKILL templates. Recommendation: majority position of the live skills (before the Hand-off and Companion Skills sections); placeholders for persona and work; fallback paragraph in full; form (a) with two conditional comment blocks in each of `SKILL.md`, `SKILL.core.md`, and `SKILL.specialized.md` (the bold Mandatory Rules row, saying "when `uses_subagents` is `true` the author MUST add this bold row"; the `## Subagent Delegation` section before `## Companion Skills`, saying "... MUST add this section"); `SKILL.minimal.md` carries neither and says that a skill with delegatable work must use a variant that carries the section; for `false` the author deletes the blocks and their comments entirely (check 9 of `validate-skill.sh`). Seven skills carry the bold row; `support-internal-sf-ps-writer` has a plain row at line 67. Projection: about 259, 232, and 242 lines for the base, core, and specialized templates (from 212, 185, and 195), about 77 to 85 lines for the minimal template, largest live skill 401 lines, cap 500.
   - D7 (`DEC-15-07`): the Contents standard. Recommendation: no exemption; `##` entries required, `###` optional; the block goes after the intro, and after the intro's own `---` where one exists (25 of the 31 files), and ends with exactly one `---` before the first other `##` heading; the six files without an intro `---` (`support-internal-sf-ps-writer/references/subagent-guide.md` and the five `support-technote-writer` files `article-types-and-templates`, `evidence-and-reproducibility`, `examples`, `input-contract`, `output-contract`) receive the block and its own `---`; GitHub slug anchors with `-1` for duplicates, underscores kept, em-dash headings giving a double hyphen, backticks stripped; placeholder headings in `subagent-guide.md` and `troubleshooting.md` are listed as written and regenerated by authors.
   - D8 (`DEC-15-08`): enforcement. Recommendation: checkbox in the quality checklist only; no script or CI change in Phase 15; a script check is recorded as future work with the audit command as interim evidence.
   - D9 (`DEC-15-09`): provenance and README for the mode template. Recommendation: add `templates/modes/mode-template.yaml.doc.md`; the README states that Phase 15 enhanced the template by additions only, keeps the "generic, not a support-troubleshooter mode, copy it" policy, and changes the maintenance-policy sentence.
   - D10 (`DEC-15-10`): abstractions added to the mode template (confirmation gates, subagent delegation, subagent opener, timestamp rule, agent persona inventory, orchestrator operating rules, structured-workflow and example skeletons). Recommendation: add all seven; skip the review, documentation-search, and knowledge-capture workflows the baseline already has; project the size (baseline 734 lines).
   - D11 (`DEC-15-11`): placement of the mandatory-subagent wording. Recommendation: (a) authoritative `SUBAGENT DELEGATION — MANDATORY` block in `roleDefinition`, plus (b) CRITICAL RULES items 21 and up, (c) a bullet at the end of WORKFLOW PATTERN step 5, (d) a PARENT MODE ROLE item with a qualifying sentence after the "Direct execution is allowed only when" list, (e) a clause after the closing reminder, (f) a comment header on the `subagent` group; the simple-read limit stays as a scoped exception inside (a).
   - D12 (`DEC-15-12`): version bump. Recommendation: MINOR, `1.13.0` to `1.14.0` (maintainer-specified); no skill behavior changes, but templates, the reference-file structure, and the template set change (constitution section 8.1 does not list the case exactly).
   - D13 (`DEC-15-13`): earlier statements that subagents are optional. Recommendation: leave earlier records untouched when the T15-01 re-run of the search confirms that no record states that subagents are optional in templates; otherwise a "Superseded by `DEC-15-##`" status line (text unchanged) on the exact records found, through a `docs(specs):` PR with maintainer approval; frozen snapshots under `specs/phases/` get no status line in either option.
5. Record every answer as given with its date; an accepted recommendation is recorded as accepted, not as an inferred choice. Keep the answer log for D6 to D13 and the D3 sub-answer in the task record for T15-05 and T15-06.
6. If the D3 sub-answer is "record as follow-up", list the plan sections that change before implementation (T15-24, the Workstream E scope and acceptance, V15-07, V15-08, the T15-13 release notes, and the Non-Goals exception bullet) and report them to the user before continuing.
7. List any other decision whose answer changes the plan scope and report it to the user before continuing.

**Validation:**
```bash
# Confirm the decision table is present in the plan (D1 to D13)
grep -c "^| D[0-9]* |" specs/plan.md
# Expected: 13

# Confirm the section heading that T15-04 reads
grep -n "^### Maintainer Decisions Required" specs/plan.md
# Expected: one match

# Confirm the date command that stamps the answers
date +%Y-%m-%d | grep -Ec '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
# Expected: 1

# This task changes no repository file
git status --short -- . ":(exclude)specs/tasks.md"
# Expected: no output
# Manual: D6 to D13 and the D3 sub-question have a captured maintainer answer; D1 to D5 are recorded as resolved
```

**Gate:** An answer is captured for D6 to D13 and the D3 sub-question, D1 to D5 are recorded as resolved, and every answer is the maintainer's actual choice (not an assumed one) in the task record.
**Task record:** Date `2026-12-04` (obtained via `date +%Y-%m-%d`). Maintainer decisions resolved: D1 (`DEC-15-01`) resolved: mandatory subagent delegation in skill templates when `uses_subagents` is `true`. D2 (`DEC-15-02`) resolved: `## Contents` in every reference template and every skills reference file. D3 (`DEC-15-03`) resolved: Goal 3 covers all non-compliant reference files in `skills/`; D3 sub-question answered: fix the one-line anchor in `support-research-unifier/references/examples.md` (`#hand-off-digest-1` -> `#hand-off-digest`). D4 (`DEC-15-04`) resolved: `templates/modes/mode-template.yaml` enhanced by additions only. D5 (`DEC-15-05`) resolved: `uses_subagents: false` remains frontmatter default with conditional mandatory body. D6 (`DEC-15-06`) answered: accepted recommendation: Form (a) with two conditional comment blocks in base/core/specialized templates, minimal variant without blocks. D7 (`DEC-15-07`) answered: accepted recommendation: standard `## Contents` with no exemptions, required `##` and optional `###`, single separator boundary, GitHub slug rules. D8 (`DEC-15-08`) answered: accepted recommendation: checkbox in `skill-quality-checklist.md` only; no script changes in Phase 15. D9 (`DEC-15-09`) answered: keep existing `templates/modes/README.md` without creating `mode-template.yaml.doc.md` (maintainer choice). D10 (`DEC-15-10`) answered: accepted recommendation: add all 7 candidate abstractions to `mode-template.yaml` by additions only. D11 (`DEC-15-11`) answered: accepted recommendation: place mandatory-subagent rules in all 6 locations with simple-read scoped exception. D12 (`DEC-15-12`) answered: accepted recommendation: bump MINOR version to 1.14.0. D13 (`DEC-15-13`) answered: add 'Superseded by DEC-15-01' status lines to historical records in `specs/decisions.md` if related (maintainer choice).

---

### T15-05 — Record `DEC-15-01` to `DEC-15-13` in `specs/decisions.md`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Write the thirteen Phase 15 decisions with status, rationale, alternatives, and approval, and register them in the ID Convention table and the Decision Index of `specs/decisions.md`.

**Expected changes:**
- `specs/decisions.md` (modified)

**Dependencies:** T15-01, T15-04

**Implementation Steps:**
1. Run `date +%Y-%m-%d` for the decision and approval dates (C-05), and re-confirm that the prefix is new (`grep -c "DEC-15-" specs/decisions.md` prints `0` before the edit; the last existing prefix row is `DEC-14-##`).
2. Read the T15-04 answer log and the T15-01 inventories (confirmed list of 31 reference files, hit list of "subagents are optional" records, baseline hashes) and use only the answers recorded there.
3. Append `## DEC-15-01` to `## DEC-15-13` after `DEC-14-12` using the `DEC-14` record layout (Date, Status, Scope, Deciders, Related Docs, Approved by, Context, Decision, Alternatives Considered, Consequences, Follow-up); `D<n>` is recorded as `DEC-15-<nn>`, and D1 to D5 state "resolved by the planning prompt and confirmed, not asked".
4. Make `DEC-15-01` record the mandatory-subagent template rule (scope of four SKILL templates, their `.doc.md` files, README, checklist, and `subagent-guide.md`; wording elements from `skills/core/support-technote-writer/SKILL.md` Mandatory Rules row line 94 and `## Subagent Delegation` lines 326 to 338, and `skills/specialized/qradar-thread-dump-investigator/SKILL.md` row line 142 and section lines 109 to 133; the opt-out path with `support-research-unifier` as precedent). Make `DEC-15-02` record the Contents rule (the standard is in `DEC-15-07`), `DEC-15-03` the confirmed list of reference files plus the `#hand-off-digest-1` to `#hand-off-digest` exception (or the "follow-up" answer), `DEC-15-04` the additive-only rule, and `DEC-15-05` that `uses_subagents: false` stays the frontmatter default, the body states the conditional rule, and `support-research-unifier` is the recorded opt-out precedent (so `DEC-12-02` is not contradicted).
5. Make `DEC-15-06` record the placement, wording, conditional form (two pre-written comment blocks; seven bold rows and the plain row at line 67 of `support-internal-sf-ps-writer`), and projected sizes as answered; `DEC-15-07` the Contents standard (heading, placement, one closing `---`, `##` required and `###` optional, GitHub slug rules, placeholder-heading treatment, no exemption); `DEC-15-08` the checkbox-only enforcement with a script check as future work; and `DEC-15-09` the `mode-template.yaml.doc.md` addition and the `templates/modes/README.md` changes.
6. Make `DEC-15-10` record the disposition of each of the seven abstractions, token names, insertion points, and projected size; `DEC-15-11` the six-place placement list (a) to (f), the scoped exception for simple reads, and the rule that the `subagent` group must not be removed; `DEC-15-12` the MINOR bump `1.13.0` to `1.14.0` with the section 8.1 rationale; and `DEC-15-13` the D13 outcome with the exact list of earlier records that receive a status line (possibly none) and the `DEC-14-09` precedent.
7. State in the related records that `DEC-11-02` (item 5), `DEC-C01`, `DEC-12-02`, `DEC-14-03`, `DEC-14-11`, and `DEC-P09` are extended, not reopened, and do not edit any of them.
8. Add the `DEC-15-##` row to the ID Convention table (text: "Phase 15 decisions D1 to D13, numbered as in `plan.md` (`DEC-15-01` to `DEC-15-13` are recorded by T15-05)") and thirteen rows to the Decision Index after the `DEC-14-12` row; if D13 accepts status lines, ship them in a separate `docs(specs):` PR with maintainer approval after the `DEC-15-13` record is written, and do not edit any other existing line.

**Validation:**
```bash
# Count the Phase 15 decisions (V15-02)
grep -c "^## DEC-15-" specs/decisions.md
# Expected: 13

# Confirm the prefix row exists once and differs from the existing prefix rows
grep -c '^| `DEC-15-##` ' specs/decisions.md
# Expected: 1
grep -c '^| `DEC-1[1-4]-##` ' specs/decisions.md
# Expected: 4

# Confirm the prefix was new at the baseline
git show 895ca4d:specs/decisions.md | grep -c "DEC-15-" || true
# Expected: 0

# Confirm 13 Decision Index rows
grep -c "^| \[DEC-15-" specs/decisions.md
# Expected: 13

# Each record carries status, alternatives, and approval
sed -n '/^## DEC-15-01/,$p' specs/decisions.md | grep -c "^- \*\*Status: Approved\*\*"
# Expected: 13
sed -n '/^## DEC-15-01/,$p' specs/decisions.md | grep -c "^### Alternatives Considered"
# Expected: 13
sed -n '/^## DEC-15-01/,$p' specs/decisions.md | grep -c "^- \*\*Approved by:\*\*"
# Expected: 13

# Key content of the named records
sed -n '/^## DEC-15-05/,/^## DEC-15-06/p' specs/decisions.md | grep -c "support-research-unifier"
# Expected: 1 or more
sed -n '/^## DEC-15-11/,/^## DEC-15-12/p' specs/decisions.md | grep -ci "simple read"
# Expected: 1 or more
sed -n '/^## DEC-15-12/,/^## DEC-15-13/p' specs/decisions.md | grep -c "1.14.0"
# Expected: 1 or more
sed -n '/^## DEC-15-13/,$p' specs/decisions.md | grep -c "DEC-14-09"
# Expected: 1 or more

# Additive only: no deleted line against the baseline
git diff --numstat 895ca4d -- specs/decisions.md | awk '{print $2}'
# Expected: 0

# Clean tree after the docs(specs) commit
git status --short -- . ":(exclude)specs/tasks.md"
# Expected: no output
```

**Gate:** Thirteen `DEC-15-##` entries exist with status, rationale, alternatives, and the maintainer's actual answer from T15-04, the prefix table and Decision Index include `DEC-15-##`, `DEC-15-05` names `support-research-unifier` as the opt-out precedent, and no earlier decision line is changed (zero deletions against `895ca4d`).
**Task record:** Date `2026-12-04` (obtained via `date +%Y-%m-%d`). Recorded `DEC-15-01` through `DEC-15-13` in `specs/decisions.md` following the canonical `DEC-14` layout. Prefix table updated with `DEC-15-##` row; Decision Index expanded with 13 new entries. All 13 records carry Approved status, alternatives considered, consequences, and maintainer approval timestamped `2026-12-04`. Zero deleted lines against baseline `895ca4d` verified.

---

### T15-06 — Add the `RSK-P15-*` risks to `specs/risk-register.md`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Add the 50 risks of "Known Risks for Phase 15" to `specs/risk-register.md` with `RSK-P15-<letter><nn>` IDs, an owning task, a status, and a mitigation, and extend the ID Convention paragraph to Phase 15.

**Expected changes:**
- `specs/risk-register.md` (modified)

**Dependencies:** T15-04

**Implementation Steps:**
1. Run `date +%Y-%m-%d` for the introduced date (C-05), and read the "Known Risks for Phase 15" table of `specs/plan.md` (50 rows) and the per-workstream "Risks and Migration Considerations" tables (constitution section 2.6).
2. Assign the letter of the owning workstream to each of the 50 rows in table order with a per-letter running number: rows 1 to 6 are A (`A01` to `A06`), rows 7 to 13 are B (`B01` to `B07`), rows 14 to 24 are C (`C01` to `C11`), rows 25 to 35 (anchor slug, `description:` line, duplicate heading, `skill-creator`, `write_file`, Contents placement, Contents standard not final, code-fence audit, unifier guide, opener check, unifier `examples.md` deviation) are E (`E01` to `E11`), the row about `references/` diffs scoped to the baseline is G (`G01`), the four skill-template rows (500 lines, `spawn_subagent` comment, variant drift, template anchor) are F (`F01` to `F04`), the next two rows (validation script, mode-template deletion) are G (`G02`, `G03`), the six release rows (`sync-skill-versions.sh`, tag before gates, date guessed, confirmation gates, changelog format, clean tree) are D (`D01` to `D06`), and the last two rows (self-matching gate rows, model-driven dry runs) are G (`G04`, `G05`). Counts: A 6, B 7, C 11, D 6, E 11, F 4, G 5.
3. Add a `### Phase 15 Risks (Active)` section after the Phase 14 section (after `RSK-P14-G06`) following the existing entry layout: `#### RSK-P15-<letter><nn>: <title>`, Severity and Probability, Status, Introduced, Description, Mitigation, Validation check. Take Severity and Probability from the table (where a risk also appears in a workstream table, Likelihood equals Probability and Impact equals Severity).
4. Name the mitigating task and the validation gate (`V15-nn`) or exit criterion (`EC-15-*`) in each entry (for example T15-03 for the "subagents are optional" search, T15-36 for the mode-template deletion check), and set the Status to "🔵 In Progress" for open risks.
5. Add one Risk Index row per risk after the `RSK-P14-G06` row, in the existing format (ID, title, Severity, Probability, Status, Mitigating Task(s)).
6. Extend the ID Convention paragraph with "Phase 15 risks use the prefix `RSK-P15-<letter><nn>`." on its last line, and do not edit any other existing risk entry.

**Validation:**
```bash
# 50 Risk Index rows, anchored to the line start (V15-03)
grep -c "^| RSK-P15-[A-G][0-9][0-9] " specs/risk-register.md
# Expected: 50

# One detail heading per planned risk
grep -c "^#### RSK-P15-[A-G][0-9][0-9]: " specs/risk-register.md
# Expected: 50

# Count per letter
grep -o "^| RSK-P15-[A-G]" specs/risk-register.md | sort | uniq -c
# Expected: A 6, B 7, C 11, D 6, E 11, F 4, G 5

# The ID Convention sentence is present once (V15-03)
grep -n "Phase 15 risks use the prefix" specs/risk-register.md
# Expected: one match
grep -c "Phase 15 risks use the prefix" specs/risk-register.md
# Expected: 1

# Only the ID Convention line is changed; everything else is added
git diff --numstat 895ca4d -- specs/risk-register.md | awk '{print $2}'
# Expected: 1
git diff -U0 895ca4d -- specs/risk-register.md | grep '^-' | grep -v '^---'
# Expected: only the last line of the ID Convention paragraph (Phase 14 sentence)

# Frozen history is unchanged (baseline 7c2a62a, the commit before the prompt)
git diff --name-status 7c2a62a -- specs/phases phase-planning-prompts external-references
# Expected: only A<TAB>phase-planning-prompts/phase-15-prompt.md

# Clean tree after the docs(specs) commit
git status --short -- . ":(exclude)specs/tasks.md"
# Expected: no output
```

**Gate:** Every Phase 15 risk (50 rows of "Known Risks for Phase 15") is in the risk register with a `RSK-P15-<letter><nn>` ID, an owning task, a status, and a mitigation, and the ID Convention paragraph names the Phase 15 prefix.
**Task record:** Date `2026-12-04` (obtained via `date +%Y-%m-%d`). Added 50 `RSK-P15-<letter><nn>` risks to `specs/risk-register.md` (A 6, B 7, C 11, D 6, E 11, F 4, G 5): 50 Risk Index rows after `RSK-P14-G06`, a `### Phase 15 Risks (Active)` detail section, and the Phase 15 prefix sentence in the ID Convention paragraph. All entries are 🔵 In Progress with an owning task and a validation gate. The plan rating Critical (release tagged before the gates) is recorded as `H` on the register scale. Only the ID Convention line was changed (1 deleted line against `895ca4d`); the frozen-history check lists only the prompt file.

---

---

## Workstream C — Mode Template Enhancement

### T15-07 — Record the mode template enhancement plan and baseline metrics

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Record baseline metrics and the enhancement plan for `templates/modes/mode-template.yaml`, including the source block disposition table, candidate token names, exact text insertion anchors, blank-line rule requirements, and size projections, without editing any repository file.

**Expected changes:**
- Finding recorded in the task record; no repository file

**Dependencies:** T15-05

**Implementation Steps:**
1. Verify baseline metrics of `templates/modes/mode-template.yaml` (734 lines, 733 newline characters, SHA-256 `23a4ee0983e2827ffb26eaed5528f29b39ec4298e88d7742e4d023dc62f44281`, 99 distinct `{{...}}` tokens, 7 root keys, and final line `- mode` without trailing newline).
2. Save a baseline comparison copy via `git show 895ca4d:templates/modes/mode-template.yaml` to a temporary path.
3. Re-read `external-references/sdd-workflower.yaml` in full and `external-references/README.md` to confirm provenance rules and source line ranges.
4. Finalize the disposition table for all source blocks (add generic, add tokenized, already present, or drop), confirming that SDD-specific workflows, skill names, and persona names are dropped.
5. Check candidate token names against the 99 baseline tokens to ensure zero collisions, and draft the exact mandatory-subagent wording for places (a) through (f) (DEC-15-11).
6. Re-verify the exact text anchor lines in `templates/modes/mode-template.yaml` for each insertion point rather than relying on line numbers alone.
7. Apply the blank-line rule inspection to each insertion point to determine where a blank line is required to prevent folded scalar lines from merging with adjacent baseline text.
8. Record the projected file size (approx. 980 to 1,040 lines) and the known baseline `STEP 2` defect as a documented follow-up.

**Validation:**
```bash
# Verify newline count on templates/modes/mode-template.yaml (734th line has no trailing newline)
wc -l templates/modes/mode-template.yaml
# Expected: 733 templates/modes/mode-template.yaml

# Verify SHA-256 baseline hash
sha256sum templates/modes/mode-template.yaml
# Expected: 23a4ee0983e2827ffb26eaed5528f29b39ec4298e88d7742e4d023dc62f44281  templates/modes/mode-template.yaml

# Count distinct placeholder tokens
grep -o "{{[A-Z_0-9]*}}" templates/modes/mode-template.yaml | sort -u | wc -l
# Expected: 99

# Verify final line and lack of trailing newline
tail -c 7 templates/modes/mode-template.yaml | od -c
# Expected: ends in -   m o d e with no trailing \n

# Verify external-references/sdd-workflower.yaml and modes/support-troubleshooter.yaml unchanged against baseline 895ca4d
git diff --stat 895ca4d -- external-references/sdd-workflower.yaml modes/support-troubleshooter.yaml
# Expected: no output
```

**Gate:** Baseline metrics and disposition table are verified against `templates/modes/mode-template.yaml` and `external-references/sdd-workflower.yaml` with zero file modifications in the repository.
**Task record:** Date `2026-12-04` (obtained via `date +%Y-%m-%d`). Recorded on branch `feature/t15-07`; no file under `templates/`, `external-references/`, or `modes/` was edited (the only changed repository file is this record).

1. **Baseline (re-verified by command):** `templates/modes/mode-template.yaml` has 733 newline characters (`wc -l` = 733; 734 lines because the final line `- mode` has no trailing newline, `od -c` shows `- m o d e` with no `\n`), SHA-256 `23a4ee0983e2827ffb26eaed5528f29b39ec4298e88d7742e4d023dc62f44281`, 99 distinct `{{...}}` tokens, one root key `customModes` with seven keys in the entry (`slug`, `name`, `description`, `roleDefinition`, `whenToUse`, `customInstructions`, `groups`), and ten groups ending `subagent`, `mode`. The file is byte-identical to `git show 895ca4d:templates/modes/mode-template.yaml` (`cmp`); the comparison copy was saved to `/tmp/t15-07-mode-template.baseline.yaml` (temporary, outside the repository). `git diff --stat 895ca4d -- external-references/sdd-workflower.yaml modes/support-troubleshooter.yaml` prints nothing. The baseline parses as YAML with tokens replaced by dummy values (throwaway venv, deleted afterwards, constitution section 3.3).
2. **Source ranges (re-read in full; `external-references/README.md` lists the file as "historical provenance, not adopted", read-only):** `external-references/sdd-workflower.yaml` has 646 lines: `roleDefinition` 9 to 140, `whenToUse` 142 to 179, `customInstructions` 181 to 633, `groups` 635 to 645. The plan table ranges are confirmed: CONFIRMATION GATES 22 to 41, SUBAGENT DELEGATION 43 to 66, SUBAGENT OPENER 68 to 74, TIMESTAMP RULE 76 to 84, OPERATING MODEL 86 to 93, SDD LIFECYCLE SKILLS 95 to 113, SDD LIFECYCLE AGENT PERSONAS 114 to 140, ORCHESTRATOR OPERATING RULES 182 to 237, GENERAL REQUEST WORKFLOW 241 to 282, review workflow 286 to 304, documentation-search workflow 308 to 328, knowledge-capture workflow 332 to 353, STRUCTURED SDD WORKFLOWS 357 to 505 (five workflows at 366, 389, 413, 456, 484), GENERIC COMPLETE FLOW EXAMPLES 509 to 627 (five examples at 516, 536, 559, 586, 609), `Remember` paragraph 631 to 633.
3. **Disposition table (final; matches the plan table):**

   | Source range | Block | Disposition | Target |
   |--------------|-------|-------------|--------|
   | 14 to 20 | YOUR ROLE | Already present | Baseline `YOUR ROLE` (line 8) |
   | 22 to 41 | CONFIRMATION GATES | Add tokenized (abstraction 1) | New block before `📋 WORKFLOW PATTERN` |
   | 43 to 66 | SUBAGENT DELEGATION | Add tokenized (abstraction 2) and mandatory block (a) | Same region; block (a) in `roleDefinition` |
   | 68 to 74 | SUBAGENT OPENER | Add tokenized (abstraction 3) | After abstraction 2 |
   | 76 to 84 | TIMESTAMP RULE | Add generic (abstraction 4) | After abstraction 3 |
   | 86 to 93 | OPERATING MODEL | Already present | Baseline line 34 |
   | 95 to 113 | SDD LIFECYCLE SKILLS | Drop (SDD-specific skill names) | Baseline `AVAILABLE SKILLS FOR DELEGATION` (line 255) |
   | 114 to 140 | SDD LIFECYCLE AGENT PERSONAS | Add tokenized as generic inventory (abstraction 5); persona names dropped | Before `🔌 AVAILABLE MCP SERVERS` |
   | 142 to 179 | `whenToUse` triggers | Drop (SDD-specific triggers) | Baseline `whenToUse` |
   | 182 to 237 | ORCHESTRATOR OPERATING RULES | Add tokenized (abstraction 6) | After abstraction 4 |
   | 241 to 282 | GENERAL REQUEST WORKFLOW | Already present | Baseline `WORKFLOW PATTERN` (line 381) |
   | 286 to 304 | CODE AND CONFIGURATION REVIEW | Already present (skipped) | Baseline line 567 |
   | 308 to 328 | DOCUMENTATION SEARCH | Already present (skipped) | Baseline line 598 |
   | 332 to 353 | KNOWLEDGE CAPTURE | Already present (skipped) | Baseline line 620 |
   | 357 to 505 | STRUCTURED SDD WORKFLOWS | Drop five SDD bodies; add one neutral skeleton (abstraction 7) | Before `Remember:` |
   | 509 to 627 | GENERIC COMPLETE FLOW EXAMPLES | Drop five SDD examples; add one neutral example skeleton (abstraction 7) | After the skeleton |
   | 631 to 633 | Closing `Remember` | Already present; add closing clause (e) | After baseline line 722 |
   | 635 to 645 | `groups` | Already present, unchanged | Baseline `groups` (includes `subagent`) |

   Dropped for being SDD-specific: the `sdd-*`, `task-*`, `release-*`, git, and QA skill names, the SDD lifecycle persona names, the `specs/` file names, the task-id branch convention, the five SDD workflow bodies and examples, the `whenToUse` triggers, and the `rules-sdd-workflower` path.
4. **Token names (fixed; none collides with a baseline token):** a grep of the baseline for every candidate returns no match. Final names: abstraction 1 `{{CONFIRMATION_GATE_ACTIONS}}`, `{{CONFIRMATION_PROMPT}}`, `{{CONFIRMATION_YES_HANDLING}}`, `{{CONFIRMATION_NO_HANDLING}}`, `{{CONFIRMATION_EDIT_HANDLING}}`; abstraction 2 `{{GENERAL_SUBAGENT_NAME}}`, `{{SUBAGENT_DELEGATION_SCOPE}}`; abstraction 3 `{{SUBAGENT_OPENER_SENTENCE}}`; abstraction 4 `{{DATE_COMMAND}}`; abstraction 5 `{{AVAILABLE_AGENT_PERSONAS}}`, `{{AGENT_PERSONAS_DIRECTORY}}`, `{{AGENT_PERSONA_NAME}}`, `{{AGENT_PERSONA_PURPOSE}}`; abstraction 6 `{{RULES_DIRECTORY}}`, `{{FINAL_REPORT_FIELDS}}`; abstraction 7 `{{WORKFLOW_NAME}}`, `{{WORKFLOW_PURPOSE}}`, `{{WORKFLOW_PREREQUISITES}}`, `{{WORKFLOW_INPUTS}}`, `{{WORKFLOW_OUTPUTS}}`, `{{WORKFLOW_STAGES}}`, `{{WORKFLOW_ERROR_RECOVERY}}`, `{{WORKFLOW_COMPLETION_CRITERIA}}`, `{{EXAMPLE_WORKFLOW_REQUEST}}`. That is 24 new tokens (99 + 24 = 123 expected after T15-08, if no further token is introduced).
5. **Insertion anchors and blank-line inspection (anchors verified by text, line numbers are the baseline numbers; insert bottom-up; "scalar" is the YAML scalar):**

   | # | Place | Anchor (baseline text) | Scalar | Blank line needed? |
   |---|-------|------------------------|--------|--------------------|
   | e | Closing clause | After line 722 `mandatory wherever required by the workflow.`, before blank line 723 and `groups:` | folded | Yes, one blank line before the clause (line 722 is a same-indent baseline line); line 723 already follows |
   | 7 | Workflow and example skeletons | After blank line 719 (below `====` at 718), before `Remember:` at 720 | folded | No new blank before; end the inserted text with `====` and one blank line so it does not merge into `Remember:` |
   | b | CRITICAL RULES 21 and up | After line 681 `20. ✅ Missing capability must be stated explicitly ...`, before blank line 682 | folded | Yes, one blank line before item 21 (negative control: without it item 21 merges into item 20); line 682 already follows |
   | c | WORKFLOW PATTERN step 5 bullet | After line 413 `- If the Skill cannot access a tool ...`, before step 6 (line 415) | folded | No, the bullet is more indented than the step text (the plan simulation is confirmed); it follows the same-indent bullets at line 413 |
   | 1 to 4, 6 | Gates, delegation, opener, timestamp, operating rules | After blank line 380, before `📋 **WORKFLOW PATTERN**` at 381 (lines 379 and 380 are blank) | folded | No, blank lines 379 and 380 face the baseline text above; each inserted block ends with `====` and a blank line |
   | 5 | Persona inventory | After blank line 297 (below `====` at 296), before `🔌 **AVAILABLE MCP SERVERS**` at 298 | folded | No new blank before; end the block with `====` and one blank line |
   | d | PARENT MODE ROLE item 11 and sentence | After line 211 `10. ❌ NEVER invent operational facts ...` and after line 218 `- The result is clearly identified as parent-mode execution` | folded | Yes, one blank line before item 11 and one before the sentence; lines 212 and 219 already follow |
   | a | `SUBAGENT DELEGATION — MANDATORY` | After blank line 40, before `**TEAM CONFIGURATION:**` at 41 | literal `\|-` | No for the parse; end the block with one blank line for readability |
   | f | Comment header | Above line 1 `customModes:` | none | Not applicable (YAML comment lines) |

   A throwaway-venv simulation (inserting marker text at every folded insertion point exactly as above, bottom-up) parsed to seven keys and the same ten groups, and kept all baseline lines of `roleDefinition` (71 of 71), `whenToUse` (14 of 14), and `customInstructions` (205 of 205) as an ordered subsequence; the negative control (item 21 without a blank line) merged into item 20, which confirms the blank-line rule. The simulation script and venv were deleted afterwards.
6. **Mandatory wording (drafts for T15-08; the simple-read limit stays a scoped exception inside (a)):**
   - (a) `**SUBAGENT DELEGATION — MANDATORY:**` For every skill whose `uses_subagents` metadata is `true`, this mode MUST ALWAYS OFFLOAD AND DELEGATE the work through `spawn_subagent`, using the agent persona that the skill names (personas live in `{{AGENT_PERSONAS_DIRECTORY}}`). Inline work is prohibited when the input is valid and the persona is available. The parent thread asks questions, spawns subagents, verifies their results, and merges them. Inline execution is allowed only as the reported failure fallback (persona not installed, or a subagent failed or returned a malformed result). Scoped exception: never spawn a subagent for simple file reads, searches, single-tool operations, or work that must be integrated into ongoing edits.
   - (b) `21. ✅ ALWAYS delegate through spawn_subagent when a skill's uses_subagents metadata is true (see SUBAGENT DELEGATION — MANDATORY)`, then `22. ❌ NEVER do the delegated work inline while the input is valid and the persona is available; inline execution is only the reported failure fallback`, then `23. ✅ ALWAYS begin every spawn_subagent description with the subagent opener sentence`.
   - (c) `- When the Skill's uses_subagents metadata is true, spawn_subagent is mandatory: offload and delegate to the persona the Skill names; inline execution is only the reported failure fallback`.
   - (d) Item `11. ✅ ALWAYS offload and delegate through spawn_subagent when a skill requires it (SUBAGENT DELEGATION — MANDATORY)`, and after the "Direct execution is allowed only when" list the sentence `Direct execution never overrides SUBAGENT DELEGATION — MANDATORY: where a skill's uses_subagents metadata is true, direct execution is limited to the reported failure fallback and to simple reads, searches, and single-tool operations.`
   - (e) After the closing paragraph: `Skills that declare uses_subagents: true are delegated to their agent personas through spawn_subagent; inline work is only the reported failure fallback.`
   - (f) `# NOTE: the subagent group in groups: is required by the mandatory subagent delegation rules and must not be removed.` above line 1, with the other template notes (tokens to replace, new blocks to keep).
7. **Projected size and follow-up:** baseline 734 lines; planned additions are about 250 to 300 lines (header about 10, block (a) about 22, persona inventory about 20, gates about 25, delegation about 25, opener about 10, timestamp about 10, operating rules about 45, skeletons about 65, items (b) to (e) about 15), so the enhanced file is projected at about 980 to 1,040 lines (T15-08 records the actual count). `DEC-15-10` states about 1,100 to 1,200 lines; the plan figure is the better estimate and the difference is not a blocker; T15-08 reports the actual number and `DEC-15-10` is not edited. Known baseline defect, recorded and not repaired: baseline line 654 `**STEP 2: Follow the .bob/rules/coding-style.md` has no closing bold marker, and line 656 `**STEP 3: Apply changes` has the same flaw; both stay unchanged and new text works around them by adding text only. The defect is carried to T15-09 (`.doc.md` follow-up) and the phase notes.
8. **Validation results:** `wc -l` prints `733 templates/modes/mode-template.yaml`; `sha256sum` prints the baseline hash; the distinct-token count is 99; `tail -c 7 | od -c` shows `-   m o d e` with no `\n`; `git diff --stat 895ca4d -- external-references/sdd-workflower.yaml modes/support-troubleshooter.yaml` prints nothing; `git status --short` shows only `specs/tasks.md` modified.

---

### T15-08 — Enhance `templates/modes/mode-template.yaml` by additions only

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Enhance `templates/modes/mode-template.yaml` by insertions only with generic tokenized abstractions from `external-references/sdd-workflower.yaml` and mandatory subagent delegation rules across six required placements (a–f), preserving all 734 baseline lines and the final line `- mode` with zero deletions.

**Expected changes:**
- `templates/modes/mode-template.yaml` (modified)

**Dependencies:** T15-05, T15-07

**Implementation Steps:**
1. Prepare insertions from the bottom of the file upward with `insert_content` (or `apply_diff`) so that anchor lines above each insertion point remain stable throughout the editing process.
2. Insert the closing "Remember" clause (e) after baseline line 722, and insert the neutral structured-workflow skeleton and example skeleton (abstraction 7) between baseline line 718 (`====`) and line 720, applying the blank-line rule.
3. Insert CRITICAL RULES items 21 and up (b) after baseline line 681 (item 20) with a separating blank line to maintain scalar folding boundaries.
4. Insert the WORKFLOW PATTERN step 5 delegation bullet (c) after baseline line 413, and insert abstractions 1 to 4 and 6 (confirmation gates, subagent delegation operating rules, subagent opener, timestamp rule, and orchestrator operating rules) between baseline line 380 and the `📋 WORKFLOW PATTERN` heading at line 381.
5. Insert the generic agent persona inventory block (abstraction 5) between baseline line 296 (`====`) and line 298 (`🔌 AVAILABLE MCP SERVERS`), and insert the PARENT MODE ROLE item 11 and qualifying sentence (d) after baseline lines 211 and 218.
6. Insert the authoritative `SUBAGENT DELEGATION — MANDATORY` block (a) in `roleDefinition` between baseline line 40 and line 41 (`**TEAM CONFIGURATION:**`), ensuring the simple-read limit is preserved as a scoped exception.
7. Insert the comment header with template usage notes and the mandatory `subagent` group warning (f) above line 1 using `#` comment lines.
8. Maintain strict six-space indentation with no tabs across all block scalars, and run `git diff --numstat` to confirm zero deletions after each batch of insertions.

**Validation:**
```bash
# Additive-only raw check against baseline 895ca4d (deletions column must be 0)
git diff --numstat 895ca4d -- templates/modes/mode-template.yaml
# Expected: <added_lines>	0	templates/modes/mode-template.yaml

# Raw baseline line presence check against baseline 895ca4d
TMP_BASE=$(mktemp)
git show 895ca4d:templates/modes/mode-template.yaml > "$TMP_BASE"
diff "$TMP_BASE" templates/modes/mode-template.yaml | grep -c '^<' || true
rm -f "$TMP_BASE"
# Expected: 0

# Verify final line and absence of trailing newline
tail -n 1 templates/modes/mode-template.yaml
# Expected:       - mode
tail -c 1 templates/modes/mode-template.yaml | od -c
# Expected: m (no trailing \n)

# Mandatory subagent wording checks at placements (a) through (f)
grep -n "MUST ALWAYS OFFLOA[D] AND DELEGATE" templates/modes/mode-template.yaml
# Expected: 1 match in roleDefinition before TEAM CONFIGURATION

grep -n "SUBAGENT DELEGATION — MANDATOR[Y]" templates/modes/mode-template.yaml
# Expected: 1 match in roleDefinition

grep -n "spawn_subagen[t]" templates/modes/mode-template.yaml
# Expected: matches in roleDefinition, PARENT MODE ROLE, WORKFLOW PATTERN, and CRITICAL RULES

grep -n "^ *2[1-9]\. " templates/modes/mode-template.yaml
# Expected: items 21+ present in CRITICAL RULES

grep -n "^#.*subagen[t]" templates/modes/mode-template.yaml
# Expected: at least 1 match in top comment header

# Genericity check on added lines (no SDD-specific names, no absolute user paths, no PII)
git diff -U0 895ca4d -- templates/modes/mode-template.yaml | grep '^+' | grep -E "sdd-|task-implement|task-verify|task-commit|release-prepare|release-publish|rules-sdd-workflower|/Users/|/home/|C:\\\\|\\\$HOME" || true
# Expected: no output

# Throwaway venv YAML parse with dummy tokens and ordered-subsequence verification
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR"
"$VENV_DIR/bin/pip" install --quiet pyyaml
"$VENV_DIR/bin/python3" - <<'PY'
import yaml, re, subprocess, sys

base_raw = subprocess.check_output(['git', 'show', '895ca4d:templates/modes/mode-template.yaml'], text=True)
curr_raw = open('templates/modes/mode-template.yaml', encoding='utf-8').read()

dummy_yaml = re.sub(r'\{\{[A-Z_0-9]+\}\}', 'dummy_val', curr_raw)
data = yaml.safe_load(dummy_yaml)

assert 'customModes' in data and len(data['customModes']) == 1, "customModes structure invalid"
mode = data['customModes'][0]
req_keys = {'slug', 'name', 'description', 'roleDefinition', 'whenToUse', 'customInstructions', 'groups'}
assert req_keys.issubset(mode.keys()), f"Missing keys: {req_keys - set(mode.keys())}"
assert 'subagent' in mode['groups'], "subagent group missing from groups list"
assert len(mode['groups']) == 10, "groups list length modified"

dummy_base = re.sub(r'\{\{[A-Z_0-9]+\}\}', 'dummy_val', base_raw)
base_data = yaml.safe_load(dummy_base)['customModes'][0]

for field in ['roleDefinition', 'whenToUse', 'customInstructions']:
    b_lines = [l.strip() for l in base_data[field].splitlines() if l.strip()]
    c_lines = [l.strip() for l in mode[field].splitlines() if l.strip()]
    it = iter(c_lines)
    for bl in b_lines:
        assert any(bl in cl for cl in it), f"Baseline line '{bl}' not found as ordered subsequence in parsed {field}"

print("YAML parse and ordered-subsequence check: PASSED")
PY
rm -rf "$VENV_DIR"
# Expected: YAML parse and ordered-subsequence check: PASSED
```

**Gate:** `templates/modes/mode-template.yaml` contains all generic abstractions and mandatory subagent rules with 0 lines deleted against baseline `895ca4d`, parses as valid YAML with dummy tokens, and retains all 734 baseline lines as an ordered subsequence.
**Task record:** Date `2026-12-04` (obtained via `date +%Y-%m-%d`). Enhanced `templates/modes/mode-template.yaml` on branch `feature/t15-08` by insertions only (bottom-up, blank-line rule applied). Placements: (f) 8-line comment header above `customModes:`; (a) `SUBAGENT DELEGATION — MANDATORY` block in `roleDefinition` before `**TEAM CONFIGURATION:**`; (d) PARENT MODE ROLE item 11 and the "Direct execution never overrides" sentence; (5) persona inventory before `🔌 AVAILABLE MCP SERVERS`; (1 to 4, 6) confirmation gates, subagent delegation, subagent opener, timestamp rule, and orchestrator operating rules before `📋 WORKFLOW PATTERN`; (c) step 5 `spawn_subagent` bullet; (b) CRITICAL RULES items 21 to 23; (7) neutral structured-workflow skeleton and example skeleton; (e) closing clause after the `Remember` paragraph. The five SDD workflow bodies and examples, SDD skill and persona names, `specs/` file names, and the `rules-sdd-workflower` path were dropped (genericity grep prints nothing); `external-references/` and `modes/` were not edited.
- **Metrics:** `git diff --numstat 895ca4d` reports 176 added and 0 deleted lines; `wc -l` prints 909 (910 lines because the last line has no newline: 734 baseline + 176), against the projected 980 to 1,040 (`DEC-15-10` is not edited). Distinct tokens: 123 (99 baseline + 24 new, as recorded in T15-07). The final line is `      - mode` without a trailing newline; `grep -c` of tab characters is 0.
- **Validation results:** the raw baseline-line check prints `0`; every mandatory-wording grep matches (`MUST ALWAYS OFFLOAD AND DELEGATE` once at line 51, items 21 to 23, `spawn_subagent` in roleDefinition, PARENT MODE ROLE, WORKFLOW PATTERN, and CRITICAL RULES, header comment matches); the throwaway-venv parse with dummy tokens prints `YAML parse and ordered-subsequence check: PASSED` (roleDefinition 71, whenToUse 14, customInstructions 205 baseline lines kept; seven keys; ten groups including `subagent`); the venv was deleted afterwards.
- **Known baseline defect, recorded and not repaired:** `**STEP 2: Follow the .bob/rules/coding-style.md` and `**STEP 3: Apply changes` still lack closing bold markers; carried to T15-09 and the phase notes.

---

### T15-09 — Create `templates/modes/mode-template.yaml.doc.md`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Create `templates/modes/mode-template.yaml.doc.md` documenting the provenance from `external-references/sdd-workflower.yaml`, block additions and line ranges, dropped SDD elements with justification, placeholder token index, known `STEP 2` defect follow-up, and the read-only generic policy.

**Expected changes:**
- `templates/modes/mode-template.yaml.doc.md` (new file)

**Dependencies:** T15-08

**Implementation Steps:**
1. Author `templates/modes/mode-template.yaml.doc.md` following the structural convention of existing `templates/skills/*.doc.md` files.
2. Document the upstream read-only source `external-references/sdd-workflower.yaml` (646 lines) and state that the source remains frozen history.
3. Include a comprehensive block disposition table listing all seven abstracted components, source line ranges, target baseline anchor lines, and token mappings.
4. Document all dropped SDD-specific components (lifecycle personas, SDD workflow bodies, SDD triggers, `specs/` conventions) with explicit rationales for omission.
5. Provide a complete catalog of all placeholder tokens, categorized by group (identity, team/platform, skills, MCPs, documentation, gates, subagents, personas, workflows).
6. Document the known baseline `STEP 2` bold formatting defect (lines 654–657) as a tracked follow-up item that was preserved pursuant to the strict additive-only rule.
7. Explicitly state the maintenance policy: `templates/modes/mode-template.yaml` is a generic template, not an installable support-troubleshooter mode, and must only be modified by explicit maintainer decision.

**Validation:**
```bash
# Verify file existence and non-empty content
[ -s templates/modes/mode-template.yaml.doc.md ] && echo "File exists"
# Expected: File exists

# Verify documented provenance and read-only source reference
grep -n "external-references/sdd-workflower.yaml" templates/modes/mode-template.yaml.doc.md
# Expected: at least 1 match

# Verify known STEP 2 defect documented as follow-up
grep -n "STEP 2" templates/modes/mode-template.yaml.doc.md
# Expected: at least 1 match

# Verify added token groups documented
grep -n -E "CONFIRMATION_PROMPT|AVAILABLE_AGENT_PERSONAS|RULES_DIRECTORY|WORKFLOW_NAME" templates/modes/mode-template.yaml.doc.md
# Expected: matches for candidate tokens
```

**Gate:** `templates/modes/mode-template.yaml.doc.md` is created with complete provenance records, disposition mappings, placeholder token listings, and the tracked `STEP 2` defect follow-up.
**Task record:** Date `2026-12-04` (obtained via `date +%Y-%m-%d`). Created `templates/modes/mode-template.yaml.doc.md` on branch `feature/t15-09`, following the structure of the `templates/skills/*.doc.md` files (Purpose, Provenance, Added Blocks, Dropped SDD Elements, Variables / Placeholders, Known Baseline Defect, Insertion Rules, Usage Instructions, Maintenance Policy, Validation Expectations). `docs/ARCHITECTURE.md` (templates tree) gained the `mode-template.yaml.doc.md` entry in the same change (rules D-01, D-02); `templates/modes/README.md` is left to T15-10.
- **Content:** provenance from `external-references/sdd-workflower.yaml` (646 lines per `external-references/README.md` and T15-07; `wc -l` prints 645 newline characters), the ten insertion hunks with source ranges, baseline anchors, and enhanced-file target lines (taken from `git diff -U0 895ca4d`), seven already-present source blocks, eight dropped SDD elements with reasons, all 123 tokens (24 added with line numbers, 99 baseline in groups; both lists diffed against the `grep -o` output of the template and match), the `STEP 2` and `STEP 3` defect at baseline lines 654 and 656 (enhanced lines 770 and 772) recorded as a follow-up and not repaired, the folded-scalar insertion rules, and the generic, not-installed, read-only policy.
- **Validation results:** file exists and is non-empty; `external-references/sdd-workflower.yaml` matches 4 times; `STEP 2` matches 2 times; token-group grep matches 6 lines; no tab characters; `git diff --numstat 895ca4d -- templates/modes/mode-template.yaml` still prints `176	0`; `git diff --stat 895ca4d -- external-references/sdd-workflower.yaml modes/support-troubleshooter.yaml` prints nothing.

---

### T15-10 — Update `templates/modes/README.md`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Update `templates/modes/README.md` to reflect the enhanced mode template, revised line and token counts, new token groups, `.doc.md` provenance file reference, updated maintenance policy, and usage guidance while preserving the generic non-installable mode policy.

**Expected changes:**
- `templates/modes/README.md` (modified)

**Dependencies:** T15-08, T15-09

**Implementation Steps:**
1. Measure exact line count (`wc -l templates/modes/mode-template.yaml`) and unique token count (`grep -o "{{[A-Z_0-9]*}}" templates/modes/mode-template.yaml | sort -u | wc -l`) from the enhanced template.
2. Update the Status section of `templates/modes/README.md` to state that Phase 15 enhanced `mode-template.yaml` by additions only and reference the newly created `mode-template.yaml.doc.md` provenance file.
3. Replace stale placeholder count and line count figures in the Placeholders section with the exact recomputed numbers.
4. Expand the placeholder groups table to document the newly added token categories (confirmation gates, subagent delegation, agent personas, orchestrator rules, and structured workflows).
5. Update the Usage section to instruct mode authors to keep the mandatory subagent blocks and never remove the `subagent` tool group.
6. Update the Maintenance Policy section to state that Phase 15 represents the recorded maintainer decision and that future updates must be additive-only under explicit maintainer approval.
7. Confirm that the policy stating the template is generic and not an installed support-troubleshooter mode is retained with its pointer to `modes/support-troubleshooter.yaml`.

**Validation:**
```bash
# Verify recomputed token count in README matches mode-template.yaml exactly
ACTUAL_TOKENS=$(grep -o "{{[A-Z_0-9]*}}" templates/modes/mode-template.yaml | sort -u | wc -l | tr -d ' ')
grep -F "$ACTUAL_TOKENS" templates/modes/README.md
# Expected: at least 1 match containing the exact token count

# Verify provenance doc reference in README
grep -n "mode-template.yaml.doc.md" templates/modes/README.md
# Expected: at least 1 match

# Verify new token groups documented in README table
grep -n -E "Confirmation gates|Agent personas|Structured workflows" templates/modes/README.md
# Expected: matches in token group table

# Verify generic policy and placeholder pointer intact
grep -n "modes/support-troubleshooter.yaml" templates/modes/README.md
# Expected: at least 1 match
```

**Gate:** `templates/modes/README.md` accurately describes the enhanced mode template, lists exact recomputed token and line counts, documents all new token groups, and links to `mode-template.yaml.doc.md`.
**Task record:** Date `2026-12-04` (obtained via `date +%Y-%m-%d`). Updated `templates/modes/README.md` on branch `feature/t15-10`; no other file changed (`docs/ARCHITECTURE.md` already lists both template files from T15-09).
- **Content:** file list now two files plus the README; Status states that Phase 15 enhanced the template by additions only (0 deletions against `895ca4d`) and links `mode-template.yaml.doc.md`; counts recomputed (123 distinct tokens: 99 baseline + 24 added; `wc -l` prints 909, 910 lines because the last line has no trailing newline); the placeholder table gained five groups (Confirmation gates, Subagent delegation, Agent personas, Orchestrator rules, Structured workflows); Usage keeps the mandatory subagent blocks and never removes the `subagent` group; Maintenance policy records Phase 15 as the maintainer decision and requires further changes to be additive-only; the generic, not-installed policy and the `modes/support-troubleshooter.yaml` pointer are retained.
- **Validation results:** token count `123` matches the README (1 match); `mode-template.yaml.doc.md` matches 5 times; token-group grep matches 3 lines; `modes/support-troubleshooter.yaml` matches once; `git diff --numstat 895ca4d -- templates/modes/mode-template.yaml` still prints `176	0`; no absolute path in the README.

---

## Workstream D — Release Preparation and Publication (v1.14.0)

### T15-11 — Confirm every carrying PR and the pre-tag gates are merged to `main`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Confirm that every Phase 15 carrying PR is merged to `main`, that the 21 pre-tag gates are marked on `main`, and that the tree is clean before any release file is touched; open no new PR.

**Expected changes:**
- no repository file (task record in `specs/tasks.md` only; no evidence PR is opened)

**Dependencies:** T15-39 (all pre-tag gates recorded)

**Implementation Steps:**
1. Run `git fetch origin`, `git checkout main`, and `git pull --ff-only origin main`; no confirmation gate applies because nothing is committed, pushed, or merged.
2. List the carrying PRs (the `T15-32` to `T15-39` evidence PRs and the template, reference-file, mode-template, and document PRs) and confirm each is `MERGED` with `gh pr view <number> --json state,mergedAt`; take every number from `gh pr list --state merged`, never guess one.
3. Confirm no Phase 15 task PR is still open with `gh pr list --state open --json number,title,headRefName`.
4. Run the pre-tag gate check: gates `V15-01` to `V15-21` are `✅ PASS` on `main` and the release gates `V15-22` to `V15-24` are still open (rule D-07).
5. Confirm `git status --short -- . ':(exclude)specs/tasks.md'` is empty, `main` equals `origin/main`, `VERSION` is `1.13.0`, and the latest tag is `v1.13.0` (no intermediate or later tag).
6. Record the carrying PR numbers in a task record; if a PR is unmerged or a gate is open, stop and report instead of marking the task.

**Validation:**
```bash
# Update main and confirm a clean tree (specs/tasks.md excluded)
git checkout main && git pull --ff-only origin main && git status --short -- . ':(exclude)specs/tasks.md'
# Expected: no output

# Local main equals origin/main
git fetch origin && test "$(git rev-parse main)" = "$(git rev-parse origin/main)" && echo OK
# Expected: OK

# No Phase 15 task PR is open
gh pr list --state open --json number,title,headRefName
# Expected: [] (or no entry for a Phase 15 task)

# The pre-tag gates V15-01 to V15-21 are not open (grep -vc exits 1 on a count of 0)
grep -E "^\| V15-(0[1-9]|1[0-9]|2[01]) " specs/validation.md | grep -vc "✅ PAS[S]" || true
# Expected: 0

# Exactly 21 pre-tag gates are marked
grep -E "^\| V15-(0[1-9]|1[0-9]|2[01]) " specs/validation.md | grep -c "✅ PAS[S]"
# Expected: 21

# Only the three release gates are still open
grep -E "^\| V15-" specs/validation.md | grep -vc "✅ PAS[S]" || true
# Expected: 3

# Release sequencing: version and latest tag are still the v1.13.0 baseline
cat VERSION && git tag -l 'v*' --sort=-v:refname | head -1
# Expected: 1.13.0 and v1.13.0
```

**Gate:** Every carrying PR is merged to `main`, gates `V15-01` to `V15-21` are `✅ PASS` on `main`, `git status --short` is clean, and no new PR is opened.
**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). No repository file changed apart from this record; authored on branch `feature/t15-11` from `main` at `f710356`. `git fetch origin`, `git checkout main`, and `git pull --ff-only origin main` reported `Already up to date`; `git rev-parse main` equals `git rev-parse origin/main` (`OK`). All 33 Phase 15 carrying PRs were confirmed `MERGED` with `gh pr view <number> --json state` (numbers taken from `gh pr list --state merged`): #378 (`feature/phase-15-plan`), #379 (`feature/phase-15-tasks`), #380 to #385 (`feature/t15-01`, `t15-04`, `t15-05`, `t15-06`, `t15-02`, `t15-07`), #386 to #388 (`feature/t15-29`, `t15-30`, `t15-31`), #389 (`feature/t15-08`), #390 to #398 (`feature/t15-19` to `t15-27`), #399 (`feature/t15-32`), #400 (`feature/t15-09`), #401 (`feature/t15-28`), #402 (`feature/t15-10`), #403 (`feature/t15-37`), #404 (`feature/t15-03`), #405 (`feature/t15-33`), #406 (`feature/t15-34`), #407 (`feature/t15-36`), #408 (`feature/t15-35`), #409 (`feature/t15-38`), and #410 (`feature/t15-39`, merged `2026-12-08T14:52:47Z`). `gh pr list --state open --json number,title,headRefName` printed `[]`. Gate checks: `grep -E "^\| V15-(0[1-9]|1[0-9]|2[01]) " specs/validation.md | grep -vc "✅ PAS[S]"` printed `0`; the same selection with `grep -c "✅ PAS[S]"` printed `21`; `grep -E "^\| V15-" specs/validation.md | grep -vc "✅ PAS[S]"` printed `3` (the release gates `V15-22` to `V15-24`, rule D-07). `git status --short -- . ':(exclude)specs/tasks.md'` printed nothing. `cat VERSION` printed `1.13.0` and the latest tag is `v1.13.0`. The record was committed in its own doc-only PR (#411), opened at the maintainer's request instead of carrying it with the release PR.

---

### T15-12 — Bump `VERSION` and sync all `metadata.version` fields to `1.14.0`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Set `VERSION` to `1.14.0` and align the `metadata.version` field of all nine `SKILL.md` files, the only `SKILL.md` change in Phase 15.

**Expected changes:**
- `VERSION` (modified)
- `skills/core/*/SKILL.md`, `skills/specialized/*/SKILL.md` (modified: `metadata.version` only)

**Dependencies:** T15-11 (carrying PRs merged, pre-tag gates marked)

**Implementation Steps:**
1. Create the single release branch `feature/t15-15` from the updated `main`; T15-12, T15-13, and T15-14 are prepared on it and T15-15 opens the release PR from it. No commit or push happens in this task (C-15 and C-19 apply in T15-15).
2. Run the Validation Step 5 pre-check and confirm it prints `0` for the pre-tag gates `V15-01` to `V15-21` before editing (rule D-07).
3. Activate `skill-creator` before touching any file under `skills/` (constitution §7.5, D-08).
4. Confirm `DEC-15-12` records the `MINOR` bump `1.13.0` to `1.14.0` (§8.1 does not list the case exactly, which the record states).
5. Write `1.14.0` to `VERSION` with `search_and_replace`, keeping the single trailing newline.
6. Run `bash scripts/sync-skill-versions.sh --dry-run`; confirm all nine skills are listed as `Would update (1.13.0 → 1.14.0)`.
7. Run `bash scripts/sync-skill-versions.sh` in write mode, then re-run `--dry-run` and confirm nine `Skipped (already 1.14.0)` lines.
8. Confirm only the `version:` line differs in each of the nine files, including `support-research-unifier`; never force-push (C-02) and never run `scripts/release.sh` in write mode.

**Validation:**
```bash
# Pre-check before the bump: pre-tag gates are all PASS
grep -E "^\| V15-(0[1-9]|1[0-9]|2[01]) " specs/validation.md | grep -vc "✅ PAS[S]" || true
# Expected: 0

# Confirm the version file
cat VERSION
# Expected: 1.14.0

# Confirm no pending sync change and all nine skills skipped as current
bash scripts/sync-skill-versions.sh --dry-run | grep -c "Skipped (already 1.14.0)"
# Expected: 9

bash scripts/sync-skill-versions.sh --dry-run | grep -c "Would update" || true
# Expected: 0

# V15-22: one version value across nine files
grep -h "  version:" skills/*/*/SKILL.md | sort | uniq -c
# Expected: one line, 9 occurrences of version: "1.14.0"

# Only the version line changed in each of the nine files
git diff --numstat -- 'skills/*/*/SKILL.md' | awk '$1==1 && $2==1' | wc -l
# Expected: 9

# Only VERSION and the nine SKILL.md files are modified
git status --short -- . ':(exclude)specs/tasks.md' | wc -l
# Expected: 10
```

**Gate:** `cat VERSION` prints `1.14.0`, `scripts/sync-skill-versions.sh --dry-run` reports nothing to change, and all nine `metadata.version` values equal `"1.14.0"`.
**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). Branch `feature/t15-15` created from `main` at `109a639` (`git fetch origin` showed `main` level with `origin/main`). The pre-check `grep -E "^\| V15-(0[1-9]|1[0-9]|2[01]) " specs/validation.md | grep -vc "✅ PAS[S]"` printed `0`. `skill-creator` was activated before touching `skills/` (D-08), and `DEC-15-12` records the `MINOR` bump `1.13.0` to `1.14.0`. `VERSION` now reads `1.14.0`. `bash scripts/sync-skill-versions.sh --dry-run` listed nine `Would update (1.13.0 → 1.14.0)` lines and changed nothing; the write run updated nine files; the re-run `--dry-run` printed nine `Skipped (already 1.14.0)` lines and `0` `Would update` lines. `grep -h "  version:" skills/*/*/SKILL.md | sort | uniq -c` printed `9   version: "1.14.0"`; `git diff --numstat -- 'skills/*/*/SKILL.md' | awk '$1==1 && $2==1' | wc -l` printed `9`; `git status --short -- . ':(exclude)specs/tasks.md' | wc -l` printed `10`. `bash scripts/ci-validate.sh` reported all 9 SKILL.md files passed. Nothing is committed or pushed in this task; the changes ride on `feature/t15-15` and are shipped by T15-15 (C-15, C-19).

---

### T15-13 — Write release notes and CHANGELOG entry for v1.14.0

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Write the release notes and the `[v1.14.0]` changelog entry with a command-derived date, covering Goals 1 to 4, the 31-file count with a per-skill table, the mode-template additions, and the two explicit statements.

**Expected changes:**
- `release-notes/RELEASE_NOTES.md` (modified)
- `CHANGELOG.md` (modified)

**Dependencies:** T15-12 (version bumped)

**Implementation Steps:**
1. Run `date +%Y-%m-%d` and use the output for every date (C-05); the first line of the notes is `## [v1.14.0] - <that date>`.
2. Read the recorded T15-04 answer to the `DEC-15-03` anchor-fix sub-question in `specs/decisions.md`; keep the clause "1 anchor corrected in an already compliant file" only if the answer is "fix".
3. Derive the per-skill file counts (6, 2, 1, 6, 6, 1, 6, 2, 1; 31 files) from `git diff --numstat v1.13.0 -- 'skills/*/*/references/*.md'` and state "31 files gained `## Contents`; 1 anchor corrected in an already compliant file".
4. Write `release-notes/RELEASE_NOTES.md` using only the allowed sections (`### Added`, `### Changed`): the Goal 1 and Goal 2 template changes with the list of changed templates, the Goal 3 per-skill table, the Goal 4 mode-template additions (confirmation gates, subagent delegation and opener, timestamp rule, persona inventory, orchestrator rules, workflow skeletons, and the new `mode-template.yaml.doc.md`), and the version sync.
5. Add the two statements verbatim: "No skill behavior, output format, response structure, or persona changed" and "The `uses_subagents: false` opt-out of `support-research-unifier` is unchanged".
6. Add an upgrade and a rollback bullet in the style of `[v1.13.0]` (rollback: `bash install.sh --version v1.13.0`).
7. Write the `CHANGELOG.md` `## [v1.14.0]` entry directly above `## [v1.13.0]` with the same text; do not run `scripts/cleanup.sh` (it would prepend the notes a second time).
8. Run `bash scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md` after every edit; leave no trailing blank line at the end of the notes file.

**Validation:**
```bash
# V15-23: validate the release notes format
bash scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md
# Expected: exit 0

# The heading carries today's date
head -1 release-notes/RELEASE_NOTES.md | grep -c "^## \[v1.14.0\] - $(date +%Y-%m-%d)$"
# Expected: 1

# Confirm the changelog entry
grep -c "\[v1.14.0\]" CHANGELOG.md
# Expected: 1

# The changelog entry equals the release notes
diff <(sed -n '/^## \[v1.14.0\]/,/^## \[v1.13.0\]/p' CHANGELOG.md | sed '$d' | sed '$d') release-notes/RELEASE_NOTES.md
# Expected: no output

# All four goals are named
for g in 'Goal 1' 'Goal 2' 'Goal 3' 'Goal 4'; do grep -qF "$g" release-notes/RELEASE_NOTES.md || echo "MISSING: $g"; done
# Expected: no output

# The 31-file count, the anchor clause, and both explicit statements are present
grep -cF '31 files gained `## Contents`' release-notes/RELEASE_NOTES.md
# Expected: 1 or more

grep -c "1 anchor corrected in an already compliant file" release-notes/RELEASE_NOTES.md
# Expected: 1 (0 only if the T15-04 answer is "follow-up")

grep -cF 'No skill behavior, output format, response structure, or persona changed' release-notes/RELEASE_NOTES.md
# Expected: 1 or more

grep -cF 'The `uses_subagents: false` opt-out of `support-research-unifier` is unchanged' release-notes/RELEASE_NOTES.md
# Expected: 1 or more

# All nine skills appear in the per-skill table
for s in support-atlassian-investigator support-ibm-knowledge-search support-internal-sf-ps-writer support-local-codebase-search support-public-sf-response-writer support-research-unifier support-technote-writer support-web-knowledge-search qradar-thread-dump-investigator; do grep -qF "$s" release-notes/RELEASE_NOTES.md || echo "MISSING: $s"; done
# Expected: no output

# No absolute path or user name in the notes
grep -nE "/Users/|/home/" release-notes/RELEASE_NOTES.md
# Expected: no output
```

**Gate:** The `[v1.14.0]` changelog entry and release notes exist with a command-derived date, cover Goals 1 to 4, the 31-file count, the mode-template additions, and both explicit statements, and `validate-changelog.sh` exits 0.
**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). Authored on branch `feature/t15-15`. `release-notes/RELEASE_NOTES.md` now opens with `## [v1.14.0] - 2026-12-08` and uses only `### Added` and `### Changed`: the Goal 3 per-skill table (6, 2, 1, 6, 6, 1, 6, 2, 1 = 31 files, matching `git diff --numstat v1.13.0 -- 'skills/*/references/*.md'` which lists 32 files, the 32nd being the one-line anchor fix in `support-research-unifier/references/examples.md`), the Goal 4 mode-template additions (177 lines, 24 new tokens) and `mode-template.yaml.doc.md`, the Goal 1 and Goal 2 template changes, the anchor-fix clause (kept: `DEC-15-03` records the T15-04 D3 answer as "fix"), the version sync, both verbatim statements, and upgrade and rollback bullets. The `CHANGELOG.md` entry was inserted directly above `## [v1.13.0]` from the same file (`scripts/cleanup.sh` not run). Validation: `bash scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md` exit 0; heading date check `1`; `grep -c "\[v1.14.0\]" CHANGELOG.md` `1`; the `diff` of the changelog entry against the notes printed nothing; no `MISSING` line for the four goals or the nine skills; the 31-file, anchor-clause, and two-statement greps each printed `1`; the absolute-path grep found nothing. No commit or push in this task.

---

### T15-14 — Run the pre-release audit and the `release.sh --dry-run` rehearsal

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Confirm CI passes, the installer lists nine skills and eight personas, nothing is staged, only the expected release files are modified, and the release contains no content beyond Phase 15 scope, and capture the evidence for `V15-22` and `V15-23`.

**Expected changes:**
- no repository file (audit only)

**Dependencies:** T15-13 (release notes written)

**Implementation Steps:**
1. Run the CI suites on the uncommitted T15-12 and T15-13 changes on `feature/t15-15`: `bash scripts/ci-test.sh all`, `bash scripts/ci-validate.sh`, `bash scripts/ci-validate-openers.sh`, and `bash scripts/ci-validate-personas.sh`.
2. Run the installer rehearsal `bash install.sh --dry-run` with `HOME` pointed at a throwaway `mktemp -d` directory; confirm nine skills, eight agent personas, and nothing from `templates/`.
3. Confirm nothing is staged (`git diff --cached --name-only`; `scripts/release.sh` preflight aborts on staged changes, even with `--dry-run`) and that the modified-file set is exactly `VERSION`, the nine `SKILL.md` files, `release-notes/RELEASE_NOTES.md`, and `CHANGELOG.md` (apart from `specs/tasks.md`).
4. Run the rehearsal `bash scripts/release.sh 1.14.0 --dry-run`; re-check the modified-file set afterwards. Never run it without `--dry-run`: it bundles commit, tag, push, and release without per-step confirmation, which conflicts with gates C-15 to C-19.
5. Review `git diff --name-status v1.13.0` (working tree against the previous tag) for content beyond Phase 15 scope, and confirm no `agent_personas/`, `scripts/`, installer, or `modes/` file changed and the `SKILL.md` diff holds only `version:` lines.
6. Run the `V15-22` and `V15-23` evidence commands below and keep the output for T15-18.

**Validation:**
```bash
# Run the CI suites
bash scripts/ci-test.sh all && bash scripts/ci-validate.sh && bash scripts/ci-validate-openers.sh && bash scripts/ci-validate-personas.sh
# Expected: exit 0

# Persona and skill counts are unchanged
find agent_personas -name '*.md' -not -name AGENTS.md | wc -l && find skills -name SKILL.md | wc -l
# Expected: 8 and 9

# The installer lists nine skills and eight personas and nothing from templates/
T=$(mktemp -d); OUT=$(HOME="$T" bash install.sh --dry-run); rm -rf "$T"
echo "$OUT" | grep -c "Would install: "; echo "$OUT" | grep -c "Would install agent: "; echo "$OUT" | grep -c "templates/" || true
# Expected: 9, 8, and 0

# Nothing is staged
git diff --cached --name-only
# Expected: no output

# Rehearse the release script without writing
bash scripts/release.sh 1.14.0 --dry-run
# Expected: exit 0, no file changes (it prints the gh release create command without running it)

# Only the expected release files are modified
git status --short -- . ':(exclude)specs/tasks.md'
# Expected: VERSION, release-notes/RELEASE_NOTES.md, CHANGELOG.md, and the nine SKILL.md files

# Content since the previous release is Phase 15 scope only
git diff --name-status v1.13.0
# Expected: templates, reference files, specs, release files, VERSION, the version-only SKILL.md edits, and CHANGELOG.md

# No persona, script, installer, or mode file changed
git diff --name-only v1.13.0 -- agent_personas scripts install.sh install.ps1 modes
# Expected: no output

# The SKILL.md diff holds only version lines
git diff v1.13.0 -- 'skills/*/*/SKILL.md' | grep -E '^[+-]' | grep -vE '^(\+\+\+|---)' | grep -vE '^[+-]  version: ' || true
# Expected: no output

# V15-22: VERSION and the nine metadata.version values
cat VERSION && grep -h "  version:" skills/*/*/SKILL.md | sort | uniq -c
# Expected: 1.14.0; one line, 9 occurrences of version: "1.14.0"

# V15-23: release notes validate and the changelog has one entry
bash scripts/validate-changelog.sh release-notes/RELEASE_NOTES.md && grep -c "\[v1.14.0\]" CHANGELOG.md
# Expected: exit 0; 1
```

**Gate:** CI and persona validation exit 0, the installer dry run lists nine skills and eight personas, nothing is staged, only the expected release files are modified, `git diff --name-status v1.13.0` shows no content beyond Phase 15 scope, and the `V15-22` and `V15-23` evidence is kept for T15-18.
**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). Audit only; no repository file changed. `bash scripts/ci-test.sh all`, `ci-validate.sh` (all 9 SKILL.md files passed), `ci-validate-openers.sh`, and `ci-validate-personas.sh` all exited 0. `find agent_personas -name '*.md' -not -name AGENTS.md | wc -l` printed `8` and `find skills -name SKILL.md | wc -l` printed `9`. The installer dry run with a throwaway `HOME` printed `9` (`Would install: `), `8` (`Would install agent: `), and `0` (`templates/`). `git diff --cached --name-only` printed nothing. `bash scripts/release.sh 1.14.0 --dry-run` exited 0 and only printed `would run:` lines (tag, push, `gh release create`). `git status --short -- . ':(exclude)specs/tasks.md'` listed only `CHANGELOG.md` and `release-notes/RELEASE_NOTES.md`, because `VERSION` and the nine `SKILL.md` files are already committed as `4da980d` (T15-12). `git diff --name-status v1.13.0` shows only Phase 15 scope (templates, reference files, specs, `docs/ARCHITECTURE.md`, `phase-planning-prompts/phase-15-prompt.md`, release files, `VERSION`, version-only `SKILL.md` edits); `git diff --name-only v1.13.0 -- agent_personas scripts install.sh install.ps1 modes` and the non-version `SKILL.md` diff printed nothing. Evidence kept for T15-18: `V15-22` `cat VERSION` printed `1.14.0` and `uniq -c` printed `9   version: "1.14.0"`; `V15-23` `validate-changelog.sh` exited 0 and printed `OK`, and the `[v1.14.0]` count printed `1`.

---

### T15-15 — Open the release PR

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Commit the release changes on `feature/t15-15` and open the release PR to `main` after the confirmation gates.

**Expected changes:**
- Open release PR from `feature/t15-15` (no additional repository file; commit carries `VERSION`, the nine `SKILL.md` files, `release-notes/RELEASE_NOTES.md`, and `CHANGELOG.md`)

**Dependencies:** T15-14 (pre-release audit passed)

**Implementation Steps:**
1. Confirm the branch is `feature/t15-15` and the changes are exactly `VERSION`, the nine `SKILL.md` files, `release-notes/RELEASE_NOTES.md`, and `CHANGELOG.md` (plus `specs/tasks.md` task records).
2. Stage those files by explicit path; do not use `git add -A`.
3. Present the commit message `chore(release): bump VERSION to 1.14.0` and the staged files through `ask_followup_question` before committing (C-15), then commit.
4. Present the target remote and branch through `ask_followup_question` before pushing (C-19); push with `git push -u origin feature/t15-15` and never force-push (C-02).
5. Present the PR title, target branch `main`, and full body (referencing `T15-12` to `T15-15` and attaching the T15-14 validation output, D-03, D-04) through `ask_followup_question` before opening the PR (C-16).
6. Open the PR with `gh pr create`, record the PR number, and do not merge it (the merge is T15-16, C-17).

**Validation:**
```bash
# The release PR is open against main from the release branch
gh pr view feature/t15-15 --json state,baseRefName,headRefName,title
# Expected: state OPEN; baseRefName main; headRefName feature/t15-15; title names the release

# The commit message matches
git log -1 --format=%s feature/t15-15
# Expected: chore(release): bump VERSION to 1.14.0

# The PR carries only release files (plus specs/tasks.md)
git diff --name-only origin/main...feature/t15-15 | sort
# Expected: CHANGELOG.md, VERSION, release-notes/RELEASE_NOTES.md, the nine SKILL.md files (and specs/tasks.md)

# Nothing is left uncommitted
git status --short -- . ':(exclude)specs/tasks.md'
# Expected: no output
```

**Gate:** The release PR is open from `feature/t15-15` to `main` with the commit message `chore(release): bump VERSION to 1.14.0` after the C-15, C-16, and C-19 confirmations, and it carries only the release files.
**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). On `feature/t15-15`, the files `CHANGELOG.md`, `release-notes/RELEASE_NOTES.md`, and `specs/tasks.md` were staged by explicit path and committed as `600baf1` with the message `chore(release): bump VERSION to 1.14.0` after the C-15 confirmation (`VERSION` and the nine `SKILL.md` files were already committed in `4da980d`, T15-12). After the C-19 confirmation, `git push -u origin feature/t15-15` fast-forwarded `4da980d..600baf1` without force. After the C-16 confirmation, `gh pr create --base main --head feature/t15-15` opened PR #412 (https://github.ibm.com/jfls/support-troubleshooter-agent/pull/412); it is not merged (T15-16, C-17). `gh pr view feature/t15-15 --json state,baseRefName,headRefName,title` printed state `OPEN`, base `main`, head `feature/t15-15`, title `chore(release): bump VERSION to 1.14.0`; `git log -1 --format=%s feature/t15-15` printed the same message; `git diff --name-only origin/main...feature/t15-15` listed `CHANGELOG.md`, `VERSION`, `release-notes/RELEASE_NOTES.md`, `specs/tasks.md`, and the nine `SKILL.md` files; `git status --short -- . ':(exclude)specs/tasks.md'` printed nothing. The T15-15 checkbox and this record are made after the push and are carried by the next Phase 15 commit or T15-18.

---

### T15-16 — Merge the release PR and create the annotated tag `v1.14.0`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Merge the release PR by rebase and create the annotated tag `v1.14.0` locally on the merged `main` commit after the C-17 and C-18 gates; the tag is not pushed here.

**Expected changes:**
- Merged release PR (no additional repository file)
- Git tag `v1.14.0` (local only)

**Dependencies:** T15-15 (release PR opened)

**Implementation Steps:**
1. Present the rebase merge strategy and diff summary through `ask_followup_question` before merging (C-17, D-06), then merge the PR with `gh pr merge <number> --rebase`.
2. Update local `main` with `git checkout main` and `git pull --ff-only origin main`; confirm the tree is clean, `main` equals `origin/main`, and `VERSION` is `1.14.0`.
3. Confirm gates `V15-01` to `V15-21` are `✅ PASS` and the T15-14 evidence for `V15-22` and `V15-23` passed (D-07); `V15-24` depends on the tag and release and is marked by T15-18.
4. Confirm release sequencing: the latest tag is `v1.13.0`, no later tag exists, and `v1.14.0` does not exist yet.
5. Re-run `bash scripts/ci-test.sh all` on the merged `main` commit that will be tagged.
6. Present the version, the release notes summary, and the commands through `ask_followup_question` (C-18).
7. Run `git tag -a v1.14.0 -m "Release 1.14.0"` on the merged `main` commit; do not run `release.sh` in write mode and do not push the tag (T15-17, C-19).

**Validation:**
```bash
# The release PR is merged
gh pr view feature/t15-15 --json state,mergedAt
# Expected: state MERGED

# Local main equals origin/main, is clean, and carries the new version
git fetch origin && test "$(git rev-parse main)" = "$(git rev-parse origin/main)" && echo OK
git status --short -- . ':(exclude)specs/tasks.md' && cat VERSION
# Expected: OK; no status output; 1.14.0

# The 21 pre-tag gates are marked before the tag
grep -E "^\| V15-(0[1-9]|1[0-9]|2[01]) " specs/validation.md | grep -c "✅ PAS[S]"
# Expected: 21

# CI on the commit to be tagged
bash scripts/ci-test.sh all
# Expected: exit 0

# v1.14.0 follows v1.13.0 and no later tag exists
git tag -l 'v*' --sort=-v:refname | sed -n 1,2p
# Expected: v1.14.0 then v1.13.0

# The tag is annotated and points at the merged main commit
git cat-file -t v1.14.0 && test "$(git rev-parse 'v1.14.0^{commit}')" = "$(git rev-parse main)" && echo OK
# Expected: tag; OK

# The tag is not on origin yet
git ls-remote --tags origin refs/tags/v1.14.0
# Expected: no output (the push is T15-17)
```

**Gate:** The release PR is merged by rebase after C-17 was approved, and the annotated tag `v1.14.0` exists locally on the merged `main` commit after C-18 was approved, with every pre-tag gate `✅ PASS` first.
**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). After the C-17 confirmation, `gh pr merge 412 --rebase` merged PR #412 (`chore(release): bump VERSION to 1.14.0`) into `main` at `2026-12-08T15:13:33Z`; the rebased `main` commit is `fdd73ff`. `git checkout main` and `git pull --ff-only origin main` left local `main` equal to `origin/main` at `fdd73ff`, `VERSION` printed `1.14.0`, and `git status --short -- . ':(exclude)specs/tasks.md'` printed nothing. `grep -E "^\| V15-(0[1-9]|1[0-9]|2[01]) " specs/validation.md | grep -c "✅ PAS[S]"` printed `21`; `V15-22` and `V15-23` were confirmed by the T15-14 evidence, and `V15-24` is left for T15-18. Before tagging, the latest tag was `v1.13.0` and `v1.14.0` did not exist locally or on `origin`. `bash scripts/ci-test.sh all` exited 0 on `fdd73ff`. After the C-18 confirmation, `git tag -a v1.14.0 -m "Release 1.14.0"` created the annotated tag (tag object `0ca3d71`) on `fdd73ff`; `git cat-file -t v1.14.0` printed `tag`, `git rev-parse 'v1.14.0^{commit}'` equals `git rev-parse main`, `git tag -l 'v*' --sort=-v:refname | sed -n 1,2p` printed `v1.14.0` then `v1.13.0`, and `git ls-remote --tags origin refs/tags/v1.14.0` printed nothing. `release.sh` was not run and the tag was not pushed (T15-17). The T15-15 and T15-16 checkboxes and records are made after the merge and are carried by the next Phase 15 commit or T15-18.

---

### T15-17 — Push the tag and publish the GHE release `v1.14.0`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Push the tag `v1.14.0` to `origin` and publish the GHE release `v1.14.0` from the release notes, then confirm it is not a draft.

**Expected changes:**
- Git tag `v1.14.0` (on `origin`)
- GHE release `v1.14.0` (no repository file; the status updates are made by T15-18)

**Dependencies:** T15-16 (release merged, tag created locally)

**Implementation Steps:**
1. Confirm the local tag `v1.14.0` points at the merged `main` commit and `main` equals `origin/main`.
2. Present the push target (remote `origin`, ref `v1.14.0`) through `ask_followup_question` (C-19), then run `git push origin v1.14.0`; never force-push (C-02) and never push all tags.
3. Present the release title, notes file, and command through `ask_followup_question` (C-18).
4. Run `GH_HOST=github.ibm.com gh release create v1.14.0 --title "Release v1.14.0" --notes-file release-notes/RELEASE_NOTES.md --verify-tag` (title style matches `v1.13.0`).
5. Verify the release with `GH_HOST=github.ibm.com gh release view v1.14.0` and keep the output as `V15-24` evidence for T15-18.

**Validation:**
```bash
# Confirm the remote tag
git ls-remote --tags origin refs/tags/v1.14.0
# Expected: one line with the tag hash

# V15-24: the release is published and not a draft
GH_HOST=github.ibm.com gh release view v1.14.0 --json isDraft,tagName
# Expected: tagName v1.14.0; isDraft false

# Confirm a clean tree (specs/tasks.md excluded)
git status --short -- . ':(exclude)specs/tasks.md'
# Expected: no output
```

**Gate:** The tag `v1.14.0` exists on `origin` after the C-19 gate, and the GHE release `v1.14.0` is published after the C-18 gate and is not a draft.
**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). Local tag `v1.14.0` (annotated, tag object `0ca3d71`) resolved to `fdd73ff`, the merged release commit; `main` equalled `origin/main` at `ff4e834` (one docs-only `specs/tasks.md` commit ahead of the tag) and the tag was absent on `origin`. After the C-19 confirmation, `git push origin v1.14.0` created the new tag `v1.14.0` on `origin` (no force, no other tags pushed); `git ls-remote --tags origin refs/tags/v1.14.0` printed `0ca3d71cd07da8cff5627f23b22ab7212591b28a	refs/tags/v1.14.0`. After the C-18 confirmation, `GH_HOST=github.ibm.com gh release create v1.14.0 --title "Release v1.14.0" --notes-file release-notes/RELEASE_NOTES.md --verify-tag` published https://github.ibm.com/jfls/support-troubleshooter-agent/releases/tag/v1.14.0; `gh release view v1.14.0 --json isDraft,tagName,url` printed `isDraft` false and `tagName` `v1.14.0` (`V15-24` evidence for T15-18). `git status --short -- . ':(exclude)specs/tasks.md'` printed nothing.

---

### T15-18 — Close out Phase 15 gates and status after publication

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Mark the release gates `V15-22` to `V15-24` `✅ PASS` after the tag and GHE release exist, set the Phase 15 roadmap row and status to `✅ Complete`, and merge the close-out as a doc-only PR.

**Expected changes:**
- `specs/validation.md` (modified: `V15-22` to `V15-24`, coverage summary, status)
- `specs/plan.md` (modified: roadmap row, dependency line, Phase 15 status, and the two capability rows set to complete)
- `specs/tasks.md` (modified: task checkboxes and status)

**Dependencies:** T15-17 (tag pushed, GHE release published)

**Implementation Steps:**
1. Create `feature/t15-18` from the updated `main` and run `date +%Y-%m-%d` for the gate dates (C-05).
2. Re-run or cite the evidence command of `V15-22` and `V15-23` (using the T15-14 output) and of `V15-24` (the T15-17 output), and mark each `✅ PASS (YYYY-MM-DD)` only after it passed; label each line "cited" or "re-run".
3. Run the open-gate check below and confirm no `V15-` row is open; use the bracket form `✅ PAS[S]` in every evidence command.
4. Update the `specs/plan.md` roadmap row, the Phase 15 dependency line, and the `**Status:**` line of the Phase 15 section to `✅ Complete`, and change the two "Planned (Phase 15; T15-18 flips this to Implemented at release)" capability rows to `Implemented` (locate them with `grep -n "Planned" specs/plan.md`, by text).
5. Update the status lines of `specs/validation.md` and `specs/tasks.md`, tick the checkboxes of T15-11 to T15-18, and run `git status --short` before marking the last gate.
6. Remove any dry-run file or scratch directory left by T15-32 to T15-36 and record the cleanup.
7. Commit after the C-15 gate, push after the C-19 gate, and merge through a doc-only PR (C-16, C-17); a direct push to `main` is allowed only with explicit user approval for SDD doc-only commits (C-01); never force-push (C-02).

**Validation:**
```bash
# No gate left open (grep -vc exits 1 on a count of 0)
grep -E "^\| V15-" specs/validation.md | grep -vc "✅ PAS[S]" || true
# Expected: 0

# All 24 gate rows are marked
grep -E "^\| V15-" specs/validation.md | grep -c "✅ PAS[S]"
# Expected: 24

# The Phase 15 roadmap row and section status read Complete
grep -n "^| Phase 15 |" specs/plan.md
sed -n '/^## Phase 15 — Authoring/,/^### Objectives/p' specs/plan.md | grep -c "Status:\*\* ✅ Complete"
# Expected: the row ends with ✅ Complete; 1

# No Phase 15 marker is left at Planned or In Progress
grep -c "Planned (Phase 15" specs/plan.md; grep -c "🟡 In Progress" specs/plan.md || true
# Expected: 0 and 0

# The tag and the release still resolve
git ls-remote --tags origin refs/tags/v1.14.0 && GH_HOST=github.ibm.com gh release view v1.14.0 --json isDraft,tagName
# Expected: the tag hash; tagName v1.14.0; isDraft false

# Clean tree after the close-out
git status --short -- . ':(exclude)specs/tasks.md'
# Expected: no output
```

**Gate:** All 24 Phase 15 gates in `specs/validation.md` are `✅ PASS`, the Phase 15 roadmap row and status are `✅ Complete`, and the close-out is merged through its own doc-only PR.
**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). Authored on `feature/t15-18` from `main` at `ff4e834`. `V15-22` to `V15-24` were re-run after publication and marked `✅ PASS (2026-12-08)` in `specs/validation.md` (`cat VERSION` printed `1.14.0`; `uniq -c` printed `9   version: "1.14.0"`; `validate-changelog.sh` exited 0 and printed `OK`; the `[v1.14.0]` count printed `1`; the remote tag printed `0ca3d71`; `gh release view` printed `isDraft` false, `tagName` `v1.14.0`). `grep -E "^\| V15-" specs/validation.md | grep -vc "✅ PAS[S]"` printed `0` and the `✅ PAS[S]` count printed `24`. In `specs/plan.md` the Phase 15 roadmap row, the Phase 15 dependency line, the Phase 15 `**Status:**` line, and the overview sentence now read Complete, and the two "Planned (Phase 15; T15-18 flips this to Implemented at release)" capability rows read `Implemented (Phase 15)`; `grep -c "Planned (Phase 15"` and `grep -c "🟡 In Progress"` both printed `0`. The `specs/validation.md` status, evidence section, and Gate Coverage Summary (24 of 24) were updated; the `specs/tasks.md` status line and the checkboxes of T15-11 to T15-18 are ticked in the Task Index. Cleanup: the scratch log `/tmp/ci-t15-16.log` from T15-16 was removed; no dry-run file or scratch directory remained in the repository. Commit, push, PR, and merge are performed after the C-15, C-19, C-16, and C-17 gates.

---

---

## Workstream E — Skill Reference Files Contents Alignment

<!-- Tier: 3 — depends on T15-05, T15-31 -->
### T15-19 — Align `support-atlassian-investigator` references with `## Contents`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Add the standard ## Contents block to the six reference files in support-atlassian-investigator to establish consistent structural navigation.

**Expected changes:**
- skills/core/support-atlassian-investigator/references/examples.md (modified)
- skills/core/support-atlassian-investigator/references/input-contract.md (modified)
- skills/core/support-atlassian-investigator/references/output-contract.md (modified)
- skills/core/support-atlassian-investigator/references/rovo-atlassian-contract.md (modified)
- skills/core/support-atlassian-investigator/references/subagent-guide.md (modified)
- skills/core/support-atlassian-investigator/references/workflow-selection.md (modified)

**Dependencies:** T15-05, T15-31

**Implementation Steps:**
1. Activate the "skill-creator" skill using use_skill("skill-creator") before editing any managed skill directory (rule D-08).
2. Run grep -n "^## " over the six reference files to find heading locations and lines.
3. Check for any duplicate "##" headings with grep "^## " <file> | sort | uniq -d (none exist).
4. Record the baseline count of description lines with grep -c '^ *description: ' references/subagent-guide.md (must be 1).
5. Generate the ## Contents markdown block listing resolving anchor links for every ## heading outside code fences following the GitHub slug rule (space becomes hyphen, underscores kept, em dash becomes double hyphen, backticks stripped).
6. Insert the generated ## Contents block and exactly one "---" horizontal separator after the introduction paragraphs (after the intro's own "---" where it exists) using insert_content or apply_diff only; never write_file.
7. Run the local contents_audit script over skills/core/support-atlassian-investigator/references to confirm compliant files with zero warnings.

**Validation:**
```bash
# Verify only additive changes (zero deletions) in references folder
git diff --numstat 895ca4d -- skills/core/support-atlassian-investigator/references/
# Expected: Only additions, zero deletions column

# Verify ## Contents heading is present exactly once per file and before other ## headings
grep -n "^## " skills/core/support-atlassian-investigator/references/*.md
# Expected: "## Contents" heading appears before other "##" headings and exactly once per file

# Verify every anchor resolves in the references directory using the audit command
contents_audit skills/core/support-atlassian-investigator/references
# Expected: Audit summary: files=6 non-compliant=0

# Verify subagent guide description count remains unchanged
grep -c '^ *description: ' skills/core/support-atlassian-investigator/references/subagent-guide.md
# Expected: 1

# Verify subagent opener validity and skill structures pass
bash scripts/ci-validate-openers.sh
# Expected: Exit code 0
bash scripts/validate-skill.sh skills/core/support-atlassian-investigator
# Expected: PASS: support-atlassian-investigator

# Confirm SKILL.md remains completely untouched
git diff --stat 895ca4d -- skills/core/support-atlassian-investigator/SKILL.md
# Expected: No output
```

**Gate:** Every reference file in support-atlassian-investigator/references/ carries a valid, resolving ## Contents section, the subagent guide opener check passes, and SKILL.md is untouched.

**Task record:** Added the standard `## Contents` block to all six reference files under `skills/core/support-atlassian-investigator/references/` (`examples.md`, `input-contract.md`, `output-contract.md`, `rovo-atlassian-contract.md`, `subagent-guide.md`, `workflow-selection.md`). Validation: `git diff --numstat` against `895ca4d` confirmed purely additive changes (zero deletions across all 6 files); `grep -n "^## "` confirmed `## Contents` heading is present exactly once per file and precedes all other `##` headings; `contents_audit` over `skills/core/support-atlassian-investigator/references` reported `files=6 non-compliant=0` with all anchors resolving; `subagent-guide.md` description count remained 1; `scripts/ci-validate-openers.sh` passed; `scripts/validate-skill.sh` passed; and `SKILL.md` remained completely untouched.

---

<!-- Tier: 3 — depends on T15-05, T15-31 -->
### T15-20 — Align `support-ibm-knowledge-search` references with `## Contents`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Add the standard ## Contents block to the two non-compliant reference files in support-ibm-knowledge-search to establish consistent structural navigation.

**Expected changes:**
- skills/core/support-ibm-knowledge-search/references/examples.md (modified)
- skills/core/support-ibm-knowledge-search/references/subagent-guide.md (modified)

**Dependencies:** T15-05, T15-31

**Implementation Steps:**
1. Activate the "skill-creator" skill using use_skill("skill-creator") before editing any managed skill directory (rule D-08).
2. Run grep -n "^## " over the two reference files to find heading locations.
3. Check for duplicate headings with grep "^## " <file> | sort | uniq -d (none exist outside code fences).
4. Record the baseline count of description lines in subagent-guide.md with grep -c '^ *description: ' (must be 1).
5. Generate the ## Contents markdown block listing resolving anchor links for every ## heading outside code fences following the GitHub slug rule.
6. Insert the ## Contents block and exactly one "---" horizontal separator after the introduction paragraphs (after the intro's own "---" where it exists) using insert_content or apply_diff only.
7. Run contents_audit over skills/core/support-ibm-knowledge-search/references to confirm compliant files.

**Validation:**
```bash
# Verify only additive changes (zero deletions) in references folder
git diff --numstat 895ca4d -- skills/core/support-ibm-knowledge-search/references/
# Expected: Only additions, zero deletions column for examples.md and subagent-guide.md

# Verify ## Contents heading is present exactly once per file and before other ## headings
grep -n "^## " skills/core/support-ibm-knowledge-search/references/examples.md skills/core/support-ibm-knowledge-search/references/subagent-guide.md
# Expected: "## Contents" heading appears before other "##" headings and exactly once per file

# Verify every anchor resolves in the references directory using the audit command
contents_audit skills/core/support-ibm-knowledge-search/references
# Expected: Audit summary: files=5 non-compliant=0

# Verify subagent guide description count remains unchanged
grep -c '^ *description: ' skills/core/support-ibm-knowledge-search/references/subagent-guide.md
# Expected: 1

# Verify subagent opener validity and skill structures pass
bash scripts/ci-validate-openers.sh
# Expected: Exit code 0
bash scripts/validate-skill.sh skills/core/support-ibm-knowledge-search
# Expected: PASS: support-ibm-knowledge-search

# Confirm SKILL.md remains completely untouched
git diff --stat 895ca4d -- skills/core/support-ibm-knowledge-search/SKILL.md
# Expected: No output
```

**Gate:** The examples.md and subagent-guide.md files in support-ibm-knowledge-search/references/ carry valid, resolving ## Contents sections, the subagent guide opener check passes, and SKILL.md is untouched.

**Task record:** Added the standard `## Contents` block to the two non-compliant reference files under `skills/core/support-ibm-knowledge-search/references/` (`examples.md`, `subagent-guide.md`). Validation: `git diff --numstat` against `895ca4d` confirmed purely additive changes (`examples.md` 10 additions, `subagent-guide.md` 8 additions, zero deletions); `grep -n "^## "` confirmed `## Contents` is present exactly once per file and precedes all other `##` headings; `contents_audit` over `skills/core/support-ibm-knowledge-search/references` reported `files=5 non-compliant=0`; `subagent-guide.md` description count remained 1; `scripts/ci-validate-openers.sh` passed; `scripts/validate-skill.sh` passed (`PASS: support-ibm-knowledge-search`); and `SKILL.md` remained completely untouched.

---

<!-- Tier: 3 — depends on T15-05, T15-31 -->
### T15-21 — Align `support-internal-sf-ps-writer` references with `## Contents`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Add the standard ## Contents block with a new horizontal separator to the single non-compliant reference file in support-internal-sf-ps-writer to establish consistent structural navigation.

**Expected changes:**
- skills/core/support-internal-sf-ps-writer/references/subagent-guide.md (modified)

**Dependencies:** T15-05, T15-31

**Implementation Steps:**
1. Activate the "skill-creator" skill using use_skill("skill-creator") before editing any managed skill directory (rule D-08).
2. Run grep -n "^## " over references/subagent-guide.md to find heading locations (first is at line 6).
3. Check for duplicate headings with grep "^## " <file> | sort | uniq -d (none exist).
4. Record the baseline count of description lines with grep -c '^ *description: ' references/subagent-guide.md (must be 1).
5. Generate the ## Contents markdown block listing resolving anchor links for every ## heading outside code fences following the GitHub slug rule.
6. Insert the ## Contents block followed by its own "---" horizontal rule immediately before the first ## heading (line 6), as this file has no intro "---", using insert_content or apply_diff only.
7. Run contents_audit over skills/core/support-internal-sf-ps-writer/references to confirm compliant files.

**Validation:**
```bash
# Verify only additive changes (zero deletions) in references folder
git diff --numstat 895ca4d -- skills/core/support-internal-sf-ps-writer/references/subagent-guide.md
# Expected: Only additions, zero deletions column

# Verify ## Contents heading is present exactly once and is before other ## headings
grep -n "^## " skills/core/support-internal-sf-ps-writer/references/subagent-guide.md
# Expected: "## Contents" heading appears before other "##" headings and exactly once

# Verify every anchor resolves in the references directory using the audit command
contents_audit skills/core/support-internal-sf-ps-writer/references
# Expected: Audit summary: files=7 non-compliant=0

# Verify subagent guide description count remains unchanged
grep -c '^ *description: ' skills/core/support-internal-sf-ps-writer/references/subagent-guide.md
# Expected: 1

# Verify subagent opener validity and skill structures pass
bash scripts/ci-validate-openers.sh
# Expected: Exit code 0
bash scripts/validate-skill.sh skills/core/support-internal-sf-ps-writer
# Expected: PASS: support-internal-sf-ps-writer

# Confirm SKILL.md remains completely untouched
git diff --stat 895ca4d -- skills/core/support-internal-sf-ps-writer/SKILL.md
# Expected: No output
```

**Gate:** The subagent-guide.md file in support-internal-sf-ps-writer/references/ carries a valid, resolving ## Contents section with exactly one horizontal separator, the opener check passes, and SKILL.md is untouched.

**Task record:** Added the standard `## Contents` block, followed by its own `---` separator, to `skills/core/support-internal-sf-ps-writer/references/subagent-guide.md` immediately before the first `##` heading (the file has no intro `---`). Validation: `git diff --numstat` against `895ca4d` confirmed a purely additive change (8 additions, zero deletions); `grep -n "^## "` confirmed `## Contents` is present exactly once (line 6) and precedes all other `##` headings; `contents_audit` over `skills/core/support-internal-sf-ps-writer/references` reported `files=7 non-compliant=0`; `subagent-guide.md` description count remained 1; `scripts/ci-validate-openers.sh` passed; `scripts/validate-skill.sh` passed (`PASS: support-internal-sf-ps-writer`); and `SKILL.md` remained completely untouched.

---

<!-- Tier: 3 — depends on T15-05, T15-31 -->
### T15-22 — Align `support-local-codebase-search` references with `## Contents`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Add the standard ## Contents block to the six reference files in support-local-codebase-search to establish consistent structural navigation.

**Expected changes:**
- skills/core/support-local-codebase-search/references/evidence-boundaries.md (modified)
- skills/core/support-local-codebase-search/references/examples.md (modified)
- skills/core/support-local-codebase-search/references/input-contract.md (modified)
- skills/core/support-local-codebase-search/references/output-contract.md (modified)
- skills/core/support-local-codebase-search/references/search-strategy.md (modified)
- skills/core/support-local-codebase-search/references/subagent-guide.md (modified)

**Dependencies:** T15-05, T15-31

**Implementation Steps:**
1. Activate the "skill-creator" skill using use_skill("skill-creator") before editing any managed skill directory (rule D-08).
2. Run grep -n "^## " over the six reference files to find heading locations, paying attention to fenced "## " lines (which must be skipped).
3. Check for duplicate headings with grep "^## " <file> | sort | uniq -d (none exist outside code fences).
4. Record baseline count of description lines with grep -c '^ *description: ' references/subagent-guide.md (must be 1).
5. Generate ## Contents block listing resolving anchor links for every ## heading outside code fences following the GitHub slug rule.
6. Insert the ## Contents block and exactly one "---" horizontal separator after the introduction paragraphs (after the intro's own "---" where it exists) using insert_content or apply_diff only.
7. Run contents_audit over skills/core/support-local-codebase-search/references to confirm compliant files.

**Validation:**
```bash
# Verify only additive changes (zero deletions) in references folder
git diff --numstat 895ca4d -- skills/core/support-local-codebase-search/references/
# Expected: Only additions, zero deletions column

# Verify ## Contents heading is present exactly once per file and before other ## headings
grep -n "^## " skills/core/support-local-codebase-search/references/*.md
# Expected: "## Contents" heading appears before other "##" headings and exactly once per file

# Verify every anchor resolves in the references directory using the audit command
contents_audit skills/core/support-local-codebase-search/references
# Expected: Audit summary: files=6 non-compliant=0

# Verify subagent guide description count remains unchanged
grep -c '^ *description: ' skills/core/support-local-codebase-search/references/subagent-guide.md
# Expected: 1

# Verify subagent opener validity and skill structures pass
bash scripts/ci-validate-openers.sh
# Expected: Exit code 0
bash scripts/validate-skill.sh skills/core/support-local-codebase-search
# Expected: PASS: support-local-codebase-search

# Confirm SKILL.md remains completely untouched
git diff --stat 895ca4d -- skills/core/support-local-codebase-search/SKILL.md
# Expected: No output
```

**Gate:** Every reference file in support-local-codebase-search/references/ carries a valid, resolving ## Contents section, the subagent guide opener check passes, and SKILL.md is untouched.

**Task record:** Added the standard `## Contents` block, followed by its own `---` separator, to all six files in `skills/core/support-local-codebase-search/references/` (`evidence-boundaries.md`, `examples.md`, `input-contract.md`, `output-contract.md`, `search-strategy.md`, `subagent-guide.md`), inserted immediately after each file's intro `---` and before the first `##` heading. Fenced `## ` lines were skipped (`examples.md`, `output-contract.md`, `evidence-boundaries.md`). Validation: `git diff --numstat` against `895ca4d` confirmed a purely additive change (10, 10, 12, 11, 11 and 8 additions; zero deletions); `grep -n "^## "` confirmed `## Contents` is present exactly once per file and precedes all other `##` headings; `contents_audit` over `skills/core/support-local-codebase-search/references` reported `files=6 non-compliant=0`; the `subagent-guide.md` description count remained 1; `scripts/ci-validate-openers.sh` passed; `scripts/validate-skill.sh` passed (`PASS: support-local-codebase-search`); and `SKILL.md` remained completely untouched.

---

<!-- Tier: 3 — depends on T15-05, T15-31 -->
### T15-23 — Align `support-public-sf-response-writer` references with `## Contents`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Add the standard ## Contents block to the six reference files in support-public-sf-response-writer to establish consistent structural navigation.

**Expected changes:**
- skills/core/support-public-sf-response-writer/references/evidence-classification.md (modified)
- skills/core/support-public-sf-response-writer/references/examples.md (modified)
- skills/core/support-public-sf-response-writer/references/formatting-and-limits.md (modified)
- skills/core/support-public-sf-response-writer/references/input-contract.md (modified)
- skills/core/support-public-sf-response-writer/references/output-contract.md (modified)
- skills/core/support-public-sf-response-writer/references/subagent-guide.md (modified)

**Dependencies:** T15-05, T15-31

**Implementation Steps:**
1. Activate the "skill-creator" skill using use_skill("skill-creator") before editing any managed skill directory (rule D-08).
2. Run grep -n "^## " over the six reference files to find heading locations.
3. Check for duplicate headings with grep "^## " <file> | sort | uniq -d (none exist).
4. Record baseline count of description lines with grep -c '^ *description: ' references/subagent-guide.md (must be 1).
5. Generate ## Contents block listing resolving anchor links for every ## heading outside code fences following the GitHub slug rule.
6. Insert the ## Contents block and exactly one "---" horizontal separator after the introduction paragraphs (after the intro's own "---" where it exists) using insert_content or apply_diff only.
7. Run contents_audit over skills/core/support-public-sf-response-writer/references to confirm compliant files.

**Validation:**
```bash
# Verify only additive changes (zero deletions) in references folder
git diff --numstat 895ca4d -- skills/core/support-public-sf-response-writer/references/
# Expected: Only additions, zero deletions column

# Verify ## Contents heading is present exactly once per file and before other ## headings
grep -n "^## " skills/core/support-public-sf-response-writer/references/*.md
# Expected: "## Contents" heading appears before other "##" headings and exactly once per file

# Verify every anchor resolves in the references directory using the audit command
contents_audit skills/core/support-public-sf-response-writer/references
# Expected: Audit summary: files=7 non-compliant=0

# Verify subagent guide description count remains unchanged
grep -c '^ *description: ' skills/core/support-public-sf-response-writer/references/subagent-guide.md
# Expected: 1

# Verify subagent opener validity and skill structures pass
bash scripts/ci-validate-openers.sh
# Expected: Exit code 0
bash scripts/validate-skill.sh skills/core/support-public-sf-response-writer
# Expected: PASS: support-public-sf-response-writer

# Confirm SKILL.md remains completely untouched
git diff --stat 895ca4d -- skills/core/support-public-sf-response-writer/SKILL.md
# Expected: No output
```

**Gate:** Every reference file in support-public-sf-response-writer/references/ carries a valid, resolving ## Contents section, the subagent guide opener check passes, and SKILL.md is untouched.

**Task record:** Added the standard `## Contents` block, followed by its own `---` separator, to six of the seven files in `skills/core/support-public-sf-response-writer/references/` (`evidence-classification.md`, `examples.md`, `formatting-and-limits.md`, `input-contract.md`, `output-contract.md`, `subagent-guide.md`), inserted immediately after each file's intro `---` and before the first `##` heading. `file-output.md` already carried a compliant block and was left unchanged, which is why the audit counts seven files. No `## ` line sits inside a code fence in the six edited files. Validation: `git diff --numstat` against `895ca4d` confirmed a purely additive change (11, 11, 9, 12, 12 and 8 additions; zero deletions); `grep -n "^## "` confirmed `## Contents` is present exactly once per file and precedes all other `##` headings; `contents_audit` over `skills/core/support-public-sf-response-writer/references` reported `files=7 non-compliant=0`; the `subagent-guide.md` description count remained 1; `scripts/ci-validate-openers.sh` passed; `scripts/validate-skill.sh` passed (`PASS: support-public-sf-response-writer`); and `SKILL.md` remained completely untouched.

---

<!-- Tier: 3 — depends on T15-05, T15-31 -->
### T15-24 — Align `support-research-unifier` references with `## Contents` and fix the anchor

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Add the standard ## Contents block to troubleshooting.md and correct the unresolved anchor link in examples.md in support-research-unifier to align reference files and fix known link deviations.

**Expected changes:**
- skills/core/support-research-unifier/references/troubleshooting.md (modified)
- skills/core/support-research-unifier/references/examples.md (modified)

**Dependencies:** T15-05, T15-31

**Implementation Steps:**
1. Activate the "skill-creator" skill using use_skill("skill-creator") before editing any managed skill directory (rule D-08).
2. Run grep -n "^## " over troubleshooting.md to find heading locations (first heading at line 8).
3. Confirm that examples.md contains "hand-off-digest-1" on line 26 with grep.
4. Generate the ## Contents markdown block for troubleshooting.md listing resolving anchor links for every ## heading outside code fences following the GitHub slug rule.
5. Insert the generated ## Contents block and exactly one "---" separator after the troubleshooting.md introductory paragraph (after the intro's own "---" at line 6) using insert_content or apply_diff only.
6. Apply exactly a one-line modification to examples.md on line 26 using apply_diff only, replacing "[Hand-Off Digest](#hand-off-digest-1)" with "[Hand-Off Digest](#hand-off-digest)" (strictly 1 line deleted and 1 line added; DEC-15-03 exception).
7. Run contents_audit over skills/core/support-research-unifier/references to confirm compliant files with zero non-compliant entries (examples.md now passes).

**Validation:**
```bash
# Verify additive edits in troubleshooting.md (zero deletions)
git diff --numstat 895ca4d -- skills/core/support-research-unifier/references/troubleshooting.md
# Expected: Only additions, zero deletions column

# Verify exactly 1 deleted and 1 added line in examples.md (the DEC-15-03 fix)
git diff --numstat 895ca4d -- skills/core/support-research-unifier/references/examples.md
# Expected: "1	1" output (1 line added, 1 line deleted)

# Verify the examples.md link was correctly updated and is the only change
git diff -- skills/core/support-research-unifier/references/examples.md
# Expected: -   - [Hand-Off Digest](#hand-off-digest-1)
# Expected: +   - [Hand-Off Digest](#hand-off-digest)

# Verify ## Contents heading is present exactly once in troubleshooting.md
grep -n "^## " skills/core/support-research-unifier/references/troubleshooting.md
# Expected: "## Contents" heading appears before other "##" headings and exactly once

# Verify every anchor resolves in the references directory using the audit command
contents_audit skills/core/support-research-unifier/references
# Expected: Audit summary: files=10 non-compliant=0

# Verify SKILL.md remains completely untouched
git diff --stat 895ca4d -- skills/core/support-research-unifier/SKILL.md
# Expected: No output

# Verify the skill passes validate-skill.sh (confirming the baseline WARN is unchanged)
bash scripts/validate-skill.sh skills/core/support-research-unifier
# Expected: PASS: support-research-unifier
```

**Gate:** The troubleshooting.md file in support-research-unifier/references/ carries a valid, resolving ## Contents section, the examples.md unresolved anchor fix is successfully applied with exactly one deleted and one added line, and SKILL.md is untouched.

**Task record:** Added the standard `## Contents` block, followed by its own `---` separator, to `skills/core/support-research-unifier/references/troubleshooting.md`, inserted immediately after the intro's `---` (line 6) and before the first `##` heading (`## Failure Mode 1 — Upstream Report Format Drift`). Applied the one-line DEC-15-03 anchor fix to line 26 of `skills/core/support-research-unifier/references/examples.md`, replacing `[Hand-Off Digest](#hand-off-digest-1)` with `[Hand-Off Digest](#hand-off-digest)`. Validation: `git diff --numstat` against `895ca4d` confirmed purely additive change in `troubleshooting.md` (11 additions, 0 deletions) and strictly 1 addition and 1 deletion in `examples.md`; `grep -n "^## "` confirmed `## Contents` appears exactly once and precedes all other `##` headings in `troubleshooting.md`; `contents_audit` over `skills/core/support-research-unifier/references` reported `files=9 non-compliant=0`; `scripts/validate-skill.sh skills/core/support-research-unifier` passed with baseline warning unchanged (`PASS: support-research-unifier`); and `SKILL.md` remained completely untouched.

---

<!-- Tier: 3 — depends on T15-05, T15-31 -->
### T15-25 — Align `support-technote-writer` references with `## Contents`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Add the standard ## Contents block to the six reference files in support-technote-writer, establishing a separate separator for files lacking an intro horizontal rule, to enable consistent navigation.

**Expected changes:**
- skills/core/support-technote-writer/references/article-types-and-templates.md (modified)
- skills/core/support-technote-writer/references/evidence-and-reproducibility.md (modified)
- skills/core/support-technote-writer/references/examples.md (modified)
- skills/core/support-technote-writer/references/input-contract.md (modified)
- skills/core/support-technote-writer/references/output-contract.md (modified)
- skills/core/support-technote-writer/references/subagent-guide.md (modified)

**Dependencies:** T15-05, T15-31

**Implementation Steps:**
1. Activate the "skill-creator" skill using use_skill("skill-creator") before editing any managed skill directory (rule D-08).
2. Run grep -n "^## " over the six reference files to find heading locations.
3. Verify that five of the six files have no introductory "---" horizontal rule (article-types-and-templates, evidence-and-reproducibility, examples, input-contract, and output-contract).
4. Record baseline count of description lines with grep -c '^ *description: ' references/subagent-guide.md (must be 1).
5. Generate ## Contents block listing resolving anchor links for every ## heading outside code fences following the GitHub slug rule.
6. Insert ## Contents block plus its own "---" horizontal separator immediately before the first ## heading for the five files lacking an intro "---" using insert_content or apply_diff only.
7. Insert ## Contents block and exactly one "---" separator after the intro "---" at line 6 for subagent-guide.md.
8. Run contents_audit over skills/core/support-technote-writer/references to confirm compliant files.

**Validation:**
```bash
# Verify only additive changes (zero deletions) in references folder
git diff --numstat 895ca4d -- skills/core/support-technote-writer/references/
# Expected: Only additions, zero deletions column

# Verify ## Contents heading is present exactly once per file and before other ## headings
grep -n "^## " skills/core/support-technote-writer/references/*.md
# Expected: "## Contents" heading appears before other "##" headings and exactly once per file

# Verify every anchor resolves in the references directory using the audit command
contents_audit skills/core/support-technote-writer/references
# Expected: Audit summary: files=7 non-compliant=0

# Verify subagent guide description count remains unchanged
grep -c '^ *description: ' skills/core/support-technote-writer/references/subagent-guide.md
# Expected: 1

# Verify subagent opener validity and skill structures pass
bash scripts/ci-validate-openers.sh
# Expected: Exit code 0
bash scripts/validate-skill.sh skills/core/support-technote-writer
# Expected: PASS: support-technote-writer

# Confirm SKILL.md remains completely untouched
git diff --stat 895ca4d -- skills/core/support-technote-writer/SKILL.md
# Expected: No output
```

**Gate:** Every reference file in support-technote-writer/references/ carries a valid, resolving ## Contents section (with its own separator where no intro rule existed), the subagent guide opener check passes, and SKILL.md is untouched.

**Task record:** Added the standard `## Contents` block, followed by its own `---` separator, to the six reference files under `skills/core/support-technote-writer/references/` (`article-types-and-templates.md`, `evidence-and-reproducibility.md`, `examples.md`, `input-contract.md`, `output-contract.md`, and `subagent-guide.md`), inserting the block immediately before the first `##` heading (for the five files lacking an intro horizontal rule) and immediately after the intro `---` separator (for `subagent-guide.md` at line 6). Validation: `git diff --numstat` against `895ca4d` confirmed purely additive changes (63 additions, 0 deletions total across the six reference files); `grep -n "^## "` confirmed `## Contents` appears exactly once and precedes all other `##` headings in each file; `contents_audit` over the references reported `files=7 non-compliant=0` with all anchors resolving; `grep -c '^ *description: '` confirmed the subagent guide description count remains 1; `bash scripts/ci-validate-openers.sh` and `bash scripts/validate-skill.sh` passed; and `SKILL.md` remained completely untouched.

---

<!-- Tier: 3 — depends on T15-05, T15-31 -->
### T15-26 — Align `support-web-knowledge-search` references with `## Contents`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Add the standard ## Contents block to the two non-compliant reference files in support-web-knowledge-search to establish consistent structural navigation.

**Expected changes:**
- skills/core/support-web-knowledge-search/references/examples.md (modified)
- skills/core/support-web-knowledge-search/references/subagent-guide.md (modified)

**Dependencies:** T15-05, T15-31

**Implementation Steps:**
1. Activate the "skill-creator" skill using use_skill("skill-creator") before editing any managed skill directory (rule D-08).
2. Run grep -n "^## " over the two reference files to find heading locations.
3. Check for duplicate headings with grep "^## " <file> | sort | uniq -d (none exist).
4. Record baseline count of description lines in subagent-guide.md with grep -c '^ *description: ' references/subagent-guide.md (must be 1).
5. Generate ## Contents block listing resolving anchor links for every ## heading outside code fences following the GitHub slug rule.
6. Insert the ## Contents block and exactly one "---" horizontal separator after the introduction paragraphs (after the intro's own "---" where it exists) using insert_content or apply_diff only.
7. Run contents_audit over skills/core/support-web-knowledge-search/references to confirm compliant files.

**Validation:**
```bash
# Verify only additive changes (zero deletions) in references folder
git diff --numstat 895ca4d -- skills/core/support-web-knowledge-search/references/
# Expected: Only additions, zero deletions column for examples.md and subagent-guide.md

# Verify ## Contents heading is present exactly once per file and before other ## headings
grep -n "^## " skills/core/support-web-knowledge-search/references/examples.md skills/core/support-web-knowledge-search/references/subagent-guide.md
# Expected: "## Contents" heading appears before other "##" headings and exactly once per file

# Verify every anchor resolves in the references directory using the audit command
contents_audit skills/core/support-web-knowledge-search/references
# Expected: Audit summary: files=6 non-compliant=0

# Verify subagent guide description count remains unchanged
grep -c '^ *description: ' skills/core/support-web-knowledge-search/references/subagent-guide.md
# Expected: 1

# Verify subagent opener validity and skill structures pass
bash scripts/ci-validate-openers.sh
# Expected: Exit code 0
bash scripts/validate-skill.sh skills/core/support-web-knowledge-search
# Expected: PASS: support-web-knowledge-search

# Confirm SKILL.md remains completely untouched
git diff --stat 895ca4d -- skills/core/support-web-knowledge-search/SKILL.md
# Expected: No output
```

**Gate:** The examples.md and subagent-guide.md files in support-web-knowledge-search/references/ carry valid, resolving ## Contents sections, the subagent guide opener check passes, and SKILL.md is untouched.

---

<!-- Tier: 3 — depends on T15-05, T15-31 -->
### T15-27 — Align `qradar-thread-dump-investigator` references with `## Contents`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Add the standard ## Contents block to the single non-compliant reference file in qradar-thread-dump-investigator to establish consistent structural navigation.

**Expected changes:**
- skills/specialized/qradar-thread-dump-investigator/references/subagent-guide.md (modified)

**Dependencies:** T15-05, T15-31

**Implementation Steps:**
1. Activate the "skill-creator" skill using use_skill("skill-creator") before editing any managed skill directory (rule D-08).
2. Run grep -n "^## " over references/subagent-guide.md to find heading locations (first is at line 8).
3. Check for duplicate headings with grep "^## " <file> | sort | uniq -d (none exist).
4. Record baseline count of description lines with grep -c '^ *description: ' references/subagent-guide.md (must be 1).
5. Generate ## Contents block listing resolving anchor links for every ## heading outside code fences following the GitHub slug rule.
6. Insert ## Contents block and exactly one "---" horizontal separator after the intro "---" at line 6 using insert_content or apply_diff only.
7. Run contents_audit over skills/specialized/qradar-thread-dump-investigator/references to confirm compliant files.

**Validation:**
```bash
# Verify only additive changes (zero deletions) in references folder
git diff --numstat 895ca4d -- skills/specialized/qradar-thread-dump-investigator/references/subagent-guide.md
# Expected: Only additions, zero deletions column

# Verify ## Contents heading is present exactly once and is before other ## headings
grep -n "^## " skills/specialized/qradar-thread-dump-investigator/references/subagent-guide.md
# Expected: "## Contents" heading appears before other "##" headings and exactly once

# Verify every anchor resolves in the references directory using the audit command
contents_audit skills/specialized/qradar-thread-dump-investigator/references
# Expected: Audit summary: files=1 non-compliant=0

# Verify subagent guide description count remains unchanged
grep -c '^ *description: ' skills/specialized/qradar-thread-dump-investigator/references/subagent-guide.md
# Expected: 1

# Verify subagent opener validity and skill structures pass
bash scripts/ci-validate-openers.sh
# Expected: Exit code 0
bash scripts/validate-skill.sh skills/specialized/qradar-thread-dump-investigator
# Expected: PASS: qradar-thread-dump-investigator

# Confirm SKILL.md remains completely untouched
git diff --stat 895ca4d -- skills/specialized/qradar-thread-dump-investigator/SKILL.md
# Expected: No output
```

**Gate:** The subagent-guide.md file in qradar-thread-dump-investigator/references/ carries a valid, resolving ## Contents section, the opener check passes, and SKILL.md is untouched.
**Task record:** Added the standard `## Contents` block, followed by its own `---` separator, to `skills/specialized/qradar-thread-dump-investigator/references/subagent-guide.md`, inserted immediately after the intro `---` (line 6) and before the first `##` heading (`## Persona inventory`). Entries: Persona inventory, Required opener format, and `` `qradar-thread-dump-analyst` ``. The file has no duplicate `##` headings and no `## ` line inside a code fence. Validation: `git diff --numstat` against `895ca4d` confirmed a purely additive change (8 additions, 0 deletions); `grep -n "^## "` confirmed `## Contents` appears exactly once (line 8) and precedes all other `##` headings; `contents_audit` over `skills/specialized/qradar-thread-dump-investigator/references` reported `files=1 non-compliant=0`; the `description:` count remained 1; `scripts/ci-validate-openers.sh` passed; `scripts/validate-skill.sh` passed (`PASS: qradar-thread-dump-investigator`); and `SKILL.md` remained completely untouched.

---

<!-- Tier: 4 — depends on T15-19, T15-20, T15-21, T15-22, T15-23, T15-24, T15-25, T15-26, T15-27 -->
### T15-28 — Cross-verify the reference-file alignment across `skills/`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Perform cross-verification across all nine live skills to ensure 100% compliance with the Contents standard, valid subagent guide openers, and zero regression of SKILL.md files.

**Expected changes:**
- None

**Dependencies:** T15-19, T15-20, T15-21, T15-22, T15-23, T15-24, T15-25, T15-26, T15-27

**Implementation Steps:**
1. Load the contents_audit shell function definition in the terminal environment.
2. Run contents_audit skills/*/*/references and verify the output is exactly "Audit summary: files=54 non-compliant=0".
3. Run bash scripts/ci-validate-openers.sh and ensure it exits with code 0, verifying that all subagent openers are preserved.
4. Iterate over all nine skill directories and run bash scripts/validate-skill.sh on each, ensuring they all exit 0.
5. Verify that no SKILL.md line counts or bodies have been modified in the workspace by running git diff --stat 895ca4d -- 'skills/*/*/SKILL.md' (must print nothing).
6. Confirm that all edits were strictly additive (except the unifier examples.md DEC-15-03 fix) and record the final verification evidence.

**Validation:**
```bash
# Run the complete skills reference files audit
contents_audit skills/*/*/references
# Expected: Audit summary: files=54 non-compliant=0

# Run the subagent guide opener validation check
bash scripts/ci-validate-openers.sh
# Expected: Exit code 0

# Run validate-skill.sh on all nine skill directories
for d in skills/core/* skills/specialized/*; do [ -d "$d" ] && bash scripts/validate-skill.sh "$d"; done | grep -c "PASS:"
# Expected: 9

# Confirm SKILL.md files remain completely untouched
git diff --stat 895ca4d -- 'skills/*/*/SKILL.md'
# Expected: No output
```

**Gate:** The complete reference audit reports 54 files with zero non-compliant entries, all validation scripts pass for the nine skills, and SKILL.md is untouched.
**Task record:** Verification-only task; no skill, persona, template, or script file was changed. `contents_audit skills/*/*/references` (function loaded from `specs/plan.md`) printed `Audit summary: files=54 non-compliant=0` (exit 0). `bash scripts/ci-validate-openers.sh` exited 0 (`All subagent-guide.md files pass opener validation.`). `validate-skill.sh` over `skills/core/*` and `skills/specialized/*` produced 9 `PASS:` lines. `git diff --stat 895ca4d -- 'skills/*/*/SKILL.md'` printed nothing. `git diff --numstat 895ca4d -- skills/` listed 32 files, all under `references/`, with exactly one line deleted, in `skills/core/support-research-unifier/references/examples.md` (the DEC-15-03 anchor fix); every other change is additive.

---

## Workstream F — Skill Template Updates

### T15-29 — Update the four SKILL templates with conditional mandatory subagent rules

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Update the four SKILL authoring templates and their `.doc.md` documentation guides in `templates/skills/` to establish mandatory subagent delegation when `uses_subagents: true` while retaining `uses_subagents: false` as the frontmatter default.

**Expected changes:**
- `templates/skills/SKILL.md` (modified)
- `templates/skills/SKILL.md.doc.md` (modified)
- `templates/skills/SKILL.core.md` (modified)
- `templates/skills/SKILL.core.md.doc.md` (modified)
- `templates/skills/SKILL.specialized.md` (modified)
- `templates/skills/SKILL.specialized.md.doc.md` (modified)
- `templates/skills/SKILL.minimal.md` (modified)
- `templates/skills/SKILL.minimal.md.doc.md` (modified)

**Dependencies:** T15-05

**Implementation Steps:**
1. Note that `templates/skills/` is not a managed skill directory under `specs/constitution.md` §7.5 (which governs `skills/core/` and `skills/specialized/`), so `use_skill("skill-creator")` is not required for template editing.
2. Confirm that all four templates retain `uses_subagents: false` as their YAML frontmatter default per `DEC-15-05`.
3. Update `templates/skills/SKILL.md`, `templates/skills/SKILL.core.md`, and `templates/skills/SKILL.specialized.md` additively per `DEC-15-06` (form a) by inserting two pre-written conditional comment blocks: (a) after the Mandatory Rules table, a comment holding the bold row placeholder and the instruction that the author MUST add this row when `uses_subagents: true`; (b) before `## Companion Skills`, a comment holding the full `## Subagent Delegation` section (`spawn_subagent` call pattern and failure-fallback paragraph in full) with the instruction that the author MUST add this section when `uses_subagents: true`.
4. Preserve and strengthen the conditional section comment, the `### Subagent Usage Patterns` heading, and the `N/A — this skill runs entirely in the main context.` line for the `uses_subagents: false` case; ensure the author hint comment contains no unescaped `spawn_subagent` literal that could trigger a check 9 warning if left behind.
5. Update `templates/skills/SKILL.minimal.md` without pre-written rows or sections, adding a one-line comment in the Mandatory Rules area and rewording the tail comment to state that a skill with delegatable work must switch to a template variant that carries the subagent delegation section, ensuring neither comment contains the literal `spawn_subagent`.
6. Update `templates/skills/SKILL.md.doc.md`, `SKILL.core.md.doc.md`, `SKILL.specialized.md.doc.md`, and `SKILL.minimal.md.doc.md` to reflect the conditional-mandatory rule, the two pre-written comment blocks, and the minimal-variant rule.
7. Re-measure the line counts of all four templates to ensure they remain well under the 500-line ceiling (§1.3).
8. If this PR merges before T15-31, ship the interim documentation update T15-02 as its closing step; if T15-31 merged first, re-check `docs/ARCHITECTURE.md` and `templates/skills/README.md` before merging.

**Validation:**
```bash
# Check frontmatter defaults across all 4 templates
grep -n "^  uses_subagents: false" templates/skills/SKILL*.md
# Expected: exactly 4 matches (1 per template variant)

# Check mandatory delegation wording in templates
grep -rn "Subagent Delegation" templates/skills/
grep -rn "MUST ALWAYS OFFLOAD AND DELEGATE" templates/skills/

# Check line counts remain under 500 lines
wc -l templates/skills/SKILL*.md
# Expected: all files strictly under 500 lines

# Check minimal template contains no spawn_subagent literal
grep -c "spawn_subagent" templates/skills/SKILL.minimal.md
# Expected: 0
```

**Gate:** All four SKILL templates retain `uses_subagents: false` as frontmatter default, the base, core, and specialized templates carry the two conditional blocks with mandatory delegation wording, `SKILL.minimal.md` contains no literal `spawn_subagent`, and all files remain under 500 lines.

**Task record:** Changed the four SKILL templates and their four `.doc.md` guides in `templates/skills/`. `SKILL.md`, `SKILL.core.md`, and `SKILL.specialized.md` each gain two pre-written conditional comment blocks (the bold Mandatory Rules row after the table; the full `## Subagent Delegation` section before the companion skills heading), with MUST wording for `uses_subagents: true` and delete-entirely wording for `false`. The `CONDITIONAL SECTION` comment is strengthened, and the author-hint comment under `### Subagent Usage Patterns` no longer carries the literal `spawn_subagent`. `SKILL.minimal.md` gets a one-line Mandatory Rules comment and a reworded tail comment (switch variant), with no `spawn_subagent` literal. The four `.doc.md` files describe the conditional-mandatory rule, the two blocks, and the minimal-variant rule. Sizes: `SKILL.md` 258 (baseline 212), `SKILL.core.md` 231 (185), `SKILL.specialized.md` 241 (195), `SKILL.minimal.md` 79 (77); all under 500. Validation: 4 frontmatter `uses_subagents: false` matches; `spawn_subagent` count in `SKILL.minimal.md` is 0; a simulated `false` unwrap (both blocks deleted) leaves 0 `spawn_subagent` literals in the three pre-written variants. `docs/ARCHITECTURE.md` and `templates/skills/README.md` re-checked after T15-02 and need no edit. No change under `skills/`, `agent_personas/`, or `scripts/`.

---

### T15-30 — Update the template guidance and quality checklists

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Update `templates/skills/README.md`, `templates/skills/skill-quality-checklist.md`, and its `.doc.md` companion file to enforce mandatory subagent delegation rules, reference `## Contents` checks, and the updated 47-item quality checklist count.

**Expected changes:**
- `templates/skills/README.md` (modified)
- `templates/skills/skill-quality-checklist.md` (modified)
- `templates/skills/skill-quality-checklist.md.doc.md` (modified)

**Dependencies:** T15-05

**Implementation Steps:**
1. Note that `templates/skills/` is not a managed skill directory under `specs/constitution.md` §7.5, so `skill-creator` is not required for template guidance updates.
2. Update `templates/skills/README.md` line 37 (minimal-tier cell for `references/subagent-guide.md`) to read `"Required if uses_subagents: true (switch to a variant that carries the delegation section)"`, and add the standard `## Contents` rule sentence per `DEC-15-07` to the reference-file table while preserving the legend definitions.
3. Add a check to Section 4 (Mandatory Rules Table) of `templates/skills/skill-quality-checklist.md` requiring that a `uses_subagents: true` skill carries the bold mandatory delegation row.
4. Add two checks to Section 5 (Subagent Usage Patterns) of `templates/skills/skill-quality-checklist.md` requiring the `## Subagent Delegation` section and the mandatory offload instruction when `uses_subagents: true`.
5. Add a checkbox to Section 8 (Reference Files) of `templates/skills/skill-quality-checklist.md` requiring every reference file to contain a valid `## Contents` section.
6. Verify the updated checklist item count (43 baseline + 1 in §4 + 2 in §5 + 1 in §8 = 47 items) using `grep -c '^- \[ \]'` and mirror the count and section changes in `templates/skills/skill-quality-checklist.md.doc.md`.
7. Run repository-wide searches (`Optional`, `if uses_subagents`, `Required if`, `do it inline`) and `grep -n -i "uses_subagents" templates/skills/*.doc.md` to ensure all hits are recorded with explicit change or keep decisions, and verify that `templates/skills/install-test-report.md.template` and `.doc.md` remain unchanged.

**Validation:**
```bash
# Check updated item count in quality checklist
grep -c '^- \[ \]' templates/skills/skill-quality-checklist.md
# Expected: 47

# Check that checklist item count is mirrored in its doc guide
grep -n "47" templates/skills/skill-quality-checklist.md.doc.md

# Check README.md minimal-tier cell and Contents rule
grep -n "Required if \`uses_subagents: true\`" templates/skills/README.md
grep -n "## Contents" templates/skills/README.md

# Confirm install-test-report files are untouched
git status --short templates/skills/install-test-report.md.template*
# Expected: empty output
```

**Gate:** The skill quality checklist contains explicit checks for mandatory subagent delegation and reference `## Contents` with an item count of 47 mirrored in its doc guide, and `README.md` reflects the Phase 15 template standards.

---

### T15-31 — Update the reference templates with `## Contents`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Update the reference templates in `templates/skills/references/` with standardized `## Contents` navigation sections, reword `subagent-guide.md` to establish mandatory delegation, and update all companion `.doc.md` files.

**Expected changes:**
- `templates/skills/references/companion-skills.md` (modified)
- `templates/skills/references/companion-skills.md.doc.md` (modified)
- `templates/skills/references/cross-skill-map.md` (modified)
- `templates/skills/references/cross-skill-map.md.doc.md` (modified)
- `templates/skills/references/file-output.md.doc.md` (modified)
- `templates/skills/references/subagent-guide.md` (modified)
- `templates/skills/references/subagent-guide.md.doc.md` (modified)
- `templates/skills/references/troubleshooting.md` (modified)
- `templates/skills/references/troubleshooting.md.doc.md` (modified)

**Dependencies:** T15-05

**Implementation Steps:**
1. Note that `templates/skills/` is not a managed skill directory under `specs/constitution.md` §7.5, so `skill-creator` is not required for reference template authoring.
2. Insert a standard `## Contents` section and trailing `---` into `companion-skills.md`, `cross-skill-map.md`, `subagent-guide.md`, and `troubleshooting.md` following `DEC-15-07` (placed after document header/intro and before the first operational `##` section).
3. Reword the three "When to Spawn" passages in `templates/skills/references/subagent-guide.md` (lines 76–77, 144–145, 189–190) to state that delegation is mandatory for designated work and inline execution is permitted only as a reported failure fallback, keeping placeholders, canonical opener text, and the 3 baseline `description:` lines unchanged.
4. Re-verify that `templates/skills/references/file-output.md` already adheres to the `## Contents` standard and requires no modifications.
5. Update companion `.doc.md` files (`companion-skills.md.doc.md`, `cross-skill-map.md.doc.md`, `file-output.md.doc.md`, `subagent-guide.md.doc.md`, `troubleshooting.md.doc.md`) to document the `## Contents` rule and instruct authors to regenerate contents entries after replacing placeholder headings.
6. Verify all anchor links in reference template `## Contents` sections resolve to valid downstream headings using GitHub slug rules.
7. If this PR merges before T15-29, ship the interim documentation update T15-02 as its closing step; if T15-29 merged first, re-check `docs/ARCHITECTURE.md` and `templates/skills/README.md` before merging.

**Validation:**
```bash
# Verify all 5 operational reference templates carry ## Contents
for f in templates/skills/references/*.md; do
  [[ "$f" == *".doc.md" ]] && continue
  grep -q "^## Contents" "$f" || echo "MISSING: $f"
done
# Expected: zero output (all 5 operational reference templates carry ## Contents)

# Verify subagent-guide.md description line count is unchanged (3 at baseline)
grep -c "^ *description: " templates/skills/references/subagent-guide.md
# Expected: 3

# Verify no "do it inline" choice wording remains in subagent-guide.md
grep -ni "do it inline" templates/skills/references/subagent-guide.md
# Expected: zero output

# Run contents audit on template references directory
# Expected: Audit summary: files=5 non-compliant=0
```

**Gate:** All five operational reference templates contain valid, resolving `## Contents` sections, `subagent-guide.md` presents delegation as mandatory with unchanged `description:` line count, and all companion `.doc.md` files are updated.

**Task record:** Changed the nine files listed under Expected changes in `templates/skills/references/`. `companion-skills.md`, `cross-skill-map.md`, `subagent-guide.md`, and `troubleshooting.md` each gain a `## Contents` section with a trailing `---` after the introduction (DEC-15-07); the `subagent-guide.md` and `troubleshooting.md` lists carry a regenerate-reminder comment because their headings are placeholders. The three "When to Spawn" passages in `subagent-guide.md` now state that delegation is mandatory and that inline execution is permitted only as the reported failure fallback; placeholders, the canonical opener text, and the 3 `description:` lines are unchanged. `file-output.md` already complied and is unmodified. The five `.doc.md` companions document the `## Contents` rule and the regenerate step; `file-output.md.doc.md` also has its Usage Instructions renumbered. Validation: no MISSING reference template; `description:` count 3; "do it inline" count 0; `contents_audit templates/skills/references` prints `files=5 non-compliant=0`; `contents_audit` over all 59 files prints `non-compliant=32` (baseline 36, minus the 4 templates; the remaining 32 are the skill reference files owned by T15-19 to T15-27); `scripts/ci-validate-openers.sh` passes; opener count 5 before and after. `docs/ARCHITECTURE.md` and `templates/skills/README.md` re-checked after T15-02 and T15-29 and need no edit (README already states that every reference file carries `## Contents`). No change under `skills/`, `agent_personas/`, or `scripts/`.

---

### T15-32 — Run the skill template dry runs and the validation check

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Execute clean dry-run generation and validation of skills generated from all updated template variants in a throwaway directory using `scripts/validate-skill.sh`, proving that both `true` and `false` variants pass without warnings and remain under 500 lines.

**Expected changes:**
None

**Dependencies:** T15-29, T15-30, T15-31

**Implementation Steps:**
1. Create a throwaway directory outside the workspace using `DRY=$(mktemp -d)`.
2. Construct the primary dry-run pair from `SKILL.core.md`: (a) `uses_subagents: false` — remove both pre-written conditional blocks and their comments entirely, retain the `N/A` usage line, add a dummy `references/` directory with non-subagent reference files, and run `scripts/validate-skill.sh`; (b) `uses_subagents: true` — unwrap the bold Mandatory Rules row and `## Subagent Delegation` section, copy `references/subagent-guide.md` with an opener pointing to an existing persona (`support-web-research-scout`), and run `scripts/validate-skill.sh`.
3. Execute `false` dry runs on `SKILL.md`, `SKILL.specialized.md`, and `SKILL.minimal.md`, verifying that check 9 of `scripts/validate-skill.sh` emits zero WARN messages (confirming no `spawn_subagent` literal exists in comments or body).
4. Execute `true` dry runs on `SKILL.md` and `SKILL.specialized.md`, verifying clean passing validation with exit code 0.
5. Record the `SKILL.minimal.md` `true` scenario as "not applicable: switch variant" per project governance.
6. Measure line counts across all generated `SKILL.md` files to confirm every variant is strictly under the 500-line ceiling (§1.3).
7. Clean up the throwaway directory (`rm -rf "$DRY"`).

**Validation:**
```bash
DRY=$(mktemp -d)
# Build $DRY/dryrun-skill-false and $DRY/dryrun-skill-true from filled-in templates,
# each with references/ (the true variant also carries subagent-guide.md naming an existing persona)
bash scripts/validate-skill.sh "$DRY/dryrun-skill-false"
bash scripts/validate-skill.sh "$DRY/dryrun-skill-true"
wc -l "$DRY"/*/SKILL.md
# Expected: each under 500 lines, exit code 0, and no WARN output on false variants
rm -rf "$DRY"
```

**Gate:** All skill template dry runs pass `scripts/validate-skill.sh` with exit code 0, all `false` variants print zero WARN lines, and all template variants remain strictly under 500 lines.

**Task record:** No repository file changed. Built seven scaffolds in a `mktemp -d` directory outside the repository from filled-in templates, each with `references/`: `false` and `true` on `SKILL.core.md` (primary pair), `false` and `true` on `SKILL.md`, `false` and `true` on `SKILL.specialized.md`, and `false` on `SKILL.minimal.md`. For `false` the pre-written row and Subagent Delegation blocks and their comments were deleted and the `N/A` line kept; for `true` the bold row and section were unwrapped, `<persona-name>` set to `support-web-research-scout`, and `references/subagent-guide.md` copied from the template with its three `description:` openers naming that persona. `scripts/validate-skill.sh` returned exit 0 and `PASS` for all seven, with zero `WARN` lines (including the four `false` runs, V15-14). Generated `SKILL.md` line counts: core false 188, core true 218, base false 215, base true 245, specialized false 198, specialized true 228, minimal false 79; all under 500. Template sizes unchanged (231, 258, 241, 79). `SKILL.minimal.md` `true` case: not applicable: switch variant. No conditional-marker comment left in any scaffold; `spawn_subagent` count 0 in the core `false` scaffold. Scaffolds and the scratch directory were removed; `git status --short` clean before this record.

---

## Workstream G — Validation and Quality Gates

### T15-33 — Run the skill, persona, and CI validation scripts

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Run the skill, CI, opener, persona, and `ci-test.sh` validation scripts on the finished work and record each exit code and the unchanged unifier WARN as evidence for `V15-10`, `V15-15`, and `V15-16`.

**Expected changes:**
- Exit codes and the unifier WARN output recorded in the task record (this file); no repository file

**Dependencies:** T15-10, T15-28, T15-31

**Implementation Steps:**
1. Spawn three subagents in one turn with `spawn_subagent`, each with `name: "general"` and a description that opens with `Act as the general agent persona.` (rule T-07): (a) `validate-skill.sh` on the nine skill directories, (b) `ci-validate.sh`, `ci-validate-openers.sh`, `ci-validate-personas.sh`, and `validate_agent.py` on the eight personas, (c) `./scripts/ci-test.sh all`.
2. Tell subagent (a) that the script takes the skill directory, not a `SKILL.md` path, and to print the `WARN` count per skill.
3. Tell subagent (b) to run `validate_agent.py` in a throwaway venv with `pyyaml` and to remove the venv afterwards (constitution §3.3).
4. Collect all three results before continuing (T-09); re-run any failed suite inline and fix the cause before going on.
5. Confirm the only `WARN` is the `support-research-unifier` baseline line (`uses_subagents: false but spawn_subagent found in body`), followed by `PASS`, unchanged from the baseline (`V15-16`).
6. Record every exit code and the unifier output in a `**Task record:**` line below this Gate.

**Validation:**
```bash
# validate-skill.sh on all nine skills (V15-15); warn count per skill
for d in skills/core/* skills/specialized/*; do
  out=$(bash scripts/validate-skill.sh "$d"); rc=$?; echo "$d warn=$(printf '%s\n' "$out" | grep -c WARN) exit=$rc"
done
# Expected: nine lines, exit=0 for all; warn=0 except support-research-unifier warn=1

# CI suites (V15-10, V15-15)
bash scripts/ci-validate.sh && bash scripts/ci-validate-openers.sh && bash scripts/ci-validate-personas.sh
# Expected: exit 0 (all 8 persona openers validated)

# validate_agent.py on every persona in a throwaway venv (V15-15)
VENV_DIR=$(mktemp -d); python3 -m venv "$VENV_DIR"; "$VENV_DIR/bin/pip" install --quiet pyyaml
for p in agent_personas/*/*.md; do "$VENV_DIR/bin/python3" scripts/validate_agent.py "$p"; echo "$p exit=$?"; done
rm -rf "$VENV_DIR"
# Expected: eight lines, exit=0 for all

# ci-test.sh (usage [validate|syntax|all], default all) (V15-15)
./scripts/ci-test.sh all; echo "ci-test exit=$?"
# Expected: ci-test exit=0

# Unifier baseline WARN unchanged (V15-16)
bash scripts/validate-skill.sh skills/core/support-research-unifier
# Expected: WARN "uses_subagents: false but spawn_subagent found in body", then PASS (as at baseline)
```

**Gate:** `validate-skill.sh` on the nine skills, `ci-validate.sh`, `ci-validate-openers.sh`, `ci-validate-personas.sh`, `validate_agent.py` on the eight personas, and `ci-test.sh all` exit 0 with the exit codes recorded, and the unifier WARN is unchanged (`V15-10`, `V15-15`, `V15-16`).

**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). No repository file changed; authored on branch `feature/t15-33` from `main` at `4c17ef2`. Three `general` subagents ran in one turn and were collected before continuing (T-07, T-09). (a) `validate-skill.sh` per skill directory, all `exit=0`: `support-atlassian-investigator`, `support-ibm-knowledge-search`, `support-internal-sf-ps-writer`, `support-local-codebase-search`, `support-public-sf-response-writer`, `support-technote-writer`, `support-web-knowledge-search`, and `qradar-thread-dump-investigator` each `warn=0`; `support-research-unifier` `warn=1`. Unifier output unchanged from baseline: `WARN: support-research-unifier — uses_subagents: false but spawn_subagent found in body (mismatch)` followed by `PASS: support-research-unifier` (`V15-16`). (b) `ci-validate.sh` exit 0 (`All 9 SKILL.md files passed validation.`), `ci-validate-openers.sh` exit 0 (`All subagent-guide.md files pass opener validation.`, `V15-10`), `ci-validate-personas.sh` exit 0 (8 `OK:` lines), and `validate_agent.py` exit 0 on all eight personas (`✅ Agent file is valid.`) in a throwaway venv with `pyyaml`, removed afterwards. (c) `./scripts/ci-test.sh all` exit 0 (YAML lint, structure, and persona checks 9/9, metadata validation passed, shell syntax check passed on all scripts, no FAIL or ERROR lines). `git status --short -- . ':(exclude)specs/tasks.md'` was clean after the runs. Evidence for `V15-10`, `V15-15`, and `V15-16` (gate rows in `specs/validation.md` are marked only by T15-39).

---

### T15-34 — Run the Contents audit and the change-scope checks

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Prove that every live reference file and reference template has a resolving `## Contents`, that the edits are additive, that no `SKILL.md`, persona, or absolute path changed, and record the result as evidence for `V15-07`, `V15-08`, `V15-09`, `V15-20`, and `V15-21`.

**Expected changes:**
- Finding recorded in the task record (this file); no repository file

**Dependencies:** T15-10, T15-28, T15-29, T15-30, T15-31

**Implementation Steps:**
1. Confirm T15-10, T15-28, T15-29, T15-30, and T15-31 are merged to `main`, because this task checks files owned by those workstreams.
2. Define `contents_audit` in the shell by pasting the function from "Planning Inspection Findings" in `specs/plan.md` (it needs only `git` and `python3`, no `pyyaml`), run it from the repository root, and keep the function out of the repository.
3. Spawn three subagents in one turn with `name: "general"` (rule T-07): (a) the `contents_audit` run and the unifier anchor check, (b) the `git diff --numstat` reference check and the `SKILL.md` zero-diff check, (c) the persona and S-24 checks; collect all three before continuing (T-09).
4. Run `git diff --numstat 895ca4d` over the reference files and confirm zero deleted lines in every file except the one `1 1` entry for `skills/core/support-research-unifier/references/examples.md` (`DEC-15-03`; zero everywhere if the T15-04 answer was "follow-up").
5. Run `git diff 895ca4d -- skills/*/*/SKILL.md` and confirm empty output (before the T15-12 version sync).
6. Set `MB=$(git merge-base HEAD main)`; run `git diff --stat "$MB" -- agent_personas/` and the S-24 search over everything outside `specs/`; if `main` already carries all Phase 15 merges the merge base is `main` itself, so re-run both against `895ca4d` and record that form.
7. Record the outputs in a `**Task record:**` line.

**Validation:**
```bash
# Contents audit over 54 live reference files and 5 reference templates (V15-07)
contents_audit
# Expected: Audit summary: files=59 non-compliant=0 (exit 0)

# Unifier examples.md deviation fixed (V15-07)
grep -c "#hand-off-digest-1" skills/core/support-research-unifier/references/examples.md
# Expected: 0

# Reference edits are additive apart from the recorded deviation line (V15-08)
git diff --numstat 895ca4d -- 'skills/*/*/references/*.md' | awk '$2 != 0'
# Expected: only "1	1	skills/core/support-research-unifier/references/examples.md" (no output on "follow-up")

# Zero lines changed in the nine SKILL.md files before the version sync (V15-09)
git diff 895ca4d -- skills/*/*/SKILL.md
# Expected: zero diff (empty output)

# Personas unchanged (V15-20; $MB is the merge base with main)
MB=$(git merge-base HEAD main); git diff "$MB" -- agent_personas/
# Expected: empty output

# S-24: no absolute path or user name in new or edited files (V15-21)
git diff "$(git merge-base HEAD main)" -- . ':!specs' | grep "^+" | grep -E "/Users/|/home/"
# Expected: no output (specs/ is excluded because the plan quotes the pattern)
```

**Gate:** `contents_audit` prints `files=59 non-compliant=0`, reference edits are additive apart from the recorded deviation line, the nine `SKILL.md` files and `agent_personas/` show zero change, and no new or edited file outside `specs/` holds an absolute path or user name (`V15-07`, `V15-08`, `V15-09`, `V15-20`, `V15-21`).

**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). No repository file changed apart from this record; authored on branch `feature/t15-34` from `main` at `84122da`. `contents_audit` was pasted from `specs/plan.md` into a throwaway file outside the repository (removed afterwards). Three `general` subagents ran in one turn and were collected before continuing (T-07, T-09). (a) `contents_audit` printed `Audit summary: files=59 non-compliant=0` (exit 0); `grep -c "#hand-off-digest-1" skills/core/support-research-unifier/references/examples.md` printed `0` (`V15-07`). (b) `git diff --numstat 895ca4d -- 'skills/*/*/references/*.md' | awk '$2 != 0'` printed only `1	1	skills/core/support-research-unifier/references/examples.md` (the `DEC-15-03` exception; 32 reference files differ from the baseline, 31 of them with zero deleted lines; `V15-08`); `git diff 895ca4d -- skills/*/*/SKILL.md` is empty (0 bytes, `V15-09`). (c) `main` already carries all Phase 15 merges, so `git merge-base HEAD main` equals `HEAD` (`84122da`); both checks were therefore also run against `895ca4d`: `git diff --stat 895ca4d -- agent_personas/` is empty (`V15-20`), and 55 files outside `specs/` changed (all under `docs/`, `skills/`, and `templates/`). The literal S-24 command (`git diff <base> -- . ':!specs' | grep "^+" | grep -E "/Users/|/home/"`) printed exactly one line against `895ca4d`, from `templates/modes/mode-template.yaml.doc.md` line 104: the documented genericity-check example whose grep pattern text contains the literal strings `/Users/|/home/`. It is a self-match of the pattern text, not an absolute path or user name. The stricter checks `grep -E "/(Users|home)/[A-Za-z0-9_.-]+"` and `grep -inE "jfls"` over the same added lines print nothing, so no absolute path or user name exists in new or edited files outside `specs/` (`V15-21`; recorded as a documented false positive for T15-39). `git status --short` was clean before this record was added. Evidence for `V15-07`, `V15-08`, `V15-09`, `V15-20`, and `V15-21` (gate rows in `specs/validation.md` are marked only by T15-39).

---

### T15-35 — Run the template grep checks for Goals 1 and 2

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Run the automated grep and audit checks over `templates/skills/` to prove the frontmatter default, the mandatory delegation wording, the checklist additions, the README row, and the reference template Contents sections (`V15-11`, `V15-12`, `V15-13`).

**Expected changes:**
- Finding recorded in the task record (this file); no repository file

**Dependencies:** T15-03, T15-29, T15-30, T15-31

**Implementation Steps:**
1. Run the check that `uses_subagents: false` stays the default in all four SKILL templates.
2. Run the wording counts for the base, core, and specialized templates (`MUST ALWAYS OFFLOA[D] AND DELEGATE`, at least two per file) and confirm the minimal template holds no literal `spawn_subagent`.
3. Count the checklist items, read section 4 (bold-row check), section 5 (section and offload checks), and section 8 (`## Contents` checkbox), and confirm the final count T15-30 recorded (planned 47, baseline 43) is mirrored in `skill-quality-checklist.md.doc.md`.
4. Confirm the subagent-guide row of `templates/skills/README.md` no longer ends in `Optional` for the minimal tier.
5. Define `contents_audit` from "Planning Inspection Findings" in `specs/plan.md` and run it over `templates/skills/references`.
6. Record every count and the audit summary in a `**Task record:**` line.

**Validation:**
```bash
# Frontmatter default kept in all four variants (V15-11)
grep -n "^  uses_subagents: false" templates/skills/SKILL*.md
# Expected: 4 lines (one per variant)

# Mandatory wording in the three variants that carry the two blocks (V15-11)
grep -c "MUST ALWAYS OFFLOA[D] AND DELEGATE" templates/skills/SKILL.md templates/skills/SKILL.core.md templates/skills/SKILL.specialized.md
# Expected: at least 2 per file

# Minimal variant carries no pre-written block (V15-11)
grep -c "spawn_subagen[t]" templates/skills/SKILL.minimal.md
# Expected: 0

# Checklist item count (V15-13; T15-30 records the final count)
grep -c "^- \[ \]" templates/skills/skill-quality-checklist.md
# Expected: 47

# Section 8 carries the Contents checkbox (V15-13)
sed -n '/^## 8 /,/^## 9 /p' templates/skills/skill-quality-checklist.md | grep -c "## Contents"
# Expected: at least 1
# Manual: sections 4 and 5 hold the bold-row, section, and offload checks

# README subagent-guide row no longer reads Optional for the minimal tier (V15-13)
grep -c '^| `references/subagent-guide.md` .*| Optional |$' templates/skills/README.md
# Expected: 0

# Reference templates carry a resolving Contents (V15-12)
contents_audit templates/skills/references
# Expected: Audit summary: files=5 non-compliant=0
```

**Gate:** All four templates keep `uses_subagents: false`, the three conditional variants carry the mandatory wording, the minimal variant carries none, the checklist count is 47 with the new checks, and `contents_audit templates/skills/references` prints `files=5 non-compliant=0` (`V15-11`, `V15-12`, `V15-13`).

**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). No repository file changed apart from this record; authored on branch `feature/t15-35` from `main` at `5331fb2`. `contents_audit` was pasted from `specs/plan.md` into a throwaway file outside the repository (removed afterwards). Results: `grep -n "^  uses_subagents: false" templates/skills/SKILL*.md` printed 4 lines (`SKILL.core.md:30`, `SKILL.md:30`, `SKILL.minimal.md:28`, `SKILL.specialized.md:30`; `V15-11`); `grep -c "MUST ALWAYS OFFLOA[D] AND DELEGATE"` printed `2` for each of `SKILL.md`, `SKILL.core.md`, and `SKILL.specialized.md` (`V15-11`); `grep -c "spawn_subagen[t]" templates/skills/SKILL.minimal.md` printed `0` (`V15-11`); `grep -c "^- \[ \]" templates/skills/skill-quality-checklist.md` printed `47`, mirrored in `skill-quality-checklist.md.doc.md` line 58 (`V15-13`); the section 8 extract holds 1 `## Contents` checkbox, and the section 4 bold-row check and the section 5 `## Subagent Delegation` section and offload checks are present (`V15-13`); the `references/subagent-guide.md` row of `templates/skills/README.md` no longer ends in `Optional` (count `0`; the minimal tier now reads "Required if `uses_subagents: true` (switch to a variant that carries the delegation section)"; `V15-13`); `contents_audit templates/skills/references` printed `Audit summary: files=5 non-compliant=0` (exit 0; `V15-12`). The checks are single-command greps, so they ran inline instead of in parallel subagents. `git status --short` was clean before this record was added. Evidence for `V15-11`, `V15-12`, and `V15-13` for T15-39.

---

### T15-36 — Validate the mode template (YAML parse, structure, token scan)

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Prove that `templates/modes/mode-template.yaml` is additive-only against `895ca4d` with both the raw and the parsed check, that it parses with dummy tokens, that the mandatory wording sits at each D11 place, and that the token count and genericity hold (`V15-04`, `V15-05`, `V15-06`).

**Expected changes:**
- Finding recorded in the task record (this file); the first run found a folded-scalar defect, fixed by one blank line in `templates/modes/mode-template.yaml` with the counts and line tables refreshed in `templates/modes/README.md` and `templates/modes/mode-template.yaml.doc.md`

**Dependencies:** T15-10

**Implementation Steps:**
1. Spawn two subagents in one turn with `name: "general"` (rule T-07): (a) the raw numstat check, the venv YAML check, and the token count, (b) the mandatory-wording greps and the genericity greps; collect both before continuing (T-09).
2. Run the raw check `git diff --numstat 895ca4d -- templates/modes/mode-template.yaml` and confirm the deletions column is `0`.
3. Run the venv YAML check (constitution §3.3, rule S-30): dummy tokens, seven keys, `subagent` group, unchanged `groups` list, baseline lines kept as an ordered subsequence; remove the venv afterwards. Both the raw and the parsed check must pass.
4. Run the five wording greps and record the hit lines for each D11 place (a) to (f) as listed in `V15-06`.
5. Compare the distinct token count and `wc -l` with the numbers in `templates/modes/README.md`.
6. Run the genericity greps over the added lines only and confirm no project-specific string, absolute path, or user name.
7. Record outputs in a `**Task record:**` line, labelled "re-run".

**Validation:**
```bash
# Raw additive-only check (V15-04)
git diff --numstat 895ca4d -- templates/modes/mode-template.yaml
# Expected: the deletions (second) column is 0

# Parsed check in a throwaway venv (V15-06; constitution §3.3, rule S-30)
VENV_DIR=$(mktemp -d)
python3 -m venv "$VENV_DIR" && "$VENV_DIR/bin/pip" install --quiet pyyaml
BASE_REF=${BASE_REF:-895ca4d}  # prompt-added baseline (not 7c2a62a)
git show "$BASE_REF:templates/modes/mode-template.yaml" > "$VENV_DIR/base.yaml"
"$VENV_DIR/bin/python3" - "$VENV_DIR/base.yaml" templates/modes/mode-template.yaml <<'PY'
import re, sys, yaml
KEYS = ['slug', 'name', 'description', 'roleDefinition', 'whenToUse',
        'customInstructions', 'groups']
SCALARS = ['roleDefinition', 'whenToUse', 'customInstructions']
def load(path):
    text = re.sub(r'\{\{[A-Z0-9_]+\}\}', 'dummy', open(path, encoding='utf-8').read())
    assert '{{' not in text, path + ': unreplaced token'
    mode = yaml.safe_load(text)['customModes'][0]
    assert all(k in mode for k in KEYS), path + ': missing key'
    assert 'subagent' in mode['groups'], path + ': subagent group missing'
    return mode
base, new = load(sys.argv[1]), load(sys.argv[2])
assert base['groups'] == new['groups'], 'groups list changed'
for k in SCALARS:
    it = iter(new[k].split('\n'))
    assert all(any(b == n for n in it) for b in base[k].split('\n')), \
        k + ': baseline lines are not an ordered subsequence'
print('YAML check passed: seven keys, subagent group, baseline lines kept in order')
PY
rc=$?; rm -rf "$VENV_DIR"; exit $rc
# Expected: "YAML check passed: ..." and exit code 0

# Mandatory wording at the D11 places (V15-06; bracket patterns, no gate row matches itself)
grep -n "MUST ALWAYS OFFLOA[D] AND DELEGATE" templates/modes/mode-template.yaml
grep -n "SUBAGENT DELEGATION — MANDATOR[Y]" templates/modes/mode-template.yaml
grep -n "spawn_subagen[t]" templates/modes/mode-template.yaml
grep -n "^ *2[1-9]\. " templates/modes/mode-template.yaml
grep -n "^#.*subagen[t]" templates/modes/mode-template.yaml
# Expected: (a) block heading once and the sentence inside it, before TEAM CONFIGURATION;
#   (b) a 2[1-9]. item with spawn_subagen[t] after item 20; (c) a bullet between steps 5 and 6;
#   (d) item 11. after item 10 and a qualifying sentence after the "Direct execution" list;
#   (e) a clause after the Remember: paragraph and before groups:; (f) a # comment above line 1

# Token and line counts equal the README (V15-05)
grep -o "{{[A-Z_0-9]*}}" templates/modes/mode-template.yaml | sort -u | wc -l
wc -l templates/modes/mode-template.yaml
# Expected: equal to the numbers in templates/modes/README.md and mode-template.yaml.doc.md
test -f templates/modes/mode-template.yaml.doc.md && echo OK
# Expected: OK

# Genericity over added lines only (V15-04)
git diff -U0 895ca4d -- templates/modes/mode-template.yaml | grep '^+' | grep -v '^+++' | grep -n -E "sdd-|task-implement|task-verify|task-commit|release-prepare|release-publish|specs/|rules-sdd-workflower"
git diff -U0 895ca4d -- templates/modes/mode-template.yaml | grep '^+' | grep -v '^+++' | grep -n -E "/Users/|/home/|C:\\\\|\\\$HOME"
# Expected: no output from either command
```

**Gate:** The mode template shows zero deleted lines (raw) and passes the parsed ordered-subsequence check, parses with dummy tokens, holds the mandatory wording at each D11 place (a) to (f), matches the documented token count, and has no project-specific or user-specific string in the added lines (`V15-04`, `V15-05`, `V15-06`).
**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). Re-run; authored on branch `feature/t15-36` from `main` at `bb0e216`. Two `general` subagents ran in one turn and were collected before continuing (T-07, T-09). **First run failed `V15-06`:** the parsed ordered-subsequence check raised `AssertionError: customInstructions`, although the raw check was clean (`176	0`). Cause: item `11.` of `PARENT MODE ROLE` (line 231) had no blank line before it, so the folded scalar `>-` joined it to baseline item `10.` and the parsed baseline line `1. ... 10. ...` no longer appeared verbatim (the `RSK-P15-C03` risk; the first run is the proof that the parsed check catches what the raw check cannot). **Fix, approved by the maintainer at the T15-36 gate:** one blank line inserted before item `11.` in `templates/modes/mode-template.yaml` (1 line added, 0 deleted), and the counts and line tables recomputed in `templates/modes/README.md` (`123` tokens, `911` lines, `wc -l` prints `910`) and `templates/modes/mode-template.yaml.doc.md` (`910` newline characters, `911` lines, `177` added, all target-line tables shifted by +1 from item 11 onward; token table checked against `grep -n` for all 24 tokens, 0 mismatches). **Re-run results:** (a) `git diff --numstat 895ca4d -- templates/modes/mode-template.yaml` prints `177	0` (`V15-04`); the venv YAML check printed `YAML check passed: seven keys, subagent group, baseline lines kept in order` with exit 0 and the venv directory was removed (`V15-06`); distinct tokens `123`, `wc -l` `910`, `awk` line count `911`, `mode-template.yaml.doc.md` exists, and the README and doc counts match (`V15-05`). (b) Wording greps, all D11 places hit: (a) heading line 49 and `MUST ALWAYS OFFLOAD AND DELEGATE` line 51, before `**TEAM CONFIGURATION:**` at line 60; (b) items `21.` to `23.` at lines 800 to 802 with `spawn_subagent` in 21 and 23, after item 20 at line 798; (c) bullet at line 530 between step 5 (line 524) and step 6 (line 532); (d) item `11.` at line 232 after item 10 at line 230, qualifying sentence at lines 241 to 244 after the `Direct execution` list; (e) clause at lines 897 to 899 after `Remember:` (line 893) and before `groups:` (line 901); (f) `#` comment lines 3, 4, and 6 naming the subagent group. (c) Both genericity greps over added lines print nothing; tab count `0`. Files changed besides this record: `templates/modes/mode-template.yaml`, `templates/modes/mode-template.yaml.doc.md`, `templates/modes/README.md`. Evidence for `V15-04`, `V15-05`, `V15-06` (gate rows in `specs/validation.md` are marked only by T15-39; T15-39 must use the `177`/`911`/`910` counts, not the `176`/`910`/`909` counts in the T15-08, T15-10, and T15-03 records).


---

### T15-37 — Run the quality checklist regression across all nine skills

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Complete and sign off `templates/skills/skill-quality-checklist.md` for all nine skills, confirming mandatory delegation in the eight subagent-using skills and the recorded `uses_subagents: false` opt-out of `support-research-unifier` (`V15-17`).

**Expected changes:**
- Completed checklist audit table recorded in the task record (this file); no repository file

**Dependencies:** T15-28, T15-29, T15-30

**Implementation Steps:**
1. Read `templates/skills/skill-quality-checklist.md` and count its items with `grep -c "^- \[ \]"` (43 at baseline; the count after T15-30 is used).
2. Spawn up to nine subagents in one turn with `name: "general"` (rule T-07), one per skill, each told to mark every applicable item with its evidence (command output, line, or file); collect all results before continuing (T-09).
3. Record each item that is not applicable with its reason and treat any failed item as a defect to fix before continuing.
4. Confirm the seven bold-row skills carry the bold `YOU MUST ALWAYS OFFLOAD` row and `support-internal-sf-ps-writer` carries its plain `Always delegate` row, and that eight skills carry a `## Subagent Delegation` section.
5. Confirm `support-research-unifier` declares `uses_subagents: false` and keeps the `## Subagent Usage Patterns` N/A line, and record that opt-out explicitly.
6. Assemble the nine-skill audit table in a `**Task record:**` line (T15-39 copies it into `specs/validation.md`).

**Validation:**
```bash
# Checklist item count used for the audit
grep -c "^- \[ \]" templates/skills/skill-quality-checklist.md
# Expected: 47 (the count T15-30 recorded)

# Seven bold Mandatory Rules rows
grep -l '^| \*\*YOU MUST ALWAYS OFFLOA[D]' skills/*/*/SKILL.md | wc -l
# Expected: 7

# The plain row of the eighth delegating skill
grep -c '^| Always delegate .*spawn_subagent' skills/core/support-internal-sf-ps-writer/SKILL.md
# Expected: 1

# Eight Subagent Delegation sections (all skills except the unifier)
grep -c "^## Subagent Delegation" skills/*/*/SKILL.md
# Expected: 1 for eight skills and 0 for support-research-unifier

# uses_subagents values: eight true, one false (the unifier opt-out)
grep -h "^  uses_subagents:" skills/*/*/SKILL.md | sort | uniq -c
# Expected: 8 true and 1 false

# Unifier N/A line recorded
grep -n "^N/A" skills/core/support-research-unifier/SKILL.md
# Expected: one line under "## Subagent Usage Patterns"
```

**Gate:** A completed checklist audit with evidence exists for all nine skills, eight skills satisfy mandatory delegation, and the `support-research-unifier` opt-out is recorded (`V15-17`).
**Task record:** Date `2026-12-04` (obtained via `date +%Y-%m-%d`). Quality checklist regression completed across all nine skills against `templates/skills/skill-quality-checklist.md` (47 items). Nine-skill audit table: (1) `support-atlassian-investigator` (Core, `uses_subagents: true`, bold offload row line 319, `## Subagent Delegation` line 258 delegating to `support-atlassian-analyst`, 6 reference files with `## Contents`, checklist sign-off PASS with 37 pass, 5 NA, zero unmanaged defects); (2) `support-ibm-knowledge-search` (Core, `uses_subagents: true`, bold offload row line 86, `## Subagent Delegation` line 294 delegating to `support-ibm-knowledge-analyst`, 5 reference files with `## Contents`, checklist sign-off PASS with 39 pass, 7 NA); (3) `support-internal-sf-ps-writer` (Core, `uses_subagents: true`, plain row line 67, `## Subagent Delegation` line 203 delegating to `support-internal-sf-ps-drafter`, 7 reference files with `## Contents`, checklist sign-off PASS with 42 pass, 4 NA); (4) `support-local-codebase-search` (Core, `uses_subagents: true`, bold offload row line 84, `## Subagent Delegation` line 239 delegating to `support-local-codebase-detective`, 6 reference files with `## Contents`, checklist sign-off PASS with 41 pass, 5 NA); (5) `support-public-sf-response-writer` (Core, `uses_subagents: true`, bold offload row line 87, `## Subagent Delegation` line 333 delegating to `support-public-sf-response-drafter`, 7 reference files with `## Contents`, checklist sign-off PASS with 42 pass, 4 NA); (6) `support-research-unifier` (Core, `uses_subagents: false` opt-out recorded, no `## Subagent Delegation` section, `### Subagent Usage Patterns` line 292 `N/A - this skill runs entirely in the main context.`, 9 reference files with `## Contents`, baseline unifier WARN preserved, checklist sign-off PASS with 40 pass, 5 NA); (7) `support-technote-writer` (Core, `uses_subagents: true`, bold offload row line 94, `## Subagent Delegation` line 326 delegating to `support-technote-author`, 7 reference files with `## Contents`, checklist sign-off PASS with 42 pass, 1 NA); (8) `support-web-knowledge-search` (Core, `uses_subagents: true`, bold offload row line 89, `## Subagent Delegation` line 323 delegating to `support-web-research-scout`, 6 reference files with `## Contents`, checklist sign-off PASS with 42 pass, 4 NA); (9) `qradar-thread-dump-investigator` (Specialized, `uses_subagents: true`, bold offload row line 142, `## Subagent Delegation` line 109 delegating to `qradar-thread-dump-analyst`, 1 reference file with `## Contents`, checklist sign-off PASS with 35 pass, 5 NA). Validation commands: item count 47; 7 bold Mandatory Rules rows; 1 plain delegating row in `support-internal-sf-ps-writer`; 8 `## Subagent Delegation` sections (1 in eight skills, 0 in unifier); 8 `uses_subagents: true` and 1 `false`; unifier N/A line present at line 292.

---

### T15-38 — Run the additive-only, installer dry-run, and frozen-history checks

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Prove that the installer dry runs list nine skills, eight agent personas, and nothing from `templates/`, and that frozen history is unchanged against baseline `7c2a62a` apart from the added prompt file (`V15-18`, `V15-19`).

**Expected changes:**
- Dry-run and diff output recorded in the task record (this file); no repository file

**Dependencies:** T15-03, T15-10, T15-28, T15-31

**Implementation Steps:**
1. Spawn two subagents in one turn with `name: "general"` (rule T-07): (a) the installer dry runs, (b) the frozen-history check; collect both before continuing (T-09).
2. Create an isolated home with `H=$(mktemp -d)` and run `HOME="$H" bash install.sh --dry-run`; count the skills and agent personas and confirm nothing from `templates/`.
3. Run `HOME="$H" pwsh -File install.ps1 -DryRun` when `pwsh` is available; otherwise record "command level only" for `install.ps1`.
4. Remove `$H` afterwards.
5. Run `git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references` (against `895ca4d` the output would be empty) and `git status --short` over the same paths to catch untracked files.
6. Confirm the only entry is `A	phase-planning-prompts/phase-15-prompt.md`; the `specs/phases/phase-15/` snapshot is created by `sdd-rotate-phase` after the release and is outside this check.
7. Record both outputs in a `**Task record:**` line.

**Validation:**
```bash
# Installer dry run in an isolated home (V15-18)
H=$(mktemp -d)
HOME="$H" bash install.sh --dry-run | grep -E "would install [0-9]+ skill|Installing [0-9]+ agent"
# Expected: "would install 9 skill(s)" and "Installing 8 agent file(s)"
HOME="$H" bash install.sh --dry-run | grep -c "Would install: "
HOME="$H" bash install.sh --dry-run | grep -c "Would install agent: "
# Expected: 9 and 8
HOME="$H" bash install.sh --dry-run | grep -c "templates"
# Expected: 0 (nothing from templates/)
command -v pwsh && HOME="$H" pwsh -File install.ps1 -DryRun | grep -E "Would install: |Would install agent: " | cut -d: -f1 | sort | uniq -c
# Expected: 9 skill lines and 8 agent lines; if pwsh is missing, record command level only
rm -rf "$H"

# Frozen history boundary (V15-19)
git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references
# Expected: only "A	phase-planning-prompts/phase-15-prompt.md"
git status --short -- phase-planning-prompts specs/phases external-references
# Expected: no output
```

**Gate:** The installer dry runs list nine skills and eight agent personas with nothing from `templates/`, and the frozen-history diff against `7c2a62a` lists only `A	phase-planning-prompts/phase-15-prompt.md` (`V15-18`, `V15-19`).
**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). No repository file changed apart from this record; authored on branch `feature/t15-38` from `main` at `1a0b95d`. Two `general` subagents ran in one turn and were collected before continuing (T-07, T-09); the throwaway home was created with `mktemp -d` after the maintainer's C-03 confirmation. (a) Installer dry run (`V15-18`): `install.sh --dry-run` printed `[DRY-RUN] Skills: would install 9 skill(s), 0 skipped.` and `[INFO]    Installing 8 agent file(s) to <temp home>/.bob/agents...`; `grep -c "Would install: "` printed `9`; `grep -c "Would install agent: "` printed `8`; `grep -c "templates"` printed `0` (grep exit 1 is the expected no-match code), so nothing from `templates/` is listed. `pwsh` was available (`/opt/homebrew/bin/pwsh`), so `install.ps1 -DryRun` ran: 9 `Would install` skill lines and 8 `Would install agent` lines (exit 0). The temporary home was removed with `rm -rf` and confirmed gone. (b) Frozen history (`V15-19`): `git diff --name-status 7c2a62a -- phase-planning-prompts specs/phases external-references` printed only `A	phase-planning-prompts/phase-15-prompt.md` (exit 0; `7c2a62a` resolves to a commit); `git status --short -- phase-planning-prompts specs/phases external-references` printed nothing. `git status --short` was clean before this record was added. Evidence for `V15-18` and `V15-19` for T15-39 (gate rows in `specs/validation.md` are marked only by T15-39).

---

### T15-39 — Record the pre-tag gates `V15-01` to `V15-21` in `specs/validation.md`

- [x] **Complete** (mark `[x]` only after implementation and the Validation block pass)

**Objective:** Populate `specs/validation.md` with the gates `V15-01` to `V15-24` mapped to `EC-15-*`, and mark the pre-tag gates `V15-01` to `V15-21` only after their evidence has passed, so the tag is created only after every pre-tag gate has passed (rule D-07).

**Expected changes:**
- `specs/validation.md` (modified: Phase 15 title and status in the header, introduction, Phase 15 gate tables, evidence section, Gate Coverage Summary)

**Dependencies:** T15-03, T15-05, T15-06, T15-32, T15-33, T15-34, T15-35, T15-36, T15-37, T15-38

**Implementation Steps:**
1. Run `date +%Y-%m-%d` for the gate dates (rule C-05).
2. Confirm T15-03, T15-05, T15-06, and T15-32 to T15-38 are merged to `main` and each task record holds its evidence.
3. Replace the Phase 15 placeholders in `specs/validation.md`: set the header title to "Authoring Templates, Reference-File Structure, and Release 1.14.0" and the status line, and replace the Acceptance Criteria comment with an introduction.
4. Carry in the introduction the baseline refs `895ca4d` and `7c2a62a`, the two marking points (pre-tag gates by T15-39, release gates by T15-18), and the "cited" or "re-run" labelling rule.
5. Create the gate tables with all 24 gates from the "Validation Gate Matrix" of `specs/plan.md`, each mapped to its `EC-15-*` row and owner task, each `🔵 In Progress`; word every row as "has passed" and use the bracket form `"✅ PAS[S]"` in every evidence command so that no row matches its own evidence command.
6. Re-run or cite the evidence of `V15-01` to `V15-21` and mark each gate `✅ PASS (YYYY-MM-DD)` only after its evidence passed; label command-level checks "re-run" and model-driven or earlier-task evidence (the `V15-01` review, the `V15-14` dry runs, the `V15-17` audit table from the T15-37 record) "cited".
7. Leave `V15-22` to `V15-24` as `🔵 In Progress` for T15-18 and update the Gate Coverage Summary (21 of 24).
8. Confirm that no gate row matches its own evidence command.

**Validation:**
```bash
# Only the three release gates stay open
grep -E "^\| V15-" specs/validation.md | grep -v "✅ PAS[S]" | cut -d'|' -f2 | tr -d ' ' | paste -sd, -
# Expected: V15-22,V15-23,V15-24

# Passing pre-tag rows
grep -E "^\| V15-" specs/validation.md | grep -c "✅ PAS[S]"
# Expected: 21

# No pending or failing pre-tag gate
grep -E "^\| V15-(0[1-9]|1[0-9]|2[01]) " specs/validation.md | grep -vc "✅ PAS[S]"
# Expected: 0

# The header placeholder is gone
grep -c "Title to be defined" specs/validation.md
# Expected: 0

# The carrying PRs are merged on main (feeding V15-02, V15-03, V15-06, V15-12)
git grep -c "^## DEC-15-" origin/main -- specs/decisions.md
git grep -c "^| RSK-P15-[A-G][0-9][0-9] " origin/main -- specs/risk-register.md
git grep -c "MUST ALWAYS OFFLOA[D] AND DELEGATE" origin/main -- templates/modes/mode-template.yaml
git grep -c "^## Contents" origin/main -- templates/skills/references/subagent-guide.md
# Expected: 13, 50, a count of 1 or more, and 1
```

**Gate:** `specs/validation.md` holds all 24 gates mapped to `EC-15-*`, `V15-01` to `V15-21` are `✅ PASS` marked only after execution and labelled "cited" or "re-run", `V15-22` to `V15-24` stay `🔵 In Progress`, and no gate row matches its own evidence command.
**Task record:** Date `2026-12-08` (obtained via `date +%Y-%m-%d`). Authored on branch `feature/t15-39` from `main` at `b6b40b7`. `specs/validation.md` populated with all 24 gates (`V15-01` to `V15-24`) mapped to `EC-15-*`. Pre-tag gates `V15-01` to `V15-21` marked `✅ PASS (2026-12-08)` after evidence cited from task records (T15-03, T15-05, T15-06, T15-32 to T15-38) or re-run inline (V15-02 and V15-03). Release gates `V15-22` to `V15-24` left `🔵 In Progress` for T15-18. Evidence labelled "cited" or "re-run" per plan convention. Validation commands: `grep -E "^\| V15-" specs/validation.md | grep -v "✅ PAS[S]" | cut -d'|' -f2 | tr -d ' ' | paste -sd, -` printed `V15-22,V15-23,V15-24`; `grep -E "^\| V15-" specs/validation.md | grep -c "✅ PAS[S]"` printed `21`; `grep -E "^\| V15-(0[1-9]|1[0-9]|2[01]) " specs/validation.md | grep -vc "✅ PAS[S]"` printed `0` (exit 1 expected); `grep -c "Title to be defined" specs/validation.md` printed `0` (exit 1 expected); carrying-PR checks on `origin/main` all passed (`DEC-15-` count `13`, `RSK-P15-` count `50`, mode-template mandatory-wording count ≥1, `subagent-guide.md` Contents count `1`). Gate Coverage Summary: 21 of 24 passed (3 release gates pending T15-18).


