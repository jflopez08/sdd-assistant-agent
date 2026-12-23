# Skill Authoring, Platform Summary, and Packaging Walkthrough

Extracted examples, platform summaries, and packaging/installation walkthrough templates for
`skill-creator`. See [`../SKILL.md`](../SKILL.md) for the core `STEP 0`–`STEP 4` workflow and
mandatory rules.

## Contents

- [Skill Writing Guide Details](#skill-writing-guide-details)
- [Packaging and Global Installation Walkthrough](#packaging-and-global-installation-walkthrough)
- [Platform-Specific Guidance Summary](#platform-specific-guidance-summary)

---

## Skill Writing Guide Details

### Anatomy of a Skill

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

### Progressive Disclosure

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

### Principle of Lack of Surprise

This goes without saying, but skills must not contain malware, exploit code, or any content that could compromise system security. A skill's contents should not surprise the user in their intent if described. Don't go along with requests to create misleading skills or skills designed to facilitate unauthorized access, data exfiltration, or other malicious activities. Things like a "roleplay as an XYZ" are OK though.

### Writing Patterns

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

---

## Packaging and Global Installation Walkthrough

### Package the Skill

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

### Offer Global Installation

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

### Install to Global Config (if selected)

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

### Final TODO Update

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

**Task complete!**

---

## Platform-Specific Guidance Summary

The exact method for running evaluations and managing workflows depends on your platform. Detect
your platform and read the appropriate file:

### Bob Users

**Bob with Orchestrator mode?** → Read [`platform-bob-orchestrator.md`](platform-bob-orchestrator.md)
- Has `new_task` tool available
- Can switch to Orchestrator mode
- Clean context isolation for testing
- **Recommended approach for Bob**

**Bob without Orchestrator?** → Read [`platform-bob-fallback.md`](platform-bob-fallback.md)
- No `new_task` available
- Manual test execution in current context
- Baseline contamination warnings
- Still useful for iteration

### Cowork Users

**Cowork environment?** → Read [`platform-cowork.md`](platform-cowork.md)
- Has subagents but no browser
- Static HTML viewer required
- Subprocess execution works
- Parallel test execution

### Generic AI Assistants

**AI with subagents?** → Read [`platform-generic-with-subagents.md`](platform-generic-with-subagents.md)
- Has parallel execution capability
- Browser available for viewer
- Full feature set with timing metrics
- Clean baseline comparisons

**AI without subagents?** → Read [`platform-generic-without-subagents.md`](platform-generic-without-subagents.md)
- Sequential execution only
- Manual test execution
- Baseline contamination
- Focus on qualitative evaluation
