#!/usr/bin/env bash
#
# validate-skill.sh — Validate a single skill directory for structural compliance
#
# Checks:
#   1. SKILL.md exists in the given directory
#   2. Frontmatter YAML parses cleanly (valid opening/closing --- delimiters)
#   3. All required metadata fields are present, and any allowed optional fields
#      (argument-hint, user-invocable, disable-model-invocation) appear strictly
#      after metadata.example_prompts
#   4. SKILL.md is ≤ 500 lines
#   5. references/ subdirectory and README.md exist in the skill directory
#   6. metadata.uses_subagents is NOT present in frontmatter
#   7. references/subagent-guide.md and references/companion-skills.md do NOT exist
#   8. SKILL.md body does NOT contain legacy delegation/companion phrases
#      ("## Subagent Delegation", "## Companion Skills and Agent Personas",
#      "YOU MUST ALWAYS OFFLOAD AND DELEGATE", or "spawn_subagent")
#   9. SKILL.md body contains "## ⚠️ Mandatory Rules" and "ask_followup_question"
#  10. Every non-stub references/*.md file (excluding files containing a standalone
#      "Not applicable" line) has a "^## Contents" heading
#
# Usage:
#   ./scripts/validate-skill.sh [--dry-run] <skill-directory>
#
# Flags:
#   --dry-run   Validate only; do not mutate anything (default behaviour — flag is a no-op but supported)
#
# Examples:
#   ./scripts/validate-skill.sh sdd-docs
#   ./scripts/validate-skill.sh --dry-run skills/sdd-docs
#   ./scripts/validate-skill.sh /path/to/some-skill
#
# Exit codes:
#   0   Skill directory passes all checks  (prints PASS: <skill>)
#   1   One or more checks failed           (prints FAIL: <skill> — <reason>)
#
# Output format (stdout):
#   PASS: sdd-docs
#   FAIL: bad-skill — SKILL.md not found
#

set -euo pipefail

# ─── Colours ─────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

# ─── Args ────────────────────────────────────────────────────────────────────
POSITIONAL_ARGS=()
for arg in "$@"; do
    case "${arg}" in
        --dry-run)
            ;; # supported; validate-only is already the default behaviour
        -*)
            echo "Unknown option: ${arg}" >&2
            echo "Usage: $0 [--dry-run] <skill-directory>" >&2
            exit 1
            ;;
        *)
            POSITIONAL_ARGS+=("${arg}")
            ;;
    esac
done

if [ "${#POSITIONAL_ARGS[@]}" -ne 1 ]; then
    echo "Usage: $0 [--dry-run] <skill-directory>" >&2
    exit 1
fi

SKILL_DIR="${POSITIONAL_ARGS[0]%/}"   # strip trailing slash

# Derive a short label for messages (basename)
SKILL_LABEL="$(basename "${SKILL_DIR}")"

# ─── Colours ─────────────────────────────────────────────────────────────────
YELLOW='\033[0;33m'

# ─── Helpers ─────────────────────────────────────────────────────────────────
WARNINGS=()

fail() {
    echo -e "${RED}FAIL: ${SKILL_LABEL} — $*${NC}"
    exit 1
}

warn() {
    WARNINGS+=("$*")
}

pass() {
    for w in "${WARNINGS[@]+"${WARNINGS[@]}"}"; do
        echo -e "${YELLOW}WARN: ${SKILL_LABEL} — ${w}${NC}"
    done
    echo -e "${GREEN}PASS: ${SKILL_LABEL}${NC}"
    exit 0
}

# ─── Preflight ───────────────────────────────────────────────────────────────
if ! command -v python3 >/dev/null 2>&1; then
    echo "ERROR: python3 is required but not found in PATH" >&2
    exit 1
fi

# ─── Check 1: SKILL.md exists ────────────────────────────────────────────────
SKILL_MD="${SKILL_DIR}/SKILL.md"
if [ ! -f "${SKILL_MD}" ]; then
    fail "SKILL.md not found"
fi

# ─── Check 4: line count ≤ 500 ───────────────────────────────────────────────
# (Done before Python to avoid spinning up a venv unnecessarily)
LINE_COUNT=$(wc -l < "${SKILL_MD}")
if [ "${LINE_COUNT}" -gt 500 ]; then
    fail "SKILL.md exceeds 500 lines (${LINE_COUNT} lines)"
fi

# ─── Check 5: references/ subdirectory and README.md exist ──────────────────
if [ ! -d "${SKILL_DIR}/references" ]; then
    fail "references/ subdirectory not found"
fi
if [ ! -f "${SKILL_DIR}/README.md" ]; then
    fail "README.md not found"
fi

# ─── Check 7: legacy delegation/companion reference files must NOT exist ─────
if [ -e "${SKILL_DIR}/references/subagent-guide.md" ]; then
    fail "forbidden legacy file present: references/subagent-guide.md"
fi
if [ -e "${SKILL_DIR}/references/companion-skills.md" ]; then
    fail "forbidden legacy file present: references/companion-skills.md"
fi

# ─── Checks 2, 3 & 6: YAML frontmatter valid, required fields, key order ─────
# Spin up a temporary Python venv for pyyaml (matches ci-validate.sh approach)
VENV_DIR=$(mktemp -d)
trap 'rm -rf "${VENV_DIR:-}"' EXIT

python3 -m venv --system-site-packages "${VENV_DIR}" >/dev/null 2>&1
if ! "${VENV_DIR}/bin/python3" -c "import yaml" >/dev/null 2>&1; then
    "${VENV_DIR}/bin/pip" install --quiet pyyaml >/dev/null 2>&1
fi

YAML_RESULT=""
YAML_EXIT=0

set +e
YAML_RESULT=$("${VENV_DIR}/bin/python3" - "${SKILL_MD}" <<'PYEOF'
import sys, yaml

filepath = sys.argv[1]
required_fields = [
    'name',
    'description',
    'metadata.author',
    'metadata.version',
    'metadata.display_name',
    'metadata.short_description',
    'metadata.iconName',
    'metadata.example_prompts',
]
optional_after_example_prompts = {
    'argument-hint',
    'user-invocable',
    'disable-model-invocation',
}

try:
    with open(filepath, encoding='utf-8') as fh:
        content = fh.read()
except OSError as e:
    print(f"cannot read file: {e}")
    sys.exit(1)

if not content.startswith(('---\n', '---\r\n')) and content.strip() != '---':
    print("no YAML frontmatter (missing opening --- delimiter)")
    sys.exit(1)

parts = content.split('---', 2)
if len(parts) < 3:
    print("no YAML frontmatter (missing closing --- delimiter)")
    sys.exit(1)

try:
    fm = yaml.safe_load(parts[1])
except yaml.YAMLError as e:
    print(f"YAML parse error: {e}")
    sys.exit(1)

if not isinstance(fm, dict):
    print("frontmatter is not a YAML mapping")
    sys.exit(1)

missing = []
for field in required_fields:
    value = fm
    for key in field.split('.'):
        if isinstance(value, dict) and key in value:
            value = value[key]
        else:
            value = None
            break
    if value in (None, '', []):
        missing.append(field)

if missing:
    print(f"missing required fields: {', '.join(missing)}")
    sys.exit(1)

# ─── Check 3 (ordering): allowed optional metadata fields after example_prompts ─
metadata = fm.get('metadata', {}) or {}
if not isinstance(metadata, dict):
    print("metadata must be a YAML mapping")
    sys.exit(1)

meta_keys = list(metadata.keys())
ep_idx = meta_keys.index('example_prompts')
misplaced = [
    k for i, k in enumerate(meta_keys)
    if k in optional_after_example_prompts and i <= ep_idx
]
if misplaced:
    print(
        f"optional metadata field(s) must appear strictly after example_prompts: "
        f"{', '.join(misplaced)}"
    )
    sys.exit(1)

# ─── Check 6: metadata.uses_subagents must NOT be present ────────────────────
if 'uses_subagents' in metadata:
    print("forbidden legacy field present: metadata.uses_subagents")
    sys.exit(1)

sys.exit(0)
PYEOF
)
YAML_EXIT=$?
set -e

if [ "${YAML_EXIT}" -ne 0 ]; then
    fail "${YAML_RESULT}"
fi

# Extract SKILL.md body (everything after the closing --- of frontmatter)
BODY=$(awk 'BEGIN{n=0} /^---$/{n++; if(n==2){found=1; next}} found{print}' "${SKILL_MD}")

# ─── Check 8: forbid legacy delegation/companion phrases in SKILL.md body ────
for forbidden in \
    "## Subagent Delegation" \
    "## Companion Skills and Agent Personas" \
    "YOU MUST ALWAYS OFFLOAD AND DELEGATE" \
    "spawn_subagent"; do
    if grep -qF -- "${forbidden}" <<<"${BODY}"; then
        fail "forbidden legacy phrase '${forbidden}' found in SKILL.md body"
    fi
done

# ─── Check 9: Mandatory Rules section & ask_followup_question ────────────────
if ! grep -qF "## ⚠️ Mandatory Rules" <<<"${BODY}"; then
    fail "SKILL.md body missing required '## ⚠️ Mandatory Rules' section"
fi
if ! grep -qF "ask_followup_question" <<<"${BODY}"; then
    fail "SKILL.md body missing required 'ask_followup_question' reference"
fi

# ─── Check 10: references/*.md must have '## Contents' TOC ──────────────────
CONTENTS_RESULT=""
set +e
CONTENTS_RESULT=$(python3 - "${SKILL_DIR}/references" <<'CONTENTS_PYEOF'
import glob, os, re, sys

refs_dir = sys.argv[1]
missing = []
for path in sorted(glob.glob(os.path.join(refs_dir, '*.md'))):
    with open(path, encoding='utf-8') as fh:
        content = fh.read()
    if re.search(r'^\s*not applicable\s*$', content, re.IGNORECASE | re.MULTILINE):
        continue
    if not re.search(r'^## Contents\b', content, re.MULTILINE):
        missing.append(os.path.basename(path))

if missing:
    print(', '.join(missing))
    sys.exit(1)
sys.exit(0)
CONTENTS_PYEOF
)
CONTENTS_EXIT=$?
set -e
if [ "${CONTENTS_EXIT}" -ne 0 ]; then
    fail "references/ file(s) missing '## Contents' heading: ${CONTENTS_RESULT}"
fi

# ─── All checks passed ────────────────────────────────────────────────────────
pass

# Made with Bob
