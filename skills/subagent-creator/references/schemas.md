# Subagent Creator - Data Schemas

Describes the file formats used by `scripts/grade_run.py`, `eval-viewer/generate_review.py`,
and the `evals/` directory. Use this as a reference when reading or writing these files manually,
or when debugging unexpected viewer behaviour.

## Contents

- [evals/evals.json](#evalsevalsjson)
- [evals/train.json](#evalstrainjson)
- [eval_metadata.json](#eval_metadatajson)
- [grading.json](#gradingjson)

---

## evals/evals.json

The canonical eval set for subagent-creator. Contains 6 prompts covering the main agent archetypes.

```json
{
  "skill_name": "subagent-creator",
  "evals": [
    {
      "id": 1,
      "prompt": "The task to give the skill",
      "expected_output": "Human-readable description of a passing result",
      "expectations": [
        "The YAML frontmatter contains a 'name' field in kebab-case",
        "The agent body contains 'You are the' identity opener"
      ]
    }
  ]
}
```

**Fields:**
- `id` — integer; used by `grade_run.py --eval-id` to look up the right expectations
- `prompt` — the task string passed to the skill (or to the baseline run)
- `expected_output` — human-readable description used for context in the viewer
- `expectations` — list of verifiable statements; `grade_run.py` evaluates each one against the
  produced YAML and writes a pass/fail result to `grading.json`

**Note:** Expectations are evaluated as structural checks by `grade_run.py`. Phrasing them as
declarative facts ("The YAML frontmatter contains…") rather than commands ("Include…") keeps them
readable in the viewer's assertion panel.

---

## evals/train.json

24-query trigger/no-trigger eval set used for testing the skill description's triggering accuracy.
Used by `skill-creator`'s `run_loop` script — see `references/testing-workflow.md` Step 7.

```json
[
  {
    "query": "Create an agent persona for a senior security analyst",
    "should_trigger": true
  },
  {
    "query": "What is the weather today?",
    "should_trigger": false
  }
]
```

**Fields:**
- `query` — a sample user message
- `should_trigger` — `true` if subagent-creator should activate, `false` if it should not

This file is not used by `grade_run.py` or the eval-viewer. It is only consumed by the
skill-creator trigger-optimisation tooling.

---

## eval_metadata.json

Written per eval directory, consumed by the eval-viewer to label results.

```json
{
  "eval_id": 1,
  "eval_name": "read-only-codebase",
  "prompt": "Create an agent persona for a read-only QRadar codebase explorer...",
  "expected_output": "A valid agent YAML file with tools: [read]...",
  "assertions": [],
  "baseline_contaminated": false
}
```

**Fields:**
- `eval_id` — must match an `id` in `evals/evals.json`; used by `grade_run.py` to load expectations
- `eval_name` — kebab-case label used as the directory name and displayed in the viewer
- `prompt` — copy of the prompt for display
- `expected_output` — copy of the expected output for display
- `assertions` — leave empty; `grade_run.py` populates it from `evals/evals.json`
- `baseline_contaminated` — set to `true` if running in fallback mode without clean context isolation

---

## grading.json

Written by `grade_run.py` into the run directory. Read by the eval-viewer to render the
assertion panel. **The field names must match exactly** — the viewer uses `text`, `passed`, and
`evidence`, not `name`/`met`/`details`.

```json
{
  "expectations": [
    {
      "text": "The YAML frontmatter contains a 'name' field in kebab-case",
      "passed": true,
      "evidence": "name field found: 'qradar-codebase-detective' — passes kebab-case check"
    },
    {
      "text": "The agent body contains a '## Canonical output schema' section",
      "passed": false,
      "evidence": "No heading matching 'Canonical output schema' found in agent body"
    }
  ],
  "summary": {
    "passed": 7,
    "failed": 2,
    "total": 9,
    "pass_rate": 0.78
  }
}
```

**Fields:**
- `expectations[].text` — the expectation string from `evals.json` (verbatim)
- `expectations[].passed` — boolean
- `expectations[].evidence` — one sentence explaining why it passed or failed; shown in the viewer
- `summary.pass_rate` — float 0–1; used in the benchmark tab

**If you're writing `grading.json` manually** (e.g., for the baseline in fallback mode), use the
same shape. A missing or differently-named field will render as blank in the assertion panel.

---

## Viewer field dependencies

The eval-viewer reads these exact paths when building the review page:

| Viewer element | Source file | Field |
|----------------|-------------|-------|
| Eval label | `eval_metadata.json` | `eval_name` |
| Prompt display | `eval_metadata.json` | `prompt` |
| Expected output | `eval_metadata.json` | `expected_output` |
| Assertion text | `grading.json` | `expectations[].text` |
| Pass/fail colour | `grading.json` | `expectations[].passed` |
| Evidence tooltip | `grading.json` | `expectations[].evidence` |
| Aggregate pass rate | `grading.json` | `summary.pass_rate` |
| Contamination warning | `eval_metadata.json` | `baseline_contaminated` |
