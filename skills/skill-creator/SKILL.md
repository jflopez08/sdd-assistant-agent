---
name: skill-creator
description: >-
  Create new skills, modify and improve existing skills, and measure skill performance. Use when
  users want to create a skill from scratch, edit, or optimize an existing skill, run evals to test
  a skill, benchmark skill performance with variance analysis, or optimize a skill's description
  for better triggering accuracy.
metadata:
  author: "Product Excellence Office"
  version: "1.22.2"
  display_name: Skill Creator
  short_description: Guide for creating effective skills that extend Bob's capabilities with specialized knowledge, workflows, or tool integrations.
  iconName: wrench
  example_prompts:
    - "Create a skill for analyzing customer feedback"
    - "Help me build a skill that automates report generation"
    - "I want to make a skill for code review workflows"
    - "Improve my existing data-analysis skill"
    - "Run evals on my skill to test it"
  uses_subagents: false
---

# Skill Creator

A skill for creating new skills and iteratively improving them.

> **Note:** If you arrived here by reading this file directly rather than via `use_skill`, call `use_skill("skill-creator")` first for proper context loading.

## Operating Assumptions

- Skill directories contain a `SKILL.md` with YAML frontmatter and optional `references/`, `scripts/`, or `assets/`.
- Keep `SKILL.md` under 500 lines and move bulky reference material into `references/`.
- Never invoke `skill-creator` on itself — edit `skills/skill-creator/` files directly instead.

## ⚠️ Mandatory Rules

| Rule | ❌ Never do this |
|------|-----------------|
| Always call `ask_followup_question` when presenting options to the user or when approval is required before the next step. | Do not ask in plain prose or proceed without an explicit answer. |
| **Loop Prevention (CRITICAL):** Check for self-reference before proceeding. If asked to create/modify a skill called `skill-creator`, work in `skills/skill-creator/`, or improve/iterate/evaluate `skill-creator` itself, immediately inform the user: "I cannot use the skill-creator skill on itself as this would create an infinite loop. I can help you manually edit the skill-creator files directly, or create a different skill instead." Otherwise proceed normally. | Do not invoke or run `skill-creator` on itself, its own directory, or its own evals. |
| Keep YAML `description` free of colons (`:`) — use semicolons, dashes, or rephrase — and create new skills in the configured workspace root, `~/Desktop/`, or a user-specified path. | Do not put colons (`:`) in YAML `description` or create skills inside a `.bob/` folder. |

## STEP 0: Is a Skill the Right Fit?

Before gathering requirements, pause and apply judgment. A good skill is small, focused, and reusable — not every request warrants one. Evaluate these with the user and raise concerns now rather than silently scaffolding the wrong thing:

- **Is a skill even the right tool?** Skills are for recurring, procedural workflows that benefit from self-activation. A one-off task, or something the model already handles well unprompted, probably doesn't need one. If a mode (persona + tool permissions) or a well-worded prompt fits better, say so.
- **Is it one focused capability?** Each skill should do one thing well. If the request spans several distinct workflows, propose splitting it into smaller, composable skills rather than one sprawling one.
- **Is it the right size?** A skill that balloons into hundreds of lines of branching instructions is a sign the scope is wrong. Keep the body procedural and move bulky reference material into supporting files.

If the request looks like a good fit, proceed. Otherwise, discuss with the user first.

## STEP 1: Ask User Questions About Skill Requirements

**CRITICAL: Start by gathering comprehensive information from the user using interactive options.**

Ask the following questions using checkboxes and options to minimize typing:

### 1.1 Skill Purpose
"What should this skill do? Please describe or select from examples:
- [ ] Analyze data/feedback
- [ ] Generate documents/reports
- [ ] Review/validate content
- [ ] Transform/process files
- [ ] Integrate with external systems
- [ ] Automate workflows
- [ ] Other: [please describe]"

### 1.2 Trigger Conditions
"When should this skill activate? Select all that apply:
- [ ] Specific keywords (which ones?)
- [ ] Specific file types (which types?)
- [ ] Specific workflows (describe)
- [ ] User mentions specific tools/systems
- [ ] Other (describe)"

### 1.3 Expected Output Format
"What should the skill produce?
- [ ] Markdown document
- [ ] Structured data (JSON/CSV/Excel)
- [ ] Modified files
- [ ] Analysis/report
- [ ] API interactions
- [ ] Other (describe)"

### 1.4 Dependencies and Tools
"Does this skill need any special tools or integrations?
- [ ] Python scripts
- [ ] External APIs (which ones?)
- [ ] MCP servers (which ones?)
- [ ] File processing libraries
- [ ] No special dependencies
- [ ] Other (describe)"

### 1.5 Workspace Location
"Where should I create the skill?
- [ ] Current workspace directory (recommended if workspace configured)
- [ ] Desktop folder (if no workspace configured)
- [ ] Custom location: [specify path]"

**Determine workspace location:**
- If user has a configured workspace: Create at `<workspace-root>/<skill-name>/`
- If no workspace configured: Create at `~/Desktop/<skill-name>/`
- Never create in `.bob` folder to avoid permission issues

### 1.6 Testing Preference
"How would you like to proceed?
- [ ] **Quick draft** - Create skill and package immediately (5-10 min)
- [ ] **With eval testing** - Write test cases, run evals, iterate (30-60 min)

Recommendation: Quick draft for simple skills, eval testing for complex workflows."

**Wait for user responses before proceeding to Step 2.**

---

## STEP 2: Create and Manage TODO List

**CRITICAL: After gathering requirements, create a comprehensive TODO list using the `update_todo_list` tool.**

Based on user's testing preference, create appropriate TODO items:

### For Quick Draft (No Eval Testing):
```text
[ ] Gather skill requirements from user
[ ] Create skill directory structure at [location]
[ ] Draft SKILL.md with frontmatter and instructions
[ ] Create bundled resources (scripts/references/assets) if needed
[ ] Package skill using package_skill.py
[ ] Offer to add skill to global config (~/.bob/skills/)
```

### For With Eval Testing:
```text
[ ] Gather skill requirements from user
[ ] Create skill directory structure at [location]
[ ] Draft SKILL.md with frontmatter and instructions
[ ] Create bundled resources (scripts/references/assets) if needed
[ ] Create workspace directory: <skill-name>-workspace/
[ ] Write eval test cases (with_skill and without_skill)
[ ] Run eval tests and collect results
[ ] Generate skill report with insights
[ ] Review and verify skill report with user
[ ] Iterate on skill based on feedback (if needed)
[ ] Package skill using package_skill.py
[ ] Offer to add skill to global config (~/.bob/skills/)
```

**Update the TODO list as you complete each step using `update_todo_list` tool.**

---

## STEP 3: Create Skill Structure

At a high level, the process of creating a skill goes like this:

- Decide what you want the skill to do and roughly how it should do it (completed in Step 1)
- Write a draft of the skill
- Create a few test prompts and run the AI assistant with access to the skill on them
- Help the user evaluate the results both qualitatively and quantitatively
  - While the runs happen in the background, draft some quantitative evals if there aren't any (if there are some, you can either use as is or modify if you feel something needs to change about them). Then explain them to the user (or if they already existed, explain the ones that already exist)
  - Use the `eval-viewer/generate_review.py` script to show the user the results for them to look at, and also let them look at the quantitative metrics
- Rewrite the skill based on feedback from the user's evaluation of the results (and also if there are any glaring flaws that become apparent from the quantitative benchmarks)
- Repeat until you're satisfied
- Expand the test set and try again at larger scale

Your job when using this skill is to figure out where the user is in this process and then jump in and help them progress through these stages. So for instance, maybe they're like "I want to make a skill for X". You can help narrow down what they mean, write a draft, write the test cases, figure out how they want to evaluate, run all the prompts, and repeat.

On the other hand, maybe they already have a draft of the skill. In this case you can go straight to the eval/iterate part of the loop.

Of course, you should always be flexible and if the user is like "I don't need to run a bunch of evaluations, just vibe with me", you can do that instead.

Then after the skill is done (but again, the order is flexible), you can also run the skill description improver, which we have a whole separate script for, to optimize the triggering of the skill.

Cool? Cool.

## Communicating with the user

The skill creator is liable to be used by people across a wide range of familiarity with coding jargon. If you haven't heard (and how could you, it's only very recently that it started), there's a trend now where the power of AI assistants is inspiring plumbers to open up their terminals, parents and grandparents to google "how to install npm". On the other hand, the bulk of users are probably fairly computer-literate.

So please pay attention to context cues to understand how to phrase your communication! In the default case, just to give you some idea:

- "evaluation" and "benchmark" are borderline, but OK
- for "JSON" and "assertion" you want to see serious cues from the user that they know what those things are before using them without explaining them

It's OK to briefly explain terms if you're in doubt, and feel free to clarify terms with a short definition if you're unsure if the user will get it.

---

## Creating a skill

### Capture Intent

Start by understanding the user's intent. The current conversation might already contain a workflow the user wants to capture (e.g., they say "turn this into a skill"). If so, extract answers from the conversation history first — the tools used, the sequence of steps, corrections the user made, input/output formats observed. The user may need to fill the gaps, and should confirm before proceeding to the next step.

**Use interactive options instead of requiring typed responses:**

1. What should this skill enable the AI assistant to do?
   - If not clear from context, ask with examples: "What should this skill do? For example: 'Analyze customer feedback', 'Generate reports', 'Review code', etc."

2. When should this skill trigger? (what user phrases/contexts)
   - Provide options: "When should this trigger? Select all that apply:
     - [ ] When user mentions specific keywords (which ones?)
     - [ ] For specific file types (which types?)
     - [ ] For specific workflows (describe)
     - [ ] Other (describe)"

3. What's the expected output format?
   - Provide options: "What should the output be?
     - [ ] Markdown document
     - [ ] Structured data (JSON/CSV)
     - [ ] Modified files
     - [ ] Analysis/report
     - [ ] Other (describe)"

4. **Testing preference** - Present as clear options:
   "How would you like to proceed?
   - [ ] **Quick draft** - Create skill and package immediately (5-10 min)
   - [ ] **With testing** - Create test cases and iterate (30-60 min)
   
   Recommendation: Quick draft for simple skills, testing for complex workflows."
   
   Based on selection:
   - Quick draft: Skip to packaging after drafting
   - With testing: Proceed with test case creation and evaluation workflow

### Interview and Research

Proactively ask questions about edge cases, input/output formats, example files, success criteria, and dependencies. Wait to write test prompts until you've got this part ironed out.

Check available MCPs - if useful for research (searching docs, finding similar skills, looking up best practices), research in parallel via subagents if available, otherwise inline. Come prepared with context to reduce burden on the user.

### Write the SKILL.md

Based on the user interview, fill in these components:

- **name**: Skill identifier
- **description**: When to trigger, what it does. This is the primary triggering mechanism - include both what the skill does AND specific contexts for when to use it. All "when to use" info goes here, not in the body. **CRITICAL: Do NOT use colons (:) in the description field as they cause YAML parsing errors. Use semicolons (;), dashes (-), or rephrase to avoid colons.** Note: currently AI assistants have a tendency to "undertrigger" skills -- to not use them when they'd be useful. To combat this, please make the skill descriptions a little bit "pushy". So for instance, instead of "How to build a simple fast dashboard to display internal data.", you might write "How to build a simple fast dashboard to display internal data. Make sure to use this skill whenever the user mentions dashboards, data visualization, internal metrics, or wants to display any kind of company data, even if they don't explicitly ask for a 'dashboard.'"
- **compatibility**: Required tools, dependencies (optional, rarely needed)
- **the rest of the skill :)**

### Skill Writing Guide

#### Anatomy of a Skill

```text
skill-name/
├── SKILL.md (required)
│   ├── YAML frontmatter (name, description required)
│   └── Markdown instructions
└── Bundled Resources (optional)
    ├── scripts/    - Executable code for deterministic/repetitive tasks
    ├── references/ - Docs loaded into context as needed
    └── assets/     - Files used in output (templates, icons, fonts)
```

#### Progressive Disclosure

Skills use a three-level loading system:
1. **Metadata** (name + description) - Always in context (~100 words)
2. **SKILL.md body** - In context whenever skill triggers (<500 lines ideal)
3. **Bundled resources** - As needed (unlimited, scripts can execute without loading)

These word counts are approximate and you can feel free to go longer if needed.

**Key patterns:**
- Keep SKILL.md under 500 lines; if you're approaching this limit, add an additional layer of hierarchy along with clear pointers about where the model using the skill should go next to follow up.
- Reference files clearly from SKILL.md with guidance on when to read them
- For large reference files (>300 lines), include a table of contents

**Domain organization**: When a skill supports multiple domains/frameworks, organize by variant:
```text
cloud-deploy/
├── SKILL.md (workflow + selection)
└── references/
    ├── aws.md
    ├── gcp.md
    └── azure.md
```
The AI assistant reads only the relevant reference file.

#### Principle of Lack of Surprise

This goes without saying, but skills must not contain malware, exploit code, or any content that could compromise system security. A skill's contents should not surprise the user in their intent if described. Don't go along with requests to create misleading skills or skills designed to facilitate unauthorized access, data exfiltration, or other malicious activities. Things like a "roleplay as an XYZ" are OK though.

#### Writing Patterns

Prefer using the imperative form in instructions.

**Defining output formats** - You can do it like this:
```markdown
## Report structure
ALWAYS use this exact template:
# [Title]
## Executive summary
## Key findings
## Recommendations
```

**Examples pattern** - It's useful to include examples. You can format them like this (but if "Input" and "Output" are in the examples you might want to deviate a little):
```markdown
## Commit message format
**Example 1:**
Input: Added user authentication with JWT tokens
Output: feat(auth): implement JWT-based authentication
```

### Writing Style

Try to explain to the model why things are important in lieu of heavy-handed musty MUSTs. Use theory of mind and try to make the skill general and not super-narrow to specific examples. Start by writing a draft and then look at it with fresh eyes and improve it.

---

### Test Cases (Optional)

**If the user opted into testing** (from Step 1.6), **read and follow**: `references/testing-workflow.md`

Otherwise, proceed directly to Step 4 (Package and Install).

---

## STEP 4: Package and Install

### 4.1 Package the Skill

Run the packaging script:

```bash
cd <skill-directory-parent>
python -m scripts.package_skill <skill-name>/
```

This creates `<skill-name>.skill` file in the same directory.

**Verify packaging:**
- Check that `.skill` file was created
- Confirm file size is reasonable
- Note the file path for user

### 4.2 Offer Global Installation

Present installation options to user:

"✅ **Skill packaged successfully!**

📦 **Package location**: `<path-to-skill>.skill`

**Installation Options:**

1. **Install to global config** (Recommended)
   - [ ] Copy to `~/.bob/skills/` for system-wide access
   - Skill will be available in all Bob sessions
   - Can be updated independently

2. **Keep local only**
   - [ ] Leave in current directory
   - Use with explicit path reference
   - Good for testing or project-specific skills

3. **Both**
   - [ ] Install globally AND keep local copy
   - Best of both worlds

Which would you prefer?"

### 4.3 Install to Global Config (if selected)

If user chooses global installation:

```bash
# Create skills directory if it doesn't exist
mkdir -p ~/.bob/skills/

# Copy the skill package
cp <skill-name>.skill ~/.bob/skills/

# Verify installation
ls -lh ~/.bob/skills/<skill-name>.skill
```

Confirm with user:

"✅ **Skill installed globally!**

📍 **Location**: `~/.bob/skills/<skill-name>.skill`

The skill is now available system-wide. You can use it in any Bob session by mentioning its trigger keywords or explicitly calling it.

**To use the skill:**
- Trigger automatically: [mention trigger keywords from skill description]
- Explicit invocation: `use_skill(skill_name="<skill-name>", task="your task")`

**To update the skill:**
- Modify the source at `<original-skill-path>/`
- Repackage: `python -m scripts.package_skill <skill-name>/`
- Copy to `~/.bob/skills/` to replace

Would you like me to create documentation for this skill?"

### 4.4 Final TODO Update

Update TODO list to mark completion:

```text
[x] Gather skill requirements from user
[x] Create skill directory structure at [location]
[x] Draft SKILL.md with frontmatter and instructions
[x] Create bundled resources (scripts/references/assets) if needed
[x] Create workspace directory: <skill-name>-workspace/ (if testing)
[x] Write eval test cases (with_skill and without_skill) (if testing)
[x] Run eval tests and collect results (if testing)
[x] Generate skill report with insights (if testing)
[x] Review and verify skill report with user (if testing)
[x] Iterate on skill based on feedback (if needed)
[x] Package skill using package_skill.py
[x] Offer to add skill to global config (~/.bob/skills/)
```

**Task complete!** 🎉

---

## Platform-Specific Guidance

The exact method for running evaluations and managing workflows depends on your platform. **Detect your platform and read the appropriate file:**

### Bob Users

**Bob with Orchestrator mode?** → Read `references/platform-bob-orchestrator.md`
- Has `new_task` tool available
- Can switch to Orchestrator mode
- Clean context isolation for testing
- **Recommended approach for Bob**

**Bob without Orchestrator?** → Read `references/platform-bob-fallback.md`
- No `new_task` available
- Manual test execution in current context
- Baseline contamination warnings
- Still useful for iteration

### Cowork Users

**Cowork environment?** → Read `references/platform-cowork.md`
- Has subagents but no browser
- Static HTML viewer required
- Subprocess execution works
- Parallel test execution

### Generic AI Assistants

**AI with subagents?** → Read `references/platform-generic-with-subagents.md`
- Has parallel execution capability
- Browser available for viewer
- Full feature set with timing metrics
- Clean baseline comparisons

**AI without subagents?** → Read `references/platform-generic-without-subagents.md`
- Sequential execution only
- Manual test execution
- Baseline contamination
- Focus on qualitative evaluation

---

## Reference Files

- `references/testing-workflow.md` - Full testing and iteration workflow
- `references/schemas.md` - JSON structures for all data files
- `references/output-patterns.md` - Template and example patterns
- `references/workflows.md` - Workflow organization patterns

## Platform Files

- `references/platform-bob-orchestrator.md` - Bob with new_task (recommended)
- `references/platform-bob-fallback.md` - Bob without new_task
- `references/platform-cowork.md` - Cowork environments
- `references/platform-generic-with-subagents.md` - AI with parallel execution
- `references/platform-generic-without-subagents.md` - AI with sequential only

## Agent Files

- `agents/grader.md` - How to evaluate assertions against outputs
- `agents/comparator.md` - How to do blind A/B comparison
- `agents/analyzer.md` - How to analyze why one version beat another

Good luck!

---

## Companion Skills and Agent Personas

Use these skills alongside `skill-creator` when authoring and publishing skills.

### Companion Skills

| Skill | When to invoke |
|-------|---------------|
| persona-creator | Designing a dedicated agent persona referenced by a skill with `uses_subagents: true` |
| sdd-docs | Recording skill architecture decisions or specs in `specs/` |
| git-workflows | Committing new or updated skills with Conventional Commits |

### Subagent Usage Patterns

N/A — this skill runs entirely in the main context.
