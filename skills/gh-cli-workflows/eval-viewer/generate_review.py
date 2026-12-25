#!/usr/bin/env python3
"""Generate a self-contained HTML review page for a skill eval run.

Reads `evals/evals.json` and an optional grading result file from a skill
directory, then renders everything into a standalone HTML file using the
viewer.html template.

Usage:
    python3 generate_review.py --skill-dir <path-to-skill> --output review.html
    python3 generate_review.py --skill-dir skills/gh-cli-workflows --output out/gh-cli-workflows-review.html
    python3 generate_review.py --skill-dir skills/gh-cli-workflows --grading path/to/grading.json --output out/review.html

No dependencies beyond the Python stdlib are required.
"""

import argparse
import json
import sys
from pathlib import Path


# ---------------------------------------------------------------------------
# Data loading
# ---------------------------------------------------------------------------

def load_evals(skill_dir: Path) -> list[dict]:
    """Load evals/evals.json from the skill directory."""
    evals_path = skill_dir / "evals" / "evals.json"
    if not evals_path.exists():
        print(f"Error: evals.json not found at {evals_path}", file=sys.stderr)
        sys.exit(1)
    try:
        return json.loads(evals_path.read_text())
    except json.JSONDecodeError as exc:
        print(f"Error: invalid JSON in {evals_path}: {exc}", file=sys.stderr)
        sys.exit(1)


def load_grading(grading_path: Path) -> dict | None:
    """Load a grading result JSON produced by grade-skill-evals.py."""
    if not grading_path.exists():
        return None
    try:
        return json.loads(grading_path.read_text())
    except (json.JSONDecodeError, OSError):
        return None


def find_grading(skill_dir: Path) -> dict | None:
    """Auto-discover the most recent grading.json under the skill directory."""
    candidates = sorted(skill_dir.rglob("grading.json"), key=lambda p: p.stat().st_mtime, reverse=True)
    for candidate in candidates:
        result = load_grading(candidate)
        if result:
            return result
    return None


# ---------------------------------------------------------------------------
# Run building
# ---------------------------------------------------------------------------

def build_runs(evals: list[dict], grading: dict | None) -> list[dict]:
    """Merge eval prompts with grading results into a list of run dicts."""
    # Build a lookup from eval id -> grading result
    grading_by_id: dict[int, dict] = {}
    if grading:
        for result in grading.get("results", []):
            grading_by_id[result["id"]] = result

    runs = []
    for eval_entry in evals:
        eval_id = eval_entry.get("id")
        prompt = eval_entry.get("prompt", "(No prompt)")
        run_id = f"eval-{eval_id}"

        # Build grading block compatible with viewer.html expectations format
        grading_block = None
        if eval_id in grading_by_id:
            result = grading_by_id[eval_id]
            summary = result.get("summary", {})
            expectations = result.get("expectations", [])
            total = summary.get("total", len(expectations))
            passed = summary.get("passed", sum(1 for e in expectations if e.get("passed")))
            failed = total - passed
            pass_rate = round(passed / total, 4) if total > 0 else 0.0
            grading_block = {
                "summary": {
                    "total": total,
                    "passed": passed,
                    "failed": failed,
                    "pass_rate": pass_rate,
                },
                "expectations": [
                    {
                        "text": e.get("text", ""),
                        "passed": e.get("passed", False),
                        "evidence": e.get("evidence", ""),
                    }
                    for e in expectations
                ],
            }
        elif eval_entry.get("expectations"):
            # No grading run yet — show expectations as unchecked
            expectations = eval_entry["expectations"]
            grading_block = {
                "summary": {
                    "total": len(expectations),
                    "passed": 0,
                    "failed": len(expectations),
                    "pass_rate": 0.0,
                },
                "expectations": [
                    {"text": e, "passed": False, "evidence": "(not yet graded)"}
                    for e in expectations
                ],
            }

        # Output files: embed expected_output as a text file if present
        outputs = []
        expected = eval_entry.get("expected_output", "")
        if expected:
            outputs.append({"name": "expected_output.txt", "type": "text", "content": expected})

        runs.append({
            "id": run_id,
            "eval_id": eval_id,
            "prompt": prompt,
            "outputs": outputs,
            "grading": grading_block,
        })

    return runs


# ---------------------------------------------------------------------------
# HTML generation
# ---------------------------------------------------------------------------

def generate_html(runs: list[dict], skill_name: str) -> str:
    """Render runs into the viewer.html template."""
    template_path = Path(__file__).parent / "viewer.html"
    if not template_path.exists():
        print(f"Error: viewer.html not found at {template_path}", file=sys.stderr)
        sys.exit(1)
    template = template_path.read_text()

    embedded = {
        "skill_name": skill_name,
        "runs": runs,
        "previous_feedback": {},
        "previous_outputs": {},
    }

    data_json = json.dumps(embedded)
    return template.replace("/*__EMBEDDED_DATA__*/", f"const EMBEDDED_DATA = {data_json};")


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------

def main() -> None:
    parser = argparse.ArgumentParser(
        description="Generate a self-contained HTML review page for a skill eval run.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=(
            "Examples:\n"
            "  python3 generate_review.py --skill-dir skills/gh-cli-workflows --output review.html\n"
            "  python3 generate_review.py --skill-dir skills/gh-cli-workflows"
            " --grading results/grading.json --output review.html\n"
        ),
    )
    parser.add_argument(
        "--skill-dir", "-d",
        type=Path,
        required=True,
        help="Path to the skill directory (must contain evals/evals.json)",
    )
    parser.add_argument(
        "--output", "-o",
        type=Path,
        required=True,
        help="Destination path for the generated HTML file",
    )
    parser.add_argument(
        "--grading", "-g",
        type=Path,
        default=None,
        help=(
            "Path to a grading.json produced by grade-skill-evals.py. "
            "If omitted, the script searches for grading.json under --skill-dir."
        ),
    )
    parser.add_argument(
        "--skill-name", "-n",
        type=str,
        default=None,
        help="Display name for the skill (defaults to the skill directory name)",
    )
    args = parser.parse_args()

    skill_dir = args.skill_dir.resolve()
    if not skill_dir.is_dir():
        print(f"Error: --skill-dir '{skill_dir}' is not a directory", file=sys.stderr)
        sys.exit(1)

    skill_name = args.skill_name or skill_dir.name

    evals = load_evals(skill_dir)

    grading: dict | None = None
    if args.grading:
        grading = load_grading(args.grading.resolve())
        if grading is None:
            print(f"Warning: could not load grading file '{args.grading}'", file=sys.stderr)
    else:
        grading = find_grading(skill_dir)

    runs = build_runs(evals, grading)
    html = generate_html(runs, skill_name)

    output = args.output.resolve()
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(html)

    print(f"\n  Eval Review Viewer")
    print(f"  {'─' * 40}")
    print(f"  Skill:   {skill_name}")
    print(f"  Evals:   {len(evals)} cases")
    print(f"  Grading: {'loaded' if grading else 'not found — showing ungraded'}")
    print(f"  Output:  {output}\n")


if __name__ == "__main__":
    main()
