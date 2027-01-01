#!/usr/bin/env bash
#
# ci-lint.sh — Validate SKILL.md metadata/structure, non-frozen phase specs, rules/sdd-rules.md, and post-install portability
#
# Pass 1: Every SKILL.md contains required frontmatter fields and valid YAML.
# Pass 2: Structural and subagent-free skill checks via validate-skill.sh.
# Pass 3: For every specs/phases/phase-<NN>/{plan,tasks}.md where numeric NN >= 32
#         OR the file does not contain a frozen status marker (`Status:.*🔒 Frozen`;
#         legacy pre-Phase-32 snapshots using `**Status:** ✅ Complete` remain exempt),
#         the file must not exceed 1,000 lines (wc -l <= 1000).
# Pass 4: rules/sdd-rules.md exists, zero stray rules/[0-9][0-9]-*.md files exist,
#         every rule bullet matches `^- \([CSTD]-[0-9]{2}\) ` (>= 95 rules), and
#         zero lines end with a trailing suffix ` \([CSTD]-[0-9]{2}\)$`.
# Pass 5: Post-install portability scan across 3 asset classes (227 files total):
#         - non_skill (19): modes/sdd-assistant.yaml, rules/sdd-rules.md, agent_personas/*.md
#           excl. AGENTS.md — full common_patterns + non_skill_patterns + guarded source-repo checks
#         - skill_md (23): skills/*/SKILL.md — full common_patterns + guarded source-repo checks
#         - skill_support (185): skills/*/README.md, references/*.md, templates/*.md, evals/*.json
#           — support_file_patterns ("Phase 32+", specs/root-files-conventions.md, numbered Gate 1-5)
#           + guarded agent_personas/, rules/sdd-rules.md, and "this repository('s)? root" checks.
#         Includes case-insensitive numbered Gate 1-5 regression guard (`\bgates?\s*[1-5]\b`)
#         across all 227 files (common_patterns + support_file_patterns).
#
# Usage:
#   ./scripts/ci-lint.sh [--fix]
#
# Flags:
#   --fix   Run sync-skill-versions.sh after detecting only metadata.version mismatches
#
# Exit codes:
#   0   All Passes 1–5 (SKILL.md, phase-spec, rules, and portability checks) pass
#   1   One or more Passes 1–5 checks fail
#   2   VERSION file not found
#
# Output format (stdout):
#   OK:   git-workflows/SKILL.md
#   FAIL: some-skill/SKILL.md — missing: metadata.iconName, metadata.example_prompts
#
# Examples:
#   ./scripts/ci-lint.sh
#   ./scripts/ci-lint.sh --fix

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
            log_error "Unknown argument: ${arg}"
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
    log_info "ci-lint.sh — SKILL.md, phase-spec, rules, and post-install portability lint (Passes 1–5)"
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

    # ─── Pass 2: structural and subagent-free skill checks via validate-skill.sh ─
    log_info "Running structural and subagent-free skill checks via validate-skill.sh..."
    echo ""

    local subagent_failed=0
    for f in "${skill_files[@]}"; do
        local skill_dir
        skill_dir="$(dirname "${f#./}")"
        local vs_result
        local vs_exit
        set +e
        vs_result=$("${SCRIPT_DIR}/validate-skill.sh" "${skill_dir}" 2>&1)
        vs_exit=$?
        set -e
        if [ "${vs_exit}" -ne 0 ]; then
            echo -e "${RED}${vs_result}${NC}"
            ((subagent_failed++)) || true
            ((failed++)) || true
        else
            # Print any WARN lines; suppress the PASS line to avoid duplication
            echo "${vs_result}" | grep -E '^.*(WARN|FAIL):' || true
        fi
    done

    echo ""

    # ─── Pass 3: Non-frozen & Phase 32+ phase-spec line-count check (<= 1000) ──
    log_info "Checking Phase 32+ and non-frozen phase-spec line limits (<= 1,000 lines)..."
    echo ""

    local phase_spec_checked=0
    local phase_spec_failed=0
    local phase_spec_limit=1000

    if [ -d "specs/phases" ]; then
        local phase_dir
        while IFS= read -r -d '' phase_dir; do
            local phase_name
            phase_name="$(basename "${phase_dir}")"
            if [[ ! "${phase_name}" =~ ^phase-([0-9]+)$ ]]; then
                continue
            fi
            local phase_num=$((10#${BASH_REMATCH[1]}))
            local spec_name
            for spec_name in plan.md tasks.md; do
                local spec_path="${phase_dir}/${spec_name}"
                if [ ! -f "${spec_path}" ]; then
                    continue
                fi
                # Enforce when NN >= 32 OR the file does not contain `Status:.*🔒 Frozen`.
                # Historical pre-Phase-32 snapshots (phase-01..phase-31) predating the
                # `🔒 Frozen` marker used `**Status:** ✅ Complete` and stay exempt.
                if [ "${phase_num}" -lt 32 ] && grep -qE '^(\*\*)?Status:(\*\*)?.*🔒 Frozen|^\*\*Status:\*\*.*✅ Complete' "${spec_path}"; then
                    continue
                fi
                local line_count
                line_count=$(wc -l < "${spec_path}" | tr -d '[:space:]')
                ((phase_spec_checked++)) || true
                if [ "${line_count}" -gt "${phase_spec_limit}" ]; then
                    echo -e "${RED}FAIL: ${spec_path} — ${line_count} lines (limit: ${phase_spec_limit})${NC}"
                    ((phase_spec_failed++)) || true
                else
                    echo -e "${GREEN}OK:   ${spec_path} (${line_count}/${phase_spec_limit} lines)${NC}"
                fi
            done
        done < <(find specs/phases -mindepth 1 -maxdepth 1 -type d -name 'phase-*' -print0 | sort -z)
    fi

    if [ "${phase_spec_checked}" -eq 0 ]; then
        log_info "No Phase 32+ or non-frozen plan.md/tasks.md files found."
    fi

    echo ""

    # ─── Pass 4: rules/sdd-rules.md prefix format & stray numbered rule files ──
    log_info "Checking rules/sdd-rules.md prefix format and stray numbered rule files..."
    echo ""

    local rules_failed=0
    local rules_count=0
    local rules_result
    local rules_rc

    set +e
    rules_result=$(python3 - <<'PYEOF'
import glob
import os
import re
import sys

errors = []
rules_file = os.path.join("rules", "sdd-rules.md")

if not os.path.isfile(rules_file):
    print(f"FAIL: {rules_file} not found")
    sys.exit(1)

stray_files = sorted(glob.glob(os.path.join("rules", "[0-9][0-9]-*.md")))
if stray_files:
    for sf in stray_files:
        errors.append(f"FAIL: stray numbered rule file found: {sf}")

prefix_re = re.compile(r"^- \([CSTD]-[0-9]{2}\) ")
suffix_re = re.compile(r" \([CSTD]-[0-9]{2}\)$")

with open(rules_file, encoding="utf-8") as fh:
    lines = fh.read().splitlines()

rule_count = 0
bad_bullets = 0
trailing_suffixes = 0

for lineno, line in enumerate(lines, start=1):
    if suffix_re.search(line):
        errors.append(f"FAIL: {rules_file}:{lineno} — trailing rule ID suffix found: {line}")
        trailing_suffixes += 1
    if line.startswith("- "):
        if prefix_re.match(line):
            rule_count += 1
        else:
            errors.append(
                f"FAIL: {rules_file}:{lineno} — bullet does not match '^- ([CSTD]-[0-9]{{2}}) ': {line}"
            )
            bad_bullets += 1

if rule_count < 95:
    errors.append(f"FAIL: {rules_file} — expected at least 95 rule bullets, found {rule_count}")

if errors:
    for err in errors:
        print(err)
    sys.exit(1)

print(
    f"OK:   {rules_file} ({rule_count} rules, 0 stray numbered files, 0 malformed bullets, 0 trailing suffixes)"
)
sys.exit(0)
PYEOF
)
    rules_rc=$?
    set -e

    if [ "${rules_rc}" -ne 0 ]; then
        echo -e "${RED}${rules_result}${NC}"
        rules_failed=1
    else
        echo -e "${GREEN}${rules_result}${NC}"
    fi

    echo ""

    # ─── Pass 5: Post-install portability check across 4 runtime asset classes + skill support files ──
    log_info "Checking post-install portability across installed runtime assets and skill support files..."
    echo ""

    local portability_failed=0
    local portability_result
    local portability_rc

    set +e
    portability_result=$(python3 - <<'PYEOF'
import glob
import os
import re
import sys

# Collect all 4 installed runtime asset classes (excluding agent_personas/AGENTS.md)
# plus installed skill support files (README.md, references/*.md, templates/*.md, evals/*.json)
# tagged by asset class: "non_skill", "skill_md", or "skill_support".
targets = []
for fixed in ("modes/sdd-assistant.yaml", "rules/sdd-rules.md"):
    if os.path.isfile(fixed):
        targets.append((fixed, "non_skill"))

for path in sorted(glob.glob(os.path.join("agent_personas", "*.md"))):
    if os.path.basename(path) == "AGENTS.md":
        continue
    targets.append((path, "non_skill"))

for path in sorted(glob.glob(os.path.join("skills", "*", "SKILL.md"))):
    targets.append((path, "skill_md"))

support_globs = (
    os.path.join("skills", "*", "README.md"),
    os.path.join("skills", "*", "references", "*.md"),
    os.path.join("skills", "*", "templates", "*.md"),
    os.path.join("skills", "*", "evals", "*.json"),
)
for pattern in support_globs:
    for path in sorted(glob.glob(pattern)):
        targets.append((path, "skill_support"))

common_patterns = [
    ("specs/root-files-conventions.md", re.compile(r"specs/root-files-conventions\.md")),
    ("phase-file-examples", re.compile(r"phase-file-examples")),
    ("DEC-P[0-9]+", re.compile(r"DEC-P[0-9]+")),
    ("DEC-0[0-9]+", re.compile(r"DEC-0[0-9]+")),
    ("specs/constitution.md.*§[0-9]", re.compile(r"specs/constitution\.md.*§[0-9]")),
    ("§2.6", re.compile(r"§2\.6")),
    ("§7.[56]", re.compile(r"§7\.[56]")),
    ("Phase 32+", re.compile(r"Phase 32\+")),
    ("numbered Gate 1-5", re.compile(r"\bgates?\s*[1-5]\b", re.IGNORECASE)),
]

# Scoped support-file patterns (#76/#82) avoid false positives on consumer-template §2.6 / ADR refs.
support_file_patterns = [
    ("Phase 32+", re.compile(r"Phase 32\+")),
    ("specs/root-files-conventions.md", re.compile(r"specs/root-files-conventions\.md")),
    ("numbered Gate 1-5", re.compile(r"\bgates?\s*[1-5]\b", re.IGNORECASE)),
]

# Catch unguarded source-repo path leaks (#82/#92) unless the line explicitly marks source-repo context.
agent_personas_re = re.compile(r"agent_personas/")
agent_personas_guard_re = re.compile(
    r"(?:source[- ]repository|source tree|source to)", re.IGNORECASE
)
rules_sdd_rules_re = re.compile(r"(?<!rules-sdd-assistant/)rules/sdd-rules\.md")
this_repo_root_re = re.compile(r"\bthis repository(?:'s)? root\b", re.IGNORECASE)
this_repo_root_guard_re = re.compile(
    r"(?:sdd-assistant-agent|source[- ]repository)", re.IGNORECASE
)

# Enforce docs/INSTALL.md & scripts/release.sh only in modes/, rules/, and agent_personas/;
# skills/release-{prepare,publish}/SKILL.md dynamically detect optional user release scripts.
non_skill_patterns = [
    ("docs/INSTALL.md", re.compile(r"docs/INSTALL\.md")),
    ("scripts/release.sh", re.compile(r"scripts/release\.sh")),
]

# Prevent false positives (RSK-P38-03) on illustrative sequential ADR examples in sdd-governance.
dec0_exempt = {"skills/sdd-governance/SKILL.md"}

errors = []
primary_count = 0
support_count = 0
for filepath, asset_class in targets:
    relpath = filepath.replace(os.sep, "/")
    if asset_class == "non_skill":
        patterns = list(common_patterns) + non_skill_patterns
        primary_count += 1
    elif asset_class == "skill_md":
        patterns = list(common_patterns)
        primary_count += 1
    else:
        patterns = list(support_file_patterns)
        support_count += 1
    try:
        with open(filepath, encoding="utf-8") as fh:
            lines = fh.read().splitlines()
    except OSError as exc:
        errors.append(f"FAIL: {relpath} — cannot read file: {exc}")
        continue

    for lineno, line in enumerate(lines, start=1):
        for label, regex in patterns:
            if label == "DEC-0[0-9]+" and relpath in dec0_exempt:
                continue
            if regex.search(line):
                errors.append(
                    f"FAIL: {relpath}:{lineno} — matched prohibited pattern '{label}': {line.strip()}"
                )
        if agent_personas_re.search(line) and not agent_personas_guard_re.search(line):
            errors.append(
                f"FAIL: {relpath}:{lineno} — unguarded 'agent_personas/' reference: {line.strip()}"
            )
        if rules_sdd_rules_re.search(line) and not agent_personas_guard_re.search(line):
            errors.append(
                f"FAIL: {relpath}:{lineno} — unguarded 'rules/sdd-rules.md' reference: {line.strip()}"
            )
        if this_repo_root_re.search(line) and not this_repo_root_guard_re.search(line):
            errors.append(
                f"FAIL: {relpath}:{lineno} — unguarded \"this repository('s)? root\" reference: {line.strip()}"
            )

if errors:
    for err in errors:
        print(err)
    sys.exit(1)

print(
    f"OK:   {len(targets)} installed runtime & skill support file(s) scanned ({primary_count} primary runtime + {support_count} skill support), 0 prohibited references"
)
sys.exit(0)
PYEOF
)
    portability_rc=$?
    set -e

    if [ "${portability_rc}" -ne 0 ]; then
        echo -e "${RED}${portability_result}${NC}"
        portability_failed=1
    else
        echo -e "${GREEN}${portability_result}${NC}"
    fi

    echo ""

    # Summary
    local total="${#skill_files[@]}"
    local passed=$((total - failed))
    local rules_status="PASS"
    if [ "${rules_failed}" -ne 0 ]; then
        rules_status="FAIL"
    fi
    local portability_status="PASS"
    if [ "${portability_failed}" -ne 0 ]; then
        portability_status="FAIL"
    fi
    log_info "Skill results: ${passed}/${total} passed, ${failed} failed."
    log_info "Phase-spec results: $((phase_spec_checked - phase_spec_failed))/${phase_spec_checked} passed, ${phase_spec_failed} failed."
    log_info "Rules results: ${rules_status}"
    log_info "Portability results: ${portability_status}"

    if [ "${failed}" -gt 0 ] || [ "${phase_spec_failed}" -gt 0 ] || [ "${rules_failed}" -gt 0 ] || [ "${portability_failed}" -gt 0 ]; then
        # If --fix and all failures are version-only (with no phase-spec, rules, or portability failures), attempt auto-fix
        if "${FIX_MODE}" && [ "${phase_spec_failed}" -eq 0 ] && [ "${rules_failed}" -eq 0 ] && [ "${portability_failed}" -eq 0 ] && [ "${version_only_fails}" -eq "${failed}" ]; then
            echo ""
            log_warn "--fix flag set and all failures are version-only — running sync-skill-versions.sh..."
            if "${SCRIPT_DIR}/sync-skill-versions.sh"; then
                log_success "Version sync complete. Re-run ci-lint.sh to confirm."
            else
                log_error "sync-skill-versions.sh failed. Fix version mismatches manually."
            fi
        else
            echo ""
            if [ "${failed}" -gt 0 ]; then
                log_error "${failed} SKILL.md check(s) failed linting."
                if [ "${version_only_fails}" -gt 0 ]; then
                    log_warn "  ${version_only_fails} failure(s) are version-only — run with --fix to auto-correct."
                fi
            fi
            if [ "${phase_spec_failed}" -gt 0 ]; then
                log_error "${phase_spec_failed} Phase 32+ / non-frozen phase-spec file(s) exceed ${phase_spec_limit} lines."
            fi
            if [ "${rules_failed}" -gt 0 ]; then
                log_error "rules/sdd-rules.md check failed."
            fi
            if [ "${portability_failed}" -gt 0 ]; then
                log_error "Post-install portability check (Pass 5) failed."
            fi
        fi
        exit 1
    fi

    log_success "All ${total} SKILL.md files, ${phase_spec_checked} phase-spec file(s), rules/sdd-rules.md, and post-install portability checks passed linting."
}

main "$@"

# Made with Bob
