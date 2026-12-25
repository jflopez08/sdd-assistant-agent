#!/usr/bin/env bash
#
# ci-validate-personas.sh — Validate all agent persona files under agent_personas/
#
# Performs four checks:
#   1. Validator parity — scripts/validate_agent.py matches
#      skills/subagent-creator/scripts/validate_agent.py (prevents drift per R-26)
#   2. Schema validation — runs scripts/validate_agent.py on every
#      agent_personas/*.md file (excluding AGENTS.md)
#   3. use_skill() ↔ skill group consistency — if a persona body (after closing
#      ---) contains use_skill(, its YAML frontmatter groups: list includes "skill"
#   4. Mode parity — modes/sdd-assistant.yaml allowedSubagents matches the exact
#      set of agent_personas/*.md stems plus built-in allow-listed agents
#      (explore, general) with no duplicates, and every custom persona stem
#      appears in customModes[0].customInstructions
#
# Usage:
#   ./scripts/ci-validate-personas.sh [--dry-run]
#
# Flags:
#   --dry-run   Validate only; do not mutate anything (default behaviour — flag is a no-op but supported)
#
# Exit codes:
#   0   All checks pass
#   1   One or more checks fail
#

set -euo pipefail

# ─── Colours ─────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# ─── Directories ─────────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
VENV_DIR=""

# ─── Flags ───────────────────────────────────────────────────────────────────
for arg in "$@"; do
    case "${arg}" in
        --dry-run)
            ;; # supported; validate-only is already the default behaviour
        *)
            echo -e "${RED}[ERROR]${NC}   Unknown argument: ${arg}" >&2
            echo "Usage: $0 [--dry-run]" >&2
            exit 1
            ;;
    esac
done

# ─── Helpers ─────────────────────────────────────────────────────────────────
log_info()    { echo -e "${BLUE}[INFO]${NC}    $*"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}    $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC}   $*" >&2; }

# ─── Preflight ───────────────────────────────────────────────────────────────
preflight() {
    if ! command -v python3 >/dev/null 2>&1; then
        log_error "python3 is required but not found in PATH"
        exit 1
    fi

    if [ ! -d "${PROJECT_ROOT}/agent_personas" ]; then
        log_error "agent_personas directory not found at ${PROJECT_ROOT}/agent_personas"
        exit 1
    fi
}

# ─── Main ────────────────────────────────────────────────────────────────────
main() {
    log_info "ci-validate-personas.sh — agent persona validation suite"
    echo ""

    cd "${PROJECT_ROOT}"

    preflight

    # Create a temporary Python virtual environment for pyyaml
    VENV_DIR=$(mktemp -d)
    trap 'rm -rf "${VENV_DIR:-}"' EXIT

    log_info "Setting up Python virtual environment for YAML validation..."
    python3 -m venv --system-site-packages "${VENV_DIR}" >/dev/null 2>&1
    if ! "${VENV_DIR}/bin/python3" -c "import yaml" >/dev/null 2>&1; then
        "${VENV_DIR}/bin/pip" install --quiet pyyaml >/dev/null 2>&1
    fi
    log_info "Virtual environment ready."
    echo ""

    local parity_failed=0
    local schema_passed=0
    local schema_failed=0
    local skill_passed=0
    local skill_failed=0
    local mode_parity_failed=0

    # ─── Check 1: Validator parity ───────────────────────────────────────────
    log_info "Check 1/4: Validator parity (validate_agent.py)..."
    echo ""

    local canonical_validator="${SCRIPT_DIR}/validate_agent.py"
    local skill_validator="${PROJECT_ROOT}/skills/subagent-creator/scripts/validate_agent.py"
    local diff_out
    local diff_rc

    set +e
    diff_out=$(diff -u "${canonical_validator}" "${skill_validator}" 2>&1)
    diff_rc=$?
    set -e

    if [ "${diff_rc}" -eq 0 ]; then
        echo -e "${GREEN}OK:   scripts/validate_agent.py matches skills/subagent-creator/scripts/validate_agent.py${NC}"
    else
        echo -e "${RED}FAIL: validate_agent.py parity check failed (drift detected per R-26)${NC}"
        echo "${diff_out}"
        parity_failed=1
    fi

    echo ""

    # Discover persona files (excluding AGENTS.md)
    local persona_files=()
    while IFS= read -r -d '' f; do
        persona_files+=("${f}")
    done < <(find "${PROJECT_ROOT}/agent_personas" -maxdepth 1 -name '*.md' ! -name 'AGENTS.md' -print0 | sort -z)

    if [ "${#persona_files[@]}" -eq 0 ]; then
        log_warn "No persona files found in ${PROJECT_ROOT}/agent_personas"
    fi

    local total="${#persona_files[@]}"

    # ─── Check 2: Schema validation ──────────────────────────────────────────
    log_info "Check 2/4: Schema validation (${total} persona file(s))..."
    echo ""

    for f in "${persona_files[@]+"${persona_files[@]}"}"; do
        local rel="${f#"${PROJECT_ROOT}/"}"
        local result
        local exit_code

        set +e
        result=$("${VENV_DIR}/bin/python3" "${canonical_validator}" "${f}" 2>&1)
        exit_code=$?
        set -e

        if [ "${exit_code}" -eq 0 ]; then
            echo -e "${GREEN}OK:   ${rel}${NC}"
            ((schema_passed++)) || true
        else
            echo -e "${RED}FAIL: ${rel} — ${result}${NC}"
            ((schema_failed++)) || true
        fi
    done

    echo ""

    # ─── Check 3: use_skill( ↔ skill group consistency ───────────────────────
    log_info "Check 3/4: use_skill( <-> skill group consistency (${total} persona file(s))..."
    echo ""

    for f in "${persona_files[@]+"${persona_files[@]}"}"; do
        local rel="${f#"${PROJECT_ROOT}/"}"
        local result
        local exit_code

        set +e
        result=$("${VENV_DIR}/bin/python3" - "${rel}" <<'PYEOF'
import re
import sys
import yaml

filepath = sys.argv[1]

try:
    with open(filepath, encoding="utf-8") as fh:
        content = fh.read()
except OSError as exc:
    print(f"FAIL: {filepath} — cannot read file: {exc}")
    sys.exit(1)

match = re.match(r"^---\r?\n(.*?)\r?\n---(?:\r?\n|$)(.*)", content, re.DOTALL)
if not match:
    print(f"FAIL: {filepath} — missing or malformed YAML frontmatter delimiters")
    sys.exit(1)

fm_text, body = match.group(1), match.group(2)

try:
    fm = yaml.safe_load(fm_text)
except yaml.YAMLError as exc:
    print(f"FAIL: {filepath} — YAML parse error: {exc}")
    sys.exit(1)

if not isinstance(fm, dict):
    print(f"FAIL: {filepath} — frontmatter is not a YAML mapping")
    sys.exit(1)

if "use_skill(" in body:
    groups = fm.get("groups")
    if not isinstance(groups, list) or "skill" not in groups:
        print(
            f"FAIL: {filepath} — body contains use_skill( but frontmatter "
            f"groups ({groups!r}) does not include 'skill'"
        )
        sys.exit(1)

print(f"OK:   {filepath}")
sys.exit(0)
PYEOF
)
        exit_code=$?
        set -e

        if [ "${exit_code}" -eq 0 ]; then
            echo -e "${GREEN}${result}${NC}"
            ((skill_passed++)) || true
        else
            echo -e "${RED}${result}${NC}"
            ((skill_failed++)) || true
        fi
    done

    echo ""

    # ─── Check 4: modes/sdd-assistant.yaml allowedSubagents & customInstructions ─
    log_info "Check 4/4: modes/sdd-assistant.yaml allowedSubagents parity & customInstructions coverage..."
    echo ""

    local mode_result
    local mode_rc
    set +e
    mode_result=$("${VENV_DIR}/bin/python3" - <<'PYEOF'
import os
import sys
import yaml

mode_path = os.path.join("modes", "sdd-assistant.yaml")
personas_dir = "agent_personas"

if not os.path.isfile(mode_path):
    print(f"FAIL: {mode_path} not found")
    sys.exit(1)

try:
    with open(mode_path, encoding="utf-8") as fh:
        data = yaml.safe_load(fh)
except (OSError, yaml.YAMLError) as exc:
    print(f"FAIL: {mode_path} — failed to read/parse YAML: {exc}")
    sys.exit(1)

custom_modes = data.get("customModes") if isinstance(data, dict) else None
if not isinstance(custom_modes, list) or not custom_modes or not isinstance(custom_modes[0], dict):
    print(f"FAIL: {mode_path} — customModes[0] mapping not found")
    sys.exit(1)

mode = custom_modes[0]
allowed_list = mode.get("allowedSubagents")
if not isinstance(allowed_list, list) or not all(isinstance(x, str) for x in allowed_list):
    print(f"FAIL: {mode_path} — customModes[0].allowedSubagents must be a list of strings")
    sys.exit(1)

custom_instructions = mode.get("customInstructions")
if not isinstance(custom_instructions, str):
    print(f"FAIL: {mode_path} — customModes[0].customInstructions must be a string")
    sys.exit(1)

persona_stems = sorted(
    os.path.splitext(name)[0]
    for name in os.listdir(personas_dir)
    if name.endswith(".md") and name != "AGENTS.md" and os.path.isfile(os.path.join(personas_dir, name))
)

BUILTIN_ALLOWED_SUBAGENTS = {"explore", "general"}

errors = []
if len(allowed_list) != len(set(allowed_list)):
    seen = set()
    dups = sorted({x for x in allowed_list if x in seen or seen.add(x)})
    errors.append(f"FAIL: {mode_path} — duplicate entries in allowedSubagents: {', '.join(dups)}")

expected_set = set(persona_stems) | BUILTIN_ALLOWED_SUBAGENTS
actual_set = set(allowed_list)
missing_in_mode = sorted(expected_set - actual_set)
extra_in_mode = sorted(actual_set - expected_set)

if missing_in_mode:
    errors.append(
        f"FAIL: {mode_path} — missing from allowedSubagents (expected persona stems + built-in allow-list {sorted(BUILTIN_ALLOWED_SUBAGENTS)}): {', '.join(missing_in_mode)}"
    )
if extra_in_mode:
    errors.append(
        f"FAIL: {mode_path} — extra entries in allowedSubagents (not a persona file or built-in allow-list {sorted(BUILTIN_ALLOWED_SUBAGENTS)}): {', '.join(extra_in_mode)}"
    )

missing_in_instructions = sorted(
    stem for stem in persona_stems if stem not in custom_instructions
)
if missing_in_instructions:
    errors.append(
        f"FAIL: {mode_path} — persona stem(s) missing from customInstructions: {', '.join(missing_in_instructions)}"
    )

if errors:
    for err in errors:
        print(err)
    sys.exit(1)

print(
    f"OK:   {mode_path} — {len(allowed_list)} allowedSubagents ({len(persona_stems)} custom personas + {len(BUILTIN_ALLOWED_SUBAGENTS)} built-in agents) match with 0 duplicates; all custom stems referenced in customInstructions"
)
sys.exit(0)
PYEOF
)
    mode_rc=$?
    set -e

    if [ "${mode_rc}" -eq 0 ]; then
        echo -e "${GREEN}${mode_result}${NC}"
    else
        echo -e "${RED}${mode_result}${NC}"
        mode_parity_failed=1
    fi

    echo ""

    # ─── Summary ─────────────────────────────────────────────────────────────
    local parity_status="PASS"
    if [ "${parity_failed}" -ne 0 ]; then
        parity_status="FAIL"
    fi
    local mode_parity_status="PASS"
    if [ "${mode_parity_failed}" -ne 0 ]; then
        mode_parity_status="FAIL"
    fi

    log_info "Parity:       ${parity_status}"
    log_info "Schema:       ${schema_passed}/${total} passed."
    log_info "Skill-group:  ${skill_passed}/${total} passed."
    log_info "Mode-parity:  ${mode_parity_status}"

    if [ "${parity_failed}" -gt 0 ] || [ "${schema_failed}" -gt 0 ] || [ "${skill_failed}" -gt 0 ] || [ "${mode_parity_failed}" -gt 0 ]; then
        echo ""
        log_error "Agent persona validation failed."
        exit 1
    fi

    echo ""
    log_success "All ${total} agent persona(s) passed validation."
}

main "$@"

# Made with Bob
