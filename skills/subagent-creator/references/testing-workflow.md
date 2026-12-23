# Subagent Creator - Testing Workflow

This workflow is for validating the subagent-creator skill with formal iteration (30–60 minutes).
It connects the eval prompts in `evals/evals.json`, the grader in `scripts/grade_run.py`, and
the review UI in `eval-viewer/generate_review.py` into a coherent loop.

Only use this if you want to iterate on the skill itself — if you just want to help a user create
an agent YAML, work directly from the SKILL.md steps.

## Contents

- [When to Use Testing](#when-to-use-testing)
- [Workflow Overview](#workflow-overview)
- [Step 1: Choose Eval Prompts](#step-1-choose-eval-prompts)
- [Step 2: Workspace Setup](#step-2-workspace-setup)
- [Step 3: Run the Evals](#step-3-run-the-evals)
- [Step 4: Grade the Outputs](#step-4-grade-the-outputs)
- [Step 5: Aggregate and Review](#step-5-aggregate-and-review)
- [Step 6: Read Feedback and Iterate](#step-6-read-feedback-and-iterate)
- [Step 7: Description Trigger Testing](#step-7-description-trigger-testing)

---

## When to Use Testing

- You've changed SKILL.md and want to verify the edits don't break the output contract
- You're investigating why produced agent YAMLs are inconsistent across runs
- You want quantitative before/after evidence for a skill improvement
- The user explicitly asked for eval-driven iteration

For quick one-off agent YAML reviews, skip this and use the STEP 5 smoke test in SKILL.md directly.

---

## Workflow Overview

1. Choose which evals to run from `evals/evals.json`
2. Create a workspace directory
3. Run each prompt with-skill and without-skill (platform instructions below)
4. Grade outputs with `scripts/grade_run.py`
5. Launch the review UI with `eval-viewer/generate_review.py`
6. Read feedback, improve SKILL.md, repeat
7. (Optional) Run trigger tests against `evals/train.json`

---

## Step 1: Choose Eval Prompts

The 6 prompts in `evals/evals.json` cover the main agent archetypes:

| ID | What it tests |
|----|---------------|
| 1  | Read-only codebase agent with strict tool constraint |
| 2  | MCP research agent with fixed three-section schema |
| 3  | Response-drafting agent with sanitisation rules |
| 4  | Blind A/B comparator with scoring schema |
| 5  | Multi-tool meeting-summary agent (read + write) |
| 6  | Out-of-scope rejection — general-purpose request the skill should push back on |

For a quick iteration cycle, run eval 1 + eval 6 (fastest to grade, most diagnostic).
For a thorough cycle, run all six.

---

## Step 2: Workspace Setup

Create a workspace directory **outside** `~/.bob/` to avoid permission prompts:

```
<your-projects-dir>/
├── subagent-creator-workspace/
│   └── iteration-1/
│       ├── eval-1-read-only-codebase/
│       │   ├── with_skill/outputs/
│       │   ├── without_skill/outputs/
│       │   └── eval_metadata.json
│       ├── eval-6-out-of-scope/
│       │   ├── with_skill/outputs/
│       │   ├── without_skill/outputs/
│       │   └── eval_metadata.json
│       └── benchmark.json        ← produced by grade_run.py
```

Create directories as you go; don't stub them all upfront.

For each eval, write an `eval_metadata.json` before running:

```json
{
  "eval_id": 1,
  "eval_name": "read-only-codebase",
  "prompt": "<copy prompt from evals.json>",
  "expected_output": "<copy expected_output from evals.json>",
  "assertions": []
}
```

The `assertions` field stays empty here — `grade_run.py` pulls them from `evals/evals.json`
automatically using `eval_id` to match.

---

## Step 3: Run the Evals

**Platform-specific instructions**: how you run each prompt (clean-context vs. inline) depends
on your environment. Read the appropriate file:

- `references/platform-bob-orchestrator.md` — Bob with `start_subtask` / `spawn_subagent` (recommended; clean context)
- `references/platform-bob-fallback.md` — Bob without `start_subtask` / `spawn_subagent` (contaminated baseline, still useful)

### What each run should produce

For each eval, the with-skill run should save its output agent file to:
```
<workspace>/iteration-1/eval-<id>-<name>/with_skill/outputs/<agent-name>.md
```

The without-skill (baseline) run saves its output to:
```
<workspace>/iteration-1/eval-<id>-<name>/without_skill/outputs/<agent-name>.md
```

If the run for eval 6 results in a refusal (no YAML produced), that is the expected output —
save a `response.md` with the refusal text instead.

---

## Step 4: Grade the Outputs

Run `grade_run.py` against each with-skill run directory. It validates the produced YAML,
applies the expectations from `evals/evals.json`, and writes `grading.json`.

```bash
# Grade a single run
python ~/.bob/skills/subagent-creator/scripts/grade_run.py \
  <workspace>/iteration-1/eval-1-read-only-codebase/with_skill/ \
  --eval-id 1

# Dry run to preview what would be graded
python ~/.bob/skills/subagent-creator/scripts/grade_run.py \
  <workspace>/iteration-1/eval-1-read-only-codebase/with_skill/ \
  --eval-id 1 --dry-run
```

Repeat for each eval directory. The `--eval-id` flag tells the grader which expectations to load
from `evals/evals.json`.

See `references/schemas.md` for the exact shape of the `grading.json` the grader produces. The
eval-viewer reads `grading.json` to render the pass/fail assertions panel.

### What the grader checks structurally

Beyond the per-eval expectations, `grade_run.py` applies these checks to every run:

- YAML parses without error
- `name` is kebab-case, matches the filename, and is not reserved (`explore`, `general`)
- `description` is a single-line inline YAML string, no block scalars (double-quoted if it contains colons per `DEC-P30-02`)
- `groups`, `allowTools`, and `denyTools` (when present) use multi-line YAML block lists
- `groups` values are all from the 10 valid Bob groups (`read`, `edit`, `execute`, `mcp`, `skill`, `workflow`, `todo`, `subtask`, `subagent`, `mode`)
- `modelTier` (if set) is `fast`, `premium`, or `ultra` (rejects `model`)
- Agent body contains an identity opener (`You are the`)
- Agent body has a `## Behaviour rules` section (or equivalent heading)
- At least one `Never` constraint present in behaviour rules
- Agent body has a `## Output Constraints` section (`DEC-P30-01`; legacy `## Canonical output schema` emits a soft deprecation warning)

---

## Step 5: Aggregate and Review

### 5.1 Generate the review UI

```bash
python ~/.bob/skills/subagent-creator/eval-viewer/generate_review.py \
  <workspace>/iteration-1 \
  --skill-name subagent-creator \
  --static <workspace>/iteration-1/review.html
```

For iteration 2+, add the previous workspace for side-by-side comparison:

```bash
python ~/.bob/skills/subagent-creator/eval-viewer/generate_review.py \
  <workspace>/iteration-2 \
  --skill-name subagent-creator \
  --previous-workspace <workspace>/iteration-1 \
  --static <workspace>/iteration-2/review.html
```

Tell the user: "I've generated a review interface at `<workspace>/iteration-1/review.html`. Open
it in your browser. The Outputs tab lets you click through each eval and leave feedback; the
Benchmark tab shows assertion pass rates. When you're done, click 'Submit All Reviews' — the
browser will download a `feedback.json`. Drop that in the workspace and let me know."

### 5.2 What they'll see

**Outputs tab** — one eval at a time:
- The prompt and expected output
- The YAML the skill produced (rendered inline)
- The baseline YAML for comparison
- The grader assertions collapsed below (green = pass, red = fail)
- A feedback textarea that auto-saves

**Benchmark tab** — aggregate pass rates per eval and per configuration (with-skill vs. without).

---

## Step 6: Read Feedback and Iterate

Read `feedback.json` when the user is done:

```json
{
  "reviews": [
    {"run_id": "eval-1-with_skill", "feedback": "output schema has only 2 sections, not 3", "timestamp": "..."},
    {"run_id": "eval-6-with_skill", "feedback": "", "timestamp": "..."}
  ],
  "status": "complete"
}
```

Empty feedback = that eval looked fine. Focus improvements on runs with specific complaints.

### How to improve SKILL.md based on grading results

| Pattern | Likely cause | Fix |
|---------|-------------|-----|
| `## Output Constraints` missing or shallow | Final output contract not clearly required | Make the per-section contract more explicit in STEP 3 (`DEC-P30-01`) |
| `Never` constraints absent | Behaviour rules section not prominent enough | Strengthen STEP 1.2 interview questions |
| `groups` has wrong values or inline list | STEP 1.3 group-mapping table or block-list rule unclear | Add examples of Bob ignoring inline arrays and legacy `tools:` |
| Eval 6 produces YAML anyway | STEP 0 "is an agent the right fit?" too weak | Add stronger pushback language |
| name/filename mismatch | STEP 4 write instructions incomplete | Add an explicit note in STEP 4 |

After editing `SKILL.md`, re-run the same evals into `iteration-2/` and regenerate the review
with `--previous-workspace` pointing at iteration-1. Repeat until the feedback is mostly empty
or pass rates plateau.

---

## Step 7: Description Trigger Testing

The `evals/train.json` file contains 24 query/should-trigger pairs for testing whether the skill
activates on the right prompts. Use this to verify the `description` field in the SKILL.md
frontmatter is discriminating — triggering on agent-design requests and not triggering on
unrelated ones.

Run the trigger eval loop from the skills root:

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path subagent-creator \
  --eval-set subagent-creator/evals/train.json \
  --max-iterations 5
```

This runs each query with and without the skill loaded, measures trigger accuracy, and can
iterate on the description automatically. Review the output to identify queries that are
mis-triggering or failing to trigger.

Trigger testing is optional — only useful if users report the skill isn't activating when expected,
or is firing on unrelated requests.
