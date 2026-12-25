# mode-template.yaml — Template Documentation

> **This file is an authoring aid.** It documents `mode-template.yaml` for authors and
> maintainers. It must not be copied into a mode and it is not installed. Only a copy of
> `mode-template.yaml` (with every placeholder replaced) is used to author a new mode.

## Purpose

`mode-template.yaml` is a **generic orchestrator template**. It is not a support-troubleshooter
mode and must not be installed or used in place. Copy it to a new location and replace every
`{{PLACEHOLDER}}` token to author a new orchestrator mode for a team or platform.

The support-troubleshooter mode is `modes/support-troubleshooter.yaml`. This template stays
generic and is never adapted to that domain.

---

## Provenance

| Item | Value |
|------|-------|
| Original file | Added during the PR #26 review (T01-27); 734 lines, 99 distinct tokens |
| Baseline commit | `895ca4d` (`git show 895ca4d:templates/modes/mode-template.yaml`) |
| Upstream source of the additions | Legacy upstream mode snapshot in `external-references/` (646 lines) |
| Enhanced in | Phase 15, task T15-08, by insertions only |
| Enhanced file | 910 newline characters (911 lines), 123 distinct tokens |
| Added / deleted lines | 177 added, 0 deleted against `895ca4d` |
| Plan and decisions | `specs/plan.md` Phase 15 Workstream C; `DEC-15-10`, `DEC-15-11` |

The legacy upstream mode snapshot in `external-references/` is **read-only frozen history**. It is listed in
`external-references/README.md` as historical provenance, not adopted. It was read, never edited,
and the same holds for `modes/support-troubleshooter.yaml`:

```bash
git diff --stat 895ca4d -- external-references/ modes/support-troubleshooter.yaml
# Expected: no output
```

The source blocks were abstracted: SDD-specific names were removed and the generic rules were
tokenized. All 734 baseline lines remain, in order, with the final line `- mode` still without a
trailing newline.

---

## Added Blocks

Line numbers in the "Target lines" column are the line numbers in the enhanced
`mode-template.yaml`. "Baseline anchor" is the baseline (`895ca4d`) line the block was inserted
after. Blocks were inserted bottom-up, so baseline anchors stay valid.

| ID | Block | Source lines | Baseline anchor | Target lines |
|----|-------|--------------|-----------------|--------------|
| f | Template notes comment header (includes the `subagent` group warning) | none (new) | above baseline line 1 | 1 to 8 |
| a | `SUBAGENT DELEGATION — MANDATORY` in `roleDefinition` | 43 to 66 (rewritten) | after blank line 40, before `**TEAM CONFIGURATION:**` | 49 to 59 |
| d | PARENT MODE ROLE item 11 (blank line 231, item 232) | 182 to 237 (rewritten) | after line 211 (item 10) | 231 to 232 |
| d | "Direct execution never overrides" sentence | 182 to 237 (rewritten) | after line 218 | 241 to 245 |
| 5 | Agent persona inventory (`AVAILABLE AGENT PERSONAS`) | 114 to 140 | after line 297, before `🔌 AVAILABLE MCP SERVERS` | 324 to 336 |
| 1 to 4, 6 | Confirmation gates, subagent delegation, opener, timestamp rule, operating rules | 22 to 84, 182 to 237 | after blank line 380, before `📋 WORKFLOW PATTERN` | 420 to 496 |
| c | WORKFLOW PATTERN step 5 `spawn_subagent` bullet | 241 to 282 | after line 413 | 530 |
| b | CRITICAL RULES items 21 to 23 | 43 to 74 (rewritten) | after line 681 (item 20) | 800 to 803 |
| 7 | Neutral structured-workflow skeleton and example skeleton | 357 to 627 (replaced) | between lines 718 and 720 | 841 to 892 |
| e | Closing clause after the `Remember` paragraph | 631 to 633 | after line 722 | 897 to 900 |

The ten insertion hunks (header included) total 177 lines. Blocks 1 to 4 and 6 sit together at
lines 420 to 496 in this order: confirmation gates (420), subagent delegation (433), subagent
opener (451), timestamp rule (459), orchestrator operating rules (470).

### Source blocks already present in the baseline

These source ranges were not added because the baseline already carries the same content:

| Source lines | Source block | Baseline location |
|--------------|--------------|-------------------|
| 14 to 20 | YOUR ROLE | baseline `YOUR ROLE` (line 8) |
| 86 to 93 | OPERATING MODEL | baseline line 34 |
| 241 to 282 | GENERAL REQUEST WORKFLOW | baseline `WORKFLOW PATTERN` (line 381) |
| 286 to 304 | CODE AND CONFIGURATION REVIEW | baseline line 567 |
| 308 to 328 | DOCUMENTATION SEARCH | baseline line 598 |
| 332 to 353 | KNOWLEDGE CAPTURE | baseline line 620 |
| 635 to 645 | `groups` | baseline `groups` (already includes `subagent`) |

---

## Dropped SDD Elements

These source elements were left out because they are specific to spec-driven development or to
the SDD Assistant mode, not generic:

| Source lines | Dropped element | Reason |
|--------------|-----------------|--------|
| 95 to 113 | SDD lifecycle skill names (`sdd-*`, `task-*`, `release-*`, git and QA skills) | A generic template must not name skills of one workflow; the baseline `AVAILABLE SKILLS` tokens cover skill lists. |
| 114 to 140 | SDD lifecycle agent persona names | Replaced by the tokenized persona inventory (block 5); names are team-specific. |
| 142 to 179 | `whenToUse` SDD triggers | Trigger phrases belong to the mode author; the baseline `whenToUse` stays. |
| 357 to 505 | Five SDD workflow bodies | Replaced by one neutral skeleton (block 7). |
| 509 to 627 | Five SDD worked examples | Replaced by one neutral example skeleton (block 7). |
| various | `specs/` file names (`plan.md`, `tasks.md`, `validation.md`) | Repository convention of one project, not generic. |
| various | Task-id branch convention (`feature/<task-id>`) | Repository convention of one project. |
| various | `rules-sdd-assistant` path | Replaced by `{{RULES_DIRECTORY}}`. |

Genericity check on the added lines (prints nothing when clean):

```bash
git diff -U0 895ca4d -- templates/modes/mode-template.yaml | grep '^+' \
  | grep -E "sdd-|task-implement|task-verify|task-commit|release-prepare|release-publish|rules-sdd-assistant|/Users/|/home/" || true
```

---

## Variables / Placeholders

The enhanced template uses 123 distinct `{{TOKEN}}` tokens: 99 from the baseline and 24 added in
Phase 15. List them with:

```bash
grep -o "{{[A-Z_0-9]*}}" templates/modes/mode-template.yaml | sort -u
```

### Added tokens (24)

| Group | Token | Target line(s) |
|-------|-------|----------------|
| Gates | `{{CONFIRMATION_GATE_ACTIONS}}` | 425 |
| Gates | `{{CONFIRMATION_PROMPT}}` | 427 |
| Gates | `{{CONFIRMATION_NO_HANDLING}}` | 429 |
| Gates | `{{CONFIRMATION_EDIT_HANDLING}}` | 430 |
| Gates | `{{CONFIRMATION_YES_HANDLING}}` | 431 |
| Subagents | `{{GENERAL_SUBAGENT_NAME}}` | 438, 483 |
| Subagents | `{{SUBAGENT_DELEGATION_SCOPE}}` | 438 |
| Subagents | `{{SUBAGENT_OPENER_SENTENCE}}` | 454 |
| Timestamp | `{{DATE_COMMAND}}` | 463 |
| Personas | `{{AGENT_PERSONAS_DIRECTORY}}` | 52, 326, 446 |
| Personas | `{{AVAILABLE_AGENT_PERSONAS}}` | 333 |
| Personas | `{{AGENT_PERSONA_NAME}}` | 331 |
| Personas | `{{AGENT_PERSONA_PURPOSE}}` | 331 |
| Operating rules | `{{RULES_DIRECTORY}}` | 489 |
| Operating rules | `{{FINAL_REPORT_FIELDS}}` | 493 |
| Workflows | `{{WORKFLOW_NAME}}` | 849, 871, 876 |
| Workflows | `{{WORKFLOW_PURPOSE}}` | 851 |
| Workflows | `{{WORKFLOW_PREREQUISITES}}` | 852 |
| Workflows | `{{WORKFLOW_INPUTS}}` | 853 |
| Workflows | `{{WORKFLOW_OUTPUTS}}` | 854 |
| Workflows | `{{WORKFLOW_STAGES}}` | 857 |
| Workflows | `{{WORKFLOW_ERROR_RECOVERY}}` | 861 |
| Workflows | `{{WORKFLOW_COMPLETION_CRITERIA}}` | 863 |
| Workflows | `{{EXAMPLE_WORKFLOW_REQUEST}}` | 873 |

None of the 24 names collides with a baseline token. `{{GENERAL_SUBAGENT_NAME}}` is the name the
mode passes as the general-purpose subagent; `{{SUBAGENT_OPENER_SENTENCE}}` is the sentence every
`spawn_subagent` description must begin with.

### Baseline tokens (99, unchanged)

| Group | Tokens |
|-------|--------|
| Mode identity | `{{AGENT_SLUG}}`, `{{AGENT_NAME}}`, `{{AGENT_ICON}}`, `{{AGENT_DESCRIPTION}}` |
| Team and platform | `{{TEAM_NAME}}`, `{{TEAM_REPOSITORY}}`, `{{TEAM_PROJECTS}}`, `{{TEAM_CRITICAL_RULES}}`, `{{PLATFORM_NAME}}`, `{{PRIMARY_TEAM_CHANNEL}}`, `{{INCIDENT_CHANNEL}}`, `{{CHANGE_CHANNEL}}`, `{{ANNOUNCEMENT_CHANNEL}}`, `{{TICKETING_PLATFORM_NAME}}`, `{{PLANNING_BOARDS}}`, `{{KEY_RUNBOOKS}}`, `{{TRAINING_RESOURCES}}`, `{{CLOUD_PLATFORMS}}`, `{{CONTAINER_PLATFORMS}}`, `{{CICD_PLATFORMS}}`, `{{OBSERVABILITY_PLATFORMS}}`, `{{INCIDENT_PLATFORMS}}`, `{{IDENTITY_AND_SECRETS_PLATFORMS}}`, `{{INFRASTRUCTURE_AS_CODE_TOOLS}}`, `{{CONFIGURATION_MANAGEMENT_TOOLS}}`, `{{ACTIVE_INCIDENT_STATES}}` |
| Skills | `{{AVAILABLE_SKILLS}}`, `{{SKILLS_ROOT}}`, `{{SKILL_NAME}}`, `{{SKILL_NUMBER}}`, `{{SKILL_GROUP}}`, `{{SKILL_SUMMARY}}`, `{{SKILL_USE_CASES}}`, `{{SKILL_TRIGGER_GUIDANCE}}`, `{{SKILL_INPUT_SUMMARY}}`, `{{SKILL_SAFETY_REQUIREMENTS}}`, `{{SKILL_REFERENCE_PATH}}`, `{{SELECTED_SKILL}}`, `{{SYSTEM_SKILLS}}`, `{{SYSTEM_SKILL_PATH}}`, `{{SYSTEM_SKILL_PURPOSE}}`, `{{SYSTEM_SKILL_INVOCATION_RULE}}`, `{{INFRASTRUCTURE_SKILL}}`, `{{INFRASTRUCTURE_SKILL_NAME}}`, `{{INFRASTRUCTURE_SKILL_PATH}}`, `{{INFRASTRUCTURE_SKILL_SUMMARY}}`, `{{INFRASTRUCTURE_SKILL_USE_CASES}}`, `{{INFRASTRUCTURE_SKILL_TRIGGERS}}`, `{{INFRASTRUCTURE_SKILL_INPUTS}}`, `{{INFRASTRUCTURE_SKILL_SAFETY}}`, `{{CHANGE_MANAGEMENT_SKILL}}`, `{{CODE_REVIEW_SKILL}}`, `{{INCIDENT_SKILL}}`, `{{OBSERVABILITY_SKILL}}`, `{{SUPPORTED_SKILL_INPUT}}`, `{{SUPPORTED_OPERATION}}` |
| MCP servers | `{{AVAILABLE_MCPS}}`, `{{MCP_NAME}}`, `{{MCP_NUMBER}}`, `{{MCP_PURPOSE}}`, `{{MCP_SCOPE}}`, `{{MCP_USE_CASES}}`, `{{MCP_LIMITATIONS}}`, `{{MCP_AUTHENTICATION}}`, `{{MCP_CONFIGURATION_PATH}}`, `{{MCP_SKILL_DEPENDENCIES}}` |
| Documentation paths | `{{DOCUMENTATION_ROOT}}`, `{{RUNBOOKS_PATH}}`, `{{ONBOARDING_DOCS_PATH}}`, `{{ARCHITECTURE_DOCS_PATH}}`, `{{ENGINEERING_STANDARDS_PATH}}`, `{{OPERATIONS_DOCS_PATH}}`, `{{SECURITY_DOCS_PATH}}`, `{{SERVICE_CATALOGUE_PATH}}`, `{{KNOWLEDGE_BASE_PATH}}`, `{{INCIDENT_HISTORY_PATH}}` |
| Worked examples and request context | `{{EXAMPLE_USER_REQUEST}}`, `{{REQUEST_SUMMARY}}`, `{{COMMAND_NAME}}`, `{{PLACEHOLDER_NAME}}`, `{{REVIEW_TYPE}}`, `{{COMPLIANCE_THRESHOLD}}`, `{{FILE_PATHS}}`, `{{SERVICE_NAME}}`, `{{ENVIRONMENT}}`, `{{TARGET}}`, `{{TARGETS}}`, `{{TIME_RANGE}}`, `{{START_TIME}}`, `{{END_TIME}}`, `{{INCIDENT_PROJECT}}`, `{{CHANGE_PROJECT}}`, `{{CHANGE_DESCRIPTION}}`, `{{CHANGE_SUMMARY}}`, `{{CREATE_OR_UPDATE_CHANGE}}`, `{{IMPLEMENTATION_PLAN}}`, `{{VALIDATION_PLAN}}`, `{{ROLLBACK_PLAN}}`, `{{HANDOFF_DESTINATION}}` |

---

## Known Baseline Defect (follow-up, not repaired)

Two baseline lines in the `SPEC-DRIVEN DEVELOPMENT WORKFLOW` block lack a closing bold marker:

| Baseline line | Enhanced line | Text |
|---------------|---------------|------|
| 654 | 771 | `**STEP 2: Follow the .bob/rules/coding-style.md` |
| 656 | 773 | `**STEP 3: Apply changes` |

The `STEP 2` defect (baseline lines 654 to 657) was **preserved**: Phase 15 enhanced the template
by additions only (zero deletions against `895ca4d`), so no baseline line may be edited. All new
text works around it by adding text and never touches either line.

Follow-up: repairing the two markers is a deliberate edit of baseline text and needs an explicit
maintainer decision (see the maintenance policy). Until then the defect is tracked here and in the
Phase 15 notes.

---

## Insertion Rules (folded block scalars)

`roleDefinition`, `whenToUse`, and `customInstructions` are YAML block scalars, so inserted text
can merge into neighbouring lines. Authors who extend the template must follow these rules:

- Keep six-space indentation inside the scalars; never use tabs.
- Put one blank line before an inserted item that follows a same-indent baseline line (for
  example CRITICAL RULES item 21 after item 20), or the item merges into the previous one.
- End each inserted `====`-separated block with `====` and one blank line so it does not merge
  into the next baseline paragraph.
- Insert bottom-up so earlier anchor lines keep their numbers.
- Do not remove the `subagent` group in `groups:`; the mandatory delegation rules require it.

---

## Usage Instructions

1. Copy `mode-template.yaml` to the destination of the new mode. Never edit it in place.
2. Replace every `{{PLACEHOLDER}}` token. Confirm that no `{{` remains in the copy.
3. Keep the added blocks (delegation, persona inventory, gates, opener, timestamp rule, operating
   rules, workflow skeletons) and populate `{{AVAILABLE_AGENT_PERSONAS}}` only from persona
   files that exist.
4. Keep the `subagent` entry in `groups:`.
5. Remove baseline content that does not apply to the new mode.
6. Validate that the copy parses as YAML, using a throwaway venv with `pyyaml` that you delete
   afterwards.

---

## Maintenance Policy

- `templates/modes/mode-template.yaml` is a **generic template, not an installable
  support-troubleshooter mode**. It is not installed by `install.sh` or `install.ps1`.
- Modify it only by an explicit maintainer decision, and keep it generic.
- The legacy upstream mode snapshot in `external-references/` stays read-only frozen history.
- When the template changes, update this file (line ranges, token list, counts) and
  `templates/modes/README.md` in the same change.

---

## Validation Expectations

- `git diff --numstat 895ca4d -- templates/modes/mode-template.yaml` reports 0 deleted lines.
- The final line of `mode-template.yaml` is `      - mode` with no trailing newline.
- With every token replaced by a dummy value, the file parses as YAML with seven keys in the
  entry and a `groups` list of ten entries that includes `subagent`.
- The distinct-token count equals the 123 recorded above.
- The genericity check prints nothing.
