# Subagent Creator - Bob Fallback Mode

Use this platform file when iterating on the subagent-creator skill in Bob and you do **not** have
access to `start_subtask` or `spawn_subagent`. Without clean task isolation, baseline runs are
contaminated — the skill
instructions are already in context when you attempt the without-skill run. This is a real
limitation, but the workflow is still useful for identifying issues and collecting feedback.

---

## Contents

- [When to Use This](#when-to-use-this)
- [⚠️ Baseline Contamination](#baseline-contamination)
- [Workspace Setup](#workspace-setup)
- [Running Eval Prompts](#running-eval-prompts)
- [Grading](#grading)
- [Presenting Results](#presenting-results)
- [Generating the Review Interface (Optional)](#generating-the-review-interface-optional)
- [Collecting Feedback](#collecting-feedback)
- [Iteration Loop](#iteration-loop)
- [Limitations](#limitations)
- [When to Upgrade](#when-to-upgrade)
- [Troubleshooting](#troubleshooting)

---

## When to Use This

- You're in Bob
- You don't have access to `start_subtask` or `spawn_subagent`
- You're willing to work with qualitative feedback rather than clean quantitative comparisons

If you have `start_subtask` or `spawn_subagent`, read `references/platform-bob-orchestrator.md` instead.

---

## ⚠️ Baseline Contamination

When you run a without-skill baseline in the same context that already loaded subagent-creator,
the skill instructions are still in your context. The baseline isn't truly independent — you may
unconsciously apply the skill's patterns even when trying not to.

**Mitigation:**
- Mark baselines explicitly: add `"baseline_contaminated": true` to `eval_metadata.json`
- Focus evaluation on the with-skill output — "is this a good agent YAML?" — rather than on the
  with/without delta
- Treat the baseline as a rough reference, not a controlled comparison
- Be honest with the user about this limitation

The workflow is still valuable for:
- Iterating on the skill instructions
- Catching obvious problems in the YAML output
- Collecting human feedback on specific evals
- Identifying which SKILL.md sections are causing inconsistencies

---

## Workspace Setup

Create the workspace **outside** `~/.bob/` to avoid permission prompts:

```
~/projects/
├── subagent-creator-workspace/
│   └── iteration-1/
│       ├── eval-1-read-only-codebase/
│       │   ├── with_skill/
│       │   │   └── outputs/
│       │   ├── without_skill/
│       │   │   └── outputs/
│       │   └── eval_metadata.json
│       └── feedback.md
```

---

## Running Eval Prompts

### 1. With-skill run

1. Call `use_skill("subagent-creator")` to load the instructions
2. Follow the skill to complete the eval prompt from `evals/evals.json`
3. Write the produced agent Markdown file to:
   `<workspace>/iteration-1/eval-<id>-<name>/with_skill/outputs/<agent-name>.md`

### 2. Without-skill baseline (⚠️ contaminated)

1. Try to complete the same prompt using only built-in capabilities, ignoring the skill
2. Write the output to:
   `<workspace>/iteration-1/eval-<id>-<name>/without_skill/outputs/<agent-name>.md`

### 3. Write eval_metadata.json

```json
{
  "eval_id": 1,
  "eval_name": "read-only-codebase",
  "prompt": "<prompt from evals.json>",
  "expected_output": "<expected_output from evals.json>",
  "baseline_contaminated": true,
  "assertions": []
}
```

---

## Grading

Run `grade_run.py` on the with-skill output:

```bash
python ~/.bob/skills/subagent-creator/scripts/grade_run.py \
  <workspace>/iteration-1/eval-1-read-only-codebase/with_skill/ \
  --eval-id 1
```

This writes `grading.json` with pass/fail for each expectation in `evals/evals.json`. The
grader runs structural checks even without a baseline, so you'll still get signal on whether
the produced YAML meets the schema contract.

Skip grading the contaminated baseline runs — the comparison isn't meaningful.

---

## Presenting Results

Without an interactive viewer, present results directly in the conversation. For each eval:

1. Show the eval prompt
2. Show or describe the with-skill YAML output
3. Note which grader assertions passed and failed
4. Ask the user: "How does this look? Anything you'd change?"

Example format:

```
## Eval 1 — Read-only codebase agent

**Prompt**: Create an agent persona for a read-only QRadar codebase explorer...

**Produced YAML** (with skill):
[paste or summarise the YAML]

**Grader results**:
✅ name is kebab-case
✅ description is valid YAML (DEC-P30-02)
✅ groups contains only 'read' (multi-line block list)
✅ identity opener present
❌ Output Constraints defines only 2 sections (expected 3+)
✅ behaviour rules contain a Never constraint

**Your feedback?**
```

---

## Generating the Review Interface (Optional)

If the user wants a visual review rather than inline presentation, use the static HTML generator:

```bash
python ~/.bob/skills/subagent-creator/eval-viewer/generate_review.py \
  <workspace>/iteration-1 \
  --skill-name subagent-creator \
  --static <workspace>/iteration-1/review.html
```

Tell the user: "Review interface is at `<workspace>/iteration-1/review.html`. Open it in your
browser, leave feedback in the textboxes, then click 'Submit All Reviews'. The browser will
download `feedback.json` — put it in the workspace and let me know."

Note: the benchmark tab will be sparse (or empty) if you skipped the baseline grading due to
contamination. That's expected.

---

## Collecting Feedback

Collect feedback directly in the conversation or from `feedback.json`:

- Empty feedback → that eval looked fine
- Specific complaints → targeted SKILL.md improvements

Document findings in `<workspace>/iteration-1/feedback.md`:

```markdown
# Iteration 1 Feedback

## Eval 1 — Read-only codebase
- ❌ Output schema only had 2 sections
- ✅ Never constraint present and specific

## Eval 6 — Out-of-scope rejection
- ✅ Correctly pushed back, didn't produce YAML

## Overall
- Schema completeness is the main gap
- Need to strengthen the "at least 3 sections" guidance in STEP 3
```

---

## Iteration Loop

1. Note which evals failed and what the complaints were
2. Edit `~/.bob/skills/subagent-creator/SKILL.md` with `apply_diff`
3. Re-run the same evals inline into `iteration-2/`
4. Compare results to iteration-1 by re-presenting them and asking for updated feedback
5. Repeat until the user is satisfied

---

## Limitations

- No clean baseline comparisons (skill instructions in context throughout)
- No reliable quantitative benchmarking (contaminated without-skill results)
- Presentation is text-only in chat unless you generate the HTML viewer

---

## When to Upgrade

Switch to `platform-bob-orchestrator.md` if you gain access to `start_subtask` or `spawn_subagent`. Clean isolation makes
a meaningful difference when diagnosing subtle issues — the contaminated baseline can mask
regressions or make improvements look larger than they are.

---

## Troubleshooting

**Permission prompts on workspace edits**
→ Move workspace outside `~/.bob/`.

**Hard to tell if baseline is genuinely worse or just contaminated**
→ Focus on the with-skill output quality alone. Don't over-index on the delta.

**`grade_run.py` error: eval ID not found**
→ Check that `--eval-id` matches an `id` in `evals/evals.json`. The file path argument should
  point at the run directory (`with_skill/`), not the `outputs/` subdirectory.
