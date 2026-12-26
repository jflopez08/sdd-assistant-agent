# sdd-tasks

Core spec-driven development (SDD) skill that owns **permanent phase-scoped task files**
(`specs/phases/phase-<NN>/tasks.md`).

Absorbs deliverable decomposition, leveled-BFS topological ordering, and cycle detection from
legacy `sdd-populate-tasks` while aligning task files with the canonical
`phase-file-examples/tasks.md` schema and enforcing the hard **≤ 1,000-line ceiling**
(`wc -l <= 1000`) for active and new phases (frozen legacy phases exempt; `D-24`).

## Directory Structure

```text
skills/sdd-tasks/
├── SKILL.md                          # Frontmatter, Mandatory Rules, 3 workflows
├── README.md                         # Human-facing overview (this file)
├── references/
│   ├── task-ordering-guide.md        # Dependency sources, leveled BFS, cycle detection, examples
│   ├── schema-and-validation.md      # 3-step resolution, VR-TASKS-* rules, line limit, splitting
│   └── troubleshooting.md            # Common failure modes and remediation
├── templates/
│   ├── phase-tasks.md.template       # Permanent specs/phases/phase-<NN>/tasks.md template
│   └── task-block.md                 # Single task block template with Task record
└── evals/
    └── evals.json                    # Subagent-free evaluation cases
```

## Workflows

| Workflow | Purpose | Writes |
|----------|---------|--------|
| **Create / Populate** | Translate `specs/phases/phase-<NN>/plan.md` into a topologically ordered `specs/phases/phase-<NN>/tasks.md` (`Status: 🔵 Active`) | Only after approval |
| **Update** | Mark tasks `[x]` only after implementation and validation pass, record `**Task record:**`, or apply scoped edits (refuses `🔒 Frozen` phases) | Only after approval |
| **Validate** | Read-only structural audit (`VR-TASKS-*`), topological sort + cycle check, index/body parity, and `wc -l <= 1000` check | Never (read-only) |

## Key Invariants

- **Permanent phase paths:** Task files live directly at `specs/phases/phase-<NN>/tasks.md`
  and transition `Status: 🔵 Active` → `Status: 🔒 Frozen` in place at phase close (no file
  moves).
- **Hard 1,000-line ceiling:** Active and new `specs/phases/phase-<NN>/tasks.md` files (frozen legacy phases exempt) must satisfy
  `wc -l <= 1000`. Oversized task lists halt and tighten or split into two sequential phases.
- **Strict topological order & cycle detection:** Leveled BFS orders Tier 0 first with zero
  forward references and halts immediately on any cycle.
- **Evidence-gated completion:** Both Task Index and body checkboxes flip to `[x]` only after
  implementation + `**Validation:**` pass, paired with a dated `**Task record:**` line.
- **Subagent-free:** Executes inline with zero subagent delegation (`DEC-P31-01`).

## Validation

```bash
./scripts/validate-skill.sh skills/sdd-tasks
```
