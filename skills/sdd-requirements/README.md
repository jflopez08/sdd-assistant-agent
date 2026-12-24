# sdd-requirements

Create, update, and validate `specs/requirements.md` — the living repo-wide "Why" document in the
8-skill SDD lifecycle.

## What it does

Owns `specs/requirements.md` across three workflows:

- **Create** — drafts a complete `specs/requirements.md` from `templates/requirements.md.template`
  covering Problem Statement, Users & Personas, Measurable Goals (Functional and Non-Functional),
  Non-Goals, Assumptions & Constraints, Success Criteria, and Open Questions.
- **Update** — applies targeted edits while gating scope changes (goals, non-goals, constraints,
  and success targets) behind explicit `ask_followup_question` confirmation.
- **Validate** — runs all `VR-REQ-01`–`VR-REQ-05` required checks and `VR-REQ-A01`–`VR-REQ-A04`
  advisory checks, verifies placement inside `specs/`, checks goal measurability, and produces a
  structured validation report.

`specs/requirements.md` is never rotated into `specs/phases/phase-<NN>/`. When all required
`VR-REQ-*` rules pass, this skill hands off to `sdd-plan`.

## How to invoke

```text
Create specs/requirements.md for my new project
Update specs/requirements.md to add a new goal and non-goal
Validate my requirements.md against VR-REQ rules
Check if my goals and success criteria are measurable
Fix my misplaced requirements.md at the project root
```

## Example output

Prompt: `Validate my requirements.md against VR-REQ rules`

```markdown
## Requirements Validation Report

- **Target:** `specs/requirements.md`
- **Checked on:** 2026-12-23
- **Result:** PASS WITH WARNINGS

| Rule ID | Check | Status | Notes |
|---------|-------|--------|-------|
| VR-REQ-04 | File present | PASS | Found `specs/requirements.md` |
| VR-REQ-05 | Placement policy | PASS | No stray `requirements.md` outside `specs/` |
| VR-REQ-01 | Problem Statement | PASS | Non-empty section present |
| VR-REQ-02 | Goals | PASS | Functional and non-functional goals present |
| VR-REQ-03 | Users / Personas | PASS | Primary user personas defined |
| VR-REQ-A01 | Non-Goals | PASS | 2 non-goals listed |
| VR-REQ-A02 | Success Criteria | WARN | Criteria lack explicit verification commands |
| VR-REQ-A03 | Assumptions & Constraints | PASS | Constraints listed separately |
| VR-REQ-A04 | Open Questions | PASS | No blocking open questions |

### Remediation
- Add a concrete command or test check to each row in `## Success Criteria`.
```

## Directory contents

| Path | Purpose |
|------|---------|
| `SKILL.md` | Agent-facing skill definition and Create / Update / Validate workflows |
| `README.md` | Human-facing overview (this file) |
| `references/schema-and-validation.md` | Full `VR-REQ-*` rule catalog, section schema, and report format |
| `references/troubleshooting.md` | Common failure modes and remediation steps |
| `templates/requirements.md.template` | Canonical starter template for `specs/requirements.md` |
| `evals/evals.json` | Evaluation cases covering Create, Update, Validate, and edge cases |

## Hand-off & related skills

| Skill | Relationship |
|-------|-------------|
| `sdd-constitution` | Upstream governance rules informing constraints in `specs/requirements.md` |
| `sdd-plan` | Next skill — consumes goals, constraints, and success criteria for roadmap phases |
| `sdd-governance` | Records approved scope-change decisions in `specs/decisions.md` |
| `sdd-status` | Runs cross-document consistency audits across all `specs/` files |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
- [`references/schema-and-validation.md`](./references/schema-and-validation.md) — `VR-REQ-*` rule table
- [`references/troubleshooting.md`](./references/troubleshooting.md) — troubleshooting guide
