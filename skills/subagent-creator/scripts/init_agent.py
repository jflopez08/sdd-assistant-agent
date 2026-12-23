#!/usr/bin/env python3
"""Scaffold a new Bob custom-agent Markdown file with all required sections stubbed.

Creates a valid starter agent at ~/.bob/agents/<name>.md (global, default)
or at .bob/agents/<name>.md (workspace-local if --workspace is set).

Usage:
    python init_agent.py <agent-name> [--workspace] [--output-dir <path>]

Examples:
    python init_agent.py my-research-scout
    python init_agent.py project-analyst --workspace
    python init_agent.py custom-agent --output-dir /tmp/agents
"""

import argparse
import re
import sys
from pathlib import Path

RESERVED_NAMES = {"explore", "general"}

# Rules printed inline in the generated file so the author sees them while editing.
AGENT_TEMPLATE = """\
---
# Agent name: optional; kebab-case, must match this filename (<name>.md).
# No uppercase, no underscores, no consecutive hyphens.
# Reserved names (cannot be used): explore, general.
name: {name}

# One sentence describing what this agent does and what tool groups it uses.
# Keep it a single-line inline string (no '>-' / '>' / '|' block scalars).
# Colons are allowed only when the whole string is wrapped in double quotes.
# Pattern:  [Role] for [domain]. [What it does]. [Key constraint].
# Example:  "Static code analysis specialist for QRadar source trees: locates throw sites and traces call chains. Read-only; never runs application code."
description: TODO role for domain. TODO what it does. TODO key constraint.

# List only the tool groups this agent actually needs (multi-line YAML list ONLY).
# Inline syntax such as groups: [read, edit] is ignored by Bob at runtime.
# Allowed values: read, edit, execute, mcp, skill, workflow, todo, subtask, subagent, mode
# If omitted, Bob defaults to read, edit, and execute.
# read     = read files, glob, grep, symbol lookup
# edit     = edit, create, or modify files
# execute  = run shell commands
# mcp      = MCP server tools (Jira, Tavily, product-knowledge, etc.)
# skill    = invoke Bob skills via use_skill
# workflow = launch workflows via start_workflow
# todo     = manage task lists via update_todo_list
# subtask  = start isolated subtasks via start_subtask
# subagent = spawn child subagents via spawn_subagent
# mode     = switch Bob modes via switch_mode
groups:
  - read

# Optional model tier: fast | premium | ultra
# modelTier: fast

# Optional maximum number of agent turns (positive integer)
# maxTurns: 20

# Optional per-tool allowlist (multi-line YAML list).
# Custom MCP tool names are permitted only when 'mcp' is included in 'groups'.
# allowTools:
#   - read_file
#   - grep

# Optional per-tool denylist (multi-line YAML list).
# denyTools:
#   - execute_command
---

You are the {title} — TODO one-sentence identity. State any exclusive tool constraint here
(e.g., "You use Tavily exclusively." or "You never run application code.").

## Your task

Given [TODO — list required inputs], you must:

1. [TODO — step 1]
2. [TODO — step 2]
3. Return your findings within the output constraints below.

## Output Constraints

Every invocation MUST return all [N] sections, even if some are empty. When a section has no
data, write "No findings" and briefly explain what was queried — do not omit the section.

**[TODO Section 1]** — [what it contains]

**[TODO Section 2]** — [what it contains]

**[TODO Section 3]** — [what it contains]

## Behaviour rules

- Never [TODO — hard constraint 1; e.g., "never write files"].
- Never [TODO — hard constraint 2; e.g., "never omit a required section"].
- If [TODO — fallback condition], [TODO — fallback action].
- Always complete all required sections even if results are sparse.
"""


def kebab_to_title(name: str) -> str:
    """Convert kebab-case to Title Case for display in the system prompt."""
    return " ".join(word.capitalize() for word in name.split("-"))


def validate_name(name: str) -> list[str]:
    """Return a list of validation errors for the agent name, or empty list if valid."""
    errors = []
    if not re.match(r"^[a-z0-9-]+$", name):
        errors.append("Name must be kebab-case (lowercase letters, digits, hyphens only).")
    if name.startswith("-") or name.endswith("-"):
        errors.append("Name cannot start or end with a hyphen.")
    if "--" in name:
        errors.append("Name cannot contain consecutive hyphens.")
    if name in RESERVED_NAMES:
        errors.append(
            f"Name '{name}' is reserved by Bob ({', '.join(sorted(RESERVED_NAMES))}). "
            "Choose a different name."
        )
    if len(name) > 64:
        errors.append(f"Name is too long ({len(name)} chars); maximum is 64.")
    return errors


def init_agent(name: str, output_dir: Path) -> Path | None:
    """Write a starter agent Markdown file to output_dir/<name>.md.

    Returns the path to the created file, or None on error.
    """
    errs = validate_name(name)
    if errs:
        for e in errs:
            print(f"❌ Invalid name: {e}", file=sys.stderr)
        return None

    output_dir.mkdir(parents=True, exist_ok=True)
    agent_file = output_dir / f"{name}.md"

    if agent_file.exists():
        print(f"❌ File already exists: {agent_file}", file=sys.stderr)
        print("   Delete it or choose a different name.", file=sys.stderr)
        return None

    content = AGENT_TEMPLATE.format(name=name, title=kebab_to_title(name))
    agent_file.write_text(content, encoding="utf-8")
    return agent_file


def main():
    parser = argparse.ArgumentParser(
        description="Scaffold a new Bob custom-agent Markdown file with all required sections stubbed.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  python init_agent.py my-research-scout
  python init_agent.py project-analyst --workspace
  python init_agent.py custom-agent --output-dir /tmp/agents
""",
    )
    parser.add_argument("name", help="Agent name in kebab-case (e.g., 'my-research-scout')")
    parser.add_argument(
        "--workspace",
        action="store_true",
        help="Write to .bob/agents/ in the current working directory instead of ~/.bob/agents/",
    )
    parser.add_argument(
        "--output-dir",
        metavar="PATH",
        help="Override output directory (ignores --workspace)",
    )
    args = parser.parse_args()

    if args.output_dir:
        output_dir = Path(args.output_dir).expanduser().resolve()
    elif args.workspace:
        output_dir = Path.cwd() / ".bob" / "agents"
    else:
        output_dir = Path.home() / ".bob" / "agents"

    print(f"🚀 Initialising agent: {args.name}")
    print(f"   Location: {output_dir}")
    print()

    result = init_agent(args.name, output_dir)

    if result is None:
        sys.exit(1)

    print(f"✅ Created: {result}")
    print()
    print("Next steps:")
    print("  1. Open the file and replace every TODO with real content.")
    print("  2. Keep 'description' a concise single-line inline string (double-quote it if it contains colons).")
    print("  3. Adjust 'groups' (multi-line YAML list) to only the tool groups needed.")
    print("     Uncomment 'modelTier', 'maxTurns', 'allowTools', or 'denyTools' if needed.")
    print("  4. Define 3–6 sections under '## Output Constraints'.")
    print("  5. Validate: python validate_agent.py <path>")
    print()
    print("The file takes effect immediately — no restart required.")


if __name__ == "__main__":
    main()
