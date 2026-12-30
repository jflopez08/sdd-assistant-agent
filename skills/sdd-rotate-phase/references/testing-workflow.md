# sdd-rotate-phase — Testing Workflow

This workflow is for validating the `sdd-rotate-phase` skill with formal, iterative eval runs
(typically 30–60 minutes). It connects the eval prompts in `evals/evals.json`, the grader
in `scripts/grade-skill-evals.py`, and the review UI in `scripts/eval-viewer/` into a
coherent improvement loop.

Only use this if you want to iterate on the skill itself — if you just want to help a user
complete a phase rotation, work directly from the SKILL.md steps.

## Contents

- [When to Use Testing](#when-to-use-testing)
- [Workflow Overview](#workflow-overview)
- [Step 1: Choose Eval Prompts](#step-1-choose-eval-prompts)
- [Step 2: Workspace Setup](#step-2-workspace-setup)
- [Step 3: Run the Evals](#step-3-run-the-evals)
- [Step 4: Grade the Outputs](#step-4-grade-the-outputs)
- [Step 5: Aggregate and Review](#step-5-aggregate-and-review)
- [Step 6: Read Feedback and Iterate](#step-6-read-feedback-and-iterate)
- [Step 7: Trigger Testing](#step-7-trigger-testing)

---

## When to Use Testing

- You've changed SKILL.md and want to verify the edits don't break the output contract
- You're investigating why the skill produces inconsistent phase rotation structures across runs
- You want quantitative before/after evidence for a skill improvement
- The user explicitly asked for eval-driven iteration

For quick one-off reviews of a phase rotation, skip this and do a manual smoke test
using the verification steps in SKILL.md directly.

---

## Workflow Overview

1. Choose which evals to run from `evals/evals.json`
2. Create a workspace directory outside the skill repo
3. Run each prompt with-skill and without-skill
4. Grade outputs with `scripts/grade-skill-evals.py`
5. Launch the review UI with `scripts/eval-viewer/generate_review.py`
6. Read feedback, improve SKILL.md, repeat
7. (Optional) Run trigger tests against `evals/train.json`

---

## Step 1: Choose Eval Prompts

The 6 prompts in `evals/evals.json` cover the main usage patterns for the `sdd-rotate-phase` skill:

| ID | What it tests |
|----|---------------|
| 1  | Standard rotation — Phase 1 fully complete, all snapshot files created and living docs updated |
| 2  | Explicit phase number argument — `/sdd-rotate-phase 03` targets the correct phase |
| 3  | Incomplete tasks — skill detects T2-05 and T2-08, pauses to confirm, carries them forward |
| 4  | Version tag — phase rotation includes a `v1.0.0` git tag alongside the standard steps |
| 5  | Wrong placement rejection — user asks for root-level `phases/` directory; skill refuses |
| 6  | Living document exclusion — user asks to rotate `requirements.md`, `constitution.md`, `decisions.md`; skill refuses |

For a quick iteration cycle, run eval 1 + eval 5 (fastest to grade, most diagnostic).
For a thorough cycle, run all six.

---

## Step 2: Workspace Setup

Create a workspace directory **outside** the skill repo to avoid permission prompts:

```
<your-projects-dir>/
└── sdd-rotate-phase-workspace/
    └── iteration-1/
        ├── eval-1-standard-rotation/
        │   ├── with_skill/outputs/
        │   ├── without_skill/outputs/
        │   └── eval_metadata.json
        ├── eval-5-wrong-placement-rejection/
        │   ├── with_skill/outputs/
        │   ├── without_skill/outputs/
        │   └── eval_metadata.json
        └── benchmark.json        ← produced by grade-skill-evals.py
```

Create directories as you go; don't stub them all upfront.

For each eval, write an `eval_metadata.json` before running:

```json
{
  "eval_id": 1,
  "eval_name": "standard-rotation",
  "prompt": "<copy prompt from evals.json>",
  "expected_output": "<copy expected_output from evals.json>",
  "assertions": []
}
```

The `assertions` field stays empty here — `grade-skill-evals.py` pulls expected behaviors
from `evals/evals.json` automatically using `eval_id` to match.

---

## Step 3: Run the Evals

Run each prompt twice: once with the `sdd-rotate-phase` skill loaded (with-skill) and once in a
clean context without it (without-skill). The without-skill run gives a baseline to compare against.

Save each run's full response as `response.md` inside the appropriate output directory:

```
eval-1-standard-rotation/with_skill/outputs/response.md
eval-1-standard-rotation/without_skill/outputs/response.md
```

For eval 5 (wrong-placement rejection), the expected with-skill output is a refusal — no snapshot
files created at the root. Save the refusal text as `response.md`. A successful with-skill run on
eval 5 produces **no files at `phases/phase-01/`**; any root-level placement is a regression.

Collect the actual output as a JSON run file before grading:

```json
[
  {
    "id": 1,
    "prompt": "<prompt from evals.json>",
    "actual_output": "<full response text>",
    "expected_behaviors": [
      "specs/phases/phase-01/ directory is created — not phases/phase-01/ at the project root",
      "specs/phases/phase-01/tasks.md is written with the frozen Phase 01 task list"
    ]
  }
]
```

Save this as `run.json` inside `eval-1-standard-rotation/with_skill/`.

---

## Step 4: Grade the Outputs

Run `grade-skill-evals.py` against each with-skill run file. It checks `actual_output` against
each expected behavior using deterministic substring matching (no LLM calls) and writes
`grading.json`.

```bash
# Grade a single eval run
python scripts/grade-skill-evals.py \
  --input <workspace>/iteration-1/eval-1-standard-rotation/with_skill/run.json \
  --output <workspace>/iteration-1/eval-1-standard-rotation/with_skill/grading.json

# Dry run — previews what would be graded without writing output
python scripts/grade-skill-evals.py \
  --input <workspace>/iteration-1/eval-1-standard-rotation/with_skill/run.json \
  --dry-run
```

Repeat for each eval directory. The grader exits with code `2` if any eval case scores below
100% — useful for CI fail-fast.

See `references/eval-schemas.md` for the exact `grading.json` structure the grader produces.

### What the grader checks

The grader applies case-insensitive substring matching for every string listed in
`expected_behaviors`. For `sdd-rotate-phase` evals this covers:

| Eval | Key checks |
|------|-----------|
| 1 | `specs/phases/phase-01/` placement, all four snapshot file names present, living docs updated |
| 2 | Explicit phase number 03 used, next phase is 04, all snapshot files inside `phase-03/` |
| 3 | T2-05 and T2-08 detected before proceeding, confirmation pause present, carryover in notes.md |
| 4 | Standard rotation complete, `v1.0.0` git tag created, `git push origin v1.0.0` included |
| 5 | No files at project root; response references `specs/phases/` as required location |
| 6 | `requirements.md`, `constitution.md`, and `decisions.md` excluded; explanation references living documents |

---

## Step 5: Aggregate and Review

### 5.1 Generate the review UI

```bash
python scripts/eval-viewer/generate_review.py \
  <workspace>/iteration-1 \
  --skill-name sdd-rotate-phase \
  --static <workspace>/iteration-1/review.html
```

For iteration 2+, add the previous workspace for side-by-side comparison:

```bash
python scripts/eval-viewer/generate_review.py \
  <workspace>/iteration-2 \
  --skill-name sdd-rotate-phase \
  --previous-workspace <workspace>/iteration-1 \
  --static <workspace>/iteration-2/review.html
```

Tell the user: "I've generated a review interface at `<workspace>/iteration-1/review.html`.
Open it in your browser. The Outputs tab lets you click through each eval and leave feedback;
the Benchmark tab shows assertion pass rates. When you're done, click 'Submit All Reviews' —
the browser will download a `feedback.json`. Drop that in the workspace and let me know."

> **Note:** `scripts/eval-viewer/` is provisioned by task T4-18. If it doesn't exist yet,
> open the grading.json files directly to review pass/fail results.

### 5.2 What they'll see

**Outputs tab** — one eval at a time:
- The prompt and expected output summary
- The full model response (rendered inline)
- The baseline without-skill response for comparison
- Grader assertions collapsed below (green = pass, red = fail)
- A feedback textarea that auto-saves

**Benchmark tab** — aggregate pass rates per eval and per configuration (with-skill vs. without).

---

## Step 6: Read Feedback and Iterate

Read `feedback.json` when the user is done:

```json
{
  "reviews": [
    {"run_id": "eval-1-with_skill", "feedback": "phase-01/ snapshot was correct but notes.md Deviations section missing", "timestamp": "..."},
    {"run_id": "eval-5-with_skill", "feedback": "", "timestamp": "..."}
  ],
  "status": "complete"
}
```

Empty feedback = that eval looked fine. Focus improvements on runs with specific complaints.

### How to improve SKILL.md based on grading results

| Pattern | Likely cause | Fix |
|---------|-------------|-----|
| Snapshot files placed at root instead of `specs/phases/` | Placement rule not prominent | Strengthen the mandatory file placement rule at the top of SKILL.md |
| `notes.md` missing or incomplete | Notes template too vague | Add a concrete `notes.md` template with required headings |
| Incomplete tasks not detected before rotation | Gate check not explicit | Add a pre-flight incomplete-task scan step before the rotation steps |
| Wrong phase number used | Phase-number argument parsing unclear | Clarify explicit-argument vs. inferred rules in SKILL.md |
| Living documents included in snapshot | Exclusion rule buried | Move the living-document exclusion list to a prominent WARNING block |
| Git tag not produced for version-tag rotations | Version-tag step optional, not conditional | Make the version-tag step an explicit conditional in the instructions |

After editing `SKILL.md`, re-run the same evals into `iteration-2/` and regenerate the review
with `--previous-workspace` pointing at `iteration-1`. Repeat until pass rates plateau.

---

## Step 7: Trigger Testing

The `evals/train.json` file contains 24 query/should-trigger pairs for testing whether the
skill activates on the right prompts. Use this to verify the `description` field in the
SKILL.md frontmatter is discriminating — triggering on phase rotation requests and not firing
on unrelated ones.

Run the trigger eval loop from the skills root:

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path sdd-rotate-phase \
  --eval-set sdd-rotate-phase/evals/train.json \
  --max-iterations 5
```

This runs each query with and without the skill loaded, measures trigger accuracy, and can
iterate on the description automatically. Review the output to identify queries that are
mis-triggering or failing to trigger.

Trigger testing is optional — only useful if users report the skill isn't activating when
expected (e.g., on `/sdd-rotate-phase` commands), or is firing on unrelated requests like
general SDD document setup or changelog editing.
