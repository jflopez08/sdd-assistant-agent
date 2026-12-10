# Testing Workflow

This workflow is for validating skills with formal testing (30-60 minutes). Only use this if the user opted into testing in Step 1.6 of the main SKILL.md.

## Contents

- [When to Use Testing](#when-to-use-testing)
- [Prerequisites](#prerequisites)
- [Workflow Overview](#workflow-overview)
- [Step 1: Create Test Cases](#step-1-create-test-cases)
- [Step 2: Workspace Setup](#step-2-workspace-setup)
- [Step 3: Run Evaluations](#step-3-run-evaluations)
- [Step 4: Draft Assertions While Tests Run](#step-4-draft-assertions-while-tests-run)
- [Step 5: Capture Timing Data](#step-5-capture-timing-data)
- [Step 6: Grade and Aggregate Results](#step-6-grade-and-aggregate-results)
- [Step 7: Launch the Viewer](#step-7-launch-the-viewer)
- [Step 8: Read Feedback](#step-8-read-feedback)
- [Step 9: Iterate on the Skill](#step-9-iterate-on-the-skill)
- [Advanced Features](#advanced-features)
- [Next Steps](#next-steps)

## When to Use Testing

- Complex workflows with edge cases
- Skills where output quality is subjective
- When you want to compare with/without skill performance
- Skills that will be widely used and need validation
- When you want quantitative metrics on skill effectiveness

## Prerequisites

Before starting, ensure you have:

- Completed the skill draft (SKILL.md written following "Creating a skill" section)
- User opted into testing (from Step 1.6)
- Identified 3-5 representative test cases
- Access to platform-specific testing tools (see `platform-*.md` files in this directory)

## Workflow Overview

1. Create test cases
2. Run evaluations (with skill and baseline)
3. Draft assertions while tests run
4. Grade results and aggregate metrics
5. Review outputs and collect feedback
6. Iterate based on feedback
7. Package when satisfied

## Step 1: Create Test Cases

After writing the skill draft, present test cases as options:

"I've drafted the skill. Here are test cases I recommend:

1. [ ] [Test case 1 description]
2. [ ] [Test case 2 description]
3. [ ] [Test case 3 description]

Select which tests to run, or:

- [ ] Run all tests
- [ ] Skip testing and package now"

If they select tests, run only the selected ones.

Save test cases to `evals/evals.json`. Don't write assertions yet — just the prompts. You'll draft assertions in the next step while the runs are in progress.

```json
{
  "skill_name": "example-skill",
  "evals": [
    {
      "id": 1,
      "prompt": "User's task prompt",
      "expected_output": "Description of expected result",
      "files": []
    }
  ]
}
```

See `references/schemas.md` for the full schema (including the `assertions` field, which you'll add later).

## Step 2: Workspace Setup

**CRITICAL: Workspace Location**

- Put results in `<skill-name>-workspace/` as a sibling to the skill directory
- Create workspace in user's current working directory, NOT in .bob folder
- Avoid .bob folder to prevent permission approval prompts on every edit
- After skill is finalized, copy to ~/.bob/skills/ for installation

Within the workspace, organize results by iteration (`iteration-1/`, `iteration-2/`, etc.) and within that, each test case gets a directory (`eval-0-descriptive-name/`, `eval-1-descriptive-name/`, etc.). Don't create all of this upfront — just create directories as you go.

## Step 3: Run Evaluations

**Platform-Specific Instructions**: The exact method for running evaluations depends on your platform. Read the appropriate platform file:

- `references/platform-bob-orchestrator.md` - Bob with new_task (recommended)
- `references/platform-bob-fallback.md` - Bob without new_task
- `references/platform-cowork.md` - Cowork environments
- `references/platform-generic-with-subagents.md` - AI with parallel execution
- `references/platform-generic-without-subagents.md` - AI with sequential only

### General Pattern

For each test case, run two evaluations:

**With-skill run:**

```markdown
Execute this task:
- Skill path: <path-to-skill>
- Task: <eval prompt>
- Input files: <eval files if any, or "none">
- Save outputs to: <workspace>/iteration-<N>/eval-<ID>-<name>/with_skill/outputs/
- Outputs to save: <what the user cares about — e.g., "the .docx file", "the final CSV">
```

**Baseline run** (same prompt, but the baseline depends on context):

- **Creating a new skill**: no skill at all. Same prompt, no skill path, save to `without_skill/outputs/`.
- **Improving an existing skill**: the old version. Before editing, snapshot the skill (`cp -r <skill-path> <workspace>/skill-snapshot/`), then point the baseline subagent at the snapshot. Save to `old_skill/outputs/`.

**CRITICAL**: Ensure clean context isolation between with-skill and baseline runs. See your platform file for specific guidance.

Write an `eval_metadata.json` for each test case (assertions can be empty for now). Give each eval a descriptive name based on what it's testing — not just "eval-0". Use this name for the directory too.

```json
{
  "eval_id": 0,
  "eval_name": "descriptive-name-here",
  "prompt": "The user's task prompt",
  "assertions": []
}
```

## Step 4: Draft Assertions While Tests Run

Don't just wait for the runs to finish — you can use this time productively. Draft quantitative assertions for each test case and explain them to the user. If assertions already exist in `evals/evals.json`, review them and explain what they check.

Good assertions are objectively verifiable and have descriptive names — they should read clearly in the benchmark viewer so someone glancing at the results immediately understands what each one checks. Subjective skills (writing style, design quality) are better evaluated qualitatively — don't force assertions onto things that need human judgment.

Update the `eval_metadata.json` files and `evals/evals.json` with the assertions once drafted. Also explain to the user what they'll see in the viewer — both the qualitative outputs and the quantitative benchmark.

## Step 5: Capture Timing Data

**Note**: This step may not be available on all platforms. Check your platform file.

When each subagent task completes, you may receive a notification containing `total_tokens` and `duration_ms`. Save this data immediately to `timing.json` in the run directory:

```json
{
  "total_tokens": 84852,
  "duration_ms": 23332,
  "total_duration_seconds": 23.3
}
```

This is the only opportunity to capture this data — it comes through the task notification and isn't persisted elsewhere. Process each notification as it arrives rather than trying to batch them.

## Step 6: Grade and Aggregate Results

Once all runs are done:

### 6.1 Grade Each Run

Spawn a grader subagent (or grade inline) that reads `agents/grader.md` and evaluates each assertion against the outputs. Save results to `grading.json` in each run directory.

**CRITICAL**: The grading.json expectations array must use the fields `text`, `passed`, and `evidence` (not `name`/`met`/`details` or other variants) — the viewer depends on these exact field names.

For assertions that can be checked programmatically, write and run a script rather than eyeballing it — scripts are faster, more reliable, and can be reused across iterations.

### 6.2 Aggregate into Benchmark

Run the aggregation script from the skill-creator directory:

```bash
python -m scripts.aggregate_benchmark <workspace>/iteration-N --skill-name <name>
```

This produces `benchmark.json` and `benchmark.md` with pass_rate, time, and tokens for each configuration, with mean ± stddev and the delta. If generating benchmark.json manually, see `references/schemas.md` for the exact schema the viewer expects.

Put each with_skill version before its baseline counterpart.

### 6.3 Analyst Pass

Read the benchmark data and surface patterns the aggregate stats might hide. See `agents/analyzer.md` (the "Analyzing Benchmark Results" section) for what to look for — things like assertions that always pass regardless of skill (non-discriminating), high-variance evals (possibly flaky), and time/token tradeoffs.

## Step 7: Launch the Viewer

**Platform-Specific**: The viewer launch method depends on your platform. See your platform file for specific instructions.

### General Pattern

Launch the viewer with both qualitative outputs and quantitative data:

```bash
nohup python <skill-creator-path>/eval-viewer/generate_review.py \
  <workspace>/iteration-N \
  --skill-name "my-skill" \
  --benchmark <workspace>/iteration-N/benchmark.json \
  > /dev/null 2>&1 &
VIEWER_PID=$!
```

For iteration 2+, also pass `--previous-workspace <workspace>/iteration-<N-1>`.

**Headless environments**: Use `--static <output_path>` to write a standalone HTML file instead of starting a server. See your platform file for details.

Note: please use generate_review.py to create the viewer; there's no need to write custom HTML.

Tell the user something like: "I've opened the results in your browser. There are two tabs — 'Outputs' lets you click through each test case and leave feedback, 'Benchmark' shows the quantitative comparison. When you're done, come back here and let me know."

### What the User Sees

The "Outputs" tab shows one test case at a time:

- **Prompt**: the task that was given
- **Output**: the files the skill produced, rendered inline where possible
- **Previous Output** (iteration 2+): collapsed section showing last iteration's output
- **Formal Grades** (if grading was run): collapsed section showing assertion pass/fail
- **Feedback**: a textbox that auto-saves as they type
- **Previous Feedback** (iteration 2+): their comments from last time, shown below the textbox

The "Benchmark" tab shows the stats summary: pass rates, timing, and token usage for each configuration, with per-eval breakdowns and analyst observations.

Navigation is via prev/next buttons or arrow keys. When done, they click "Submit All Reviews" which saves all feedback to `feedback.json`.

## Step 8: Read Feedback

When the user tells you they're done, read `feedback.json`:

```json
{
  "reviews": [
    {"run_id": "eval-0-with_skill", "feedback": "the chart is missing axis labels", "timestamp": "..."},
    {"run_id": "eval-1-with_skill", "feedback": "", "timestamp": "..."},
    {"run_id": "eval-2-with_skill", "feedback": "perfect, love this", "timestamp": "..."}
  ],
  "status": "complete"
}
```

Empty feedback means the user thought it was fine. Focus your improvements on the test cases where the user had specific complaints.

Kill the viewer server when you're done with it:

```bash
kill $VIEWER_PID 2>/dev/null
```

## Step 9: Iterate on the Skill

This is the heart of the loop. You've run the test cases, the user has reviewed the results, and now you need to make the skill better based on their feedback.

### How to Think About Improvements

1. **Generalize from the feedback.** The big picture thing that's happening here is that we're trying to create skills that can be used a million times (maybe literally, maybe even more who knows) across many different prompts. Here you and the user are iterating on only a few examples over and over again because it helps move faster. The user knows these examples in and out and it's quick for them to assess new outputs. But if the skill you and the user are codeveloping works only for those examples, it's useless. Rather than put in fiddly overfitty changes, or oppressively constrictive MUSTs, if there's some stubborn issue, you might try branching out and using different metaphors, or recommending different patterns of working. It's relatively cheap to try and maybe you'll land on something great.

2. **Keep the prompt lean.** Remove things that aren't pulling their weight. Make sure to read the transcripts, not just the final outputs — if it looks like the skill is making the model waste a bunch of time doing things that are unproductive, you can try getting rid of the parts of the skill that are making it do that and seeing what happens.

3. **Explain the why.** Try hard to explain the **why** behind everything you're asking the model to do. Today's LLMs are *smart*. They have good theory of mind and when given a good harness can go beyond rote instructions and really make things happen. Even if the feedback from the user is terse or frustrated, try to actually understand the task and why the user is writing what they wrote, and what they actually wrote, and then transmit this understanding into the instructions. If you find yourself writing ALWAYS or NEVER in all caps, or using super rigid structures, that's a yellow flag — if possible, reframe and explain the reasoning so that the model understands why the thing you're asking for is important. That's a more humane, powerful, and effective approach.

4. **Look for repeated work across test cases.** Read the transcripts from the test runs and notice if the subagents all independently wrote similar helper scripts or took the same multi-step approach to something. If all 3 test cases resulted in the subagent writing a `create_docx.py` or a `build_chart.py`, that's a strong signal the skill should bundle that script. Write it once, put it in `scripts/`, and tell the skill to use it. This saves every future invocation from reinventing the wheel.

This task is pretty important (we are trying to create billions a year in economic value here!) and your thinking time is not the blocker; take your time and really mull things over. I'd suggest writing a draft revision and then looking at it anew and making improvements. Really do your best to get into the head of the user and understand what they want and need.

### The Iteration Loop

After improving the skill:

1. Apply your improvements to the skill
2. Rerun all test cases into a new `iteration-<N+1>/` directory, including baseline runs. If you're creating a new skill, the baseline is always `without_skill` (no skill) — that stays the same across iterations. If you're improving an existing skill, use your judgment on what makes sense as the baseline: the original version the user came in with, or the previous iteration.
3. Launch the reviewer with `--previous-workspace` pointing at the previous iteration
4. Wait for the user to review and tell you they're done
5. Read the new feedback, improve again, repeat

Keep going until:

- The user says they're happy
- The feedback is all empty (everything looks good)
- You're not making meaningful progress
- The user asks to skip further testing and package the skill

## Advanced Features

### Blind Comparison (Optional)

**Only proceed if the user specifically requests blind comparison.**

For situations where you want a more rigorous comparison between two versions of a skill (e.g., the user asks "is the new version actually better?"), there's a blind comparison system. Read `agents/comparator.md` and `agents/analyzer.md` for the details. The basic idea is: give two outputs to an independent agent without telling it which is which, and let it judge quality. Then analyze why the winner won.

This is optional, requires subagents, and most users won't need it. The human review loop is usually sufficient.

### Description Optimization (Optional)

**Only proceed if the user specifically requests description optimization.**

The description field in SKILL.md frontmatter is the primary mechanism that determines whether the AI assistant invokes a skill. After creating or improving a skill, you can offer: "Would you like me to optimize the skill description for better triggering accuracy? This involves creating test queries and running an optimization loop."

See the main SKILL.md for the full description optimization workflow, or check if your platform supports the CLI tools needed for this feature.

## Next Steps

After completing testing and iteration:

1. Return to the main workflow
2. Proceed to Step 4: Package and Install
3. The skill is ready for production use!
