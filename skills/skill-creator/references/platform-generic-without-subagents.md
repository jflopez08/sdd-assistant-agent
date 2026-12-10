# Generic AI Assistant without Subagents

This platform file provides guidance for AI assistants without subagent/parallel execution capabilities.

## Contents

- [Prerequisites](#prerequisites)
- [When to Use This Platform](#when-to-use-this-platform)
- [Workspace Setup](#workspace-setup)
- [Testing Workflow Adaptations](#testing-workflow-adaptations)
  - [Baseline Contamination Warning](#️-baseline-contamination-warning)
  - [Running Test Cases Manually](#running-test-cases-manually)
  - [Presenting Results](#presenting-results)
  - [Grading](#grading)
  - [Feedback Collection](#feedback-collection)
  - [Iteration](#iteration)
- [Packaging](#packaging)
- [Best Practices](#best-practices)
- [Limitations](#limitations)
- [When to Upgrade](#when-to-upgrade)
- [Troubleshooting](#troubleshooting)

## Prerequisites

- AI assistant without subagent support
- Sequential execution only
- Running in current context
- Python 3.11+ for scripts

## When to Use This Platform

Use this platform file when:

- You don't have subagent or parallel execution support
- You must run tests sequentially in current context
- You're not using Bob or Cowork specifically
- You need a fallback approach

**Note**: This approach has limitations (baseline contamination) but is still useful for iteration.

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
        └── feedback.md
```

## Testing Workflow Adaptations

### ⚠️ Baseline Contamination Warning

**CRITICAL LIMITATION**: Without subagents, baseline tests are contaminated because the skill is already in your context.

When you run a "without skill" test after reading the skill's SKILL.md, the skill's instructions are still in your context. This means the baseline isn't truly independent.

**Mitigation**:

- Mark baselines as contaminated in eval_metadata.json: `"baseline_contaminated": true`
- Focus on qualitative evaluation rather than quantitative comparison
- Use human review to assess skill value
- Acknowledge the limitation to the user

Despite this limitation, the workflow is still useful for iteration and user feedback.

### Running Test Cases Manually

For each test case:

#### 1. Run WITH-skill test

1. Read the skill's SKILL.md
2. Follow its instructions to complete the test prompt
3. Save outputs to: `<skill-name>-workspace/iteration-1/eval-<id>-<name>/with_skill/outputs/`

#### 2. Run WITHOUT-skill baseline (contaminated)

⚠️ **Contamination Note**: The skill instructions are still in your context from step 1.

1. Try to complete the same prompt without referring to the skill
2. Use only your built-in capabilities
3. Save outputs to: `<skill-name>-workspace/iteration-1/eval-<id>-<name>/without_skill/outputs/`
4. Mark in eval_metadata.json: `"baseline_contaminated": true`

#### 3. Create eval_metadata.json

```json
{
  "eval_id": 1,
  "eval_name": "descriptive-name-here",
  "prompt": "The user's task prompt",
  "expected_output": "Description of expected result",
  "baseline_contaminated": true,
  "assertions": []
}
```

### Presenting Results

Present results directly in the conversation:

For each test case:

1. Show the user the prompt
2. Show/describe the with-skill output
   - If it's a file (docx, xlsx, pdf), save it and tell them where it is
   - If it's text/markdown, show it inline
3. Show/describe the baseline output (note contamination)
4. Ask for feedback: "How does this look? Anything you'd change?"
5. Document their feedback

Example presentation:

```markdown
## Test Case 1: Data Analysis

**Prompt**: Analyze sales data and create a summary report

**With Skill Output**:
- Created analysis_report.md with 5 key insights
- Included 3 visualizations (charts saved to outputs/)
- Executive summary with recommendations

**Without Skill Output** (⚠️ contaminated baseline):
- Created basic_analysis.md with 3 insights
- No visualizations
- Missing executive summary

**Comparison**: The skill version is more comprehensive and structured.

How does this look? Any issues with the with-skill output?
```

### Grading

**Manual Grading Only**

- Review outputs against assertions inline
- Document pass/fail with clear evidence
- Save to `grading.json`

**No Automated Benchmarking**

- Skip `aggregate_benchmark.py` (requires clean baselines)
- Focus on qualitative feedback
- Document improvements iteration-to-iteration

### Feedback Collection

Collect feedback directly in conversation:

1. Present each test case result
2. Ask for user feedback
3. Document in `<skill-name>-workspace/iteration-1/feedback.md`

Example feedback.md:

```markdown
# Iteration 1 Feedback

## Test Case 1: Data Analysis
- ✅ Good structure and insights
- ⚠️ Could add more context for recommendations
- 💡 Consider adding trend analysis

## Test Case 2: Report Generation
- ✅ Clean formatting
- ❌ Missing table of contents
- 💡 Add page numbers

## Overall
- Skill provides good structure
- Need better error handling
- Consider adding templates
```

### Iteration

After collecting feedback:

1. Apply improvements to the skill
2. Rerun test cases manually in `iteration-2/`
3. Present new results with comparison to iteration-1
4. Collect more feedback
5. Repeat until satisfied

## Packaging

Packaging works normally with `package_skill.py`:

```bash
cd <skill-directory-parent>
python -m scripts.package_skill <skill-name>/
```

This creates `<skill-name>.skill` file.

## Best Practices

1. **Acknowledge contamination** - Be transparent with user about baseline limitations
2. **Focus on qualitative feedback** - User review is more valuable than contaminated metrics
3. **Document feedback clearly** - Use markdown files for tracking
4. **Iterate based on user input** - Their feedback is the primary signal
5. **Keep test sets small** - 3-5 test cases, manual execution is slower
6. **Look for obvious improvements** - Don't over-optimize based on contaminated baselines

## Limitations

**Cannot do:**

- Clean baseline comparisons (context contamination)
- Quantitative benchmarking (unreliable metrics)
- Parallel test execution (sequential only)
- Automated viewer generation (manual presentation)
- Real-time timing metrics (not available)

**Can do:**

- Iterate on skill improvements
- Collect qualitative user feedback
- Identify obvious issues
- Refine skill instructions
- Package and install skills

## When to Upgrade

Consider switching to a platform with subagents if:

- You gain access to subagent capabilities
- You need clean baseline comparisons
- You want quantitative metrics
- You're testing complex skills
- You need rigorous validation

## Troubleshooting

**Issue**: Hard to remember skill instructions when running baseline

- **Solution**: This is expected (contamination). Focus on user feedback instead

**Issue**: Results seem too similar between with-skill and baseline

- **Solution**: This is contamination. Acknowledge it and rely on user judgment

**Issue**: Difficult to present complex outputs inline

- **Solution**: Save files to workspace and tell user where to find them

**Issue**: Can't generate quantitative metrics

- **Solution**: This is expected without clean baselines. Focus on qualitative evaluation
