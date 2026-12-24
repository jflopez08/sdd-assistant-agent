# sdd-validation

Core spec-driven development (SDD) skill that owns **permanent phase-scoped validation files**
(`specs/phases/phase-<NN>/validation.md`).

Aligns gate tracking with the canonical `phase-file-examples/validation.md` schema: mapping
`V<NN>-*` gates to `EC-<NN>-*` exit criteria and `T<N>-*` tasks, separating Pre-tag and
Release marking points, enforcing `re-run` vs. `cited` evidence labels, using the
bracket-form `"✅ PAS[S]"` grep convention to prevent self-matching, and keeping header and
Gate Coverage Summary counts synchronized.

## Directory Structure

```text
skills/sdd-validation/
├── SKILL.md                               # Frontmatter, Mandatory Rules, 3 workflows
├── README.md                              # Human-facing overview (this file)
├── references/
│   ├── gate-schema-and-evidence.md        # 3-step resolution, schema, mapping, evidence, VR-VAL-*
│   └── troubleshooting.md                 # Common failure modes and remediation
├── templates/
│   └── phase-validation.md.template       # Permanent specs/phases/phase-<NN>/validation.md template
└── evals/
    └── evals.json                         # Subagent-free evaluation cases
```

## Workflows

| Workflow | Purpose | Writes |
|----------|---------|--------|
| **Create** | Derive `specs/phases/phase-<NN>/validation.md` from `plan.md` (`EC-<NN>-*`) and `tasks.md` (`T<N>-*`) | Only after approval |
| **Update** | Record `re-run` or `cited` evidence for Pre-tag vs. Release gates and sync header + summary counts (refuses `🔒 Frozen` phases) | Only after approval |
| **Validate** | Read-only audit of `VR-VAL-*` schema, `EC`/`T`/`V` traceability, bracket-form `"✅ PAS[S]"` counts, evidence labels, and summary parity | Never (read-only) |

## Key Invariants

- **Permanent phase paths:** Validation files live directly at
  `specs/phases/phase-<NN>/validation.md` and transition `Status: 🔵 Active` →
  `Status: 🔒 Frozen` in place at phase close (no file moves).
- **Two marking points:** Pre-tag gates must all show `✅ PASS` before creating the release
  tag; Release gates are marked `✅ PASS` only after publication and closeout verification.
- **Labelled evidence:** Every Evidence Section entry is explicitly labelled `re-run` or
  `cited` with an ISO date from `date +%Y-%m-%d` and verified output.
- **Bracket-form grep convention:** Gate-counting greps use `"✅ PAS[S]"` so a gate row
  quoting its own evidence command never self-matches.
- **Subagent-free:** Executes inline with zero subagent delegation (`DEC-P31-01`).

## Validation

```bash
./scripts/validate-skill.sh skills/sdd-validation
```
