# Cowork Environments

This platform file provides guidance for using skill-creator in Cowork environments.

## Contents

- [Prerequisites](#prerequisites)
- [When to Use This Platform](#when-to-use-this-platform)
- [Workspace Setup](#workspace-setup)
- [Testing Workflow Adaptations](#testing-workflow-adaptations)
  - [Running Test Cases with Subagents](#running-test-cases-with-subagents)
  - [Timeout Handling](#timeout-handling)
  - [Static HTML Viewer (Required)](#static-html-viewer-required)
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

- Cowork AI assistant
- Subagents available for parallel execution
- No browser/display available (headless)
- Subprocess execution works
- Python 3.11+ for scripts

## When to Use This Platform

Use this platform file when:

- You're working in Cowork
- You have subagents for parallel execution
- You're in a headless environment (no display)
- You can execute subprocesses

## Workspace Setup

**Workspace Location**

- Create workspace in user's current working directory
- Use: `<skill-name>-workspace/` as sibling to skill directory
- Organize by iteration: `iteration-1/`, `iteration-2/`, etc.

Example structure:

```text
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

Cowork supports parallel subagent execution. For each test case, spawn two subagents in the same turn:

**With-skill run:**

```markdown
Execute this task:
- Skill path: <path-to-skill>
- Task: <eval prompt>
- Input files: <eval files if any, or "none">
- Save outputs to: <workspace>/iteration-<N>/eval-<ID>-<name>/with_skill/outputs/
- Outputs to save: <what the user cares about>
```

**Baseline run** (same prompt, no skill):

```markdown
Execute this task:
- Task: <same eval prompt>
- Input files: <same as above>
- Save outputs to: <workspace>/iteration-<N>/eval-<ID>-<name>/without_skill/outputs/
- Outputs to save: <same as above>

Complete this task WITHOUT loading any skills.
```

Launch all runs at once so they finish around the same time.

### Timeout Handling

Cowork environments may have timeout issues. If you encounter timeouts:

1. Run test cases sequentially instead of parallel
2. Reduce the number of test cases per iteration
3. Simplify test prompts to reduce execution time

### Static HTML Viewer (Required)

**CRITICAL**: Cowork has no browser/display, so you MUST use the static HTML approach.

```bash
python <skill-creator-path>/eval-viewer/generate_review.py \
  <workspace>/iteration-N \
  --skill-name "my-skill" \
  --benchmark <workspace>/iteration-N/benchmark.json \
  --static <workspace>/iteration-N/review.html
```

**Do NOT use `webbrowser.open()`** - it will fail in headless environments.

Tell the user: "I've generated a review interface at `<workspace>/iteration-N/review.html`. Download this file and open it in your browser to review outputs and leave feedback."

### Feedback Collection

Since there's no running server, the viewer's "Submit All Reviews" button will download `feedback.json` as a file.

After the user reviews:

1. They click "Submit All Reviews" in the viewer
2. Browser downloads `feedback.json`
3. User uploads `feedback.json` back to the workspace
4. You read it from `<workspace>/iteration-N/feedback.json`

### Grading and Benchmarking

**Automated Grading (Preferred)**

- Write Python scripts to check assertions
- Run via subprocess
- Save results to `grading.json`

**Aggregation**

```bash
python -m scripts.aggregate_benchmark <workspace>/iteration-N --skill-name <name>
```

Produces:

- `benchmark.json`: Quantitative metrics
- `benchmark.md`: Human-readable summary

### Iteration

After reading feedback:

1. Apply improvements to the skill
2. Rerun all test cases in `iteration-<N+1>/`
3. Generate new review.html with `--previous-workspace iteration-<N>`
4. Repeat until satisfied

## Advanced Features

### Blind Comparison

Blind comparison works with subagents:

1. Spawn independent evaluation subagents
2. Don't tell them which version is which
3. Let them judge quality
4. Analyze results

See `agents/comparator.md` and `agents/analyzer.md` for details.

### Description Optimization

CLI tools may work via subprocess in Cowork:

```bash
python -m scripts.run_loop \
  --eval-set <path-to-trigger-eval.json> \
  --skill-path <path-to-skill> \
  --model <model-id> \
  --max-iterations 5 \
  --verbose
```

Try running it. If it works, great! If not, skip this step.

## Packaging

Packaging works normally with `package_skill.py`:

```bash
cd <skill-directory-parent>
python -m scripts.package_skill <skill-name>/
```

This creates `<skill-name>.skill` file.

## Best Practices

1. **Always use --static flag** for viewer generation
2. **Handle timeouts gracefully** - switch to sequential if needed
3. **Use subprocess for scripts** - they work well in Cowork
4. **Keep test sets focused** - 3-5 test cases per iteration
5. **Document everything** - Save outputs with clear naming
6. **Automate grading** - Scripts work well via subprocess
7. **Plan for file transfers** - User needs to download/upload feedback.json

## Troubleshooting

**Issue**: Subagent timeouts

- **Solution**: Run test cases sequentially instead of parallel, or reduce test complexity

**Issue**: webbrowser.open() fails

- **Solution**: Always use --static flag, never try to open browser

**Issue**: Feedback.json not found

- **Solution**: User needs to download from browser and upload to workspace

**Issue**: CLI tools don't work

- **Solution**: Try subprocess execution; if it fails, skip description optimization

**Issue**: Can't see viewer output

- **Solution**: Generate static HTML and tell user to download it
