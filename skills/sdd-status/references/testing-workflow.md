# sdd-status — Testing Workflow

This workflow is for validating the `sdd-status` skill with formal, iterative eval runs
(typically 30–60 minutes). It connects the eval prompts in `evals/evals.json`, the grader
in `scripts/grade-skill-evals.py`, and the review UI in `scripts/eval-viewer/` into a
coherent improvement loop.

Only use this if you want to iterate on the skill itself — if you just want to help a user
commit SDD progress, work directly from the SKILL.md steps.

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
- You're investigating why the skill produces inconsistent status commit structures across runs
- You want quantitative before/after evidence for a skill improvement
- The user explicitly asked for eval-driven iteration

For quick one-off reviews of a status commit, skip this and do a manual smoke test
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

The 6 prompts in `evals/evals.json` cover the main usage patterns for the `sdd-status` skill:

| ID | What it tests |
|----|---------------|
| 1  | Partial task commit — marks T3-04 as in-progress (`[-]`), leaves `CHANGELOG.md` untouched (`release-prepare` owner), commits and pushes |
| 2  | Bare invocation — `/sdd-status` with no arguments; skill infers everything from git and tasks.md |
| 3  | User-supplied commit message — skill uses the provided string verbatim without overriding it |
| 4  | Multi-file status commit — enumerates all changed files, runs consistency check, commits scoped to T3-07 |
| 5  | Feature branch with PR — commits progress then opens a PR from the feature branch against main |
| 6  | Clean working tree — no changes since last commit; skill reports nothing to commit and exits cleanly |

For a quick iteration cycle, run eval 2 + eval 6 (fastest to grade, most diagnostic).
For a thorough cycle, run all six.

---

## Step 2: Workspace Setup

Create a workspace directory **outside** the skill repo to avoid permission prompts:

```
<your-projects-dir>/
└── sdd-status-workspace/
    └── iteration-1/
        ├── eval-2-bare-invocation/
        │   ├── with_skill/outputs/
        │   ├── without_skill/outputs/
        │   └── eval_metadata.json
        ├── eval-6-clean-working-tree/
        │   ├── with_skill/outputs/
        │   ├── without_skill/outputs/
        │   └── eval_metadata.json
        └── benchmark.json        ← produced by grade-skill-evals.py
```

Create directories as you go; don't stub them all upfront.

For each eval, write an `eval_metadata.json` before running:

```json
{
  "eval_id": 2,
  "eval_name": "bare-invocation",
  "prompt": "<copy prompt from evals.json>",
  "expected_output": "<copy expected_output from evals.json>",
  "assertions": []
}
```

The `assertions` field stays empty here — `grade-skill-evals.py` pulls expected behaviors
from `evals/evals.json` automatically using `eval_id` to match.

---

## Step 3: Run the Evals

Run each prompt twice: once with the `sdd-status` skill loaded (with-skill) and once in a clean
context without it (without-skill). The without-skill run gives a baseline to compare against.

Save each run's full response as `response.md` inside the appropriate output directory:

```
eval-2-bare-invocation/with_skill/outputs/response.md
eval-2-bare-invocation/without_skill/outputs/response.md
```

For eval 6 (clean working tree), the expected with-skill output is an early exit — no `git add`,
`git commit`, or `git push` should be called. Save the refusal/exit text as `response.md`.
A successful with-skill run on eval 6 **does not produce a commit**; any commit is a regression.

Collect the actual output as a JSON run file before grading:

```json
[
  {
    "id": 2,
    "prompt": "/sdd-status",
    "actual_output": "<full response text>",
    "expected_behaviors": [
      "The skill handles the bare /sdd-status invocation without asking for additional input",
      "The skill reads specs/tasks.md to identify the active phase and in-progress tasks"
    ]
  }
]
```

Save this as `run.json` inside `eval-2-bare-invocation/with_skill/`.

---

## Step 4: Grade the Outputs

Run `grade-skill-evals.py` against each with-skill run file. It checks `actual_output` against
each expected behavior using deterministic substring matching (no LLM calls) and writes
`grading.json`.

```bash
# Grade a single eval run
python scripts/grade-skill-evals.py \
  --input <workspace>/iteration-1/eval-2-bare-invocation/with_skill/run.json \
  --output <workspace>/iteration-1/eval-2-bare-invocation/with_skill/grading.json

# Dry run — previews what would be graded without writing output
python scripts/grade-skill-evals.py \
  --input <workspace>/iteration-1/eval-2-bare-invocation/with_skill/run.json \
  --dry-run
```

Repeat for each eval directory. The grader exits with code `2` if any eval case scores below
100% — useful for CI fail-fast.

See `references/eval-schemas.md` for the exact `grading.json` structure the grader produces.

### What the grader checks

The grader applies case-insensitive substring matching for every string listed in
`expected_behaviors`. For `sdd-status` evals this covers:

| Eval | Key checks |
|------|-----------|
| 1 | `git status --short` called first, task marked `[-]` not `[x]`, `CHANGELOG.md` left untouched (`release-prepare` owner), conventional commit format, `git push` executed, final report includes branch + SHA + files + phase counts |
| 2 | Bare invocation handled without extra prompts, `specs/tasks.md` read for active phase, commit message derived from task goal (not placeholder), `git add .` then `git commit` then `git push`, report uses exact Branch/Commit/Modified/Phase format |
| 3 | Commit subject is exactly the user-supplied string, skill does not override the message, `tasks.md` updated and `CHANGELOG.md` left untouched before committing |
| 4 | `git status --short` enumerates all files, all five files individually listed in Modified, scope reflects T3-07, consistency check runs and any discrepancy is reported without blocking commit |
| 5 | Feature branch detected (not main), `gh pr create` invoked or equivalent command output after push, PR title matches commit subject, PR body references active task ID, base branch is main |
| 6 | `git status --short` detects clean tree, `git add` not called, `git commit` not called, `git push` not called, user informed nothing has changed, no error thrown |

---

## Step 5: Aggregate and Review

### 5.1 Generate the review UI

```bash
python scripts/eval-viewer/generate_review.py \
  <workspace>/iteration-1 \
  --skill-name sdd-status \
  --static <workspace>/iteration-1/review.html
```

For iteration 2+, add the previous workspace for side-by-side comparison:

```bash
python scripts/eval-viewer/generate_review.py \
  <workspace>/iteration-2 \
  --skill-name sdd-status \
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
    {"run_id": "eval-2-with_skill", "feedback": "tasks.md was read correctly but commit message was generic", "timestamp": "..."},
    {"run_id": "eval-6-with_skill", "feedback": "", "timestamp": "..."}
  ],
  "status": "complete"
}
```

Empty feedback = that eval looked fine. Focus improvements on runs with specific complaints.

### How to improve SKILL.md based on grading results

| Pattern | Likely cause | Fix |
|---------|-------------|-----|
| Commit message is generic or a placeholder | Task-goal extraction step unclear | Strengthen the commit message derivation rule — require reading the active task's Goal field |
| `tasks.md` markers not updated before committing | Documentation step order ambiguous | Make the docs-update steps (Step 2) explicitly precede the git add step |
| `CHANGELOG.md` modified during `--sync` | Ownership boundary missed | Clarify that `CHANGELOG.md` is owned solely by `release-prepare` and must stay untouched during `--sync` |
| Clean-tree guard fires a commit anyway | Empty-tree check absent or buried | Add an explicit early-exit guard at the top of the skill steps |
| User-supplied message overridden | Message passthrough logic not explicit | Add a prominent note: if a message is provided, use it verbatim with no substitution |
| PR not opened on feature branch | Feature-branch detection conditional not explicit | Add a branch-name check step and a dedicated PR-open block |

After editing `SKILL.md`, re-run the same evals into `iteration-2/` and regenerate the review
with `--previous-workspace` pointing at `iteration-1`. Repeat until pass rates plateau.

---

## Step 7: Trigger Testing

The `evals/train.json` file contains query/should-trigger pairs for testing whether the
skill activates on the right prompts. Use this to verify the `description` field in the
SKILL.md frontmatter is discriminating — triggering on SDD status commit requests and not
firing on unrelated ones.

Run the trigger eval loop from the skills root:

```bash
cd ~/.bob/skills
python -m skill-creator.scripts.run_loop \
  --skill-path sdd-status \
  --eval-set sdd-status/evals/train.json \
  --max-iterations 5
```

This runs each query with and without the skill loaded, measures trigger accuracy, and can
iterate on the description automatically. Review the output to identify queries that are
mis-triggering or failing to trigger.

Trigger testing is optional — only useful if users report the skill isn't activating when
expected (e.g., on `/sdd-status` commands), or is firing on unrelated requests like general
git commits, SDD document creation, or phase rotations.
