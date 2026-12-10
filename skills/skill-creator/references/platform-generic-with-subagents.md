# Generic AI Assistant with Subagents

This platform file provides guidance for AI assistants with subagent/parallel execution capabilities.

## Contents

- [Prerequisites](#prerequisites)
- [When to Use This Platform](#when-to-use-this-platform)
- [Workspace Setup](#workspace-setup)
- [Testing Workflow Adaptations](#testing-workflow-adaptations)
  - [Running Test Cases with Subagents](#running-test-cases-with-subagents)
  - [Capturing Timing Data](#capturing-timing-data)
  - [Interactive Viewer](#interactive-viewer)
  - [Feedback Collection](#feedback-collection)
  - [Grading and Benchmarking](#grading-and-benchmarking)
  - [Iteration](#iteration)
- [Advanced Features](#advanced-features)
  - [Blind Comparison](#blind-comparison)
  - [Description Optimization](#description-optimization)
- [Packaging](#packaging)
- [Best Practices](#best-practices)
- [Troubleshooting](#troubleshooting)

## Prerequisites

- AI assistant with subagent support
- Parallel execution capability
- Browser available for viewer
- Python 3.11+ for scripts

## When to Use This Platform

Use this platform file when:

- You have subagent or parallel execution support
- You can spawn independent execution contexts
- You have browser access for the viewer
- You're not using Bob or Cowork specifically

## Workspace Setup

**Workspace Location**

- Create workspace in user's current working directory
- Use: `<skill-name>-workspace/` as sibling to skill directory
- Organize by iteration: `iteration-1/`, `iteration-2/`, etc.

Example structure:

```
/workspace/
├── my-skill/                    # Skill being developed
│   ├── SKILL.md
│   ├── scripts/
│   └── references/
└── my-skill-workspace/          # Test workspace (sibling)
    ├── evals/
    │   └── evals.json
    └── iteration-1/
        ├── eval-0-basic/
        │   ├── with_skill/outputs/
        │   ├── without_skill/outputs/
        │   └── eval_metadata.json
        ├── benchmark.json
        └── review.html
```

## Testing Workflow Adaptations

### Running Test Cases with Subagents

Spawn subagents for parallel execution. For each test case, spawn two subagents in the same turn:

**With-skill run:**

```
Execute this task:
- Skill path: <path-to-skill>
- Task: <eval prompt>
- Input files: <eval files if any, or "none">
- Save outputs to: <workspace>/iteration-<N>/eval-<ID>-<name>/with_skill/outputs/
- Outputs to save: <what the user cares about>
```

**Baseline run** (same prompt, no skill):

```
Execute this task:
- Task: <same eval prompt>
- Input files: <same as above>
- Save outputs to: <workspace>/iteration-<N>/eval-<ID>-<name>/without_skill/outputs/
- Outputs to save: <same as above>

Complete this task WITHOUT loading any skills.
```

**CRITICAL**: Ensure clean context isolation. Each subagent should start with a fresh context - the baseline subagent should not have access to the skill's instructions.

Launch all runs at once so they finish around the same time.

### Capturing Timing Data

If your platform provides timing notifications when subagent tasks complete, capture this data immediately:

```json
{
  "total_tokens": 84852,
  "duration_ms": 23332,
  "total_duration_seconds": 23.3
}
```

Save to `timing.json` in each run directory. This is the only opportunity to capture this data.

### Interactive Viewer

Launch the viewer with browser support:

```bash
nohup python <skill-creator-path>/eval-viewer/generate_review.py \
  <workspace>/iteration-N \
  --skill-name "my-skill" \
  --benchmark <workspace>/iteration-N/benchmark.json \
  > /dev/null 2>&1 &
VIEWER_PID=$!
```

For iteration 2+, also pass `--previous-workspace <workspace>/iteration-<N-1>`.

The viewer will open in the user's browser automatically. Tell them: "I've opened the results in your browser. There are two tabs — 'Outputs' lets you click through each test case and leave feedback, 'Benchmark' shows the quantitative comparison. When you're done, come back here and let me know."

### Feedback Collection

The viewer runs as a local server. When the user clicks "Submit All Reviews", it saves `feedback.json` to the workspace directory.

After the user tells you they're done:

1. Read `<workspace>/iteration-N/feedback.json`
2. Kill the viewer server: `kill $VIEWER_PID 2>/dev/null`
3. Process the feedback

### Grading and Benchmarking

**Automated Grading (Preferred)**

- Spawn a grader subagent that reads `agents/grader.md`
- Or write Python scripts to check assertions
- Save results to `grading.json`

**Aggregation**

```bash
python -m scripts.aggregate_benchmark <workspace>/iteration-N --skill-name <name>
```

Produces:

- `benchmark.json`: Quantitative metrics with timing
- `benchmark.md`: Human-readable summary

### Iteration

After reading feedback:

1. Apply improvements to the skill
2. Rerun all test cases in `iteration-<N+1>/` with fresh subagents
3. Launch viewer with `--previous-workspace iteration-<N>`
4. Repeat until satisfied

## Advanced Features

### Blind Comparison

Blind comparison works well with subagents:

1. Spawn independent evaluation subagents
2. Give them two outputs without identifying which is which
3. Let them judge quality
4. Analyze why the winner won

See `agents/comparator.md` and `agents/analyzer.md` for details.

### Description Optimization

Run the optimization loop:

```bash
python -m scripts.run_loop \
  --eval-set <path-to-trigger-eval.json> \
  --skill-path <path-to-skill> \
  --model <model-id> \
  --max-iterations 5 \
  --verbose
```

This automatically iterates on the skill description to improve triggering accuracy.

## Packaging

Packaging works normally with `package_skill.py`:

```bash
cd <skill-directory-parent>
python -m scripts.package_skill <skill-name>/
```

This creates `<skill-name>.skill` file.

## Best Practices

1. **Use parallel execution** - Spawn all test runs at once
2. **Ensure clean context isolation** - Baseline subagents should not see skill
3. **Capture timing data** - Save immediately when notifications arrive
4. **Use interactive viewer** - Better UX than static HTML
5. **Automate grading** - Use subagents or scripts
6. **Keep test sets focused** - 3-5 test cases per iteration
7. **Document everything** - Save outputs with clear naming

## Troubleshooting

**Issue**: Baseline tests seem to know about the skill

- **Solution**: Verify subagents have clean context isolation

**Issue**: Timing data missing

- **Solution**: Check if your platform provides timing notifications; if not, skip timing metrics

**Issue**: Viewer doesn't open

- **Solution**: Check browser availability; fallback to --static flag if needed

**Issue**: Parallel execution causes issues

- **Solution**: Run test cases sequentially instead
