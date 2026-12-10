# Bob Compatibility Guide for Skill-Creator

This document explains how the skill-creator has been adapted to work in Bob.

## Using Skill-Creator in Bob

**IMPORTANT: Use the `use_skill` tool**

To invoke skill-creator in Bob, use the `use_skill` tool:

```
use_skill(
  skill_name="skill-creator",
  task="Create a skill for [user's request]"
)
```

This ensures proper skill invocation and context management.

## User Experience Philosophy

**Minimize typing, maximize selection:**
- Present options with checkboxes instead of asking for typed input
- Use multiple choice whenever possible
- Only ask for typed input when absolutely necessary (e.g., skill name, specific requirements)
- Provide examples and suggestions to guide selection

## Bob Workflow

### 1. Create the Skill
- Interview user about requirements using **option-based questions**:
  
  **Skill purpose** (if not clear from context):
  "What should this skill do? For example:
  - [ ] Analyze customer feedback
  - [ ] Generate reports
  - [ ] Review code
  - [ ] Transform files
  - [ ] Other: [describe]"
  
  **Trigger conditions**:
  "When should this trigger? Select all that apply:
  - [ ] Specific keywords (which ones?)
  - [ ] Specific file types (which types?)
  - [ ] Specific workflows (describe)
  - [ ] Other (describe)"
  
  **Output format**:
  "What should the output be?
  - [ ] Markdown document
  - [ ] Structured data (JSON/CSV)
  - [ ] Modified files
  - [ ] Analysis/report
  - [ ] Other (describe)"

- Draft SKILL.md with frontmatter and instructions
- Create bundled resources (scripts, references, assets)

- **Testing preference** - Present as clear options:
  "How would you like to proceed?
  - [ ] **Quick draft** - Create skill and package immediately (5-10 min)
  - [ ] **With testing** - Create test cases and iterate (30-60 min)
  
  Recommendation: Quick draft for simple skills, testing for complex workflows."
  
  Based on selection:
  - Quick draft: Skip to step 5 (Packaging)
  - With testing: Proceed to step 2

### 2. Test the Skill (Optional - Sequential with new_task)

**Only proceed if user opted in to testing.**

**IMPORTANT: Workspace Location**
- Create workspace in user's current directory, NOT in .bob folder
- Use: `<skill-name>-workspace/` as sibling to current working directory
- Avoid .bob folder to prevent permission approval prompts on every edit

**RECOMMENDED APPROACH (Orchestrator Mode):**

Use `new_task` to run test cases sequentially with clean context isolation:

```
For each test case:
  1. Use new_task for WITH-SKILL test:
     - Create NEW session with skill access
     - Task: "Execute this skill test case"
     - Skill path: <path-to-skill>
     - Test prompt: <eval prompt>
     - Save outputs to: <skill-name>-workspace/iteration-N/eval-ID/with_skill/outputs/
  
  2. Use new_task for WITHOUT-SKILL baseline:
     - Create NEW session WITHOUT skill access (critical for clean baseline)
     - Task: Same prompt, no skill path provided
     - Save to: <skill-name>-workspace/iteration-N/eval-ID/without_skill/outputs/
  
  3. Create eval_metadata.json for each test case
```

**Why separate sessions matter**: If you run "without skill" in the same session that just used the skill, the skill's instructions are still in context, contaminating the baseline. Each test needs a fresh session.

**FALLBACK APPROACH (if new_task unavailable):**

⚠️ **Warning**: Without new_task, baseline tests are contaminated because the skill is already in your context. This approach is less rigorous but still useful for iteration.

Run tests manually in current context:
```
For each test case:
  1. WITH SKILL:
     - Read the skill's SKILL.md
     - Follow its instructions to complete the test prompt
     - Save outputs to: <skill-name>-workspace/iteration-N/eval-ID/with_skill/outputs/
  
  2. WITHOUT SKILL (contaminated baseline):
     - Try to complete same prompt without referring to skill
     - Note: Skill instructions are still in your context
     - Save to: <skill-name>-workspace/iteration-N/eval-ID/without_skill/outputs/
     - Mark in eval_metadata.json: "baseline_contaminated": true
```

### 3. Evaluate Results (Optional)

**Only proceed if user opted in to testing.**

**RECOMMENDED: Static HTML Viewer**

Generate a standalone HTML review interface:

```bash
python <skill-creator-path>/eval-viewer/generate_review.py \
  <skill-name>-workspace/iteration-N \
  --skill-name "my-skill" \
  --benchmark <skill-name>-workspace/iteration-N/benchmark.json \
  --static <skill-name>-workspace/iteration-N/review.html
```

Then tell the user: "I've generated a review interface at `<skill-name>-workspace/iteration-N/review.html`. Open it in your browser to review outputs and leave feedback. When done, download the feedback.json file and let me know."

**FALLBACK: Inline Presentation**

If HTML generation fails, present results directly:
```
For each test case:
  - Show the user the prompt
  - Show/describe the with-skill output
  - Show/describe the baseline output
  - Ask: "How does this look? Anything you'd change?"
  - Document their feedback
```

### 4. Iterate (Optional - only if testing)

**Only proceed if user opted in to testing and wants to iterate.**

- Apply improvements based on user feedback
- Rerun test cases sequentially
- Collect more feedback
- Repeat until satisfied or user asks to skip to packaging

### 5. Package and Install

- Run `package_skill.py` to create .skill file
- Copy to ~/.bob/skills/ for installation
- User can now use the skill in Bob

## Environment Detection

The skill automatically detects capabilities and adapts:

1. **Check for Orchestrator mode**: If `new_task` is available, use sequential execution with clean context
2. **Check for HTML generation**: Try static HTML viewer first, fall back to inline presentation
3. **Check for CLI tools**: Attempt description optimization if tools are available

Look for workflow sections marked:
- `**WITH new_task (Orchestrator Mode):**` - Preferred approach
- `**WITHOUT SUBAGENTS (Bob and similar environments):**` - Fallback approach

## Capabilities and Workarounds

| Feature | Bob Support | Implementation |
|---------|-------------|----------------|
| **Test execution** | ✅ Sequential | Use `new_task` for clean context isolation |
| **Automated grading** | ✅ Yes | Grade using `agents/grader.md` or write Python scripts |
| **Eval viewer** | ✅ Static HTML | Generate with `--static` flag, user opens manually |
| **Quantitative benchmarking** | ⚠️ Partial | Can aggregate pass rates, but not timing metrics |
| **Blind comparison** | ✅ Sequential | Use `new_task` to run comparisons with clean context |
| **Description optimization** | ⚠️ Maybe | Try CLI tools; skip if unavailable |
| **Parallel execution** | ❌ No | Sequential only (slower but complete) |
| **Real-time metrics** | ❌ No | Cannot capture duration_ms from task notifications |

## Best Practices for Bob

1. **Work in user's directory, not .bob folder** - Create workspace in current directory to avoid permission prompts
2. **Ask about testing preferences** - Don't assume users want formal testing; many prefer to draft and use immediately
3. **Use Orchestrator mode when available** - Switch to Orchestrator mode for `new_task` support, enabling proper context isolation
4. **Always use fresh sessions for baselines** - Critical: "without skill" tests need new sessions to avoid context contamination
5. **Generate static HTML viewer** - Always try the static HTML approach first for better user experience
6. **Keep test sets focused** - 3-5 test cases per iteration is ideal for sequential execution
7. **Automate grading** - Write Python scripts for assertions rather than manual inspection
8. **Document everything** - Save outputs to files with clear naming conventions
9. **Iterate efficiently** - Sequential execution is slower, so make targeted improvements based on clear feedback
10. **Try description optimization** - Attempt CLI tools; they may work in your environment

## Workspace Organization

```
user-workspace/                    # User's current directory
├── my-skill/                      # Skill being developed (NOT in .bob)
│   ├── SKILL.md
│   ├── scripts/
│   └── references/
└── my-skill-workspace/            # Test workspace (sibling to skill)
    ├── evals/
    │   └── evals.json
    ├── iteration-1/
    │   ├── eval-0-tax-form/
    │   │   ├── with_skill/outputs/
    │   │   ├── without_skill/outputs/
    │   │   └── eval_metadata.json
    │   ├── benchmark.json
    │   └── review.html
    └── iteration-2/
        └── ...
```

**After skill is finalized**: Copy to ~/.bob/skills/ for installation, but develop in user's workspace.

## Example Bob Session (With Testing - Orchestrator Mode)

```
User: "Help me create a skill for PDF form filling"

Bob: [Uses use_skill tool to invoke skill-creator]
     
     "I'll create the skill in your current directory to avoid .bob permission issues.
     
     Let me understand what you need:
     
     When should this skill trigger? Select all that apply:
     - [x] When user mentions 'PDF form'
     - [x] When user mentions 'fill form'
     - [ ] For specific file types
     - [ ] Other
     
     What should the output be?
     - [x] Modified PDF files
     - [ ] Markdown document
     - [ ] Structured data
     - [ ] Other
     
     How would you like to proceed?
     - [ ] Quick draft - Create and package immediately (5-10 min)
     - [x] With testing - Create test cases and iterate (30-60 min)"
     
User: [Selects options]

Bob: [Creates ./pdf-form-filler/ directory with SKILL.md]
     [Creates ./pdf-form-filler-workspace/ for test results]
     [Creates test cases in pdf-form-filler-workspace/evals/evals.json]
     
     "I'll test this skill with your 3 test cases using Orchestrator mode
     for clean context isolation. Each test will run in a fresh session..."
     
     [Switches to Orchestrator mode]
     
     [For each test case:]
       [new_task #1: WITH skill - fresh session with skill access]
       [new_task #2: WITHOUT skill - fresh session, no skill access]
     
     [Generates static HTML viewer]
     
     "I've generated a review interface at pdf-form-filler-workspace/iteration-1/review.html.
     Open it in your browser to see:
     - Side-by-side comparison of with-skill vs baseline outputs
     - All 3 test cases with navigation
     - Feedback forms for each test
     
     When you're done reviewing, download the feedback.json file and let me know."
     
User: [Reviews in browser, downloads feedback.json]
     "The tax form looks good but can you add validation?"

Bob: [Reads feedback.json]
     [Updates pdf-form-filler/SKILL.md with validation guidance]
     [Reruns tests in iteration-2 with fresh sessions]
     [Generates new review.html with previous iteration comparison]
     
     "Updated! Check pdf-form-filler-workspace/iteration-2/review.html -
     you can now see the improvements compared to iteration 1.
     
     When you're satisfied, I'll copy the skill to ~/.bob/skills/ for installation."
```

## Example Bob Session (Without Testing - Quick Draft)

```
User: "Help me create a skill for PDF form filling"

Bob: [Uses use_skill tool to invoke skill-creator]
     
     "I'll create the skill in your current directory: ./pdf-form-filler/
     
     How would you like to proceed?
     - [x] Quick draft - Create and package immediately (5-10 min)
     - [ ] With testing - Create test cases and iterate (30-60 min)
     
     Recommendation: Quick draft is perfect for straightforward skills like this."
     
User: [Selects Quick draft]

Bob: [Creates ./pdf-form-filler/ directory with SKILL.md]
     [Drafts skill with form-filling instructions]
     [Creates bundled resources if needed]
     
     "Done! I've created the skill at ./pdf-form-filler/
     
     Ready to package and install it to ~/.bob/skills/?"
     
User: "Yes"

Bob: [Runs package_skill.py]
     [Copies to ~/.bob/skills/]
     
     "Installed! You can now use the pdf-form-filler skill in Bob."
```

## Example Bob Session (Fallback Mode)

```
User: "Help me create a skill for PDF form filling"

Bob: [Interviews user about requirements]
     
     "I'll create the skill in your current directory: ./pdf-form-filler/
     Workspace will be at: ./pdf-form-filler-workspace/"
     
     [Creates skill and workspace directories]
     [Drafts SKILL.md with form-filling instructions]
     [Creates test cases]
     
     "I'll test this skill with your 3 test cases. Since new_task isn't
     available, I'll run them manually in my current context.
     
     ⚠️ Note: The 'without skill' baseline will be contaminated because
     the skill instructions are already in my context. This is less rigorous
     but still useful for iteration."
     
     [Runs each test case sequentially in current context]
     
     "Here are the results:
     
     Test 1: Tax Form
     - With skill: Created filled_tax_form.pdf with all 12 fields populated
     - Without skill (contaminated): Created form but missed 3 required fields
     - The skill version is more complete
     
     Test 2: Application Form
     - With skill: Filled form correctly, proper formatting
     - Without skill (contaminated): Text overlapped in several fields
     - The skill version has better formatting
     
     How do these look? Any issues?"
     
User: "The tax form looks good but can you add validation?"

Bob: [Updates pdf-form-filler/SKILL.md with validation guidance]
     [Reruns tests]
     [Presents new results]
     
     "When you're satisfied, I can copy the skill to ~/.bob/skills/ for installation."
```