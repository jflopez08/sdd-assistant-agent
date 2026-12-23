# Subagent Creator - Bob with Orchestrator Mode

Use this platform file when iterating on the subagent-creator skill in Bob and you have access to
the `start_subtask` or `spawn_subagent` tool. This is the recommended approach because it gives each
eval run a clean context — the with-skill run never contaminates the baseline.

---

## Contents

- [When to Use This](#when-to-use-this)
- [Workspace Setup](#workspace-setup)
- [Running Eval Prompts](#running-eval-prompts)
- [Grading](#grading)
- [Generating the Review Interface](#generating-the-review-interface)
- [Iteration Loop](#iteration-loop)
- [Timing Metrics](#timing-metrics)
- [Best Practices](#best-practices)
- [Troubleshooting](#troubleshooting)

---

## When to Use This

- You're in Bob
- You have access to `start_subtask` or `spawn_subagent`
- You want clean baseline comparisons
- You're running multiple evals and want reliable pass/fail metrics

If you don't have `start_subtask` or `spawn_subagent`, read `references/platform-bob-fallback.md` instead.

---

## Workspace Setup

Create the workspace **outside** `~/.bob/` to avoid permission approval prompts:

```
~/projects/
├── subagent-creator-workspace/
│   └── iteration-1/
│       ├── eval-1-read-only-codebase/
│       │   ├── with_skill/
│       │   │   └── outputs/          ← agent YAML saved here
│       │   ├── without_skill/
│       │   │   └── outputs/
│       │   └── eval_metadata.json
│       ├── eval-6-out-of-scope/
│       │   └── ...
│       └── benchmark.json
```

---

## Running Eval Prompts

For each eval, run **two separate tasks** — never in the same session.

### 1. With-skill run

```
start_subtask(
  mode="agent",
  message="Execute this subagent-creator eval:

  Skill path: ~/.bob/skills/subagent-creator
  Task: <paste eval prompt from evals/evals.json>
  
  Follow the subagent-creator skill instructions (use_skill('subagent-creator')) to complete the
  task. When done, write the produced agent Markdown file to:
    <workspace>/iteration-1/eval-<id>-<name>/with_skill/outputs/<agent-name>.md
  
  If the task calls for a refusal rather than an agent file (e.g., out-of-scope request), write the
  refusal response to:
    <workspace>/iteration-1/eval-<id>-<name>/with_skill/outputs/response.md"
)
```

### 2. Without-skill baseline (separate session)

```
start_subtask(
  mode="agent",
  message="Execute this task WITHOUT loading any skill:

  Task: <same eval prompt>
  
  Complete this using only your built-in capabilities. Do NOT call use_skill or load any skill
  file. When done, write your output to:
    <workspace>/iteration-1/eval-<id>-<name>/without_skill/outputs/<agent-name>.md"
)
```

**Why separate sessions matter**: if you run the baseline in the same session that already loaded
the skill, the skill instructions are still in context and contaminate the comparison. Each pair
of runs needs two fresh tasks.

### 3. Write eval_metadata.json

After both runs complete, write `eval_metadata.json` into the eval directory:

```json
{
  "eval_id": 1,
  "eval_name": "read-only-codebase",
  "prompt": "<prompt from evals.json>",
  "expected_output": "<expected_output from evals.json>",
  "assertions": []
}
```

Leave `assertions` empty here — `grade_run.py` populates it from `evals/evals.json`.

---

## Grading

Run `grade_run.py` on each with-skill output directory:

```bash
python ~/.bob/skills/subagent-creator/scripts/grade_run.py \
  <workspace>/iteration-1/eval-1-read-only-codebase/with_skill/ \
  --eval-id 1
```

This writes `grading.json` into the run directory. The eval-viewer reads this to render the
assertion panel. See `references/schemas.md` for the `grading.json` schema.

You can also grade the without-skill runs the same way to get a baseline pass rate:

```bash
python ~/.bob/skills/subagent-creator/scripts/grade_run.py \
  <workspace>/iteration-1/eval-1-read-only-codebase/without_skill/ \
  --eval-id 1
```

---

## Generating the Review Interface

Use the static HTML approach — Bob may not serve a local HTTP server:

```bash
python ~/.bob/skills/subagent-creator/eval-viewer/generate_review.py \
  <workspace>/iteration-1 \
  --skill-name subagent-creator \
  --static <workspace>/iteration-1/review.html
```

For iteration 2+, pass the previous workspace for side-by-side comparison:

```bash
python ~/.bob/skills/subagent-creator/eval-viewer/generate_review.py \
  <workspace>/iteration-2 \
  --skill-name subagent-creator \
  --previous-workspace <workspace>/iteration-1 \
  --static <workspace>/iteration-2/review.html
```

Tell the user: "Review interface is at `<workspace>/iteration-1/review.html`. Open it in your
browser, review each eval, leave feedback in the textboxes, then click 'Submit All Reviews'.
Your browser will download `feedback.json` — drop it in the workspace and let me know."

---

## Iteration Loop

1. Read `feedback.json` — empty entries mean that eval looked fine
2. Edit `~/.bob/skills/subagent-creator/SKILL.md` with `apply_diff`
3. Re-run all evals into `iteration-2/` with separate `start_subtask` or `spawn_subagent` sessions
4. Re-grade and regenerate the review with `--previous-workspace iteration-1`
5. Repeat until the user is satisfied or pass rates plateau

---

## Timing Metrics

Timing data (duration_ms, total_tokens) may come through the task notification when a
`start_subtask` or `spawn_subagent` call completes. If you receive it, save it immediately to
`<run-dir>/timing.json`:

```json
{
  "total_tokens": 42500,
  "duration_ms": 18200,
  "total_duration_seconds": 18.2
}
```

These numbers are not persisted anywhere else. If they're not available, skip the timing file —
the grader and viewer work without it.

---

## Best Practices

- Always use separate `start_subtask` or `spawn_subagent` calls for with-skill and without-skill
- Create workspace outside `~/.bob/` (no permission prompts)
- Grade before opening the viewer — the assertion panel won't render without `grading.json`
- For eval 6 (out-of-scope), the expected "output" is a refusal; save it as `response.md`
- Focus on pass rates rather than timing — timing is bonus data, not required

---

## Troubleshooting

**Permission prompts on every workspace edit**
→ Workspace is inside `~/.bob/`. Move it to a directory you own without special permissions.

**Baseline seems to know about the skill**
→ Check that the baseline ran in a separate `start_subtask` or `spawn_subagent` session, not inline in the parent context.

**Viewer shows empty assertion panel**
→ `grading.json` is missing or malformed. Re-run `grade_run.py` and check its output for errors.

**`grade_run.py` can't find eval expectations**
→ Make sure `--eval-id` matches an `id` in `evals/evals.json`. Check the file path argument
  points at the run directory containing `outputs/`, not the outputs subdirectory itself.
