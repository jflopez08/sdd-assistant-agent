"""Unit tests for scripts/validate_agent.py."""

import importlib.util
from pathlib import Path
import tempfile
import unittest


SCRIPT_PATH = Path(__file__).resolve().parent.parent / "validate_agent.py"

_SPEC = importlib.util.spec_from_file_location("validate_agent", SCRIPT_PATH)
assert _SPEC is not None and _SPEC.loader is not None
_MODULE = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(_MODULE)

validate_agent = _MODULE.validate_agent


VALID_BODY = """\
You are the Sample Agent — validates fixture behavior in unit tests.

## Your task

Perform the assigned validation checks cleanly.

## Output Constraints

Return a concise bulleted summary.

## Behaviour rules

- Stay strictly within the assigned scope.
"""


def _write_fixture(tmp_dir: str, filename: str, content: str) -> Path:
    path = Path(tmp_dir) / filename
    path.write_text(content, encoding="utf-8")
    return path


class ValidateAgentPositiveTests(unittest.TestCase):
    """Fixtures that must return is_valid=True."""

    def test_valid_minimal_frontmatter_omits_optional_name_and_groups(self) -> None:
        content = (
            "---\n"
            "description: Minimal valid custom agent for fixture testing.\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = _write_fixture(tmp, "minimal-agent.md", content)
            is_valid, errors, warnings = validate_agent(str(path))

        self.assertTrue(is_valid)
        self.assertEqual(errors, [])
        self.assertTrue(
            any("groups" in w for w in warnings),
            f"Expected warning about omitted 'groups', got: {warnings}",
        )

    def test_valid_full_frontmatter_all_seven_fields_zero_warnings(self) -> None:
        content = (
            "---\n"
            "name: full-agent\n"
            "description: Exercises all seven official Bob custom-agent fields.\n"
            "groups:\n"
            "  - read\n"
            "  - edit\n"
            "  - execute\n"
            "  - skill\n"
            "modelTier: fast\n"
            "maxTurns: 10\n"
            "allowTools:\n"
            "  - read_file\n"
            "  - use_skill\n"
            "denyTools:\n"
            "  - execute_command\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = _write_fixture(tmp, "full-agent.md", content)
            is_valid, errors, warnings = validate_agent(str(path))

        self.assertTrue(is_valid)
        self.assertEqual(errors, [])
        self.assertEqual(warnings, [])

    def test_valid_all_ten_official_groups(self) -> None:
        groups = [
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
        ]
        groups_yaml = "\n".join(f"  - {g}" for g in groups)
        content = (
            "---\n"
            "name: all-groups-agent\n"
            "description: Uses all ten official Bob tool groups.\n"
            "groups:\n"
            f"{groups_yaml}\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = _write_fixture(tmp, "all-groups-agent.md", content)
            is_valid, errors, warnings = validate_agent(str(path))

        self.assertTrue(is_valid)
        self.assertEqual(errors, [])
        self.assertEqual(warnings, [])

    def test_valid_custom_mcp_tools_when_mcp_group_enabled(self) -> None:
        content = (
            "---\n"
            "name: mcp-agent\n"
            "description: Uses custom MCP server tool names with mcp enabled.\n"
            "groups:\n"
            "  - read\n"
            "  - mcp\n"
            "allowTools:\n"
            "  - read_file\n"
            "  - jira_search_issues\n"
            "  - mcp__docs__query\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = _write_fixture(tmp, "mcp-agent.md", content)
            is_valid, errors, warnings = validate_agent(str(path))

        self.assertTrue(is_valid)
        self.assertEqual(errors, [])
        self.assertEqual(warnings, [])

    def test_valid_description_with_colon_quoted_and_block_scalar(self) -> None:
        quoted = (
            "---\n"
            "name: colon-quoted\n"
            'description: "Use when: verifying quoted colons."\n'
            "groups:\n"
            "  - read\n"
            "---\n\n"
            + VALID_BODY
        )
        block = (
            "---\n"
            "name: colon-block\n"
            "description: >-\n"
            "  Use when: verifying folded block scalar colons.\n"
            "groups:\n"
            "  - read\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            for filename, content in (
                ("colon-quoted.md", quoted),
                ("colon-block.md", block),
            ):
                with self.subTest(filename=filename):
                    path = _write_fixture(tmp, filename, content)
                    is_valid, errors, warnings = validate_agent(str(path))
                    self.assertTrue(is_valid)
                    self.assertEqual(errors, [])
                    self.assertEqual(warnings, [])

    def test_valid_model_tiers(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            for tier in ("fast", "premium", "ultra"):
                with self.subTest(modelTier=tier):
                    content = (
                        "---\n"
                        f"name: tier-{tier}\n"
                        f"description: Tests modelTier {tier}.\n"
                        "groups:\n"
                        "  - read\n"
                        f"modelTier: {tier}\n"
                        "---\n\n"
                        + VALID_BODY
                    )
                    path = _write_fixture(tmp, f"tier-{tier}.md", content)
                    is_valid, errors, warnings = validate_agent(str(path))
                    self.assertTrue(is_valid)
                    self.assertEqual(errors, [])
                    self.assertEqual(warnings, [])

    def test_valid_behavior_and_behaviour_rules_spellings(self) -> None:
        us_body = VALID_BODY.replace("## Behaviour rules", "## Behavior rules")
        with tempfile.TemporaryDirectory() as tmp:
            for label, body in (("uk", VALID_BODY), ("us", us_body)):
                with self.subTest(spelling=label):
                    content = (
                        "---\n"
                        f"name: spelling-{label}\n"
                        f"description: Tests {label} heading spelling.\n"
                        "groups:\n"
                        "  - read\n"
                        "---\n\n"
                        + body
                    )
                    path = _write_fixture(tmp, f"spelling-{label}.md", content)
                    is_valid, errors, warnings = validate_agent(str(path))
                    self.assertTrue(is_valid)
                    self.assertEqual(errors, [])
                    self.assertEqual(warnings, [])


class ValidateAgentNegativeTests(unittest.TestCase):
    """Fixtures that must return is_valid=False with descriptive errors."""

    def test_legacy_tools_key_rejected(self) -> None:
        content = (
            "---\n"
            "name: legacy-tools\n"
            "description: Uses removed legacy tools key.\n"
            "tools:\n"
            "  - read\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = _write_fixture(tmp, "legacy-tools.md", content)
            is_valid, errors, _warnings = validate_agent(str(path))

        self.assertFalse(is_valid)
        self.assertTrue(
            any("tools:" in e and "groups:" in e for e in errors),
            f"Expected legacy 'tools:' migration error pointing to 'groups:', got: {errors}",
        )

    def test_browser_group_rejected_explicitly(self) -> None:
        content = (
            "---\n"
            "name: browser-agent\n"
            "description: Requests invalid browser tool group.\n"
            "groups:\n"
            "  - read\n"
            "  - browser\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = _write_fixture(tmp, "browser-agent.md", content)
            is_valid, errors, _warnings = validate_agent(str(path))

        self.assertFalse(is_valid)
        self.assertTrue(
            any("browser" in e and "not a valid Bob tool group" in e for e in errors),
            f"Expected explicit browser group rejection, got: {errors}",
        )

    def test_unknown_group_rejected(self) -> None:
        content = (
            "---\n"
            "name: unknown-group\n"
            "description: Requests unknown tool group.\n"
            "groups:\n"
            "  - read\n"
            "  - teleport\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = _write_fixture(tmp, "unknown-group.md", content)
            is_valid, errors, _warnings = validate_agent(str(path))

        self.assertFalse(is_valid)
        self.assertTrue(
            any("teleport" in e and "unknown value" in e for e in errors),
            f"Expected unknown group error for 'teleport', got: {errors}",
        )

    def test_inline_yaml_lists_rejected(self) -> None:
        cases = [
            ("groups", "groups: [read]\n"),
            (
                "allowTools",
                "groups:\n  - read\nallowTools: [read_file]\n",
            ),
            (
                "denyTools",
                "groups:\n  - read\ndenyTools: [use_skill]\n",
            ),
        ]
        with tempfile.TemporaryDirectory() as tmp:
            for field, snippet in cases:
                with self.subTest(field=field):
                    content = (
                        "---\n"
                        f"name: inline-{field.lower()}\n"
                        f"description: Tests inline list rejection for {field}.\n"
                        f"{snippet}"
                        "---\n\n"
                        + VALID_BODY
                    )
                    path = _write_fixture(tmp, f"inline-{field.lower()}.md", content)
                    is_valid, errors, _warnings = validate_agent(str(path))
                    self.assertFalse(is_valid)
                    self.assertTrue(
                        any("Inline YAML list syntax" in e and field in e for e in errors),
                        f"Expected inline list error for '{field}', got: {errors}",
                    )

    def test_model_key_rejected_pointing_to_model_tier(self) -> None:
        content = (
            "---\n"
            "name: wrong-model-key\n"
            "description: Uses model instead of modelTier.\n"
            "groups:\n"
            "  - read\n"
            "model: fast\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = _write_fixture(tmp, "wrong-model-key.md", content)
            is_valid, errors, _warnings = validate_agent(str(path))

        self.assertFalse(is_valid)
        self.assertTrue(
            any("modelTier" in e and "'model'" in e for e in errors),
            f"Expected 'model' -> 'modelTier' error, got: {errors}",
        )

    def test_invalid_model_tier_rejected(self) -> None:
        content = (
            "---\n"
            "name: bad-tier\n"
            "description: Uses invalid modelTier value.\n"
            "groups:\n"
            "  - read\n"
            "modelTier: turbo\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = _write_fixture(tmp, "bad-tier.md", content)
            is_valid, errors, _warnings = validate_agent(str(path))

        self.assertFalse(is_valid)
        self.assertTrue(
            any("modelTier" in e and "turbo" in e for e in errors),
            f"Expected invalid modelTier error, got: {errors}",
        )

    def test_invalid_max_turns_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            for raw_value in ("0", "-1", "true", '"5"'):
                with self.subTest(maxTurns=raw_value):
                    content = (
                        "---\n"
                        "name: bad-turns\n"
                        "description: Uses invalid maxTurns value.\n"
                        "groups:\n"
                        "  - read\n"
                        f"maxTurns: {raw_value}\n"
                        "---\n\n"
                        + VALID_BODY
                    )
                    path = _write_fixture(tmp, "bad-turns.md", content)
                    is_valid, errors, _warnings = validate_agent(str(path))
                    self.assertFalse(is_valid)
                    self.assertTrue(
                        any("maxTurns" in e and "positive integer" in e for e in errors),
                        f"Expected maxTurns error for {raw_value}, got: {errors}",
                    )

    def test_reserved_names_rejected_in_name_field_and_filename_stem(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            for reserved in ("explore", "general"):
                with self.subTest(name=reserved, source="name-field"):
                    content = (
                        "---\n"
                        f"name: {reserved}\n"
                        "description: Attempts reserved name in name field.\n"
                        "groups:\n"
                        "  - read\n"
                        "---\n\n"
                        + VALID_BODY
                    )
                    path = _write_fixture(tmp, f"{reserved}.md", content)
                    is_valid, errors, _warnings = validate_agent(str(path))
                    self.assertFalse(is_valid)
                    self.assertTrue(
                        any(reserved in e and "reserved" in e for e in errors),
                        f"Expected reserved name error for '{reserved}', got: {errors}",
                    )

                with self.subTest(name=reserved, source="filename-stem"):
                    content = (
                        "---\n"
                        "description: Attempts reserved filename stem with name omitted.\n"
                        "groups:\n"
                        "  - read\n"
                        "---\n\n"
                        + VALID_BODY
                    )
                    path = _write_fixture(tmp, f"{reserved}.md", content)
                    is_valid, errors, _warnings = validate_agent(str(path))
                    self.assertFalse(is_valid)
                    self.assertTrue(
                        any(
                            "Filename stem" in e and reserved in e and "reserved" in e
                            for e in errors
                        ),
                        f"Expected reserved filename stem error for '{reserved}', got: {errors}",
                    )

    def test_unknown_non_mcp_tool_rejected_without_mcp_group(self) -> None:
        cases = [
            ("allowTools", "groups:\n  - read\n"),
            ("denyTools", "groups:\n  - read\n"),
            ("allowTools", ""),
            ("denyTools", ""),
        ]
        with tempfile.TemporaryDirectory() as tmp:
            for field, groups_block in cases:
                with self.subTest(field=field, groups_omitted=(groups_block == "")):
                    content = (
                        "---\n"
                        "name: bad-tool\n"
                        "description: References unknown tool without mcp group.\n"
                        f"{groups_block}"
                        f"{field}:\n"
                        "  - custom_unknown_tool\n"
                        "---\n\n"
                        + VALID_BODY
                    )
                    path = _write_fixture(tmp, "bad-tool.md", content)
                    is_valid, errors, _warnings = validate_agent(str(path))
                    self.assertFalse(is_valid)
                    self.assertTrue(
                        any(
                            field in e and "custom_unknown_tool" in e and "unknown tool" in e
                            for e in errors
                        ),
                        f"Expected unknown tool error for '{field}', got: {errors}",
                    )

    def test_yaml_and_yml_extensions_rejected(self) -> None:
        content = (
            "---\n"
            "name: ext-agent\n"
            "description: Wrong file extension.\n"
            "groups:\n"
            "  - read\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            for ext in (".yaml", ".yml"):
                with self.subTest(extension=ext):
                    path = _write_fixture(tmp, f"ext-agent{ext}", content)
                    is_valid, errors, _warnings = validate_agent(str(path))
                    self.assertFalse(is_valid)
                    self.assertTrue(
                        any(ext in e and ".md" in e for e in errors),
                        f"Expected extension error for '{ext}', got: {errors}",
                    )

    def test_missing_frontmatter_and_empty_body_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            no_fm = _write_fixture(tmp, "no-fm.md", VALID_BODY)
            is_valid, errors, _warnings = validate_agent(str(no_fm))
            self.assertFalse(is_valid)
            self.assertTrue(
                any("---" in e for e in errors),
                f"Expected missing frontmatter delimiter error, got: {errors}",
            )

            empty_body_content = (
                "---\n"
                "name: empty-body\n"
                "description: Missing body text.\n"
                "groups:\n"
                "  - read\n"
                "---\n\n   \n"
            )
            empty_body = _write_fixture(tmp, "empty-body.md", empty_body_content)
            is_valid, errors, _warnings = validate_agent(str(empty_body))
            self.assertFalse(is_valid)
            self.assertTrue(
                any("empty" in e.lower() for e in errors),
                f"Expected empty body error, got: {errors}",
            )


class ValidateAgentWarningTests(unittest.TestCase):
    """Fixtures that must return is_valid=True with specific soft warnings."""

    def test_deprecated_canonical_output_schema_warns(self) -> None:
        deprecated_body = VALID_BODY.replace(
            "## Output Constraints", "## Canonical output schema"
        )
        content = (
            "---\n"
            "name: deprecated-heading\n"
            "description: Uses deprecated output schema heading.\n"
            "groups:\n"
            "  - read\n"
            "---\n\n"
            + deprecated_body
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = _write_fixture(tmp, "deprecated-heading.md", content)
            is_valid, errors, warnings = validate_agent(str(path))

        self.assertTrue(is_valid)
        self.assertEqual(errors, [])
        self.assertTrue(
            any(
                "deprecated" in w.lower()
                and "canonical output schema" in w.lower()
                and "output constraints" in w.lower()
                for w in warnings
            ),
            f"Expected DEC-P30-01 deprecation warning, got: {warnings}",
        )

    def test_unquoted_description_colon_warns(self) -> None:
        content = (
            "---\n"
            "name: raw-colon\n"
            "description: Handles lookup:v2 queries safely.\n"
            "groups:\n"
            "  - read\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = _write_fixture(tmp, "raw-colon.md", content)
            is_valid, errors, warnings = validate_agent(str(path))

        self.assertTrue(is_valid)
        self.assertEqual(errors, [])
        self.assertTrue(
            any("unquoted" in w.lower() and "colon" in w.lower() for w in warnings),
            f"Expected DEC-P30-02 unquoted colon warning, got: {warnings}",
        )

    def test_unexpected_extra_frontmatter_key_warns_without_failing(self) -> None:
        content = (
            "---\n"
            "name: extra-key\n"
            "description: Contains an unexpected top-level frontmatter key.\n"
            "groups:\n"
            "  - read\n"
            "customOwner: qa-team\n"
            "---\n\n"
            + VALID_BODY
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = _write_fixture(tmp, "extra-key.md", content)
            is_valid, errors, warnings = validate_agent(str(path))

        self.assertTrue(is_valid)
        self.assertEqual(errors, [])
        self.assertTrue(
            any("unexpected key" in w.lower() and "customOwner" in w for w in warnings),
            f"Expected unexpected key warning for 'customOwner', got: {warnings}",
        )


if __name__ == "__main__":
    unittest.main()
