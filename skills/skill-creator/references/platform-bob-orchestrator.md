# Bob with Orchestrator Mode

This platform file provides guidance for using skill-creator in Bob with Orchestrator mode and the `new_task` tool.

## Contents

- [Prerequisites](#prerequisites)
- [When to Use This Platform](#when-to-use-this-platform)
- [Workspace Setup](#workspace-setup)
- [Testing Workflow Adaptations](#testing-workflow-adaptations)
  - [Switching to Orchestrator Mode](#switching-to-orchestrator-mode)
  - [Running Test Cases](#running-test-cases)
  - [Generating Review Interface](#generating-review-interface)
  - [Grading and Benchmarking](#grading-and-benchmarking)
  - [Feedback Collection](#feedback-collection)
  - [Iteration](#iteration)
- [Advanced Features](#advanced-features)
  - [Blind Comparison](#blind-comparison)
  - [Description Optimization](#description-optimization)
- [Packaging](#packaging)
- [Best Practices](#best-practices)
- [Troubleshooting](#troubleshooting)

## Prerequisites

- Bob AI assistant
- `new_task` tool available
- Can switch to Orchestrator mode
- Python 3.11+ for scripts

## When to Use This Platform

Use this platform file when:

- You're working in Bob
- You have access to the `new_task` tool
- You can switch to Orchestrator mode
- You want clean context isolation for testing

This is the **recommended approach** for Bob users.

## Workspace Setup

**CRITICAL: Workspace Location**

- Create skill in user's current directory, NOT in .bob folder
- Create workspace as sibling: `<skill-name>-workspace/`
- After finalization, copy to ~/.bob/skills/ for installation
- This avoids permission approval prompts on every edit

Example structure:

```
/Users/username/projects/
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

### Switching to Orchestrator Mode

Before running eval tests, switch to Orchestrator mode to access the `new_task` tool:

```
switch_mode(
  mode_slug="orchestrator",
  reason="Need to run eval tests with clean context isolation using new_task tool"
)
```

### Running Test Cases

**CRITICAL: Use separate new_task sessions for WITH-skill and WITHOUT-skill tests to avoid context contamination.**

For each test case:

#### 1. Run WITH-skill test using new_task

```
new_task(
  mode="code",
  message="Execute this skill test case:
  
  - Skill path: <path-to-skill>
  - Task: <eval prompt>
  - Input files: <eval files if any, or 'none'>
  - Save outputs to: <skill-name>-workspace/iteration-1/eval-<id>-<name>/with_skill/outputs/
  - Outputs to save: <what the user cares about — e.g., 'the .docx file', 'the final CSV'>
  
  After completing the task, save all specified outputs to the directory above."
)
```

#### 2. Run WITHOUT-skill baseline using new_task (SEPARATE session)

**CRITICAL**: This MUST be a separate new_task session with NO skill access.

```
new_task(
  mode="code",
  message="Execute this baseline test case WITHOUT any skill:
  
  - Task: <same eval prompt as above>
  - Input files: <same as above>
  - Save outputs to: <skill-name>-workspace/iteration-1/eval-<id>-<name>/without_skill/outputs/
  - Outputs to save: <same as above>
  
  Complete this task using only your built-in capabilities, without loading any skills.
  After completing the task, save all specified outputs to the directory above."
)
```

**Why separate sessions matter**: If you run without-skill in the same session that just used the skill, the skill's instructions are still in context, contaminating the baseline. Each test needs a fresh session.

#### 3. Create eval_metadata.json for each test

```json
{
  "eval_id": 1,
  "eval_name": "descriptive-name-here",
  "prompt": "The user's task prompt",
  "expected_output": "Description of expected result",
  "assertions": []
}
```

### Generating Review Interface

Use the static HTML approach since Bob may not have browser access:

```bash
python <skill-creator-path>/eval-viewer/generate_review.py \
  <skill-name>-workspace/iteration-1 \
  --skill-name "my-skill" \
  --benchmark <skill-name>-workspace/iteration-1/benchmark.json \
  --static <skill-name>-workspace/iteration-1/review.html
```

Then tell the user: "I've generated a review interface at `<skill-name>-workspace/iteration-1/review.html`. Open it in your browser to review outputs and leave feedback. When done, download the feedback.json file and let me know."

### Grading and Benchmarking

**Automated Grading (Preferred)**

- Write Python scripts to check assertions
- Save to `<skill-name>-workspace/grading_scripts/`
- Run and save results to `grading.json`

**Manual Grading (Fallback)**

- Review outputs against assertions inline
- Document pass/fail with evidence
- Save to `grading.json`

**Aggregation**

```bash
python -m scripts.aggregate_benchmark <skill-name>-workspace/iteration-1 --skill-name <skill-name>
```

Produces:

- `benchmark.json`: Quantitative metrics (pass rates, not timing)
- `benchmark.md`: Human-readable summary

**Note**: Real-time timing metrics (duration_ms) may not be available from new_task notifications. Focus on pass rates and assertion results.

### Feedback Collection

After the user reviews in their browser:

1. They click "Submit All Reviews" in the viewer
2. Browser downloads `feedback.json`
3. User tells you they're done
4. Read `feedback.json` from their downloads or ask them to copy it to the workspace

### Iteration

After reading feedback:

1. Apply improvements to the skill
2. Rerun all test cases in `iteration-2/` using new_task (separate sessions)
3. Generate new review.html with `--previous-workspace iteration-1`
4. Repeat until satisfied

## Advanced Features

### Blind Comparison

Use `new_task` to run A/B comparisons with clean context:

1. Spawn independent evaluation tasks
2. Don't tell the evaluator which version is which
3. Let it judge quality
4. Analyze why the winner won

See `agents/comparator.md` and `agents/analyzer.md` for details.

### Description Optimization

Try running the CLI tools - they may work in Bob:

```bash
python -m scripts.run_loop \
  --eval-set <path-to-trigger-eval.json> \
  --skill-path <path-to-skill> \
  --model <model-id> \
  --max-iterations 5 \
  --verbose
```

If CLI tools don't work, skip this step.

## Packaging

Packaging works normally with `package_skill.py`:

```bash
cd <skill-directory-parent>
python -m scripts.package_skill <skill-name>/
```

This creates `<skill-name>.skill` file.

### Installation

Copy to global config for system-wide access:

```bash
mkdir -p ~/.bob/skills/
cp <skill-name>.skill ~/.bob/skills/
ls -lh ~/.bob/skills/<skill-name>.skill
```

The skill is now available in all Bob sessions.

## Best Practices

1. **Always use separate new_task sessions** for with-skill and without-skill tests
2. **Create workspace in user's directory**, not .bob folder
3. **Use static HTML viewer** for better compatibility
4. **Automate grading** with Python scripts when possible
5. **Focus on pass rates** rather than timing metrics
6. **Keep test sets focused** - 3-5 test cases per iteration
7. **Document everything** - Save outputs with clear naming
8. **Iterate efficiently** - Sequential execution is slower, make targeted improvements

## Troubleshooting

**Issue**: Permission prompts when editing workspace files

- **Solution**: Ensure workspace is in user's directory, not .bob folder

**Issue**: Baseline tests seem to know about the skill

- **Solution**: Verify you're using separate new_task sessions, not running in same context

**Issue**: Viewer doesn't open automatically

- **Solution**: Use --static flag and tell user to open HTML file manually

**Issue**: Timing metrics missing from benchmark

- **Solution**: This is expected - focus on pass rates and assertion results

**Issue**: CLI tools for description optimization don't work

- **Solution**: Skip description optimization or try alternative approaches
