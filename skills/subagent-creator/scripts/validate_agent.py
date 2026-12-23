#!/usr/bin/env python3
"""Validate a Bob custom-agent Markdown file (~/.bob/agents/<name>.md).

Checks the official IBM Bob custom-agent schema rules — distinct from SKILL.md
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

RESERVED_NAMES = {"explore", "general"}

ALLOWED_GROUPS = {
    "read",
    "edit",
    "execute",
    "mcp",
    "skill",
    "workflow",
    "todo",
    "subtask",
    "subagent",
    "mode",
}

DEFAULT_GROUPS = {"read", "edit", "execute"}

ALLOWED_MODEL_TIERS = {"fast", "premium", "ultra"}

KNOWN_BUILTIN_TOOLS = {
    "read_file",
    "glob",
    "grep",
    "list_files",
    "GetSymbolsOverview",
    "FindSymbol",
    "FindReferencingSymbols",
    "postprocess_file",
    "write_file",
    "apply_diff",
    "insert_content",
    "search_and_replace",
    "execute_command",
    "spawn_subagent",
    "start_subtask",
    "switch_mode",
    "use_skill",
    "start_workflow",
    "update_todo_list",
    "ask_followup_question",
}

KNOWN_KEYS = {
    "name",
    "description",
    "groups",
    "modelTier",
    "maxTurns",
    "allowTools",
    "denyTools",
}


def _parse_frontmatter_fallback(frontmatter_text: str) -> dict:
    """Minimal fallback parser when PyYAML is not installed.

    Supports flat key: value lines, block scalars (>- / > / | / |-),
    multi-line lists under groups/allowTools/denyTools, and integer maxTurns.
    """
    fm: dict = {}
    current_key: str | None = None
    list_keys = {"groups", "allowTools", "denyTools", "tools"}

    for line in frontmatter_text.splitlines():
        if not line.strip() or line.lstrip().startswith("#"):
            continue

        # Multi-line list item
        m_item = re.match(r"^\s+-\s+(.*)$", line)
        if m_item and current_key in list_keys:
            item = m_item.group(1).strip().strip('"').strip("'")
            if isinstance(fm.get(current_key), list):
                fm[current_key].append(item)
            else:
                fm[current_key] = [item]
            continue

        # Top-level key: value
        m_kv = re.match(r"^([A-Za-z_][\w-]*):\s*(.*)$", line)
        if m_kv:
            key = m_kv.group(1)
            raw_val = m_kv.group(2).strip()
            current_key = key

            if raw_val in (">-", ">", "|", "|-"):
                fm[key] = ""
            elif raw_val == "":
                fm[key] = None
            elif raw_val.startswith("[") and raw_val.endswith("]"):
                inner = raw_val[1:-1].strip()
                if inner:
                    fm[key] = [
                        part.strip().strip('"').strip("'")
                        for part in inner.split(",")
                    ]
                else:
                    fm[key] = []
            elif key == "maxTurns":
                if raw_val.lower() == "true":
                    fm[key] = True
                elif raw_val.lower() == "false":
                    fm[key] = False
                elif re.fullmatch(r"-?\d+", raw_val):
                    fm[key] = int(raw_val)
                else:
                    fm[key] = raw_val.strip('"').strip("'")
            else:
                fm[key] = raw_val.strip('"').strip("'")
            continue

        # Continuation line for multiline scalar (e.g. description: >-)
        if line.startswith((" ", "\t")) and current_key is not None:
            if isinstance(fm.get(current_key), str):
                fm[current_key] = (fm[current_key] + " " + line.strip()).strip()

    return fm


def _check_kebab_case(value: str, label: str, errors: list[str]) -> None:
    """Validate kebab-case format and reject reserved Bob agent names."""
    if not re.match(r"^[a-z0-9-]+$", value):
        errors.append(
            f"{label} must be kebab-case (lowercase letters, digits, hyphens only); got: '{value}'"
        )
    elif value.startswith("-") or value.endswith("-") or "--" in value:
        errors.append(
            f"{label} cannot start/end with a hyphen or contain consecutive hyphens; got: '{value}'"
        )
    if value in RESERVED_NAMES:
        errors.append(
            f"{label} '{value}' is reserved by Bob and cannot be used for a custom agent."
        )


def validate_agent(agent_path: str) -> tuple[bool, list[str], list[str]]:
    """Validate an IBM Bob custom-agent Markdown file.

    Returns:
        (is_valid, errors, warnings)
        errors   — hard failures; the agent should not be deployed
        warnings — soft issues; the agent will work but quality may suffer
    """
    path = Path(agent_path)
    errors: list[str] = []
    warnings: list[str] = []

    # ── File existence and extension ──────────────────────────────────────────
    if not path.exists():
        return False, [f"File not found: {path}"], []

    if path.suffix.lower() in {".yaml", ".yml"}:
        errors.append(
            f"File extension is '{path.suffix}'; agent persona files must use '.md' "
            f"(IBM Bob custom agents are Markdown files with YAML frontmatter)."
        )
    elif path.suffix != ".md":
        warnings.append(f"File extension is '{path.suffix}'; convention is '.md'")

    content = path.read_text(encoding="utf-8")

    # ── YAML frontmatter delimiters ───────────────────────────────────────────
    if not content.startswith("---"):
        errors.append("File must start with '---' (YAML frontmatter delimiter)")
        return False, errors, warnings

    rest = content[3:]
    match = re.search(r"\n---(\n|$)", rest)
    if not match:
        errors.append("Frontmatter has no closing '---' delimiter")
        return False, errors, warnings

    frontmatter_text = rest[: match.start()]
    body = rest[match.end():]

    # ── Raw frontmatter checks (before YAML parsing, skip comment lines) ──────
    raw_description_unquoted_colon = False
    for line in frontmatter_text.splitlines():
        if line.lstrip().startswith("#"):
            continue

        m_inline = re.match(r"^(groups|allowTools|denyTools)\s*:\s*\[", line)
        if m_inline:
            key = m_inline.group(1)
            errors.append(
                f"Inline YAML list syntax for '{key}' is ignored by Bob at runtime; "
                f"use a multi-line block list with one '- item' per line."
            )

        if re.match(r"^model\s*:", line):
            errors.append(
                "Bob custom agents use 'modelTier' ('fast' | 'premium' | 'ultra'), not 'model'."
            )

        if re.match(r"^tools\s*:", line):
            errors.append(
                "Legacy 'tools:' key is not supported by Bob custom agents; "
                f"migrate to multi-line 'groups:' (valid values: {sorted(ALLOWED_GROUPS)})."
            )

        m_desc = re.match(r"^description\s*:\s*(.+)$", line)
        if m_desc:
            raw_val = m_desc.group(1).strip()
            if raw_val and raw_val[0] not in ("'", '"', ">", "|") and ":" in raw_val:
                raw_description_unquoted_colon = True

    # ── YAML parsing ──────────────────────────────────────────────────────────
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
        fm = _parse_frontmatter_fallback(frontmatter_text)
        warnings.append(
            "PyYAML is not installed; using simplified parser. "
            "Install pyyaml for accurate YAML validation: pip install pyyaml"
        )

    # ── Field validation (7 official optional frontmatter fields) ─────────────
    stem = path.stem

    # name (optional; if omitted, validate filename stem)
    if "name" in fm:
        raw_name = fm["name"]
        if not isinstance(raw_name, str) or not raw_name.strip():
            errors.append(f"'name' must be a non-empty string, got: {raw_name!r}")
        else:
            name = raw_name.strip()
            _check_kebab_case(name, "'name'", errors)
            if stem != name:
                errors.append(
                    f"'name' field ('{name}') does not match filename ('{stem}.md'). "
                    f"Rename the file or change the name field."
                )
    else:
        _check_kebab_case(stem, "Filename stem", errors)

    # description (optional; soft warning if omitted or unquoted colon)
    if "description" not in fm:
        warnings.append(
            "Frontmatter omits optional field 'description'. "
            "Add a concise description so users and orchestrators know when to use this agent."
        )
    else:
        raw_desc = fm["description"]
        desc = "" if raw_desc is None else str(raw_desc).strip()
        if raw_description_unquoted_colon:
            warnings.append(
                "'description' is unquoted and contains a colon (':'). "
                "Wrap it in quotes or use a block scalar ('>-') to avoid YAML parse errors."
            )
        if len(desc) > 512:
            warnings.append(
                f"'description' is {len(desc)} characters. Agent descriptions should be "
                f"concise (one sentence, ~100–150 chars)."
            )

    # groups (optional; soft warning if omitted so least-privilege is explicit)
    effective_groups: set[str]
    if "groups" not in fm:
        effective_groups = set(DEFAULT_GROUPS)
        warnings.append(
            "Frontmatter omits optional field 'groups'. Omitting 'groups' grants default "
            "groups (read, edit, execute); declare 'groups' explicitly for least privilege."
        )
    else:
        raw_groups = fm["groups"]
        effective_groups = set()
        if not isinstance(raw_groups, list):
            errors.append(
                f"'groups' must be a non-empty YAML list, got: {type(raw_groups).__name__}"
            )
        elif len(raw_groups) == 0:
            errors.append("'groups' must be a non-empty YAML list")
        else:
            for item in raw_groups:
                if not isinstance(item, str) or not item.strip():
                    errors.append(
                        f"'groups' must contain only non-empty strings; got: {item!r}"
                    )
                    continue
                group = item.strip()
                effective_groups.add(group)
                if group == 'browser':
                    errors.append(
                        "'groups' contains 'browser': 'browser' is not a valid Bob tool group. "
                        f"Allowed values are: {sorted(ALLOWED_GROUPS)}."
                    )
                elif group not in ALLOWED_GROUPS:
                    errors.append(
                        f"'groups' contains unknown value '{group}'. "
                        f"Allowed values are: {sorted(ALLOWED_GROUPS)}."
                    )

    # modelTier (optional)
    if "modelTier" in fm:
        tier = fm["modelTier"]
        if not isinstance(tier, str) or tier not in ALLOWED_MODEL_TIERS:
            errors.append(
                f"'modelTier' must be one of {sorted(ALLOWED_MODEL_TIERS)}; got: {tier!r}"
            )

    # maxTurns (optional)
    if "maxTurns" in fm:
        max_turns = fm["maxTurns"]
        if isinstance(max_turns, bool) or not isinstance(max_turns, int) or max_turns <= 0:
            errors.append(
                f"'maxTurns' must be a positive integer; got: {max_turns!r}"
            )

    # allowTools / denyTools (optional)
    mcp_enabled = "mcp" in effective_groups
    for field in ("allowTools", "denyTools"):
        if field not in fm:
            continue
        raw_tools = fm[field]
        if not isinstance(raw_tools, list):
            errors.append(
                f"'{field}' must be a YAML list of non-empty strings, got: {type(raw_tools).__name__}"
            )
            continue
        for item in raw_tools:
            if not isinstance(item, str) or not item.strip():
                errors.append(
                    f"'{field}' must contain only non-empty strings; got: {item!r}"
                )
                continue
            tool_name = item.strip()
            if tool_name not in KNOWN_BUILTIN_TOOLS and not mcp_enabled:
                errors.append(
                    f"'{field}' contains unknown tool '{tool_name}'. "
                    f"Built-in tools: {sorted(KNOWN_BUILTIN_TOOLS)}. "
                    "Custom MCP tools are permitted only when 'mcp' is in 'groups'."
                )

    # ── Unexpected top-level keys (don't duplicate 'tools'/'model' errors) ────
    extra = set(fm.keys()) - KNOWN_KEYS - {"tools", "model"}
    if extra:
        warnings.append(
            f"Frontmatter has unexpected key(s): {sorted(extra)}. "
            f"Official Bob custom-agent fields are: {sorted(KNOWN_KEYS)}."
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

        # Your task section
        if "your task" not in body_lower:
            warnings.append(
                "Body is missing an expected section: '## Your task'. "
                "Agents without this section tend to produce inconsistent output."
            )

        # Output Constraints section (DEC-P30-01)
        if not re.search(r"^##\s+output constraints\b", body_lower, re.MULTILINE):
            if re.search(r"^##\s+canonical output schema\b", body_lower, re.MULTILINE):
                warnings.append(
                    "Body uses deprecated heading '## Canonical output schema'; "
                    "migrate to '## Output Constraints'."
                )
            else:
                warnings.append(
                    "Body is missing expected section: '## Output Constraints'. "
                    "Agents without this section tend to produce inconsistent output."
                )

        # Behaviour / Behavior rules section
        if "behaviour rules" not in body_lower and "behavior rules" not in body_lower:
            warnings.append(
                "Body is missing an expected section: '## Behaviour rules'. "
                "Agents without this section tend to produce inconsistent output."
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
