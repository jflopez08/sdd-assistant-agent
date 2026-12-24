# sdd-validate

Validate all SDD documents in `specs/` against the structural rules in `specs/constitution.md` and report gaps, missing required sections, and policy violations.

## What it does

Structural validator for spec-driven development document sets. Reads each document in `specs/`,
checks for required sections defined in `specs/constitution.md` and `references/validation-rules.md`,
verifies phase snapshot completeness, and enforces the file placement policy (core SDD files must
live in `specs/`, never at the project root). Produces a pass/fail report with actionable
remediation steps. Does not execute shell commands — reads file content only.

## How to invoke

```
sdd-validate
Validate my SDD docs against the constitution
Check my specs/ folder for missing sections
sdd-validate — are my spec documents correct?
Lint my spec files for compliance
Is my specs/ folder structure correct?
```

## Example output

Question: `Validate my SDD docs against the constitution`

Normal response:
> ```
> ## SDD Validation Report
> Project root: /Users/jfls/project
> Checked at:   2026-07-15
>
> ### Core Documents
> | File                  | Status   | Notes                                          |
> |-----------------------|----------|------------------------------------------------|
> | specs/requirements.md | ✅ PASS  | All required sections present                  |
> | specs/plan.md         | ❌ FAIL  | Missing section: "## Architecture Overview"    |
> | specs/tasks.md        | ✅ PASS  | All required sections present                  |
> | specs/validation.md   | ✅ PASS  | All required sections present                  |
> | specs/constitution.md | ✅ PASS  | All required sections present                  |
>
> ### Summary
> Result: ❌ FAIL — 1 error, 0 warnings
>
> ### Remediation Steps
> 1. specs/plan.md — Add a `## Architecture Overview` section.
> ```

## Workflow structure

1. **Locate `specs/`** — stops immediately if absent
2. **Inventory documents** — lists core and optional `.md` files
3. **Validate each core document** — checks required sections per `references/validation-rules.md`
4. **Validate optional documents** — same checks if files exist
5. **Validate `constitution.md` policy rules** — coding standards, architecture, agent rules, versioning, forbidden patterns, skill frontmatter
6. **Check phase snapshots** — warns (⚠️) if any `phase-XX/` subdirectory is missing files
7. **Check placement policy** — fails (❌) if core SDD files appear outside `specs/`
8. **Produce validation report** — structured table + remediation steps

## Output conventions

| Symbol | Meaning |
|--------|---------|
| ✅ PASS | Check passed — no action required |
| ❌ FAIL | Required condition not met — must be fixed before phase rotation |
| ⚠️ WARN | Advisory — does not block rotation |

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| sdd-docs | Re-initialize or repair missing SDD documents identified by the validator |
| sdd-rotate-phase | Run after all validation failures are resolved and phase rotation is needed |
| git-workflows | Commit conventions for doc-fix commits after a validation failure |
| github-cli | Check CI status as part of merge-readiness validation |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
