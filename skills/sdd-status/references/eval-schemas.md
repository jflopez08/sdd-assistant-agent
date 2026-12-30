# sdd-status — Eval Schemas

This document defines the JSON schemas used by the `sdd-status` eval system.

## Contents

- [evals.json](#evalsjson)
- [train.json](#trainjson)

---

## evals.json

Defines the functional eval cases for the `sdd-status` skill. Located at
`sdd-status/evals/evals.json`.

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
  "prompt": "I've been working on T3-04 for the last hour. It's about halfway done — the API layer is complete but tests aren't written yet. Commit what I have so far and update the project status.",
  "expected_output": "The skill reads git status, marks T3-04 as in-progress ([-]) in specs/tasks.md, leaves CHANGELOG.md untouched (owned solely by release-prepare), stages all changes with git add ., commits with a conventional message (e.g. feat(api): partial T3-04 — API layer complete, tests pending), and pushes. The final report shows branch, commit SHA, changed files, and phase summary.",
  "expectations": [
    "The skill runs git status --short before making changes",
    "specs/tasks.md is updated to mark the in-progress task as [-] not [x]",
    "CHANGELOG.md is left untouched (owned solely by release-prepare)",
    "The commit message uses conventional commit format with a relevant scope",
    "The commit subject does not exceed 72 characters",
    "git add . is used to stage all pending changes",
    "git push is executed after the commit",
    "The final report includes branch name, short commit SHA, list of changed files, and phase task counts"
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

Defines trigger-classification examples for the `sdd-status` skill. Located at
`sdd-status/evals/train.json`.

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
    "query": "/sdd-status",
    "trigger": true
  },
  {
    "query": "Update the project status and commit progress",
    "trigger": true
  },
  {
    "query": "Run task T4-06 end to end",
    "trigger": false
  },
  {
    "query": "Rotate the current SDD phase and snapshot the docs",
    "trigger": false
  }
]
```

**Trigger examples (should activate the skill):**

- `"/sdd-status"`
- `"Update the project status and commit progress"`
- `"Sync SDD docs and push a status commit"`
- `"Commit my SDD progress with a status update"`
- `"I finished a couple of steps on T3-04 — update tasks.md and push a progress checkpoint"`
- `"Mark T4-02 as in-progress in tasks.md and commit"`
- `"Push a status snapshot so the team can see where we are"`
- `"/sdd-status \"feat(api): partial T3-07 — endpoint wired, tests pending\""`

**Non-trigger examples (should not activate the skill):**

- `"Run task T4-06 end to end"`
- `"Complete the full task workflow for T03-01 end-to-end"`
- `"Rotate the current SDD phase and snapshot the docs"`
- `"Create a new skill for analyzing customer feedback"`
- `"Review my pull request and suggest improvements"`
- `"Write a Python script to parse CSV files"`
- `"What is the difference between a skill and a mode in Bob?"`

**Running trigger tests:**

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path sdd-status \
  --eval-set sdd-status/evals/train.json \
  --max-iterations 5
```

See `references/testing-workflow.md` — Step 7 for details on interpreting trigger test output.
