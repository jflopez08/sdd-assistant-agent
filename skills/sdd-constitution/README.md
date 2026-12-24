# sdd-constitution

Create, update, and structurally validate `specs/constitution.md` for a spec-driven development
(SDD) project.

## What it does

Manages the project's single normative governance document at `specs/constitution.md` across three
workflows:

- **Create:** Initializes `specs/constitution.md` from `templates/constitution.md.template`,
  pre-populated with coding, architecture, tooling, security, testing, PR, agent, versioning, and
  §2.6 permanent phase-layout rules (`specs/phases/phase-<NN>/`, freeze-in-place rotation, 3-step
  phase resolution, and the mandatory `≤ 1,000`-line cap on phase `plan.md` and `tasks.md`).
- **Update:** Applies minimal targeted amendments with mandatory maintainer approval via
  `ask_followup_question` before modifying **§7 (Agent Rules)** or **§8 (Versioning & Release)**,
  and updates both the `**Version:**` header and dated Version History table.
- **Validate:** Runs a read-only structural and §2.6 compliance check (`VR-CONST-*` rules) and
  reports gaps, placement violations, placeholder leftovers, and version-history drift.

## How to invoke

```text
Create specs/constitution.md for my new project
Update specs/constitution.md to add a linting rule
Amend §7 Agent Rules in specs/constitution.md
Validate specs/constitution.md for compliance
Check if our constitution includes the §2.6 phase layout rules
```

## Workflows

| Mode | Mutates `specs/constitution.md`? | Key Guard |
|------|----------------------------------|-----------|
| Create | Yes (new file only) | Refuses to overwrite an existing file without explicit confirmation |
| Update | Yes (targeted patch) | Explicit approval required for §7 / §8 changes; bumps version + dated history row |
| Validate | No (read-only) | Reports `VR-CONST-*` pass/fail/warn checks with concrete remediation |

## Example output

Prompt: *"Validate specs/constitution.md for compliance"*

```markdown
## Constitution Validation Report
**Target:** specs/constitution.md
**Result:** ✅ PASS — 0 errors, 0 warnings

| Check | Rule ID | Status | Notes |
|-------|---------|--------|-------|
| Placement policy | VR-CONST-06 | ✅ PASS | Located only at specs/constitution.md |
| §2.6 Phase layout & 1,000-line cap | VR-CONST-09 | ✅ PASS | Permanent layout, freeze-in-place, 3-step resolution, and line cap present |
| Version History sync | VR-CONST-10 | ✅ PASS | Header version 1.0 matches latest history row |
```

## Directory layout

```text
sdd-constitution/
├── SKILL.md                               # Agent-facing instructions
├── README.md                              # Human-facing overview (this file)
├── evals/
│   └── evals.json                         # Test cases for Create, Update, Validate
├── references/
│   ├── schema-and-validation.md           # VR-CONST-* rules, §2.6 checks, report template
│   └── troubleshooting.md                 # Failure modes and remediation
└── templates/
    └── constitution.md.template           # Starter template with §1–§10 and §2.6
```

## Related skills

| Skill | When to invoke |
|-------|---------------|
| `sdd-requirements` | Next step after creating `specs/constitution.md` |
| `sdd-governance` | Log ADRs in `specs/decisions.md` accompanying constitution amendments |
| `sdd-plan` | Create `specs/plan.md` and `specs/phases/phase-<NN>/plan.md` |
| `sdd-tasks` | Add retroactive compliance tasks to the active `specs/phases/phase-<NN>/tasks.md` |
| `sdd-status` | Run full cross-document validation and progress audit across `specs/` |

## See also

- [`SKILL.md`](./SKILL.md) — full agent-facing instructions
