#!/usr/bin/env bash
#
# ci-validate.sh — Validate metadata completeness and YAML validity for all SKILL.md files
#
# Checks that every SKILL.md in the repository contains all required frontmatter fields
# and that the frontmatter parses as valid YAML.
#
# Usage:
#   ./scripts/ci-validate.sh [--fix]
#
# Flags:
#   --fix   Run sync-skill-versions.sh after detecting only metadata.version mismatches
#
# Exit codes:
#   0   All SKILL.md files pass metadata completeness and YAML validity checks
#   1   One or more SKILL.md files have missing required fields or invalid YAML
#   2   VERSION file not found
#
# Output format (stdout):
#   OK:   git-workflows/SKILL.md
#   FAIL: some-skill/SKILL.md — missing: metadata.iconName, metadata.example_prompts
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

# ─── Flags ───────────────────────────────────────────────────────────────────
FIX_MODE=false
for arg in "$@"; do
    case "${arg}" in
        --fix)
            FIX_MODE=true
            ;;
        *)
            echo -e "${RED}[ERROR]${NC}   Unknown argument: ${arg}" >&2
            echo "Usage: $0 [--fix]" >&2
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
    if [ ! -f "${PROJECT_ROOT}/VERSION" ]; then
        log_error "VERSION file not found at ${PROJECT_ROOT}/VERSION"
        exit 2
    fi

    if ! command -v python3 >/dev/null 2>&1; then
        log_error "python3 is required but not found in PATH"
        exit 1
    fi
}

# ─── Main ────────────────────────────────────────────────────────────────────
main() {
    log_info "ci-validate.sh — SKILL.md metadata completeness and YAML validity check"
    echo ""

    cd "${PROJECT_ROOT}"

    preflight

    local version
    version=$(cat VERSION | tr -d '[:space:]')

    # Create a temporary Python virtual environment for pyyaml (DEC-005)
    local venv_dir
    venv_dir=$(mktemp -d)
    trap 'rm -rf "${venv_dir:-}"' EXIT

    log_info "Setting up Python virtual environment for YAML validation..."
    python3 -m venv --system-site-packages "${venv_dir}" >/dev/null 2>&1
    if ! "${venv_dir}/bin/python3" -c "import yaml" >/dev/null 2>&1; then
        "${venv_dir}/bin/pip" install --quiet pyyaml >/dev/null 2>&1
    fi
    log_info "Virtual environment ready."
    echo ""

    # Find all SKILL.md files under skills/ (excluding .git/)
    local skill_files=()
    while IFS= read -r -d '' f; do
        skill_files+=("${f}")
    done < <(find skills -name 'SKILL.md' -not -path './.git/*' -print0 | sort -z)

    if [ "${#skill_files[@]}" -eq 0 ]; then
        log_warn "No SKILL.md files found in ${PROJECT_ROOT}"
        exit 0
    fi

    log_info "Checking ${#skill_files[@]} SKILL.md file(s)..."
    echo ""

    local failed=0
    local version_only_fails=0

    for f in "${skill_files[@]}"; do
        # Strip leading "./"
        local rel="${f#./}"

        # Run the Python checker inline
        local result
        local exit_code
        set +e
        result=$("${venv_dir}/bin/python3" - "${rel}" "${version}" <<'PYEOF'
import sys, yaml

filepath = sys.argv[1]
repo_version = sys.argv[2]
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
    print(f"FAIL: {filepath} — cannot read file: {e}")
    sys.exit(1)

if not content.startswith('---\n') and content != '---':
    print(f"FAIL: {filepath} — no YAML frontmatter (missing opening --- delimiter)")
    sys.exit(1)

parts = content.split('---', 2)
if len(parts) < 3:
    print(f"FAIL: {filepath} — no YAML frontmatter (missing closing --- delimiter)")
    sys.exit(1)

try:
    fm = yaml.safe_load(parts[1])
except yaml.YAMLError as e:
    print(f"FAIL: {filepath} — YAML parse error: {e}")
    sys.exit(1)

if not isinstance(fm, dict):
    print(f"FAIL: {filepath} — frontmatter is not a YAML mapping")
    sys.exit(1)

missing = []
version_mismatch = False
actual_version = None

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
    elif field == 'metadata.version':
        actual_version = str(value)
        if actual_version != repo_version:
            version_mismatch = True

if missing:
    print(f"FAIL: {filepath} — missing: {', '.join(missing)}")
    sys.exit(1)

if version_mismatch:
    print(f"FAIL_VERSION_ONLY: {filepath} — version mismatch (got '{actual_version}', want '{repo_version}')")
    sys.exit(2)

print(f"OK:   {filepath}")
sys.exit(0)
PYEOF
)
        exit_code=$?
        set -e

        if [ "${exit_code}" -eq 2 ]; then
            echo -e "${YELLOW}${result}${NC}"
            ((version_only_fails++)) || true
            ((failed++)) || true
        elif [ "${exit_code}" -ne 0 ]; then
            echo -e "${RED}${result}${NC}"
            ((failed++)) || true
        else
            echo -e "${GREEN}${result}${NC}"
        fi
    done

    echo ""

    # ─── Structure validation via validate-skill.sh ───────────────────────────
    # All skills are required to meet the full structure standard (references/
    # dir, ≤500 lines, and the Phase 31 subagent-free skill contract).
    log_info "Running structure validation (validate-skill.sh) for all skills..."
    echo ""

    local struct_failed=0
    local all_skills=()
    for d in skills/*/; do
        if [ -f "${d}SKILL.md" ]; then
            all_skills+=("${d%/}")
        fi
    done

    for skill_dir in "${all_skills[@]}"; do
        local struct_result
        local struct_exit
        set +e
        struct_result=$("${SCRIPT_DIR}/validate-skill.sh" "${skill_dir}" 2>&1)
        struct_exit=$?
        set -e

        if [ "${struct_exit}" -ne 0 ]; then
            echo -e "${RED}${struct_result}${NC}"
            ((struct_failed++)) || true
            ((failed++)) || true
        else
            echo -e "${GREEN}${struct_result}${NC}"
        fi
    done

    echo ""

    # Summary
    local total="${#skill_files[@]}"
    local struct_total="${#all_skills[@]}"
    local yaml_passed=$((total - (failed - struct_failed)))
    local struct_passed=$((struct_total - struct_failed))
    log_info "YAML lint:   ${yaml_passed}/${total} passed."
    log_info "Structure:   ${struct_passed}/${struct_total} passed (all skills)."

    if [ "${failed}" -gt 0 ]; then
        # If --fix and all failures are version-only, attempt auto-fix
        if "${FIX_MODE}" && [ "${version_only_fails}" -eq "${failed}" ]; then
            echo ""
            log_warn "--fix flag set and all failures are version-only — running sync-skill-versions.sh..."
            if "${SCRIPT_DIR}/sync-skill-versions.sh"; then
                log_success "Version sync complete. Re-run ci-validate.sh to confirm."
            else
                log_error "sync-skill-versions.sh failed. Fix version mismatches manually."
            fi
        else
            echo ""
            log_error "${failed} SKILL.md file(s) failed validation."
            if [ "${version_only_fails}" -gt 0 ]; then
                log_warn "  ${version_only_fails} failure(s) are version-only — run with --fix to auto-correct."
            fi
        fi
        exit 1
    fi

    log_success "All ${total} SKILL.md files passed validation."
}

main "$@"

# Made with Bob
