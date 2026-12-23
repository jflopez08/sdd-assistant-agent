#!/usr/bin/env bash
#
# validate-skill.sh — Validate a single skill directory for structural compliance
#
# Checks:
#   1. SKILL.md exists in the given directory
#   2. Frontmatter YAML parses cleanly
#   3. All required metadata fields are present
#   4. SKILL.md is ≤ 500 lines
#   5. references/ subdirectory exists
#   6. metadata.uses_subagents field is present
#   7. metadata.uses_subagents is a native YAML boolean (not a quoted string)
#   8. If uses_subagents: true, references/subagent-guide.md must exist
#   9. If uses_subagents: false, fail if "## Subagent Delegation" or spawn_subagent appears in the SKILL.md body
#  10. If references/subagent-guide.md exists, validate canonical opener in every description block
#  11. SKILL.md body contains "## ⚠️ Mandatory Rules" and "ask_followup_question"
#  12. If uses_subagents: true, SKILL.md body contains "## Subagent Delegation", "YOU MUST ALWAYS OFFLOAD AND DELEGATE", and "spawn_subagent"
#  13. Every references/*.md file (unless it contains a standalone "Not applicable" line) has a "^## Contents" heading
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

# ─── Check 5: references/ exists ─────────────────────────────────────────────
if [ ! -d "${SKILL_DIR}/references" ]; then
    fail "references/ subdirectory not found"
fi

# ─── Checks 2 & 3: YAML frontmatter valid + required fields ──────────────────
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

try:
    with open(filepath, encoding='utf-8') as fh:
        content = fh.read()
except OSError as e:
    print(f"cannot read file: {e}")
    sys.exit(1)

if not content.startswith('---\n') and content.strip() != '---':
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

# ─── Check 6: uses_subagents field present ────────────────────────────────────
metadata = fm.get('metadata', {}) or {}
if 'uses_subagents' not in metadata:
    print("missing required field: metadata.uses_subagents")
    sys.exit(1)

# ─── Check 7: uses_subagents is a native YAML boolean ─────────────────────────
uses_subagents = metadata['uses_subagents']
if not isinstance(uses_subagents, bool):
    print(
        f"metadata.uses_subagents must be a native YAML boolean (true/false), "
        f"got {type(uses_subagents).__name__}: {uses_subagents!r}"
    )
    sys.exit(1)

# Emit the boolean value so the shell can act on it
print(f"uses_subagents={'true' if uses_subagents else 'false'}")
sys.exit(0)
PYEOF
)
YAML_EXIT=$?
set -e

if [ "${YAML_EXIT}" -ne 0 ]; then
    fail "${YAML_RESULT}"
fi

# Extract the uses_subagents value emitted by Python (last line of output)
USES_SUBAGENTS=$(echo "${YAML_RESULT}" | grep '^uses_subagents=' | cut -d= -f2)

# ─── Check 8: uses_subagents: true → references/subagent-guide.md must exist ──
if [ "${USES_SUBAGENTS}" = "true" ] && [ ! -f "${SKILL_DIR}/references/subagent-guide.md" ]; then
    fail "uses_subagents: true but references/subagent-guide.md not found"
fi

# Extract SKILL.md body (everything after the closing --- of frontmatter)
BODY=$(awk 'BEGIN{n=0} /^---$/{n++; if(n==2){found=1; next}} found{print}' "${SKILL_MD}")

# ─── Check 9: uses_subagents: false → forbid delegation section/spawn_subagent ─
if [ "${USES_SUBAGENTS}" = "false" ]; then
    if grep -qF "## Subagent Delegation" <<<"${BODY}"; then
        fail "uses_subagents: false but '## Subagent Delegation' found in SKILL.md body"
    fi
    if grep -qF "spawn_subagent" <<<"${BODY}"; then
        fail "uses_subagents: false but 'spawn_subagent' found in SKILL.md body"
    fi
fi

# ─── Check 10: opener compliance in subagent-guide.md ────────────────────────
SUBAGENT_GUIDE="${SKILL_DIR}/references/subagent-guide.md"
if [ -f "${SUBAGENT_GUIDE}" ]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    PERSONAS_DIR="$(cd "${SCRIPT_DIR}/../agent_personas" && pwd)"
    OPENER_RESULT=""
    set +e
    OPENER_RESULT=$(python3 - "${SUBAGENT_GUIDE}" "${PERSONAS_DIR}" <<'OPENER_PYEOF'
import re, sys, os

filepath     = sys.argv[1]
personas_dir = sys.argv[2]

content = open(filepath, encoding='utf-8').read()

if re.search(r'^\s*not applicable\s*$', content, re.IGNORECASE | re.MULTILINE):
    sys.exit(0)

patterns = [
    r'description:\s*`\s*\n(.*?)(?:`)',
    r'description\s*=\s*"""\s*\n(.*?)(?:""")',
]

blocks = []
for pat in patterns:
    blocks.extend(re.findall(pat, content, re.DOTALL))

if not blocks:
    sys.exit(0)

persona_re_bold   = re.compile(r'^\s*\*\*Act as the ([a-z][a-z0-9-]+) agent persona\.\*\*\s*$')
persona_re_unbold = re.compile(r'^\s*Act as the ([a-z][a-z0-9-]+) agent persona\.\s*$')

fail_lines = []
for block in blocks:
    lines = [l for l in block.split('\n') if l.strip()]
    if not lines:
        continue
    first = lines[0]
    m = persona_re_bold.match(first) or persona_re_unbold.match(first)
    if not m:
        fail_lines.append(
            f'expected opener "Act as the <persona> agent persona." on first '
            f'non-blank line of spawn_subagent description block, got: "{first.strip()}"'
        )
        continue
    persona = m.group(1)
    if not os.path.isfile(os.path.join(personas_dir, f'{persona}.md')):
        fail_lines.append(
            f'opener references persona "{persona}" but agent_personas/{persona}.md does not exist'
        )

for line in fail_lines:
    print(line)

sys.exit(1 if fail_lines else 0)
OPENER_PYEOF
)
    OPENER_EXIT=$?
    set -e
    if [ "${OPENER_EXIT}" -ne 0 ]; then
        fail "subagent-guide.md opener check: ${OPENER_RESULT}"
    fi
fi

# ─── Check 11: Mandatory Rules section & ask_followup_question ───────────────
if ! grep -qF "## ⚠️ Mandatory Rules" <<<"${BODY}"; then
    fail "SKILL.md body missing required '## ⚠️ Mandatory Rules' section"
fi
if ! grep -qF "ask_followup_question" <<<"${BODY}"; then
    fail "SKILL.md body missing required 'ask_followup_question' reference"
fi

# ─── Check 12: uses_subagents: true → delegation contract in body ────────────
if [ "${USES_SUBAGENTS}" = "true" ]; then
    if ! grep -qF "## Subagent Delegation" <<<"${BODY}"; then
        fail "uses_subagents: true but SKILL.md body missing '## Subagent Delegation' section"
    fi
    if ! grep -qF "YOU MUST ALWAYS OFFLOAD AND DELEGATE" <<<"${BODY}"; then
        fail "uses_subagents: true but SKILL.md body missing 'YOU MUST ALWAYS OFFLOAD AND DELEGATE'"
    fi
    if ! grep -qF "spawn_subagent" <<<"${BODY}"; then
        fail "uses_subagents: true but SKILL.md body missing 'spawn_subagent'"
    fi
fi

# ─── Check 13: references/*.md must have '## Contents' TOC ──────────────────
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
