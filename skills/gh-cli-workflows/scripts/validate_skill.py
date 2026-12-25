#!/usr/bin/env python3
"""
validate_skill.py — Thin wrapper that validates the gh-cli-workflows skill directory.

Calls scripts/validate-skill.sh from the repo root and emits a JSON result:
  { "skill": "<name>", "passed": true|false, "messages": ["..."] }

Exit codes:
  0   skill passes all checks
  1   one or more checks failed
"""

import json
import re
import subprocess
import sys
from pathlib import Path

# Skill root is the parent of this file's scripts/ directory
SKILL_ROOT = Path(__file__).resolve().parent.parent

# Repo root is two levels above the skill root
# (repo_root/skills/gh-cli-workflows/scripts/validate_skill.py  →  repo_root)
REPO_ROOT = SKILL_ROOT.parent.parent

VALIDATE_SCRIPT = REPO_ROOT / "scripts" / "validate-skill.sh"

SKILL_NAME = SKILL_ROOT.name


def main() -> int:
    if not VALIDATE_SCRIPT.is_file():
        result = {
            "skill": SKILL_NAME,
            "passed": False,
            "messages": [f"validate-skill.sh not found at {VALIDATE_SCRIPT}"],
        }
        print(json.dumps(result))
        return 1

    proc = subprocess.run(
        ["bash", str(VALIDATE_SCRIPT), str(SKILL_ROOT)],
        capture_output=True,
        text=True,
    )

    raw_output = (proc.stdout + proc.stderr).strip()
    # Strip ANSI colour codes for clean message text
    clean = re.sub(r"\x1b\[[0-9;]*m", "", raw_output)

    passed = proc.returncode == 0
    messages = [line for line in clean.splitlines() if line.strip()]

    result = {
        "skill": SKILL_NAME,
        "passed": passed,
        "messages": messages,
    }
    print(json.dumps(result))
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
