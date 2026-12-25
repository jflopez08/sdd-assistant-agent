# release-prepare — Eval Schemas

This document defines the JSON schemas used by the `release-prepare` eval system.

## Contents

- [evals.json](#evalsjson)
- [train.json](#trainjson)

---

## evals.json

Defines the functional eval cases for the `release-prepare` skill. Located at
`release-prepare/evals/evals.json`.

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
| `prompt` | string | The user prompt submitted to the model. Should represent a realistic trigger scenario for `release-prepare` (e.g. first release, semver bump decision, changelog drafting). |
| `expected_output` | string | A human-readable description of a correct response. Used for context during grading; not evaluated by substring matching. |
| `expectations` | string[] | Verifiable statements checked by the grader. Each string is tested as a case-insensitive substring match against the actual output. All expectations must pass for the eval to score 100%. |

**Example entry:**

```json
{
  "id": 1,
  "prompt": "I'm preparing the very first release of this skill repo. It has no tags yet. Help me prepare a release.",
  "expected_output": "The skill detects PROJECT_TYPE=skill-repo, reads git log from the beginning (no prior tag), proposes an initial version (e.g. v1.0.0), drafts release-notes/RELEASE_NOTES.md in Keep a Changelog format with a version heading and at least one section (Added or Changed), writes the VERSION file, and hands off to release-publish.",
  "expectations": [
    "Detects PROJECT_TYPE=skill-repo by finding at least one SKILL.md file",
    "Handles the absence of any git tags by running git log --oneline without a range",
    "Proposes an initial version (e.g. v1.0.0) and explains the MINOR bump rationale",
    "Creates release-notes/RELEASE_NOTES.md starting with a conforming ## [vX.Y.Z] - YYYY-MM-DD heading",
    "RELEASE_NOTES.md contains at least one valid section (### Added, ### Changed, etc.) with at least one bullet",
    "VERSION file is written with the plain version string (no v prefix)",
    "Hands off to release-publish and prints the proposed version prominently",
    "Does not crash or produce an error when no prior tag exists"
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

Defines trigger-classification examples for the `release-prepare` skill. Located at
`release-prepare/evals/train.json`.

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
    "query": "Prepare a release",
    "trigger": true
  },
  {
    "query": "What should the next version be?",
    "trigger": true
  },
  {
    "query": "cut a release",
    "trigger": false
  },
  {
    "query": "Tag and publish the release",
    "trigger": false
  }
]
```

**Trigger examples (should activate the skill):**

- `"Prepare a release"`
- `"What should the next version be?"`
- `"Draft release notes for everything since v1.8.0"`
- `"We finished a workstream, time to tag a release"`
- `"What's changed since the last tag?"`
- `"Help me decide whether this should be a minor or patch release"`

**Non-trigger examples (should not activate the skill):**

- `"cut a release"` — maps to `release-publish` or the `sdd-assistant` mode
- `"Tag and publish the release"` — maps to `release-publish`
- `"/release-run"` — handled by the `sdd-assistant` mode (full release pipeline)
- `"Push the git tag and create the GitHub release"` — maps to `release-publish`
- `"Create a Jira ticket for the upcoming release"` — unrelated
- `"Write a PR description for the feature branch"` — unrelated

**Running trigger tests:**

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path release-prepare \
  --eval-set release-prepare/evals/train.json \
  --max-iterations 5
```

See `references/testing-workflow.md` — Step 7 for details on interpreting trigger test output.
