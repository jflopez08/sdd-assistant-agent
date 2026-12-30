#!/usr/bin/env bash
#
# ci-test.sh — CI test runner for the sdd-assistant-agent skill repository
#
# Exercises all automated checks available in the repository:
#   - SKILL.md metadata validation (via ci-validate.sh)
#   - Skill eval JSON parse & schema validation (skills/*/evals/*.json)
#   - gh-cli-workflows offline unit tests (when skills/gh-cli-workflows/scripts/test_gh_scripts.sh exists)
#   - git-workflows commit validation unit tests (when skills/git-workflows/scripts/test_validate_commit.sh exists)
#   - git-workflows branch cleanup unit tests (when skills/git-workflows/scripts/test_clean_branches.sh exists)
#   - install.sh surgical uninstall integration tests (scripts/tests/test_install_uninstall.sh)
#   - Agent persona validation (via ci-validate-personas.sh & test_validate_agent.py)
#   - Shell script syntax checking (via bash -n on scripts/*.sh, scripts/tests/test_install_uninstall.sh, skills/gh-cli-workflows/scripts/*.sh, skills/git-workflows/scripts/*.sh, and install.sh)
#   - Python syntax checking (via python3 -m py_compile on skills/gh-cli-workflows/scripts/issue_triage_summary.py, when present)
#   - PowerShell AST syntax checking (via pwsh on install.ps1, when pwsh is installed)
#
# Usage:
#   ./scripts/ci-test.sh [test-type]
#
# Test types:
#   validate — run ci-validate.sh metadata checks, skills/*/evals/*.json schema checks, gh-cli-workflows and git-workflows offline unit tests (test_validate_commit.sh, test_clean_branches.sh), and test_install_uninstall.sh
#   personas — run ci-validate-personas.sh and validate_agent.py unit tests
#   syntax   — run bash -n on scripts/*.sh, scripts/tests/test_install_uninstall.sh, skills/gh-cli-workflows/scripts/*.sh (when present), skills/git-workflows/scripts/*.sh (when present), and install.sh, python3 -m py_compile on skills/gh-cli-workflows/scripts/issue_triage_summary.py (when present), plus pwsh AST check on install.ps1
#   all      — run validate, personas, then syntax (default)
#
# Exit codes:
#   0   All selected checks pass
#   1   One or more checks fail

set -euo pipefail

# ─── Directories ─────────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# ─── Test type ───────────────────────────────────────────────────────────────
TEST_TYPE="${1:-all}"

# ─── Colours ─────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# ─── Helpers ─────────────────────────────────────────────────────────────────
log_info()    { echo -e "${BLUE}[INFO]${NC}    $*"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}    $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC}   $*" >&2; }

# ─── Validate ────────────────────────────────────────────────────────────────
run_validate() {
    log_info "Running SKILL.md metadata validation..."
    echo ""

    if "${SCRIPT_DIR}/ci-validate.sh"; then
        log_success "Metadata validation passed."
    else
        log_error "Metadata validation failed."
        exit 1
    fi

    echo ""
    log_info "Validating skills/*/evals/*.json parse and schema..."
    echo ""

    if ! command -v python3 >/dev/null 2>&1; then
        log_error "python3 is required for eval JSON validation but not found in PATH"
        exit 1
    fi

    if python3 - "${PROJECT_ROOT}" <<'PYEOF'
import glob
import json
import os
import sys

root = sys.argv[1]
pattern = os.path.join(root, "skills", "*", "evals", "*.json")
files = sorted(glob.glob(pattern))

if not files:
    print("FAIL: no skills/*/evals/*.json files found")
    sys.exit(1)

def check_eval_items(rel, items):
    if not isinstance(items, list) or len(items) == 0:
        return [f"{rel}: eval list must be a non-empty list"]
    errs = []
    for idx, item in enumerate(items):
        if not isinstance(item, dict):
            errs.append(f"{rel}[{idx}]: expected object")
            continue
        item_id = item.get("id")
        if isinstance(item_id, bool) or not isinstance(item_id, (int, str)) or (
            isinstance(item_id, str) and not item_id.strip()
        ):
            errs.append(f"{rel}[{idx}]: 'id' must be a non-empty int or str")
        for key in ("prompt", "expected_output"):
            val = item.get(key)
            if not isinstance(val, str) or not val.strip():
                errs.append(f"{rel}[{idx}]: '{key}' must be a non-empty str")
        exps = item.get("expectations")
        if (
            not isinstance(exps, list)
            or len(exps) == 0
            or not all(isinstance(e, str) and e.strip() for e in exps)
        ):
            errs.append(f"{rel}[{idx}]: 'expectations' must be a non-empty list of non-empty strings")
    return errs

def check_train_items(rel, items):
    if not isinstance(items, list) or len(items) == 0:
        return [f"{rel}: train.json must be a non-empty list"]
    errs = []
    for idx, item in enumerate(items):
        if not isinstance(item, dict):
            errs.append(f"{rel}[{idx}]: expected object")
            continue
        query = item.get("query")
        if not isinstance(query, str) or not query.strip():
            errs.append(f"{rel}[{idx}]: 'query' must be a non-empty str")
        has_trigger = isinstance(item.get("trigger"), bool)
        has_should_trigger = isinstance(item.get("should_trigger"), bool)
        if not (has_trigger or has_should_trigger):
            errs.append(f"{rel}[{idx}]: must contain boolean 'trigger' or 'should_trigger'")
    return errs

errors = []
for path in files:
    rel = os.path.relpath(path, root).replace(os.sep, "/")
    try:
        with open(path, encoding="utf-8") as fh:
            data = json.load(fh)
    except (OSError, json.JSONDecodeError) as exc:
        errors.append(f"{rel}: JSON parse/read error: {exc}")
        continue

    basename = os.path.basename(path)
    if basename == "evals.json":
        if isinstance(data, list):
            errors.extend(check_eval_items(rel, data))
        elif isinstance(data, dict):
            skill_name = data.get("skill_name")
            if not isinstance(skill_name, str) or not skill_name.strip():
                errors.append(f"{rel}: dict schema requires non-empty str 'skill_name'")
            errors.extend(check_eval_items(rel, data.get("evals")))
        else:
            errors.append(f"{rel}: expected top-level list or dict")
    elif basename == "train.json":
        errors.extend(check_train_items(rel, data))
    else:
        errors.append(f"{rel}: unsupported eval JSON filename (expected evals.json or train.json)")

if errors:
    for err in errors:
        print(f"FAIL: {err}")
    print(f"FAIL: {len(errors)} violation(s) across {len(files)} eval JSON file(s)")
    sys.exit(1)

print(f"OK:   {len(files)} skills/*/evals/*.json file(s) passed JSON parse and schema validation")
PYEOF
    then
        log_success "Eval JSON validation passed."
    else
        log_error "Eval JSON validation failed."
        exit 1
    fi

    local gh_tests="${PROJECT_ROOT}/skills/gh-cli-workflows/scripts/test_gh_scripts.sh"
    if [ -f "${gh_tests}" ]; then
        echo ""
        log_info "Running gh-cli-workflows offline unit tests..."
        echo ""
        if bash "${gh_tests}"; then
            log_success "gh-cli-workflows unit tests passed."
        else
            log_error "gh-cli-workflows unit tests failed."
            exit 1
        fi
    fi

    local commit_tests="${PROJECT_ROOT}/skills/git-workflows/scripts/test_validate_commit.sh"
    if [ -f "${commit_tests}" ]; then
        echo ""
        log_info "Running git-workflows commit validation unit tests..."
        echo ""
        if bash "${commit_tests}"; then
            log_success "git-workflows commit validation unit tests passed."
        else
            log_error "git-workflows commit validation unit tests failed."
            exit 1
        fi
    fi

    local clean_branch_tests="${PROJECT_ROOT}/skills/git-workflows/scripts/test_clean_branches.sh"
    if [ -f "${clean_branch_tests}" ]; then
        echo ""
        log_info "Running git-workflows branch cleanup unit tests..."
        echo ""
        if bash "${clean_branch_tests}"; then
            log_success "git-workflows branch cleanup unit tests passed."
        else
            log_error "git-workflows branch cleanup unit tests failed."
            exit 1
        fi
    fi

    local install_uninstall_tests="${SCRIPT_DIR}/tests/test_install_uninstall.sh"
    if [ -f "${install_uninstall_tests}" ]; then
        echo ""
        log_info "Running install.sh surgical uninstall integration tests..."
        echo ""
        if bash "${install_uninstall_tests}"; then
            log_success "install.sh uninstall integration tests passed."
        else
            log_error "install.sh uninstall integration tests failed."
            exit 1
        fi
    fi
}

# ─── Personas ────────────────────────────────────────────────────────────────
run_personas() {
    log_info "Running agent persona validation..."
    echo ""

    if "${SCRIPT_DIR}/ci-validate-personas.sh"; then
        log_success "Agent persona validation passed."
    else
        log_error "Agent persona validation failed."
        exit 1
    fi

    echo ""
    log_info "Running validate_agent.py unit tests..."
    echo ""

    if ! command -v python3 >/dev/null 2>&1; then
        log_error "python3 is required but not found in PATH"
        exit 1
    fi

    local test_rc=0
    set +e
    (
        set -euo pipefail
        venv_dir="$(mktemp -d)"
        trap 'rm -rf "${venv_dir:-}"' EXIT
        python3 -m venv --system-site-packages "${venv_dir}" >/dev/null 2>&1
        if ! "${venv_dir}/bin/python3" -c "import yaml" >/dev/null 2>&1; then
            "${venv_dir}/bin/pip" install --quiet pyyaml >/dev/null 2>&1
        fi
        "${venv_dir}/bin/python3" -m unittest discover -s "${SCRIPT_DIR}/tests" -p "test_validate_agent.py" -v
    )
    test_rc=$?
    set -e

    echo ""
    if [ "${test_rc}" -eq 0 ]; then
        log_success "validate_agent.py unit tests passed."
    else
        log_error "validate_agent.py unit tests failed."
        exit 1
    fi
}

# ─── Syntax ──────────────────────────────────────────────────────────────────
run_syntax() {
    log_info "Running shell script syntax checks..."
    echo ""

    local failed=0

    local syntax_files=("${SCRIPT_DIR}"/*.sh "${SCRIPT_DIR}/tests/test_install_uninstall.sh" "${PROJECT_ROOT}/install.sh")
    if [ -d "${PROJECT_ROOT}/skills/gh-cli-workflows/scripts" ]; then
        for gh_sh in "${PROJECT_ROOT}/skills/gh-cli-workflows/scripts"/*.sh; do
            if [ -f "${gh_sh}" ]; then
                syntax_files+=("${gh_sh}")
            fi
        done
    fi
    if [ -d "${PROJECT_ROOT}/skills/git-workflows/scripts" ]; then
        for git_sh in "${PROJECT_ROOT}/skills/git-workflows/scripts"/*.sh; do
            if [ -f "${git_sh}" ]; then
                syntax_files+=("${git_sh}")
            fi
        done
    fi

    for f in "${syntax_files[@]}"; do
        set +e
        bash -n "${f}" 2>/dev/null
        local rc=$?
        set -e

        if [ "${rc}" -eq 0 ]; then
            echo -e "${GREEN}OK:   ${f#"${PROJECT_ROOT}/"}${NC}"
        else
            echo -e "${RED}FAIL: ${f#"${PROJECT_ROOT}/"}${NC}"
            ((failed++)) || true
        fi
    done

    local issue_triage_py="${PROJECT_ROOT}/skills/gh-cli-workflows/scripts/issue_triage_summary.py"
    if [ -f "${issue_triage_py}" ]; then
        if command -v python3 >/dev/null 2>&1; then
            local pycache_tmp
            pycache_tmp="$(mktemp -d)"
            set +e
            PYTHONPYCACHEPREFIX="${pycache_tmp}" python3 -m py_compile "${issue_triage_py}" 2>/dev/null
            local py_rc=$?
            set -e
            rm -rf "${pycache_tmp}"

            if [ "${py_rc}" -eq 0 ]; then
                echo -e "${GREEN}OK:   skills/gh-cli-workflows/scripts/issue_triage_summary.py (py_compile)${NC}"
            else
                echo -e "${RED}FAIL: skills/gh-cli-workflows/scripts/issue_triage_summary.py (py_compile)${NC}"
                ((failed++)) || true
            fi
        else
            log_warn "python3 is not installed locally — skipping issue_triage_summary.py syntax check."
        fi
    fi

    if command -v pwsh >/dev/null 2>&1; then
        set +e
        INSTALL_PS1_PATH="${PROJECT_ROOT}/install.ps1" pwsh -NoProfile -NonInteractive -Command '$errors = $null; [void][System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path $env:INSTALL_PS1_PATH).Path, [ref]$null, [ref]$errors); if ($errors.Count -gt 0) { $errors | ForEach-Object { Write-Error $_.ToString() }; exit 1 }'
        local ps_rc=$?
        set -e

        if [ "${ps_rc}" -eq 0 ]; then
            echo -e "${GREEN}OK:   install.ps1 (pwsh AST)${NC}"
        else
            echo -e "${RED}FAIL: install.ps1 (pwsh AST)${NC}"
            ((failed++)) || true
        fi
    else
        log_warn "pwsh is not installed locally — skipping install.ps1 AST syntax check (enforced in GitHub Actions)."
    fi

    echo ""

    if [ "${failed}" -gt 0 ]; then
        log_error "${failed} script(s) failed syntax check."
        exit 1
    fi

    log_success "All scripts passed syntax check."
}

# ─── Main ────────────────────────────────────────────────────────────────────
main() {
    log_info "ci-test.sh — sdd-assistant-agent CI test runner"
    log_info "Test type: ${TEST_TYPE}"
    echo ""

    case "${TEST_TYPE}" in
        validate)
            run_validate
            ;;
        personas)
            run_personas
            ;;
        syntax)
            run_syntax
            ;;
        all)
            run_validate
            echo ""
            run_personas
            echo ""
            run_syntax
            ;;
        *)
            log_error "Unknown test type: ${TEST_TYPE}"
            echo "Valid types: validate, personas, syntax, all" >&2
            exit 1
            ;;
    esac
}

main "$@"

# Made with Bob
