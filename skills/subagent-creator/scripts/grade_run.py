#!/usr/bin/env python3
"""Grade a subagent-creator eval run by validating the produced agent Markdown file.

Combines deterministic structural checks (via validate_agent.py) with
expectation matching against the grading.json schema expected by the
skill-creator eval-viewer.

Usage:
    python grade_run.py <run-dir>               # grades run-dir/outputs/
    python grade_run.py <run-dir> --eval-id 1   # annotate with eval id
    python grade_run.py <run-dir> --dry-run     # print grading, don't write

The run directory must contain an outputs/ subdirectory.  The grader looks
for any *.md file there (the generated agent).  If none is found it falls back
to *.yaml / *.yml or output.txt.  A grading.json is written to
<run-dir>/grading.json in the format expected by eval-viewer/viewer.html.

Exit codes:
    0 — grading written (or dry-run completed)
    1 — usage error or run-dir/outputs not found
"""

import argparse
import json
import re
import sys
from pathlib import Path

# ── Locate validate_agent alongside this script ───────────────────────────────
_SCRIPTS_DIR = Path(__file__).parent
sys.path.insert(0, str(_SCRIPTS_DIR))
from validate_agent import validate_agent  # noqa: E402


def _find_agent_file(outputs_dir: Path) -> Path | None:
    """Return the first *.md in outputs_dir, falling back to *.yaml/*.yml or None."""
    mds = sorted(outputs_dir.glob("*.md"))
    if mds:
        return mds[0]
    yamls = sorted(outputs_dir.glob("*.yaml")) + sorted(outputs_dir.glob("*.yml"))
    return yamls[0] if yamls else None


def _find_output_text(outputs_dir: Path) -> str:
    """Return the text content of the most interesting output file."""
    for ext in ("*.md", "*.txt"):
        files = sorted(outputs_dir.glob(ext))
        if files:
            try:
                return files[0].read_text(encoding="utf-8", errors="replace")
            except OSError:
                pass
    return ""


def _check_output_text(text: str) -> list[dict]:
    """Heuristic checks on free-text output (used when no agent file was produced)."""
    expectations = []

    def _check(description: str, condition: bool, evidence: str) -> None:
        expectations.append(
            {"text": description, "passed": condition, "evidence": evidence}
        )

    has_yaml_block = bool(re.search(r"```ya?ml", text, re.IGNORECASE))
    _check(
        "Output contains a YAML code block with the agent definition",
        has_yaml_block,
        "Found ```yaml code block" if has_yaml_block else "No ```yaml code block found in output",
    )

    has_name = bool(re.search(r"\bname:\s*\S+", text))
    _check(
        "Output contains a 'name:' field",
        has_name,
        "Found 'name:' in output" if has_name else "No 'name:' field found in output",
    )

    has_description = bool(re.search(r"\bdescription:", text))
    _check(
        "Output contains a 'description:' field",
        has_description,
        "Found 'description:' in output"
        if has_description
        else "No 'description:' field found",
    )

    has_groups = bool(re.search(r"\bgroups:", text))
    has_inline_groups = bool(re.search(r"\bgroups:\s*\[", text))
    _check(
        "Output contains a multi-line 'groups:' field",
        has_groups and not has_inline_groups,
        "Found multi-line 'groups:' in output"
        if (has_groups and not has_inline_groups)
        else (
            "Found inline 'groups: [...]' — Bob ignores inline YAML lists; use multi-line list format"
            if has_inline_groups
            else "No 'groups:' field found"
        ),
    )

    has_identity = bool(re.search(r"you are the ", text, re.IGNORECASE))
    _check(
        "Output contains 'You are the ...' identity opener",
        has_identity,
        "Found identity opener" if has_identity else "No 'You are the' opener found",
    )

    return expectations


def grade_run(run_dir: Path, eval_id: int | None = None) -> dict:
    """Grade the outputs in run_dir and return a grading.json-compatible dict."""
    outputs_dir = run_dir / "outputs"
    if not outputs_dir.is_dir():
        return {
            "expectations": [
                {
                    "text": "outputs/ directory exists in the run directory",
                    "passed": False,
                    "evidence": f"No outputs/ directory found at {run_dir}",
                }
            ],
            "summary": {"passed": 0, "failed": 1, "total": 1, "pass_rate": 0.0},
        }

    agent_path = _find_agent_file(outputs_dir)
    expectations: list[dict] = []

    if agent_path:
        # ── Deterministic structural validation ───────────────────────────────
        valid, errors, warnings = validate_agent(str(agent_path))

        # Hard errors → failed expectations
        for err in errors:
            expectations.append(
                {
                    "text": f"[structure] {err}",
                    "passed": False,
                    "evidence": f"validate_agent.py reported error: {err}",
                }
            )

        # Warnings → soft expectations (pass unless it's a no-op)
        for warn in warnings:
            is_yaml_warning = "PyYAML is not installed" in warn
            expectations.append(
                {
                    "text": f"[style] {warn}",
                    "passed": is_yaml_warning,  # YAML-absent warning isn't the agent's fault
                    "evidence": f"validate_agent.py reported warning: {warn}",
                }
            )

        if not errors:
            # File is structurally valid — confirm it clearly
            expectations.append(
                {
                    "text": "Agent Markdown file passes all structural validation checks",
                    "passed": True,
                    "evidence": f"validate_agent.py exited 0 for {agent_path.name}",
                }
            )

        # ── Content heuristics (applied to the raw file text) ─────────────────
        raw = agent_path.read_text(encoding="utf-8", errors="replace")
        body_lower = raw.lower()

        def _heuristic(desc: str, cond: bool, ev: str) -> None:
            expectations.append({"text": desc, "passed": cond, "evidence": ev})

        has_output_constraints = bool(
            re.search(r"^##\s+output constraints\b", body_lower, re.MULTILINE)
        )
        has_legacy_schema = bool(
            re.search(r"^##\s+(canonical output schema|output schema)\b", body_lower, re.MULTILINE)
        )
        _heuristic(
            "Body contains a '## Output Constraints' section",
            has_output_constraints or has_legacy_schema,
            "Found '## Output Constraints'"
            if has_output_constraints
            else (
                "Found legacy '## Canonical output schema' (consider migrating to '## Output Constraints')"
                if has_legacy_schema
                else "Section heading not found"
            ),
        )

        has_rules = bool(re.search(r"##\s*behaviou?r rules", body_lower))
        _heuristic(
            "Body contains a '## Behaviour rules' section",
            has_rules,
            "Found '## Behaviour rules'" if has_rules else "Section heading not found",
        )

        never_count = len(re.findall(r"\bnever\b", body_lower))
        _heuristic(
            "Body contains at least one 'Never' constraint",
            never_count >= 1,
            f"Found {never_count} 'Never' occurrence(s) in body",
        )

        section_count = len(re.findall(r"^\*\*[^*\n]+\*\*", raw, re.MULTILINE))
        _heuristic(
            "Output Constraints defines at least three named sections (bold headings)",
            section_count >= 3,
            f"Found {section_count} bold section heading(s) in body",
        )

    else:
        # No agent file found — check free-text output for partial compliance
        expectations.append(
            {
                "text": "A *.md agent file was produced in outputs/",
                "passed": False,
                "evidence": f"No .md file found in {outputs_dir}",
            }
        )
        raw_text = _find_output_text(outputs_dir)
        if raw_text:
            expectations.extend(_check_output_text(raw_text))

    # ── Summary ───────────────────────────────────────────────────────────────
    passed = sum(1 for e in expectations if e["passed"])
    failed = len(expectations) - passed
    pass_rate = passed / len(expectations) if expectations else 0.0

    result: dict = {
        "expectations": expectations,
        "summary": {
            "passed": passed,
            "failed": failed,
            "total": len(expectations),
            "pass_rate": round(pass_rate, 4),
        },
    }

    if eval_id is not None:
        result["eval_id"] = eval_id

    return result


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Grade a subagent-creator eval run by validating the produced agent Markdown file."
    )
    parser.add_argument("run_dir", type=Path, help="Path to the run directory (must contain outputs/)")
    parser.add_argument("--eval-id", type=int, default=None, help="Eval id to embed in grading.json")
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Print grading result to stdout without writing grading.json",
    )
    args = parser.parse_args()

    run_dir = args.run_dir.resolve()
    if not run_dir.is_dir():
        print(f"Error: {run_dir} is not a directory", file=sys.stderr)
        sys.exit(1)

    grading = grade_run(run_dir, eval_id=args.eval_id)

    if args.dry_run:
        print(json.dumps(grading, indent=2))
        return

    grading_path = run_dir / "grading.json"
    grading_path.write_text(json.dumps(grading, indent=2) + "\n", encoding="utf-8")

    summary = grading["summary"]
    rate_pct = round(summary["pass_rate"] * 100)
    status = "✅" if summary["pass_rate"] >= 0.8 else ("⚠️" if summary["pass_rate"] >= 0.5 else "❌")
    print(f"{status} {summary['passed']}/{summary['total']} checks passed ({rate_pct}%)")
    print(f"   Written: {grading_path}")


if __name__ == "__main__":
    main()
