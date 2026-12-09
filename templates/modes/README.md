# Mode Templates

This directory holds the mode templates for the repository. It contains two files and this README:

- [`mode-template.yaml`](mode-template.yaml): the generic orchestrator template.
- [`mode-template.yaml.doc.md`](mode-template.yaml.doc.md): the provenance and token documentation
  for the template.

## Status

`mode-template.yaml` is a **generic orchestrator template**. It is **not** a supported
support-troubleshooter mode and must not be installed or used as one.

- It was added during the PR #26 review (T01-27).
- Phase 15 enhanced it by **additions only** (zero lines deleted against baseline `895ca4d`), by
  maintainer decision. The additions are generic: confirmation gates, mandatory subagent
  delegation, an agent persona inventory, orchestrator operating rules, and structured workflow
  skeletons.
- Its content describes a generic orchestrator (the baseline is an SRE and Platform Engineering
  one), not the support-troubleshooter domain.
- Its provenance, the block additions, the dropped SDD elements, and the known baseline defect are
  recorded in [`mode-template.yaml.doc.md`](mode-template.yaml.doc.md).

## Purpose

Use the template as a starting point when you author a **new** orchestrator mode for a team or
platform. Copy it to a new location, then replace every placeholder token. Never edit it in place
to produce a mode.

## Placeholders

The template uses `{{PLACEHOLDER}}` tokens (123 distinct tokens on 911 lines at the time of
writing: 99 baseline tokens and 24 added in Phase 15; `wc -l` prints 910 because the last line has
no trailing newline). Common groups:

| Group | Example tokens |
|-------|----------------|
| Mode identity | `{{AGENT_SLUG}}`, `{{AGENT_NAME}}`, `{{AGENT_ICON}}`, `{{AGENT_DESCRIPTION}}` |
| Team and platform | `{{TEAM_NAME}}`, `{{PLATFORM_NAME}}`, `{{TEAM_REPOSITORY}}`, `{{TEAM_CRITICAL_RULES}}` |
| Skills and MCP servers | `{{AVAILABLE_SKILLS}}`, `{{AVAILABLE_MCPS}}`, `{{SKILL_NAME}}`, `{{SKILLS_ROOT}}` |
| Documentation paths | `{{DOCUMENTATION_ROOT}}`, `{{RUNBOOKS_PATH}}`, `{{ONBOARDING_DOCS_PATH}}` |
| Confirmation gates | `{{CONFIRMATION_GATE_ACTIONS}}`, `{{CONFIRMATION_PROMPT}}`, `{{CONFIRMATION_NO_HANDLING}}`, `{{CONFIRMATION_EDIT_HANDLING}}`, `{{CONFIRMATION_YES_HANDLING}}` |
| Subagent delegation | `{{GENERAL_SUBAGENT_NAME}}`, `{{SUBAGENT_DELEGATION_SCOPE}}`, `{{SUBAGENT_OPENER_SENTENCE}}` |
| Agent personas | `{{AGENT_PERSONAS_DIRECTORY}}`, `{{AVAILABLE_AGENT_PERSONAS}}`, `{{AGENT_PERSONA_NAME}}`, `{{AGENT_PERSONA_PURPOSE}}` |
| Orchestrator rules | `{{DATE_COMMAND}}`, `{{RULES_DIRECTORY}}`, `{{FINAL_REPORT_FIELDS}}` |
| Structured workflows | `{{WORKFLOW_NAME}}`, `{{WORKFLOW_PURPOSE}}`, `{{WORKFLOW_STAGES}}`, `{{WORKFLOW_ERROR_RECOVERY}}`, `{{EXAMPLE_WORKFLOW_REQUEST}}` |

To list and count the tokens in the current file:

```bash
grep -o "{{[A-Z_0-9]*}}" templates/modes/mode-template.yaml | sort -u
grep -o "{{[A-Z_0-9]*}}" templates/modes/mode-template.yaml | sort -u | wc -l
```

The full token list with target line numbers is in
[`mode-template.yaml.doc.md`](mode-template.yaml.doc.md).

## Usage

1. Copy `mode-template.yaml` to the destination for the new mode.
2. Replace every `{{PLACEHOLDER}}` token and remove baseline content that does not apply.
3. Keep the mandatory subagent blocks (the delegation rule, the subagent opener, and the
   persona inventory) and populate `{{AVAILABLE_AGENT_PERSONAS}}` only from persona files that
   exist.
4. Never remove the `subagent` entry from `groups:`; the mandatory delegation rules require it.
5. Confirm no `{{` remains in the copy.
6. Validate that the YAML parses, using a throwaway venv with `pyyaml` that you delete afterwards.

## Maintenance policy

- Phase 15 is the recorded maintainer decision that enhanced `mode-template.yaml`. Any further
  change needs a new explicit maintainer decision and must be additive-only (no baseline line
  deleted or edited).
- Keep the template generic. Do not adapt it to support-troubleshooter.
- When the template changes, update this README and
  [`mode-template.yaml.doc.md`](mode-template.yaml.doc.md) in the same change (token count, line
  count, and file list).
- The support-troubleshooter mode is [`modes/support-troubleshooter.yaml`](../../modes/support-troubleshooter.yaml).
  It is an empty placeholder today. The future workflow-merge phase will author it.
