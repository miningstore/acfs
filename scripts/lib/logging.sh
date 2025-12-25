#!/bin/bash
# ACFS Logging Library
# Standardized logging functions with colored output following AGENTS.md conventions
# All progress output goes to stderr to keep stdout clean for piping

# Source colors if not already loaded
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/colors.sh" 2>/dev/null || {
    # Fallback color definitions if colors.sh not found
    readonly ACFS_RED='\033[31m'
    readonly ACFS_GREEN='\033[32m'
    readonly ACFS_YELLOW='\033[33m'
    readonly ACFS_BLUE='\033[34m'
    readonly ACFS_GRAY='\033[90m'
    readonly ACFS_NC='\033[0m'
}

# Prevent double-sourcing
[[ -n "${ACFS_LOGGING_LOADED:-}" ]] && return 0
readonly ACFS_LOGGING_LOADED=1

# Global quiet mode flag (suppress info/detail, preserve errors)
ACFS_QUIET="${ACFS_QUIET:-0}"

# Log a step header with step number
# Usage: log_step 1 8 "Checking Ubuntu version"
log_step() {
    local current="$1"
    local total="$2"
    local message="$3"
    [[ "$ACFS_QUIET" == "1" ]] && return 0
    echo -e "${ACFS_BLUE}[${current}/${total}] ${message}${ACFS_NC}" >&2
}

# Log an info message (blue)
# Usage: log_info "Installing zsh"
log_info() {
    local message="$1"
    [[ "$ACFS_QUIET" == "1" ]] && return 0
    echo -e "${ACFS_BLUE}[Info] ${message}${ACFS_NC}" >&2
}

# Log an installing message
# Usage: log_installing "zsh"
log_installing() {
    local tool="$1"
    [[ "$ACFS_QUIET" == "1" ]] && return 0
    echo -e "${ACFS_BLUE}[Installing] ${tool}${ACFS_NC}" >&2
}

# Log a detail/description message (gray)
# Usage: log_detail "Z shell with advanced features"
log_detail() {
    local message="$1"
    [[ "$ACFS_QUIET" == "1" ]] && return 0
    echo -e "${ACFS_GRAY}${message}${ACFS_NC}" >&2
}

# Log a success message (green with checkmark)
# Usage: log_success "zsh installed successfully"
log_success() {
    local message="$1"
    [[ "$ACFS_QUIET" == "1" ]] && return 0
    echo -e "${ACFS_GREEN}✓ ${message}${ACFS_NC}" >&2
}

# Log a warning message (yellow)
# Usage: log_warning "Configuration file not found, using defaults"
log_warning() {
    local message="$1"
    echo -e "${ACFS_YELLOW}⚠️  ${message}${ACFS_NC}" >&2
}

# Log an error message (red with X) - always shown even in quiet mode
# Usage: log_error "Installation failed"
log_error() {
    local message="$1"
    echo -e "${ACFS_RED}✖ ${message}${ACFS_NC}" >&2
}

# Log an error and exit with code
# Usage: die "Critical failure" 1
die() {
    local message="$1"
    local code="${2:-1}"
    log_error "$message"
    exit "$code"
}

# Log a skipped action (gray with skip indicator)
# Usage: log_skip "zsh" "already installed"
log_skip() {
    local item="$1"
    local reason="${2:-already exists}"
    [[ "$ACFS_QUIET" == "1" ]] && return 0
    echo -e "${ACFS_GRAY}⊘ ${item} (${reason})${ACFS_NC}" >&2
}

# Log a command being run (debug-level, only when verbose)
# Usage: log_cmd "apt-get update"
log_cmd() {
    local command="$1"
    [[ "${ACFS_VERBOSE:-0}" != "1" ]] && return 0
    echo -e "${ACFS_GRAY}$ ${command}${ACFS_NC}" >&2
}

# Print a section divider
# Usage: log_divider
log_divider() {
    [[ "$ACFS_QUIET" == "1" ]] && return 0
    echo -e "${ACFS_GRAY}────────────────────────────────────────${ACFS_NC}" >&2
}

# Print the ACFS banner
# Usage: log_banner
log_banner() {
    [[ "$ACFS_QUIET" == "1" ]] && return 0
    cat >&2 << 'EOF'

     _    ____ _____ ____
    / \  / ___|  ___/ ___|
   / _ \| |   | |_  \___ \
  / ___ \ |___|  _|  ___) |
 /_/   \_\____|_|   |____/

  Agentic Coding Flywheel Setup

EOF
}
