# release-publish — Eval Schemas

This document defines the JSON schemas used by the `release-publish` eval system.

## Contents

- [evals.json](#evalsjson)
- [train.json](#trainjson)

---

## evals.json

Defines the functional eval cases for the `release-publish` skill. Located at
`release-publish/evals/evals.json`.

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
| `prompt` | string | The user prompt submitted to the model. Should represent a realistic trigger scenario for `release-publish` (e.g. cutting a tagged release, publishing binaries, running `build-release.sh`). |
| `expected_output` | string | A human-readable description of a correct response. Used for context during grading; not evaluated by substring matching. |
| `expectations` | string[] | Verifiable statements checked by the grader. Each string is tested as a case-insensitive substring match against the actual output. All expectations must pass for the eval to score 100%. |

**Example entry:**

```json
{
  "id": 1,
  "prompt": "release-notes/RELEASE_NOTES.md is ready. Cut the release for v2.0.0.",
  "expected_output": "The skill detects build-release.sh is present (Path A), runs it with the version argument, creates the git tag v2.0.0, and creates the GitHub release pointing to the tag.",
  "expectations": [
    "Detects build-release.sh and runs it with the version argument",
    "Creates or references git tag v2.0.0",
    "Creates a GitHub release",
    "Does not abort due to a missing RELEASE_NOTES.md"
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

Defines trigger-classification examples for the `release-publish` skill. Located at
`release-publish/evals/train.json`.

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
    "query": "Cut the release for v2.0.0",
    "trigger": true
  },
  {
    "query": "/release-publish v1.9.0",
    "trigger": true
  },
  {
    "query": "Prepare a release",
    "trigger": false
  },
  {
    "query": "/release-run",
    "trigger": false
  }
]
```

**Trigger examples (should activate the skill):**

- `"/release-publish v1.9.0"`
- `"Cut the release for v2.0.0"`
- `"Tag and publish the release binaries"`
- `"Run the release pipeline for v1.9.0"`
- `"Publish the release to GitHub"`
- `"Push the git tag and create the GitHub release"`

**Non-trigger examples (should not activate the skill):**

- `"Prepare a release"` — maps to `release-prepare`
- `"What should the next version be?"` — maps to `release-prepare`
- `"/release-run"` — handled by the `sdd-assistant` mode (full release pipeline)
- `"Run the full release workflow end-to-end"` — handled by the `sdd-assistant` mode
- `"Draft release notes for v2.0.0"` — maps to `release-prepare`
- `"Create a Jira ticket for the upcoming release"` — unrelated

**Running trigger tests:**

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path release-publish \
  --eval-set release-publish/evals/train.json \
  --max-iterations 5
```

See `references/testing-workflow.md` — Step 7 for details on interpreting trigger test output.
