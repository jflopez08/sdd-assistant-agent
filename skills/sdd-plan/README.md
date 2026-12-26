# sdd-plan

Core spec-driven development (SDD) skill that owns the **living repository roadmap**
(`specs/plan.md`) and **permanent phase-scoped plans** (`specs/phases/phase-<NN>/plan.md`).

Absorbs roadmap authoring from legacy `sdd-docs` and next-phase drafting from legacy
`sdd-plan-next-phase` while aligning phase plans with the canonical `phase-file-examples/`
schema and enforcing the hard **≤ 1,000-line ceiling** (`wc -l <= 1000`) for active and new phases (frozen legacy phases exempt; `D-24`).

## Directory Structure

```text
skills/sdd-plan/
├── SKILL.md                              # Frontmatter, Mandatory Rules, 4 workflows
├── README.md                             # Human-facing overview (this file)
├── references/
│   ├── phase-plan-format.md              # phase-file-examples/plan.md schema & EC-<NN>-* rules
│   ├── schema-and-validation.md          # 3-step resolution, VR-PLAN/VR-PPLAN, line limit, splitting
│   └── troubleshooting.md                # Common failure modes and remediation
├── templates/
│   ├── roadmap-plan.md.template          # Root living specs/plan.md template
│   └── phase-plan.md.template            # Permanent specs/phases/phase-<NN>/plan.md template
└── evals/
    └── evals.json                        # Subagent-free evaluation cases
```

## Workflows

| Workflow | Purpose | Writes |
|----------|---------|--------|
| **Create** | Initialize living `specs/plan.md` roadmap (and optionally `phase-01/plan.md`) | Only after approval |
| **Plan-Next-Phase** | Read prior phase exit status + requirements + notes, draft `specs/phases/phase-<NN>/plan.md` (`Status: 🔵 Active`), register row in root `specs/plan.md` | Only after approval |
| **Update** | Patch architecture, roadmap rows, or active phase scope (refuses `🔒 Frozen` phases) | Only after approval |
| **Validate** | Read-only structural audit (`VR-PLAN-*`, `VR-PPLAN-*`) + `wc -l <= 1000` check | Never (read-only) |

## Key Invariants

- **Permanent phase paths:** Phase plans live directly at `specs/phases/phase-<NN>/plan.md`
  and transition `Status: 🔵 Active` → `Status: 🔒 Frozen` in place at phase close (no file
  moves, no root `plan.md` trimming).
- **Hard 1,000-line ceiling:** Active and new `specs/phases/phase-<NN>/plan.md` files (frozen legacy phases exempt) must satisfy
  `wc -l <= 1000`. Oversized plans halt and split into two sequential phases.
- **Deterministic 3-step resolution:** (1) explicit `--phase <NN>` or `T<N>-XX` prefix,
  (2) `Status: 🔵 Active` / `🔵 In Progress` scan, (3) legacy root fallback with migration hint.
- **Subagent-free:** Executes inline with zero subagent delegation (`DEC-P31-01`).

## Validation

```bash
./scripts/validate-skill.sh skills/sdd-plan
```
