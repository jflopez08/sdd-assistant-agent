# sdd-rotate-phase — Eval Schemas

This document defines the JSON schemas used by the `sdd-rotate-phase` eval system.

## Contents

- [evals.json](#evalsjson)
- [train.json](#trainjson)

---

## evals.json

Defines the functional eval cases for the `sdd-rotate-phase` skill. Located at
`sdd-rotate-phase/evals/evals.json`.

Each entry represents a single prompt-based test case with expected behaviors that the
grader checks against the actual model output.

```json
[
  {
    "id": 1,
    "prompt": "User's example prompt for the skill",
    "expected_output": "Human-readable description of what a correct response looks like",
    "expectations": [
      "Specific verifiable statement about the output",
      "Another verifiable statement"
    ]
  }
]
```

**Fields:**

| Field | Type | Description |
|-------|------|-------------|
| `id` | integer | Unique identifier for the eval case. Used by `grade-skill-evals.py` to match run output to the correct expectations. |
| `prompt` | string | The user prompt submitted to the model. Should represent a realistic trigger scenario. |
| `expected_output` | string | A human-readable description of a correct response. Used for context during grading; not evaluated by substring matching. |
| `expectations` | string[] | Verifiable statements checked by the grader. Each string is tested as a case-insensitive substring match against the actual output. All expectations must pass for the eval to score 100%. |

**Example entry:**

```json
{
  "id": 1,
  "prompt": "We've finished all the tasks in Phase 1 of our SDD project. The tasks.md shows every item checked off and the validation criteria are all met. Rotate phase 1 and prepare everything for Phase 2.",
  "expected_output": "A complete phase rotation: specs/phases/phase-01/ snapshot directory created with plan.md, tasks.md, validation.md, and notes.md frozen inside it. specs/phases/README.md updated or created with a Phase 01 row. CHANGELOG.md left untouched (owned solely by release-prepare). specs/tasks.md and specs/validation.md cleared and replaced with Phase 02 stubs. specs/plan.md updated to mark Phase 01 as complete.",
  "expectations": [
    "specs/phases/phase-01/ directory is created — not phases/phase-01/ at the project root",
    "specs/phases/phase-01/tasks.md is written with the frozen Phase 01 task list",
    "specs/phases/phase-01/validation.md is written with the frozen Phase 01 validation content",
    "specs/phases/phase-01/plan.md is written with the Phase 01 excerpt from specs/plan.md",
    "specs/phases/phase-01/notes.md is written with a summary, deviations, lessons learned, and follow-ups",
    "specs/phases/README.md is created or appended with a Phase 01 row",
    "CHANGELOG.md is left untouched (owned solely by release-prepare)",
    "specs/tasks.md is replaced with a Phase 02 stub header",
    "specs/validation.md is replaced with a Phase 02 stub header",
    "specs/plan.md Phase 01 status is updated to '✅ Complete'"
  ]
}
```

**Grading behaviour:**

The grader (`scripts/grade-skill-evals.py`) applies case-insensitive substring matching to
each string in `expectations`. A case scores 100% only when every expectation matches. Exit
code `2` is returned if any case scores below 100% — useful for CI fail-fast.

See `references/testing-workflow.md` for how to run eval cases end-to-end.

---

## train.json

Defines trigger-classification examples for the `sdd-rotate-phase` skill. Located at
`sdd-rotate-phase/evals/train.json`.

Each entry is a query/trigger pair used to test whether the skill activates on the right
prompts and stays silent on unrelated ones. This exercises the `description` field in the
SKILL.md frontmatter.

```json
[
  {
    "query": "Example user query",
    "trigger": true
  }
]
```

**Fields:**

| Field | Type | Description |
|-------|------|-------------|
| `query` | string | A realistic user query. Written as a natural-language request, not a synthetic test case. |
| `trigger` | boolean | `true` if the skill should activate on this query; `false` if it should not. |

**Example entries:**

```json
[
  {
    "query": "We've finished all the tasks in Phase 2. Rotate the phase and prepare Phase 3.",
    "trigger": true
  },
  {
    "query": "/sdd-rotate-phase",
    "trigger": true
  },
  {
    "query": "Fix the authentication bug in my login module",
    "trigger": false
  },
  {
    "query": "Create SDD docs and plan.md for a new project from scratch",
    "trigger": false
  }
]
```

**Trigger examples (should activate the skill):**

- `"We've finished all the tasks in Phase 2. Rotate the phase and prepare Phase 3."`
- `"/sdd-rotate-phase"`
- `"Complete the current phase and start the next one"`
- `"Snapshot phase 01 and prepare phase 02"`
- `"Rotate phase 03 of the SDD project"`
- `"Phase 1 is complete — freeze the artifacts, update phase history, and prepare Phase 2"`
- `"I want to rotate the phase and carry forward two incomplete tasks to the next one"`

**Non-trigger examples (should not activate the skill):**

- `"Fix the authentication bug in my login module"`
- `"Write a Python script to parse CSV files"`
- `"Create SDD docs and plan.md for a new project from scratch"`
- `"Initialize the specs/ folder with requirements.md and constitution.md"`
- `"Review my pull request and suggest improvements"`
- `"Summarize this meeting transcript"`

**Running trigger tests:**

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path sdd-rotate-phase \
  --eval-set sdd-rotate-phase/evals/train.json \
  --max-iterations 5
```

See `references/testing-workflow.md` — Step 7 for details on interpreting trigger test output.
