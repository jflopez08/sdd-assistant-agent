#!/usr/bin/env bash
# install.sh — Install or upgrade sdd-assistant-agent skills, agents, rules, and mode on macOS and Linux
#
# Usage (run from the repository root, or pipe from a raw URL):
#   bash install.sh [--version <tag>] [--workspace <path>] [--dry-run] [--clean] [--uninstall|-u] [--help]
#
# Flags:
#   --version <tag>       Install a specific release tag (e.g. v1.30.0).
#                         Without this flag the installer copies from the local working tree.
#   --workspace <path>,   Install into or uninstall from a workspace-scoped <path>/.bob/ directory
#   -w <path>             (writes/updates <path>/.bob/custom_modes.yaml directly; no settings/ subdir).
#   --dry-run             Print all actions without modifying any destination files.
#   --clean               Remove stale/retired rules, skills, personas, and legacy v1.30.0 migration artifacts; warn about other orphaned skills.
#   --uninstall, -u       Surgically remove managed sdd-assistant skills, agents, rules, and mode entry
#                         (works offline/piped; preserves user-owned skills, agents, and other custom modes).
#                         Pair with --workspace/-w, --dry-run, and/or --clean as needed.
#   --help                Print this usage text and exit.
#
# Environment variables (export before running or piping to bash):
#   GH_TOKEN     — personal access token (optional for public GitHub; required for private repos/GHE or to avoid rate limits)
#   SKILLS_DIR   — override skills install directory (default: ~/.bob/skills)
#   AGENTS_DIR   — override agents install directory (default: ~/.bob/agents)
#   RULES_DIR    — override rules install directory (default: ~/.bob/rules-sdd-assistant)
#   MODES_DIR    — override custom modes directory (default: ~/.bob/settings; workspace default: <workspace>/.bob)
#   GH_HOST      — GitHub host (default: github.com; override for GHE)
#   REPO         — repository path (default: jflopez08/sdd-assistant-agent)
#   NO_COLOR     — set to any value to disable colored output

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration (overridable via environment)
# ---------------------------------------------------------------------------
GH_HOST="${GH_HOST:-github.com}"
REPO="${REPO:-jflopez08/sdd-assistant-agent}"
_ENV_SKILLS_DIR="${SKILLS_DIR:-}"
_ENV_AGENTS_DIR="${AGENTS_DIR:-}"
_ENV_RULES_DIR="${RULES_DIR:-}"
_ENV_MODES_DIR="${MODES_DIR:-}"
SKILLS_DIR="${_ENV_SKILLS_DIR:-${HOME}/.bob/skills}"
AGENTS_DIR="${_ENV_AGENTS_DIR:-${HOME}/.bob/agents}"
RULES_DIR="${_ENV_RULES_DIR:-${HOME}/.bob/rules-sdd-assistant}"
MODES_DIR="${_ENV_MODES_DIR:-${HOME}/.bob/settings}"
GH_TOKEN="${GH_TOKEN:-}"
VERSION="${VERSION:-}"
REPO_DIR=""
SKILL_DIRS=()
UNINSTALL_AGENTS=()
UNINSTALL_REMOVED_SKILLS=0
UNINSTALL_REMOVED_AGENTS=0
UNINSTALL_REMOVED_RULES=0
UNINSTALL_REMOVED_RULES_DIR=false
UNINSTALL_REMOVED_MODE=0
UNINSTALL_MODE_BACKUP=""
_INSTALL_TMP_DIR=""
_ACTIVE_VENV_DIR=""

# Canonical lists of managed artifacts (used for offline/piped --uninstall)
MANAGED_SKILLS=(
    "gh-cli-workflows"
    "git-workflows"
    "qa-bash"
    "qa-go"
    "qa-powershell"
    "qa-python"
    "qa-rust"
    "release-prepare"
    "release-publish"
    "sdd-constitution"
    "sdd-governance"
    "sdd-plan"
    "sdd-requirements"
    "sdd-rotate-phase"
    "sdd-status"
    "sdd-tasks"
    "sdd-validation"
    "skill-creator"
    "subagent-creator"
    "task-implement"
    "task-merge"
    "task-review"
    "task-verify"
)

MANAGED_AGENTS=(
    "gh-workflows-runner.md"
    "git-workflows-runner.md"
    "qa-runner-bash.md"
    "qa-runner-go.md"
    "qa-runner-powershell.md"
    "qa-runner-python.md"
    "qa-runner-rust.md"
    "release-changelog-validator.md"
    "release-preflight-checker.md"
    "release-qa-reviewer.md"
    "sdd-phase-planner.md"
    "sdd-snapshot-agent.md"
    "sdd-spec-author.md"
    "sdd-spec-validator.md"
    "task-implementer.md"
    "task-reviewer.md"
    "task-verifier.md"
)

_cleanup_all_tmp() {
    [ -n "${_INSTALL_TMP_DIR:-}" ] && rm -rf "${_INSTALL_TMP_DIR}"
    [ -n "${_ACTIVE_VENV_DIR:-}" ] && rm -rf "${_ACTIVE_VENV_DIR}"
    _INSTALL_TMP_DIR=""
    _ACTIVE_VENV_DIR=""
}
trap '_cleanup_all_tmp' EXIT

# ---------------------------------------------------------------------------
# Flags (parsed below)
# ---------------------------------------------------------------------------
FLAG_VERSION="${VERSION}"
FLAG_WORKSPACE=""
WORKSPACE_ROOT=""
FLAG_DRY_RUN=false
FLAG_CLEAN=false
FLAG_UNINSTALL=false
FLAG_HELP=false

# ---------------------------------------------------------------------------
# Colorized output — disabled when NO_COLOR is set or stdout is not a tty
# ---------------------------------------------------------------------------
if [ -z "${NO_COLOR:-}" ] && [ -t 1 ]; then
    _RED='\033[0;31m'
    _GREEN='\033[0;32m'
    _YELLOW='\033[1;33m'
    _BLUE='\033[0;34m'
    _NC='\033[0m'
else
    _RED='' _GREEN='' _YELLOW='' _BLUE='' _NC=''
fi

log_info()    { echo -e "${_BLUE}[INFO]${_NC}    $*"; }
log_success() { echo -e "${_GREEN}[SUCCESS]${_NC} $*"; }
log_warn()    { echo -e "${_YELLOW}[WARN]${_NC}    $*"; }
log_error()   { echo -e "${_RED}[ERROR]${_NC}   $*" >&2; }
log_dry()     { echo -e "${_YELLOW}[DRY-RUN]${_NC} $*"; }

# ---------------------------------------------------------------------------
# Parse flags
# ---------------------------------------------------------------------------
parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --version|-v)
                if [[ $# -lt 2 || "$2" == --* ]]; then
                    log_error "--version requires a tag argument (e.g. --version v1.30.0)"
                    exit 1
                fi
                FLAG_VERSION="$2"
                shift 2
                ;;
            --workspace|-w)
                if [[ $# -lt 2 || -z "$2" || "$2" == --* ]]; then
                    log_error "--workspace requires a directory path argument (e.g. --workspace /path/to/repo)"
                    exit 1
                fi
                FLAG_WORKSPACE="$2"
                shift 2
                ;;
            --dry-run)
                FLAG_DRY_RUN=true
                shift
                ;;
            --clean)
                FLAG_CLEAN=true
                shift
                ;;
            --uninstall|-u)
                FLAG_UNINSTALL=true
                shift
                ;;
            --help|-h)
                FLAG_HELP=true
                shift
                ;;
            *)
                log_error "Unknown flag: $1"
                log_error "Run 'bash install.sh --help' for usage."
                exit 1
                ;;
        esac
    done
}

# ---------------------------------------------------------------------------
# Resolve --workspace target directory and derive .bob/ paths
# ---------------------------------------------------------------------------
resolve_workspace() {
    if [ -z "${FLAG_WORKSPACE}" ]; then
        return
    fi

    if [ ! -d "${FLAG_WORKSPACE}" ]; then
        log_error "Workspace directory does not exist: ${FLAG_WORKSPACE}"
        exit 1
    fi

    WORKSPACE_ROOT="$(cd "${FLAG_WORKSPACE}" && pwd)"
    SKILLS_DIR="${_ENV_SKILLS_DIR:-${WORKSPACE_ROOT}/.bob/skills}"
    AGENTS_DIR="${_ENV_AGENTS_DIR:-${WORKSPACE_ROOT}/.bob/agents}"
    RULES_DIR="${_ENV_RULES_DIR:-${WORKSPACE_ROOT}/.bob/rules-sdd-assistant}"
    MODES_DIR="${_ENV_MODES_DIR:-${WORKSPACE_ROOT}/.bob}"
}

# ---------------------------------------------------------------------------
# Print usage
# ---------------------------------------------------------------------------
print_help() {
    cat <<'EOF'

Usage: bash install.sh [--version <tag>] [--workspace <path>] [--dry-run] [--clean] [--uninstall|-u] [--help]

Flags:
  --version <tag>       Install a specific release tag (e.g. --version v1.30.0).
                        Without this flag the installer copies from the local working tree.
  --workspace <path>,   Install into or uninstall from a workspace-scoped <path>/.bob/ directory:
  -w <path>               <path>/.bob/skills
                          <path>/.bob/agents
                          <path>/.bob/rules-sdd-assistant
                          <path>/.bob/custom_modes.yaml (directly under .bob/, no settings/ subdir)
                        Also installs sdd-rules.md to ~/.bob/rules-sdd-assistant as a global
                        fallback unless RULES_DIR is overridden. --workspace --uninstall removes
                        only the workspace copy (run --uninstall without --workspace to remove
                        the global fallback copy).
                        Explicit SKILLS_DIR/AGENTS_DIR/RULES_DIR/MODES_DIR env overrides take precedence.
  --dry-run             Print all intended actions without modifying any files.
  --clean               Remove stale/retired rules, skills, personas, and legacy v1.30.0 migration artifacts; warn about other orphaned skills.
  --uninstall, -u       Surgically remove managed sdd-assistant skills, agents, sdd-rules.md, and
                        the 'sdd-assistant' entry in custom_modes.yaml. Preserves all user-owned
                        skills, agents, other custom modes, and non-empty rules directories.
                        Works offline or when piped (no network or local checkout required).
                        Can be combined with --workspace/-w, --dry-run, and/or --clean.
  --help                Print this help text and exit 0.

Environment variables:
  GH_TOKEN     Personal access token (optional for public GitHub; required for private repos/GHE or avoiding rate limits)
  VERSION      Pin to a specific release tag (overridden by --version)
  SKILLS_DIR   Skills install directory      (default: ~/.bob/skills)
  AGENTS_DIR   Agents install directory      (default: ~/.bob/agents)
  RULES_DIR    Rules install directory       (default: ~/.bob/rules-sdd-assistant)
  MODES_DIR    Custom modes directory        (default: ~/.bob/settings; workspace default: <workspace>/.bob)
  GH_HOST      GitHub host                  (default: github.com; override for GHE)
  REPO         Repository path              (default: jflopez08/sdd-assistant-agent)
  NO_COLOR     Set to any value to disable colored output

Offline / local-clone usage:
  Run without --version to install directly from the local working tree.
  The --version flag downloads the specified release tarball from GitHub Releases.
  Run with --uninstall (-u) to remove managed artifacts offline or when piped via stdin;
  no network access or local checkout is required.

EOF
}

# ---------------------------------------------------------------------------
# Discover skill directories dynamically (any skills/ subdirectory containing SKILL.md; active tree: 23 skills)
# ---------------------------------------------------------------------------
discover_skills() {
    # REPO_DIR is set by set_repo_dir() — either the local tree or a downloaded tarball
    local skills_root="${REPO_DIR}/skills"
    SKILL_DIRS=()
    if [ ! -d "${skills_root}" ]; then
        log_warn "No skills/ directory found in source — no skills to install."
        return
    fi
    while IFS= read -r -d '' skill_md; do
        local skill_dir
        skill_dir=$(dirname "${skill_md}")
        SKILL_DIRS+=("$(basename "${skill_dir}")")
    done < <(find "${skills_root}" -mindepth 2 -maxdepth 2 -name "SKILL.md" -print0 2>/dev/null | sort -z)
}

# ---------------------------------------------------------------------------
# Collect uninstall targets from embedded arrays, merging local checkout items when present
# ---------------------------------------------------------------------------
collect_uninstall_targets() {
    SKILL_DIRS=("${MANAGED_SKILLS[@]}")
    UNINSTALL_AGENTS=("${MANAGED_AGENTS[@]}")
    REPO_DIR=""

    local script_src="${BASH_SOURCE[0]:-}"
    if [ -n "${script_src}" ] && [ "${script_src}" != "bash" ] && [ "${script_src}" != "-" ] && [ -f "${script_src}" ]; then
        local candidate_dir
        candidate_dir="$(cd "$(dirname "${script_src}")" && pwd)"
        if [ -d "${candidate_dir}/skills" ] || [ -d "${candidate_dir}/agent_personas" ]; then
            REPO_DIR="${candidate_dir}"
        fi
    fi

    if [ -n "${REPO_DIR}" ]; then
        if [ -d "${REPO_DIR}/skills" ]; then
            while IFS= read -r -d '' skill_md; do
                local skill_name
                skill_name="$(basename "$(dirname "${skill_md}")")"
                local seen=false
                for existing in "${SKILL_DIRS[@]}"; do
                    if [ "${existing}" = "${skill_name}" ]; then
                        seen=true
                        break
                    fi
                done
                if ! ${seen}; then
                    SKILL_DIRS+=("${skill_name}")
                fi
            done < <(find "${REPO_DIR}/skills" -mindepth 2 -maxdepth 2 -name "SKILL.md" -print0 2>/dev/null | sort -z)
        fi

        if [ -d "${REPO_DIR}/agent_personas" ]; then
            while IFS= read -r -d '' agent_file; do
                local agent_name
                agent_name="$(basename "${agent_file}")"
                local seen=false
                for existing in "${UNINSTALL_AGENTS[@]}"; do
                    if [ "${existing}" = "${agent_name}" ]; then
                        seen=true
                        break
                    fi
                done
                if ! ${seen}; then
                    UNINSTALL_AGENTS+=("${agent_name}")
                fi
            done < <(find "${REPO_DIR}/agent_personas" -maxdepth 1 -type f -name "*.md" -not -name "AGENTS.md" -print0 2>/dev/null | sort -z)
        fi
    fi
}

# ---------------------------------------------------------------------------
# Resolve the latest release tag from GitHub Releases API
# ---------------------------------------------------------------------------
resolve_latest_release() {
    log_info "Resolving latest release tag from ${GH_HOST}..."

    local api_url="https://${GH_HOST}/api/v3/repos/${REPO}/releases/latest"
    if [ "${GH_HOST}" = "github.com" ]; then
        api_url="https://api.${GH_HOST}/repos/${REPO}/releases/latest"
    fi

    local auth_header=""
    [ -n "${GH_TOKEN}" ] && auth_header="Authorization: token ${GH_TOKEN}"

    local response
    if [ -n "${auth_header}" ]; then
        response=$(curl -sSL -H "${auth_header}" "${api_url}" 2>/dev/null) || true
    else
        response=$(curl -sSL "${api_url}" 2>/dev/null) || true
    fi

    local latest_tag=""
    if [ -n "${response}" ]; then
        # Extract "tag_name": "v..."
        latest_tag=$(echo "${response}" | grep -o '"tag_name": *"[^"]*"' | head -1 | sed 's/"tag_name": *"//;s/"//') || true
    fi

    if [ -z "${latest_tag}" ]; then
        log_error "Could not resolve latest release tag from ${api_url}."
        [ -z "${GH_TOKEN}" ] && log_error "This host may require authentication — try setting GH_TOKEN."
        exit 1
    fi

    FLAG_VERSION="${latest_tag}"
    log_info "Resolved latest release: ${FLAG_VERSION}"
}

# ---------------------------------------------------------------------------
# Set REPO_DIR: either the local working tree or a downloaded release tarball
# ---------------------------------------------------------------------------
set_repo_dir() {
    if [ -z "${FLAG_VERSION}" ]; then
        # Check if running via stdin/piped script (e.g. curl ... | bash)
        local script_src="${BASH_SOURCE[0]:-}"
        if [ -z "${script_src}" ] || [ "${script_src}" = "bash" ] || [ "${script_src}" = "-" ] || [ ! -f "${script_src}" ]; then
            log_info "Running via stdin/pipe with no version specified — fetching latest release..."
            resolve_latest_release
            download_release
            return
        fi

        # No --version flag and running from file: use the local working tree
        REPO_DIR="$(cd "$(dirname "${script_src}")" && pwd)"
        log_info "Installing from local working tree: ${REPO_DIR}"
        return
    fi

    # --version <tag>: validate tag then download tarball
    validate_tag
    download_release
}

# ---------------------------------------------------------------------------
# Validate that the requested tag exists on GitHub Releases (requires network)
# ---------------------------------------------------------------------------
validate_tag() {
    # Normalise: ensure leading v
    [[ "${FLAG_VERSION}" == v* ]] || FLAG_VERSION="v${FLAG_VERSION}"
    log_info "Validating tag ${FLAG_VERSION} on ${GH_HOST}..."

    local api_url="https://${GH_HOST}/api/v3/repos/${REPO}/releases/tags/${FLAG_VERSION}"
    if [ "${GH_HOST}" = "github.com" ]; then
        api_url="https://api.${GH_HOST}/repos/${REPO}/releases/tags/${FLAG_VERSION}"
    fi

    local auth_header=""
    [ -n "${GH_TOKEN}" ] && auth_header="Authorization: token ${GH_TOKEN}"

    local http_code
    if [ -n "${auth_header}" ]; then
        http_code=$(curl -sSL -o /dev/null -w "%{http_code}" -H "${auth_header}" "${api_url}" 2>/dev/null) || http_code="000"
    else
        http_code=$(curl -sSL -o /dev/null -w "%{http_code}" "${api_url}" 2>/dev/null) || http_code="000"
    fi

    if [ "${http_code}" != "200" ]; then
        log_error "tag ${FLAG_VERSION} not found in GitHub releases"
        log_error "(HTTP ${http_code} from ${api_url})"
        exit 1
    fi

    log_success "Tag ${FLAG_VERSION} confirmed."
}

# ---------------------------------------------------------------------------
# Download and extract the release tarball to a temp directory
# ---------------------------------------------------------------------------
download_release() {
    _INSTALL_TMP_DIR=$(mktemp -d)

    local auth_header=""
    [ -n "${GH_TOKEN}" ] && auth_header="Authorization: token ${GH_TOKEN}"

    local tarball_url
    if [ "${GH_HOST}" != "github.com" ]; then
        tarball_url="https://${GH_HOST}/${REPO}/archive/${FLAG_VERSION}.tar.gz"
    else
        tarball_url="https://${GH_HOST}/${REPO}/archive/refs/tags/${FLAG_VERSION}.tar.gz"
    fi

    log_info "Downloading ${tarball_url}..."
    local tarball_path="${_INSTALL_TMP_DIR}/source.tar.gz"

    if [ -n "${auth_header}" ]; then
        curl -fsSL -H "${auth_header}" -o "${tarball_path}" "${tarball_url}" 2>/dev/null || {
            log_error "Failed to download release tarball."
            log_error "Check your network access and that ${FLAG_VERSION} exists as a release."
            exit 2
        }
    elif ! curl -fsSL -o "${tarball_path}" "${tarball_url}" 2>/dev/null; then
        log_error "Failed to download release tarball."
        log_error "Check your network access and that ${FLAG_VERSION} exists as a release."
        [ -z "${GH_TOKEN}" ] && log_error "This host may require authentication — try setting GH_TOKEN."
        exit 2
    fi

    log_info "Extracting tarball..."
    if ! tar xz -C "${_INSTALL_TMP_DIR}" -f "${tarball_path}" 2>/dev/null; then
        log_error "Failed to extract tarball — the archive may be corrupt or require authentication."
        exit 2
    fi

    local extracted
    extracted=$(find "${_INSTALL_TMP_DIR}" -maxdepth 1 -type d ! -path "${_INSTALL_TMP_DIR}" | head -1)
    if [ -z "${extracted}" ] || [ ! -d "${extracted}" ]; then
        log_error "Could not locate extracted repository directory."
        exit 2
    fi

    REPO_DIR="${extracted}"
    log_success "Downloaded and extracted ${FLAG_VERSION}."
}

# ---------------------------------------------------------------------------
# Check if ~/.bob/ exists; warn if not (DEC-009)
# ---------------------------------------------------------------------------
check_bob_installation() {
    if [ -n "${WORKSPACE_ROOT}" ]; then
        return
    fi
    if [ ! -d "${HOME}/.bob" ]; then
        log_warn "~/.bob/ does not exist — Bob AI may not be installed."
        log_warn "Skills and agents will be installed and available once Bob is set up."
    fi
}

# ---------------------------------------------------------------------------
# Install all discovered skill directories
# ---------------------------------------------------------------------------
install_skills() {
    log_info "Installing ${#SKILL_DIRS[@]} skill(s) to ${SKILLS_DIR}..."
    if ! ${FLAG_DRY_RUN}; then
        mkdir -p "${SKILLS_DIR}"
    fi

    local installed=0
    local skipped=0

    for skill in "${SKILL_DIRS[@]}"; do
        local src="${REPO_DIR}/skills/${skill}"
        local dst="${SKILLS_DIR}/${skill}"

        if [ ! -d "${src}" ]; then
            log_warn "  Skill directory not found in source: ${skill} (skipped)"
            ((skipped++)) || true
            continue
        fi

        if ${FLAG_DRY_RUN}; then
            log_dry "  Would install: ${skill} → ${dst}"
        else
            rm -rf "${dst}"
            cp -r "${src}" "${dst}"
            log_info "  Installed: ${skill} → ${dst}"
        fi
        ((installed++)) || true
    done

    if ${FLAG_DRY_RUN}; then
        log_dry "Skills: would install ${installed} skill(s), ${skipped} skipped."
    else
        log_success "Skills installed: ${installed} installed, ${skipped} skipped."
    fi
}

# ---------------------------------------------------------------------------
# Install agent persona files (active tree: 17 personas)
# ---------------------------------------------------------------------------
install_agents() {
    local agents_src="${REPO_DIR}/agent_personas"

    if [ ! -d "${agents_src}" ]; then
        log_info "No agent_personas/ directory found in source — skipping agent install."
        return
    fi

    local agent_files=()
    while IFS= read -r -d '' f; do
        agent_files+=("${f}")
    done < <(find "${agents_src}" -maxdepth 1 -type f -not -name "AGENTS.md" -print0 2>/dev/null || true)

    if [ "${#agent_files[@]}" -eq 0 ]; then
        log_info "agent_personas/ directory is empty — no agents to install."
        return
    fi

    log_info "Installing ${#agent_files[@]} agent file(s) to ${AGENTS_DIR}..."
    if ! ${FLAG_DRY_RUN}; then
        mkdir -p "${AGENTS_DIR}"
    fi

    for agent_file in "${agent_files[@]}"; do
        local fname
        fname=$(basename "${agent_file}")
        if ${FLAG_DRY_RUN}; then
            log_dry "  Would install agent: ${fname} → ${AGENTS_DIR}/${fname}"
        else
            cp "${agent_file}" "${AGENTS_DIR}/${fname}"
            log_info "  Installed agent: ${fname} → ${AGENTS_DIR}/${fname}"
        fi
    done

    if ! ${FLAG_DRY_RUN}; then
        log_success "Agents installed: ${#agent_files[@]} file(s)."
    fi
}

# ---------------------------------------------------------------------------
# Install rules (active tree: 1 consolidated rule file, sdd-rules.md) to ~/.bob/rules-sdd-assistant/ (or <workspace>/.bob/rules-sdd-assistant/)
# ---------------------------------------------------------------------------
install_rules() {
    local rules_src="${REPO_DIR}/rules"

    if [ ! -d "${rules_src}" ]; then
        log_info "No rules/ directory found in source — skipping rules install."
        return
    fi

    local rule_files=()
    while IFS= read -r -d '' f; do
        rule_files+=("${f}")
    done < <(find "${rules_src}" -maxdepth 1 -type f -name "*.md" -not -name "AGENTS.md" -print0 2>/dev/null || true)

    if [ "${#rule_files[@]}" -eq 0 ]; then
        log_info "rules/ directory is empty — no rules to install."
        return
    fi

    log_info "Installing ${#rule_files[@]} rule file(s) to ${RULES_DIR}..."
    if ! ${FLAG_DRY_RUN}; then
        mkdir -p "${RULES_DIR}"
    fi

    for rule_file in "${rule_files[@]}"; do
        local fname
        fname=$(basename "${rule_file}")
        if ${FLAG_DRY_RUN}; then
            log_dry "  Would install rule: ${fname} → ${RULES_DIR}/${fname}"
        else
            cp "${rule_file}" "${RULES_DIR}/${fname}"
            log_info "  Installed rule: ${fname} → ${RULES_DIR}/${fname}"
        fi
    done

    if ! ${FLAG_DRY_RUN}; then
        log_success "Rules installed: ${#rule_files[@]} file(s)."
    fi

    # For workspace installs without an explicit RULES_DIR override, also install
    # rules to ~/.bob/rules-sdd-assistant as a global fallback.
    if [ -n "${WORKSPACE_ROOT}" ] && [ -z "${_ENV_RULES_DIR}" ]; then
        local fallback_rules_dir="${HOME}/.bob/rules-sdd-assistant"
        if [ "${RULES_DIR%/}" != "${fallback_rules_dir%/}" ]; then
            log_info "Installing ${#rule_files[@]} global fallback rule file(s) to ${fallback_rules_dir}..."
            if ! ${FLAG_DRY_RUN}; then
                mkdir -p "${fallback_rules_dir}"
            fi

            for rule_file in "${rule_files[@]}"; do
                local fname
                fname=$(basename "${rule_file}")
                if ${FLAG_DRY_RUN}; then
                    log_dry "  Would install global fallback rule: ${fname} → ${fallback_rules_dir}/${fname}"
                else
                    cp "${rule_file}" "${fallback_rules_dir}/${fname}"
                    log_info "  Installed global fallback rule: ${fname} → ${fallback_rules_dir}/${fname}"
                fi
            done

            if ! ${FLAG_DRY_RUN}; then
                log_success "Global fallback rules installed: ${#rule_files[@]} file(s)."
            fi
        fi
    fi
}

# ---------------------------------------------------------------------------
# install_mode — YAML-aware merge of sdd-assistant mode into custom_modes.yaml
# ---------------------------------------------------------------------------
install_mode() {
    local mode_src="${REPO_DIR}/modes/sdd-assistant.yaml"
    local custom_modes="${MODES_DIR}/custom_modes.yaml"

    if [ ! -f "${mode_src}" ]; then
        log_warn "modes/sdd-assistant.yaml not found in source — skipping mode install."
        return
    fi

    if ! command -v python3 >/dev/null 2>&1; then
        log_warn "python3 not found — skipping automatic mode install."
        log_warn "To install manually, merge modes/sdd-assistant.yaml into ${custom_modes}:"
        log_warn "  Add or replace the 'sdd-assistant' entry in the customModes list."
        return
    fi

    if ${FLAG_DRY_RUN}; then
        log_dry "Would merge sdd-assistant mode into ${custom_modes}"
        return
    fi

    log_info "Installing sdd-assistant mode into ${custom_modes}..."
    mkdir -p "${MODES_DIR}"

    # Backup before any modification
    local backup=""
    if [ -f "${custom_modes}" ]; then
        backup="${custom_modes}.bak.$(date +%Y%m%d%H%M%S)"
        cp "${custom_modes}" "${backup}"
        log_info "  Backed up ${custom_modes} → ${backup}"
    fi

    local tmp_out="${custom_modes}.tmp"

    # Create a temporary venv so pyyaml is available regardless of how Python
    # was installed (Homebrew, system, pyenv, etc.) without touching system packages.
    _ACTIVE_VENV_DIR=$(mktemp -d)
    trap '[ -n "${_ACTIVE_VENV_DIR:-}" ] && rm -rf "${_ACTIVE_VENV_DIR}"; _ACTIVE_VENV_DIR=""; trap - RETURN' RETURN
    python3 -m venv --system-site-packages "${_ACTIVE_VENV_DIR}" >/dev/null 2>&1
    if ! "${_ACTIVE_VENV_DIR}/bin/python3" -c "import yaml" >/dev/null 2>&1; then
        "${_ACTIVE_VENV_DIR}/bin/pip" install --quiet pyyaml >/dev/null 2>&1 || true
    fi

    local py_exit=0
    "${_ACTIVE_VENV_DIR}/bin/python3" - "${mode_src}" "${custom_modes}" "${tmp_out}" <<'PYEOF' || py_exit=$?
import sys, os

try:
    import yaml
except ImportError:
    print("[WARN]    PyYAML not available — skipping mode install.", file=sys.stderr)
    sys.exit(0)

mode_src, custom_modes_path, tmp_out = sys.argv[1], sys.argv[2], sys.argv[3]

# Use a literal block representer for multi-line strings so the output
# stays human-readable (matching the source file style) instead of emitting
# quoted scalars with backslash line-continuations.
class _LiteralStr(str):
    pass

def _literal_representer(dumper, data):
    if "\n" in data:
        return dumper.represent_scalar("tag:yaml.org,2002:str", data, style="|")
    return dumper.represent_scalar("tag:yaml.org,2002:str", data)

def _mark_multiline(obj):
    """Recursively wrap multi-line strings so they serialise as literal blocks."""
    if isinstance(obj, dict):
        return {k: _mark_multiline(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_mark_multiline(v) for v in obj]
    if isinstance(obj, str) and "\n" in obj:
        return _LiteralStr(obj)
    return obj

yaml.add_representer(_LiteralStr, _literal_representer)

mode_src, custom_modes_path, tmp_out = sys.argv[1], sys.argv[2], sys.argv[3]

# Read source mode entry
with open(mode_src, "r") as f:
    source_doc = yaml.safe_load(f)

if not isinstance(source_doc, dict):
    print(f"[ERROR]   {mode_src} is not a valid YAML mapping.", file=sys.stderr)
    sys.exit(3)

# The mode file may be a full customModes document or a bare mode entry
if "customModes" in source_doc:
    # Full document — find the sdd-assistant entry
    entries = source_doc.get("customModes", []) or []
    mode_entry = next((e for e in entries if e.get("slug") == "sdd-assistant"), None)
    if mode_entry is None:
        print("[ERROR]   No slug 'sdd-assistant' found in modes/sdd-assistant.yaml.", file=sys.stderr)
        sys.exit(3)
else:
    # Bare mode entry
    mode_entry = source_doc

# Read existing custom_modes.yaml (empty doc if missing)
existing_doc = {"customModes": []}
if os.path.exists(custom_modes_path):
    with open(custom_modes_path, "r") as f:
        loaded = yaml.safe_load(f)
    if loaded is not None:
        existing_doc = loaded
    if "customModes" not in existing_doc or not isinstance(existing_doc["customModes"], list):
        existing_doc["customModes"] = []

modes_list = existing_doc["customModes"]

# Replace-or-append
replaced = False
for i, entry in enumerate(modes_list):
    if isinstance(entry, dict) and entry.get("slug") == "sdd-assistant":
        modes_list[i] = mode_entry
        replaced = True
        break
if not replaced:
    modes_list.append(mode_entry)

existing_doc["customModes"] = modes_list

# Mark multi-line strings before dumping so they use literal block style
existing_doc = _mark_multiline(existing_doc)

# Write to tmp, validate, then atomic replace
with open(tmp_out, "w") as f:
    yaml.dump(existing_doc, f, default_flow_style=False, allow_unicode=True, sort_keys=False)

# Validate round-trip
with open(tmp_out, "r") as f:
    yaml.safe_load(f)

print(f"[ok] {'replaced' if replaced else 'appended'} sdd-assistant entry")
PYEOF

    if [ "${py_exit}" -ne 0 ]; then
        log_error "Mode merge failed (exit ${py_exit})."
        if [ -n "${backup}" ] && [ -f "${backup}" ]; then
            cp "${backup}" "${custom_modes}"
            log_warn "  Restored backup from ${backup}."
        fi
        rm -f "${tmp_out}"
        exit "${py_exit}"
    fi

    if [ ! -f "${tmp_out}" ]; then
        log_warn "PyYAML not available — mode install skipped (see WARN above)."
        return
    fi

    mv "${tmp_out}" "${custom_modes}"
    log_success "Mode sdd-assistant installed to ${custom_modes}."
}

# ---------------------------------------------------------------------------
# --uninstall / -u: surgically remove managed sdd-assistant skills, agents, rules, and mode entry
# ---------------------------------------------------------------------------
run_uninstall() {
    log_info "Running --uninstall: removing managed sdd-assistant artifacts..."

    UNINSTALL_REMOVED_SKILLS=0
    UNINSTALL_REMOVED_AGENTS=0
    UNINSTALL_REMOVED_RULES=0
    UNINSTALL_REMOVED_RULES_DIR=false
    UNINSTALL_REMOVED_MODE=0
    UNINSTALL_MODE_BACKUP=""

    # 1. Remove managed skill directories (leave all other user skills untouched)
    if [ -d "${SKILLS_DIR}" ]; then
        for skill in "${SKILL_DIRS[@]}"; do
            local skill_path="${SKILLS_DIR}/${skill}"
            if [ -d "${skill_path}" ] || [ -L "${skill_path}" ]; then
                if ${FLAG_DRY_RUN}; then
                    log_dry "  Would remove skill: ${skill_path}"
                else
                    rm -rf "${skill_path}"
                    log_info "  Removed skill: ${skill_path}"
                fi
                ((UNINSTALL_REMOVED_SKILLS++)) || true
            fi
        done
    fi
    if [ "${UNINSTALL_REMOVED_SKILLS}" -eq 0 ]; then
        log_info "  No managed skill directories found in ${SKILLS_DIR}."
    fi

    # 2. Remove managed agent persona files (leave all other user personas untouched)
    if [ -d "${AGENTS_DIR}" ]; then
        for agent_name in "${UNINSTALL_AGENTS[@]}"; do
            local agent_path="${AGENTS_DIR}/${agent_name}"
            if [ -f "${agent_path}" ] || [ -L "${agent_path}" ]; then
                if ${FLAG_DRY_RUN}; then
                    log_dry "  Would remove agent: ${agent_path}"
                else
                    rm -f "${agent_path}"
                    log_info "  Removed agent: ${agent_path}"
                fi
                ((UNINSTALL_REMOVED_AGENTS++)) || true
            fi
        done
    fi
    if [ "${UNINSTALL_REMOVED_AGENTS}" -eq 0 ]; then
        log_info "  No managed agent personas found in ${AGENTS_DIR}."
    fi

    # 3. Remove sdd-rules.md; remove RULES_DIR only if basename is rules-sdd-assistant and empty afterwards
    local rules_file="${RULES_DIR}/sdd-rules.md"
    if [ -f "${rules_file}" ] || [ -L "${rules_file}" ]; then
        if ${FLAG_DRY_RUN}; then
            log_dry "  Would remove rule file: ${rules_file}"
            if [ "$(basename "${RULES_DIR}")" = "rules-sdd-assistant" ]; then
                local dir_entries
                dir_entries=$(ls -A "${RULES_DIR}" 2>/dev/null || true)
                if [ "${dir_entries}" = "sdd-rules.md" ]; then
                    log_dry "  Would remove empty rules directory: ${RULES_DIR}"
                    UNINSTALL_REMOVED_RULES_DIR=true
                fi
            fi
        else
            rm -f "${rules_file}"
            log_info "  Removed rule file: ${rules_file}"
            if [ "$(basename "${RULES_DIR}")" = "rules-sdd-assistant" ] && [ -z "$(ls -A "${RULES_DIR}" 2>/dev/null || true)" ]; then
                if rmdir "${RULES_DIR}" 2>/dev/null; then
                    log_info "  Removed empty rules directory: ${RULES_DIR}"
                    UNINSTALL_REMOVED_RULES_DIR=true
                fi
            fi
        fi
        ((UNINSTALL_REMOVED_RULES++)) || true
    else
        log_info "  No managed rule file found (${rules_file})."
    fi

    if [ -n "${WORKSPACE_ROOT}" ] && [ -z "${_ENV_RULES_DIR}" ]; then
        local fallback_rules_dir="${HOME}/.bob/rules-sdd-assistant"
        local fallback_rules_file="${fallback_rules_dir}/sdd-rules.md"
        if [ "${RULES_DIR%/}" != "${fallback_rules_dir%/}" ] && { [ -f "${fallback_rules_file}" ] || [ -L "${fallback_rules_file}" ]; }; then
            log_info "  Preserved global fallback rule file: ${fallback_rules_file}"
            log_info "  To remove the global fallback copy, run 'bash install.sh --uninstall' (without --workspace)."
        fi
    fi

    # 4. Remove ONLY slug == 'sdd-assistant' from custom_modes.yaml
    local custom_modes="${MODES_DIR}/custom_modes.yaml"
    if [ -f "${custom_modes}" ]; then
        if ! command -v python3 >/dev/null 2>&1; then
            log_warn "  python3 not found — skipping sdd-assistant mode removal from ${custom_modes}."
        else
            local dry_run_flag="0"
            ${FLAG_DRY_RUN} && dry_run_flag="1"
            local tmp_out="${custom_modes}.uninstall.tmp"

            _ACTIVE_VENV_DIR=$(mktemp -d)
            trap '[ -n "${_ACTIVE_VENV_DIR:-}" ] && rm -rf "${_ACTIVE_VENV_DIR}"; _ACTIVE_VENV_DIR=""; trap - RETURN' RETURN
            python3 -m venv --system-site-packages "${_ACTIVE_VENV_DIR}" >/dev/null 2>&1
            if ! "${_ACTIVE_VENV_DIR}/bin/python3" -c "import yaml" >/dev/null 2>&1; then
                "${_ACTIVE_VENV_DIR}/bin/pip" install --quiet pyyaml >/dev/null 2>&1 || true
            fi

            local uninst_py_out=""
            local uninst_py_exit=0
            uninst_py_out=$("${_ACTIVE_VENV_DIR}/bin/python3" - "${custom_modes}" "${tmp_out}" "${dry_run_flag}" <<'PYEOF'
import sys, os, shutil
from datetime import datetime

try:
    import yaml
except ImportError:
    print("no_pyyaml")
    sys.exit(0)

custom_modes_path, tmp_out, dry_run = sys.argv[1], sys.argv[2], (sys.argv[3] == "1")

class _LiteralStr(str):
    pass

def _literal_representer(dumper, data):
    if "\n" in data:
        return dumper.represent_scalar("tag:yaml.org,2002:str", data, style="|")
    return dumper.represent_scalar("tag:yaml.org,2002:str", data)

def _mark_multiline(obj):
    """Recursively wrap multi-line strings so they serialise as literal blocks."""
    if isinstance(obj, dict):
        return {k: _mark_multiline(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_mark_multiline(v) for v in obj]
    if isinstance(obj, str) and "\n" in obj:
        return _LiteralStr(obj)
    return obj

yaml.add_representer(_LiteralStr, _literal_representer)

with open(custom_modes_path, "r") as f:
    doc = yaml.safe_load(f)

if not isinstance(doc, dict) or not isinstance(doc.get("customModes"), list):
    print("absent")
    sys.exit(0)

modes_list = doc["customModes"]
filtered = [e for e in modes_list if not (isinstance(e, dict) and e.get("slug") == "sdd-assistant")]

if len(filtered) == len(modes_list):
    print("absent")
    sys.exit(0)

if dry_run:
    print("would_remove")
    sys.exit(0)

ts = datetime.now().strftime("%Y%m%d%H%M%S")
backup_path = f"{custom_modes_path}.bak.{ts}"
if os.path.exists(backup_path):
    backup_path = f"{custom_modes_path}.bak.{ts}.pre-uninstall"
shutil.copy2(custom_modes_path, backup_path)

doc["customModes"] = filtered
doc = _mark_multiline(doc)

with open(tmp_out, "w") as f:
    yaml.dump(doc, f, default_flow_style=False, allow_unicode=True, sort_keys=False)

# Validate round-trip
with open(tmp_out, "r") as f:
    reloaded = yaml.safe_load(f)

if not isinstance(reloaded, dict) or not isinstance(reloaded.get("customModes"), list):
    raise RuntimeError("Round-trip validation failed: customModes list missing")

print(f"removed:{backup_path}")
PYEOF
) || uninst_py_exit=$?

            if [ "${uninst_py_exit}" -ne 0 ]; then
                log_error "  Failed to remove sdd-assistant mode from ${custom_modes} (exit ${uninst_py_exit})."
                rm -f "${tmp_out}"
                exit "${uninst_py_exit}"
            fi

            case "${uninst_py_out}" in
                no_pyyaml)
                    log_warn "  PyYAML not available — skipping sdd-assistant mode removal from ${custom_modes}."
                    ;;
                absent)
                    log_info "  No 'sdd-assistant' mode entry found in ${custom_modes}."
                    ;;
                would_remove)
                    log_dry "  Would remove mode entry: slug 'sdd-assistant' from ${custom_modes}"
                    UNINSTALL_REMOVED_MODE=1
                    ;;
                removed:*)
                    local uninst_backup="${uninst_py_out#removed:}"
                    mv "${tmp_out}" "${custom_modes}"
                    UNINSTALL_MODE_BACKUP="${uninst_backup}"
                    UNINSTALL_REMOVED_MODE=1
                    log_info "  Backed up ${custom_modes} → ${uninst_backup}"
                    log_info "  Removed mode entry: slug 'sdd-assistant' from ${custom_modes}"
                    ;;
                *)
                    log_warn "  Unexpected output during mode uninstall: ${uninst_py_out}"
                    rm -f "${tmp_out}"
                    ;;
            esac
        fi
    else
        log_info "  No custom_modes.yaml found (${custom_modes})."
    fi
}

# ---------------------------------------------------------------------------
# --clean: remove stale/retired rules, skills, and personas; warn about orphaned skills
# ---------------------------------------------------------------------------
run_clean() {
    log_info "Running --clean: checking for stale artifacts..."

    # Stale unordered rule filenames (pre-Phase-28 names without numeric prefix)
    # and numbered rule files retired in v1.27.0 (Phase 33, consolidated into sdd-rules.md)
    local stale_rules=("critical.md" "code-style.md" "testing.md" "documentation.md")
    local retired_rules=("01-critical.md" "02-code-style.md" "03-testing.md" "04-documentation.md")
    local removed_rules=0
    local removed_retired_rules=0

    if [ -d "${RULES_DIR}" ]; then
        for fname in "${stale_rules[@]}"; do
            if [ -n "${REPO_DIR:-}" ] && [ -f "${REPO_DIR}/rules/${fname}" ]; then
                continue
            fi
            local stale_path="${RULES_DIR}/${fname}"
            if [ -f "${stale_path}" ]; then
                if ${FLAG_DRY_RUN}; then
                    log_dry "  Would remove stale rule: ${stale_path}"
                else
                    rm -f "${stale_path}"
                    log_warn "  Removed stale rule: ${stale_path}"
                fi
                ((removed_rules++)) || true
            fi
        done

        for fname in "${retired_rules[@]}"; do
            if [ -n "${REPO_DIR:-}" ] && [ -f "${REPO_DIR}/rules/${fname}" ]; then
                continue
            fi
            local retired_rule_path="${RULES_DIR}/${fname}"
            if [ -f "${retired_rule_path}" ]; then
                if ${FLAG_DRY_RUN}; then
                    log_dry "  Would remove retired rule (retired in v1.27.0): ${retired_rule_path} (replacement: sdd-rules.md)"
                else
                    rm -f "${retired_rule_path}"
                    log_warn "  Removed retired rule (retired in v1.27.0): ${retired_rule_path} (replacement: sdd-rules.md)"
                fi
                ((removed_rules++)) || true
                ((removed_retired_rules++)) || true
            fi
        done
    fi

    if [ "${removed_rules}" -eq 0 ]; then
        log_info "  No stale or retired rule files found."
    elif [ "${removed_retired_rules}" -gt 0 ]; then
        log_info "  Rule replacement: 01-critical.md/02-code-style.md/03-testing.md/04-documentation.md -> sdd-rules.md."
    fi

    # Deprecated skill directories retired in v1.26.0 (Phase 32), v1.27.0 (Phase 33), and v1.30.0 (Phase 36)
    local deprecated_skills_p32=("sdd-docs" "sdd-plan-next-phase" "sdd-populate-tasks" "sdd-validate")
    local deprecated_skills_p33=("quick-commit" "task-commit")
    local deprecated_skills_p36=("github-cli")
    local deprecated_skills=("${deprecated_skills_p32[@]}" "${deprecated_skills_p33[@]}" "${deprecated_skills_p36[@]}")
    local removed_skills=0
    local removed_skills_p32=0
    local removed_skills_p33=0
    local removed_skills_p36=0

    if [ -d "${SKILLS_DIR}" ]; then
        for skill_name in "${deprecated_skills_p32[@]}"; do
            local in_release=false
            for s in "${SKILL_DIRS[@]}"; do
                if [ "${s}" = "${skill_name}" ]; then
                    in_release=true
                    break
                fi
            done
            if ${in_release}; then
                continue
            fi
            local deprecated_path="${SKILLS_DIR}/${skill_name}"
            if [ -d "${deprecated_path}" ]; then
                if ${FLAG_DRY_RUN}; then
                    log_dry "  Would remove deprecated skill (retired in v1.26.0): ${deprecated_path}"
                else
                    rm -rf "${deprecated_path}"
                    log_warn "  Removed deprecated skill (retired in v1.26.0): ${deprecated_path}"
                fi
                ((removed_skills++)) || true
                ((removed_skills_p32++)) || true
            fi
        done

        for skill_name in "${deprecated_skills_p33[@]}"; do
            local in_release=false
            for s in "${SKILL_DIRS[@]}"; do
                if [ "${s}" = "${skill_name}" ]; then
                    in_release=true
                    break
                fi
            done
            if ${in_release}; then
                continue
            fi
            local deprecated_path="${SKILLS_DIR}/${skill_name}"
            if [ -d "${deprecated_path}" ]; then
                if ${FLAG_DRY_RUN}; then
                    log_dry "  Would remove deprecated skill (retired in v1.27.0): ${deprecated_path} (replacement: git-workflows)"
                else
                    rm -rf "${deprecated_path}"
                    log_warn "  Removed deprecated skill (retired in v1.27.0): ${deprecated_path} (replacement: git-workflows)"
                fi
                ((removed_skills++)) || true
                ((removed_skills_p33++)) || true
            fi
        done

        for skill_name in "${deprecated_skills_p36[@]}"; do
            local in_release=false
            for s in "${SKILL_DIRS[@]}"; do
                if [ "${s}" = "${skill_name}" ]; then
                    in_release=true
                    break
                fi
            done
            if ${in_release}; then
                continue
            fi
            local deprecated_path="${SKILLS_DIR}/${skill_name}"
            if [ -d "${deprecated_path}" ]; then
                if ${FLAG_DRY_RUN}; then
                    log_dry "  Would remove deprecated skill (retired in v1.30.0): ${deprecated_path} (replacement: gh-cli-workflows)"
                else
                    rm -rf "${deprecated_path}"
                    log_warn "  Removed deprecated skill (retired in v1.30.0): ${deprecated_path} (replacement: gh-cli-workflows)"
                fi
                ((removed_skills++)) || true
                ((removed_skills_p36++)) || true
            fi
        done
    fi

    if [ "${removed_skills}" -eq 0 ]; then
        log_info "  No deprecated skill directories found."
    else
        if [ "${removed_skills_p32}" -gt 0 ]; then
            log_info "  Skill replacements (v1.26.0): sdd-docs -> sdd-constitution/sdd-requirements/sdd-plan/sdd-tasks/sdd-validation/sdd-governance; sdd-plan-next-phase -> sdd-plan; sdd-populate-tasks -> sdd-tasks; sdd-validate -> sdd-status."
        fi
        if [ "${removed_skills_p33}" -gt 0 ]; then
            log_info "  Skill replacements (v1.27.0): quick-commit -> git-workflows; task-commit -> git-workflows."
        fi
        if [ "${removed_skills_p36}" -gt 0 ]; then
            log_info "  Skill replacement (v1.30.0): github-cli -> gh-cli-workflows."
        fi
    fi

    # Legacy sibling rules directory retired in v1.30.0 (rules-sdd-workflower -> rules-sdd-assistant)
    if [ "$(basename "${RULES_DIR}")" = "rules-sdd-assistant" ]; then
        local legacy_rules_dir
        legacy_rules_dir="$(dirname "${RULES_DIR}")/rules-sdd-workflower"
        if [ -d "${legacy_rules_dir}" ]; then
            if ${FLAG_DRY_RUN}; then
                log_dry "  Would remove legacy rules directory (retired in v1.30.0): ${legacy_rules_dir} (replacement: rules-sdd-assistant)"
            else
                rm -rf "${legacy_rules_dir}"
                log_warn "  Removed legacy rules directory (retired in v1.30.0): ${legacy_rules_dir} (replacement: rules-sdd-assistant)"
            fi
        else
            log_info "  No legacy rules directory found (${legacy_rules_dir})."
        fi
    fi

    # Legacy mode entry retired in v1.30.0 (slug: sdd-workflower -> slug: sdd-assistant)
    local custom_modes="${MODES_DIR}/custom_modes.yaml"
    if [ -f "${custom_modes}" ]; then
        if ! command -v python3 >/dev/null 2>&1; then
            log_warn "  python3 not found — skipping legacy mode entry cleanup in ${custom_modes}."
        else
            local dry_run_flag="0"
            ${FLAG_DRY_RUN} && dry_run_flag="1"
            local tmp_out="${custom_modes}.clean.tmp"

            _ACTIVE_VENV_DIR=$(mktemp -d)
            trap '[ -n "${_ACTIVE_VENV_DIR:-}" ] && rm -rf "${_ACTIVE_VENV_DIR}"; _ACTIVE_VENV_DIR=""; trap - RETURN' RETURN
            python3 -m venv --system-site-packages "${_ACTIVE_VENV_DIR}" >/dev/null 2>&1
            if ! "${_ACTIVE_VENV_DIR}/bin/python3" -c "import yaml" >/dev/null 2>&1; then
                "${_ACTIVE_VENV_DIR}/bin/pip" install --quiet pyyaml >/dev/null 2>&1 || true
            fi

            local clean_py_out=""
            local clean_py_exit=0
            clean_py_out=$("${_ACTIVE_VENV_DIR}/bin/python3" - "${custom_modes}" "${tmp_out}" "${dry_run_flag}" <<'PYEOF'
import sys, os, shutil
from datetime import datetime

try:
    import yaml
except ImportError:
    print("no_pyyaml")
    sys.exit(0)

custom_modes_path, tmp_out, dry_run = sys.argv[1], sys.argv[2], (sys.argv[3] == "1")

class _LiteralStr(str):
    pass

def _literal_representer(dumper, data):
    if "\n" in data:
        return dumper.represent_scalar("tag:yaml.org,2002:str", data, style="|")
    return dumper.represent_scalar("tag:yaml.org,2002:str", data)

def _mark_multiline(obj):
    """Recursively wrap multi-line strings so they serialise as literal blocks."""
    if isinstance(obj, dict):
        return {k: _mark_multiline(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [_mark_multiline(v) for v in obj]
    if isinstance(obj, str) and "\n" in obj:
        return _LiteralStr(obj)
    return obj

yaml.add_representer(_LiteralStr, _literal_representer)

with open(custom_modes_path, "r") as f:
    doc = yaml.safe_load(f)

if not isinstance(doc, dict) or not isinstance(doc.get("customModes"), list):
    print("absent")
    sys.exit(0)

modes_list = doc["customModes"]
filtered = [e for e in modes_list if not (isinstance(e, dict) and e.get("slug") == "sdd-workflower")]

if len(filtered) == len(modes_list):
    print("absent")
    sys.exit(0)

if dry_run:
    print("would_remove")
    sys.exit(0)

ts = datetime.now().strftime("%Y%m%d%H%M%S")
backup_path = f"{custom_modes_path}.bak.{ts}"
if os.path.exists(backup_path):
    backup_path = f"{custom_modes_path}.bak.{ts}.pre-clean"
shutil.copy2(custom_modes_path, backup_path)

doc["customModes"] = filtered
doc = _mark_multiline(doc)

with open(tmp_out, "w") as f:
    yaml.dump(doc, f, default_flow_style=False, allow_unicode=True, sort_keys=False)

# Validate round-trip
with open(tmp_out, "r") as f:
    reloaded = yaml.safe_load(f)

if not isinstance(reloaded, dict) or not isinstance(reloaded.get("customModes"), list):
    raise RuntimeError("Round-trip validation failed: customModes list missing")

print(f"removed:{backup_path}")
PYEOF
) || clean_py_exit=$?

            if [ "${clean_py_exit}" -ne 0 ]; then
                log_error "  Failed to clean legacy mode entry in ${custom_modes} (exit ${clean_py_exit})."
                rm -f "${tmp_out}"
                exit "${clean_py_exit}"
            fi

            case "${clean_py_out}" in
                no_pyyaml)
                    log_warn "  PyYAML not available — skipping legacy mode entry cleanup in ${custom_modes}."
                    ;;
                absent)
                    log_info "  No legacy 'sdd-workflower' mode entry found in ${custom_modes}."
                    ;;
                would_remove)
                    log_dry "  Would remove legacy mode entry (retired in v1.30.0): slug 'sdd-workflower' from ${custom_modes} (replacement: sdd-assistant)"
                    ;;
                removed:*)
                    local clean_backup="${clean_py_out#removed:}"
                    mv "${tmp_out}" "${custom_modes}"
                    log_info "  Backed up ${custom_modes} → ${clean_backup}"
                    log_warn "  Removed legacy mode entry (retired in v1.30.0): slug 'sdd-workflower' from ${custom_modes} (replacement: sdd-assistant)"
                    ;;
                *)
                    log_warn "  Unexpected output during legacy mode cleanup: ${clean_py_out}"
                    rm -f "${tmp_out}"
                    ;;
            esac
        fi
    fi

    # Deprecated agent personas retired in v1.27.0 (Phase 33) and v1.28.0 (Phase 34)
    local deprecated_agents=(
        "quick-commit-agent.md"
        "sdd-status-analyzer.md"
        "release-preflight-clean-tree.md"
        "release-preflight-tag-check.md"
        "release-preflight-test-suite.md"
    )
    local removed_agents=0
    local removed_agents_p33=0
    local removed_agents_p34=0

    if [ -d "${AGENTS_DIR}" ]; then
        for agent_name in "${deprecated_agents[@]}"; do
            if [ -n "${REPO_DIR:-}" ] && [ -f "${REPO_DIR}/agent_personas/${agent_name}" ]; then
                continue
            fi
            local deprecated_agent_path="${AGENTS_DIR}/${agent_name}"
            if [ -f "${deprecated_agent_path}" ]; then
                local retired_ver replacement
                case "${agent_name}" in
                    quick-commit-agent.md)
                        retired_ver="v1.27.0"
                        replacement="git-workflows-runner.md"
                        ((removed_agents_p33++)) || true
                        ;;
                    sdd-status-analyzer.md)
                        retired_ver="v1.28.0"
                        replacement="sdd-spec-validator.md"
                        ((removed_agents_p34++)) || true
                        ;;
                    release-preflight-clean-tree.md|release-preflight-tag-check.md|release-preflight-test-suite.md)
                        retired_ver="v1.28.0"
                        replacement="release-preflight-checker.md"
                        ((removed_agents_p34++)) || true
                        ;;
                esac
                if ${FLAG_DRY_RUN}; then
                    log_dry "  Would remove deprecated persona (retired in ${retired_ver}): ${deprecated_agent_path} (replacement: ${replacement})"
                else
                    rm -f "${deprecated_agent_path}"
                    log_warn "  Removed deprecated persona (retired in ${retired_ver}): ${deprecated_agent_path} (replacement: ${replacement})"
                fi
                ((removed_agents++)) || true
            fi
        done
    fi

    if [ "${removed_agents}" -eq 0 ]; then
        log_info "  No deprecated agent personas found."
    else
        if [ "${removed_agents_p33}" -gt 0 ]; then
            log_info "  Persona replacement (v1.27.0): quick-commit-agent.md -> git-workflows-runner.md."
        fi
        if [ "${removed_agents_p34}" -gt 0 ]; then
            log_info "  Persona replacements (v1.28.0): sdd-status-analyzer.md -> sdd-spec-validator.md; release-preflight-{clean-tree,tag-check,test-suite}.md -> release-preflight-checker.md."
        fi
    fi

    # Warn about other orphaned skill directories (installed but not in current release)
    if [ -d "${SKILLS_DIR}" ]; then
        local orphaned=0
        for installed_skill_dir in "${SKILLS_DIR}"/*/; do
            [ -d "${installed_skill_dir}" ] || continue
            local skill_name
            skill_name=$(basename "${installed_skill_dir}")
            local found=false
            for s in "${SKILL_DIRS[@]}"; do
                if [ "${s}" = "${skill_name}" ]; then
                    found=true
                    break
                fi
            done
            if ${found}; then
                continue
            fi
            local is_deprecated=false
            for d in "${deprecated_skills[@]}"; do
                if [ "${d}" = "${skill_name}" ]; then
                    is_deprecated=true
                    break
                fi
            done
            if ${is_deprecated}; then
                continue
            fi
            log_warn "  Orphaned skill (not in current release): ${skill_name} at ${installed_skill_dir}"
            ((orphaned++)) || true
        done
        if [ "${orphaned}" -eq 0 ]; then
            log_info "  No orphaned skill directories found."
        fi
    fi
}

# ---------------------------------------------------------------------------
# Print installation summary
# ---------------------------------------------------------------------------
print_summary() {
    echo ""
    if ${FLAG_DRY_RUN}; then
        log_dry "Dry run complete — no files were modified."
    else
        log_success "Installation complete!"
    fi
    echo ""
    if [ -n "${WORKSPACE_ROOT}" ]; then
        echo "  Scope:      workspace (${WORKSPACE_ROOT})"
    else
        echo "  Scope:      global (${HOME}/.bob)"
    fi
    if [ -n "${FLAG_VERSION}" ]; then
        echo "  Version:    ${FLAG_VERSION}"
    else
        echo "  Source:     local working tree"
    fi
    echo "  Skills dir: ${SKILLS_DIR}"
    echo "  Agents dir: ${AGENTS_DIR}"
    echo "  Rules dir:  ${RULES_DIR}"
    if [ -n "${WORKSPACE_ROOT}" ] && [ -z "${_ENV_RULES_DIR}" ] && [ "${RULES_DIR%/}" != "${HOME%/}/.bob/rules-sdd-assistant" ]; then
        echo "  Rules fallback: ${HOME}/.bob/rules-sdd-assistant"
    fi
    echo "  Modes dir:  ${MODES_DIR}"
    echo ""
    if [ -n "${WORKSPACE_ROOT}" ]; then
        log_info "Workspace note: trust this workspace in Bob before using project-scoped modes/skills."
        log_info "Workspace note: consider adding '.bob/custom_modes.yaml.bak.*' to .gitignore for backup hygiene."
        echo ""
    fi
    if ! ${FLAG_DRY_RUN}; then
        echo "Installed skills:"
        for skill in "${SKILL_DIRS[@]}"; do
            if [ -d "${SKILLS_DIR}/${skill}" ]; then
                printf "  ✓ %s\n" "${skill}"
            fi
        done
        echo ""
    fi
    log_info "Documentation: https://${GH_HOST}/${REPO}"
    echo ""
}

# ---------------------------------------------------------------------------
# Print uninstall summary
# ---------------------------------------------------------------------------
print_uninstall_summary() {
    local total=$((UNINSTALL_REMOVED_SKILLS + UNINSTALL_REMOVED_AGENTS + UNINSTALL_REMOVED_RULES + UNINSTALL_REMOVED_MODE))
    echo ""
    if ${FLAG_DRY_RUN}; then
        log_dry "Dry run complete — no files were modified."
    elif [ "${total}" -eq 0 ]; then
        log_success "Nothing to uninstall — sdd-assistant artifacts are not present."
    else
        log_success "Uninstall complete!"
    fi
    echo ""
    if [ -n "${WORKSPACE_ROOT}" ]; then
        echo "  Scope:      workspace (${WORKSPACE_ROOT})"
    else
        echo "  Scope:      global (${HOME}/.bob)"
    fi
    echo "  Skills dir: ${SKILLS_DIR}"
    echo "  Agents dir: ${AGENTS_DIR}"
    echo "  Rules dir:  ${RULES_DIR}"
    echo "  Modes dir:  ${MODES_DIR}"
    echo ""
    local verb="Removed"
    ${FLAG_DRY_RUN} && verb="Would remove"
    echo "  ${verb} skills: ${UNINSTALL_REMOVED_SKILLS}"
    echo "  ${verb} agents: ${UNINSTALL_REMOVED_AGENTS}"
    if ${UNINSTALL_REMOVED_RULES_DIR}; then
        echo "  ${verb} rules:  ${UNINSTALL_REMOVED_RULES} (and empty rules-sdd-assistant directory)"
    else
        echo "  ${verb} rules:  ${UNINSTALL_REMOVED_RULES}"
    fi
    if [ "${UNINSTALL_REMOVED_MODE}" -gt 0 ]; then
        echo "  ${verb} mode:   sdd-assistant"
    else
        echo "  ${verb} mode:   0 (not found)"
    fi
    if [ -n "${UNINSTALL_MODE_BACKUP}" ]; then
        echo "  Backup:     ${UNINSTALL_MODE_BACKUP}"
    fi
    echo ""
    log_info "Documentation: https://${GH_HOST}/${REPO}"
    echo ""
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
main() {
    parse_args "$@"

    if ${FLAG_HELP}; then
        print_help
        exit 0
    fi

    resolve_workspace

    if ${FLAG_UNINSTALL}; then
        echo ""
        log_info "sdd-assistant agent for Bob — uninstaller"
        ${FLAG_DRY_RUN} && log_dry "Dry-run mode active — no files will be modified."
        echo ""

        collect_uninstall_targets
        run_uninstall
        if ${FLAG_CLEAN}; then
            run_clean
            if ! ${FLAG_DRY_RUN} && [ -d "${RULES_DIR}" ] && [ "$(basename "${RULES_DIR}")" = "rules-sdd-assistant" ] && [ -z "$(ls -A "${RULES_DIR}" 2>/dev/null || true)" ]; then
                if rmdir "${RULES_DIR}" 2>/dev/null; then
                    log_info "  Removed empty rules directory: ${RULES_DIR}"
                    UNINSTALL_REMOVED_RULES_DIR=true
                fi
            fi
        fi
        print_uninstall_summary
        exit 0
    fi

    echo ""
    log_info "sdd-assistant agent for Bob — installer"
    ${FLAG_DRY_RUN} && log_dry "Dry-run mode active — no files will be modified."
    echo ""

    set_repo_dir
    discover_skills
    check_bob_installation
    install_skills
    install_agents
    install_rules
    install_mode
    ${FLAG_CLEAN} && run_clean
    print_summary
}

main "$@"
