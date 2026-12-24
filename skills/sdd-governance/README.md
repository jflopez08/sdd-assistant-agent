# sdd-governance

Create, update, and validate the three optional repo-wide SDD governance documents under `specs/`.

## What it does

Owns the lifecycle of the three optional, non-rotated governance logs that sit at the `specs/`
root alongside the five core SDD specifications:

- **`specs/decisions.md`** — append-only architectural decision record (ADR) register. Prior
  decisions are never deleted or rewritten; replacements append a new ADR and transition the old
  entry's status to `Superseded (by ...)`.
- **`specs/risk-register.md`** — project risk register with emoji statuses (`🟢 Mitigated`,
  `🟡 Monitored`, `🔵 Accepted`, `🔴 Open`, `⏸ Deferred`), Severity/Probability ratings,
  mitigating task links, and per-risk validation gates.
- **`specs/spec-index.md`** — capability map connecting `SPEC-*` entries across
  `specs/requirements.md`, `specs/plan.md`, and phase-scoped `specs/phases/phase-<NN>/` files.

Supports three operations per document: **Create** (from bundled templates), **Update** (with
strict append-only enforcement for `decisions.md`), and **Validate** (read-only checks for unique
IDs, valid statuses, required sections, and cross-references).

## How to invoke

```text
create SDD governance documents
initialize decisions.md, risk-register.md, and spec-index.md
append an ADR to specs/decisions.md
supersede DEC-012 with a new decision
add a risk to specs/risk-register.md
update spec-index.md with a new capability
validate SDD governance docs
```

## Example output

Prompt: "Validate `specs/decisions.md`, `specs/risk-register.md`, and `specs/spec-index.md`"

Response summary:

```markdown
| Document | Status | Checks Passed | Issues (ID / Line / Fix) |
|----------|--------|---------------|--------------------------|
| `specs/decisions.md` | PASS | 5/5 | None |
| `specs/risk-register.md` | WARN | 4/5 | `RSK-P33-02` still `🔴 Open` ahead of closeout |
| `specs/spec-index.md` | PASS | 5/5 | None |
```

## Bundled layout

```text
sdd-governance/
├── SKILL.md                           # LLM-facing workflow instructions
├── README.md                          # Human-facing documentation (this file)
├── references/
│   ├── governance-schemas.md          # Schemas, ID conventions, and validation checks
│   └── troubleshooting.md             # Common failure modes and remediation
├── templates/
│   ├── decisions.md.template          # Append-only ADR register template
│   ├── risk-register.md.template      # Risk register + validation gate template
│   └── spec-index.md.template         # Capability index + traceability map template
└── evals/
    └── evals.json                     # Subagent-free evaluation test cases
```

## Companion skills

| Skill | When to invoke |
|-------|---------------|
| `sdd-constitution` | Maintain normative rules in `specs/constitution.md` |
| `sdd-requirements` | Maintain project goals and constraints in `specs/requirements.md` |
| `sdd-plan` | Maintain root roadmap and `specs/phases/phase-<NN>/plan.md` |
| `sdd-tasks` | Maintain task blocks linked from risks and capability specs |
| `sdd-validation` | Maintain gate evidence in `specs/phases/phase-<NN>/validation.md` |
| `sdd-status` | Run full cross-document integrity audit and phase progress report |
| `sdd-rotate-phase` | Freeze a completed phase in place after governance closeout |

## See also

- [`SKILL.md`](./SKILL.md) — full LLM-facing instructions
- [`references/governance-schemas.md`](./references/governance-schemas.md) — schemas and checks
- [`references/troubleshooting.md`](./references/troubleshooting.md) — failure modes and fixes
