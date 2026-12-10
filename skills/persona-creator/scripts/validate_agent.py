#!/usr/bin/env python3
"""Validate a Bob agent Markdown file (~/.bob/agents/<name>.md).

Checks the unique schema rules for agent files — distinct from SKILL.md
validation. Catches the most common authoring mistakes before deployment.

Usage:
    python3 validate_agent.py <path/to/agent.md>

Exit codes:
    0 — valid
    1 — invalid (error printed to stderr)
"""

import re
import sys
from pathlib import Path

try:
    import yaml as _yaml
    _HAVE_YAML = True
except ImportError:
    _HAVE_YAML = False

ALLOWED_TOOLS = {"read", "edit", "execute", "browser", "mcp"}

# Headings expected in the body of a well-formed agent.
# Checked case-insensitively. Missing ones produce warnings, not errors.
EXPECTED_HEADINGS = [
    "your task",
    "canonical output schema",
    "behaviour rules",
]


def validate_agent(agent_path: str) -> tuple[bool, list[str], list[str]]:
    """Validate an agent YAML file.

    Returns:
        (is_valid, errors, warnings)
        errors   — hard failures; the agent should not be deployed
        warnings — soft issues; the agent will work but quality may suffer
    """
    path = Path(agent_path)
    errors: list[str] = []
    warnings: list[str] = []

    # ── File existence ────────────────────────────────────────────────────────
    if not path.exists():
        return False, [f"File not found: {path}"], []

    if path.suffix != ".md":
        warnings.append(f"File extension is '{path.suffix}'; convention is '.md'")

    content = path.read_text(encoding="utf-8")

    # ── YAML frontmatter ──────────────────────────────────────────────────────
    if not content.startswith("---"):
        errors.append("File must start with '---' (YAML frontmatter delimiter)")
        return False, errors, warnings

    # Find the closing --- of the frontmatter
    rest = content[3:]
    match = re.search(r"\n---(\n|$)", rest)
    if not match:
        errors.append("Frontmatter has no closing '---' delimiter")
        return False, errors, warnings

    frontmatter_text = rest[: match.start()]
    body = rest[match.end():]

    if _HAVE_YAML:
        try:
            fm = _yaml.safe_load(frontmatter_text)
        except _yaml.YAMLError as exc:
            errors.append(f"YAML parse error in frontmatter: {exc}")
            return False, errors, warnings
        if not isinstance(fm, dict):
            errors.append("Frontmatter must be a YAML mapping")
            return False, errors, warnings
    else:
        # Minimal regex parser — covers the flat key: value lines agents use.
        fm = {}
        for line in frontmatter_text.splitlines():
            m = re.match(r"^(\w[\w-]*):\s*(.*)", line)
            if m:
                key, val = m.group(1), m.group(2).strip().strip('"').strip("'")
                if val in (">-", ">", "|", "|-"):
                    val = ""  # multiline block — collect below
                if key not in fm:
                    fm[key] = val
            elif line.startswith("  - ") and "tools" in fm:
                # collect list items under tools
                item = line.strip().lstrip("- ").strip()
                if isinstance(fm["tools"], list):
                    fm["tools"].append(item)
                else:
                    fm["tools"] = [item]
            elif line.startswith("  ") and fm:
                # continuation line for multiline scalar (e.g. description: >-)
                last_key = list(fm)[-1]
                if isinstance(fm[last_key], str):
                    fm[last_key] = (fm[last_key] + " " + line.strip()).strip()
        warnings.append(
            "PyYAML is not installed; using simplified parser. "
            "Install pyyaml for accurate YAML validation: pip install pyyaml"
        )

    # ── Required fields ───────────────────────────────────────────────────────
    if "name" not in fm:
        errors.append("Frontmatter missing required field: 'name'")
    else:
        name = str(fm["name"]).strip()
        if not re.match(r"^[a-z0-9-]+$", name):
            errors.append(
                f"'name' must be kebab-case (lowercase letters, digits, hyphens only); got: '{name}'"
            )
        elif name.startswith("-") or name.endswith("-") or "--" in name:
            errors.append(
                f"'name' cannot start/end with a hyphen or contain consecutive hyphens; got: '{name}'"
            )
        # Check filename matches name field
        stem = path.stem  # filename without extension
        if stem != name:
            errors.append(
                f"'name' field ('{name}') does not match filename ('{stem}.md'). "
                f"Rename the file or change the name field."
            )

    if "description" not in fm:
        errors.append("Frontmatter missing required field: 'description'")
    else:
        desc = str(fm["description"]).strip()
        if ":" in desc:
            errors.append(
                f"'description' contains a colon — this causes YAML parse errors in some "
                f"contexts. Use a semicolon or rephrase to avoid it."
            )
        if len(desc) > 512:
            warnings.append(
                f"'description' is {len(desc)} characters. Agent descriptions should be "
                f"concise (one sentence, ~100–150 chars)."
            )

    if "tools" not in fm:
        errors.append("Frontmatter missing required field: 'tools'")
    else:
        raw_tools = fm["tools"]
        if not isinstance(raw_tools, list):
            errors.append(f"'tools' must be a YAML list, got: {type(raw_tools).__name__}")
        else:
            unknown = set(str(t) for t in raw_tools) - ALLOWED_TOOLS
            if unknown:
                errors.append(
                    f"'tools' contains unknown value(s): {sorted(unknown)}. "
                    f"Allowed values are: {sorted(ALLOWED_TOOLS)}. "
                    f"Unknown tools are silently ignored at runtime."
                )

    # ── Unexpected top-level keys ─────────────────────────────────────────────
    known_keys = {"name", "description", "tools"}
    extra = set(fm.keys()) - known_keys
    if extra:
        warnings.append(
            f"Frontmatter has unexpected key(s): {sorted(extra)}. "
            f"Agent files only support: name, description, tools."
        )

    # ── Body checks ───────────────────────────────────────────────────────────
    body_lower = body.lower()

    if not body.strip():
        errors.append("Agent body (system prompt) is empty")
    else:
        # Identity opener
        if not re.search(r"you are the ", body_lower):
            warnings.append(
                "Body does not contain 'You are the ...' identity opener. "
                "Every agent should start with 'You are the [Name] — [description].'"
            )

        # Expected headings
        for heading in EXPECTED_HEADINGS:
            if heading not in body_lower:
                warnings.append(
                    f"Body is missing an expected section: '## {heading.title()}'. "
                    f"Agents without this section tend to produce inconsistent output."
                )

    return len(errors) == 0, errors, warnings


def main():
    if len(sys.argv) != 2:
        print("Usage: python validate_agent.py <path/to/agent.md>")
        sys.exit(1)

    agent_path = sys.argv[1]
    valid, errors, warnings = validate_agent(agent_path)

    for w in warnings:
        print(f"⚠️  Warning: {w}")

    if valid:
        if warnings:
            print()
        print("✅ Agent file is valid.")
        sys.exit(0)
    else:
        if warnings:
            print()
        for e in errors:
            print(f"❌ Error: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
