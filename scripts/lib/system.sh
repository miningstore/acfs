#!/bin/bash
# ACFS System Detection Library
# Ubuntu version detection and upgrade support

# Source dependencies
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/logging.sh" 2>/dev/null || true

# Prevent double-sourcing
[[ -n "${ACFS_SYSTEM_LOADED:-}" ]] && return 0
readonly ACFS_SYSTEM_LOADED=1

# Target configuration
readonly ACFS_MIN_UBUNTU_VERSION="${ACFS_MIN_UBUNTU_VERSION:-22.04}"
readonly ACFS_TARGET_UBUNTU_VERSION="${ACFS_TARGET_UBUNTU_VERSION:-25.10}"

# Check if running on Ubuntu
# Usage: is_ubuntu
# Returns: 0 if Ubuntu, 1 otherwise
is_ubuntu() {
    if [[ -f /etc/os-release ]]; then
        grep -qi "ubuntu" /etc/os-release && return 0
    fi
    if command -v lsb_release &>/dev/null; then
        lsb_release -is 2>/dev/null | grep -qi "ubuntu" && return 0
    fi
    return 1
}

# Get current Ubuntu version
# Usage: get_ubuntu_version
# Output: Version string like "22.04"
get_ubuntu_version() {
    if command -v lsb_release &>/dev/null; then
        lsb_release -rs 2>/dev/null
    elif [[ -f /etc/os-release ]]; then
        grep VERSION_ID /etc/os-release | cut -d'"' -f2
    else
        echo "unknown"
    fi
}

# Get Ubuntu codename
# Usage: get_ubuntu_codename
# Output: Codename like "jammy" or "oracular"
get_ubuntu_codename() {
    if command -v lsb_release &>/dev/null; then
        lsb_release -cs 2>/dev/null
    elif [[ -f /etc/os-release ]]; then
        grep VERSION_CODENAME /etc/os-release | cut -d'=' -f2
    else
        echo "unknown"
    fi
}

# Compare version numbers
# Usage: version_compare "22.04" "25.10"
# Returns: -1 if first < second, 0 if equal, 1 if first > second
version_compare() {
    local v1="$1"
    local v2="$2"

    # Split versions
    local v1_major v1_minor v2_major v2_minor
    v1_major="${v1%%.*}"
    v1_minor="${v1#*.}"
    v2_major="${v2%%.*}"
    v2_minor="${v2#*.}"

    # Compare major version
    if [[ "$v1_major" -lt "$v2_major" ]]; then
        echo "-1"
        return
    elif [[ "$v1_major" -gt "$v2_major" ]]; then
        echo "1"
        return
    fi

    # Compare minor version
    if [[ "$v1_minor" -lt "$v2_minor" ]]; then
        echo "-1"
    elif [[ "$v1_minor" -gt "$v2_minor" ]]; then
        echo "1"
    else
        echo "0"
    fi
}

# Check if Ubuntu version meets minimum requirement
# Usage: check_ubuntu_minimum
# Returns: 0 if meets minimum, 1 otherwise
check_ubuntu_minimum() {
    local current
    current="$(get_ubuntu_version)"

    if [[ "$current" == "unknown" ]]; then
        log_error "Could not determine Ubuntu version"
        return 1
    fi

    local result
    result=$(version_compare "$current" "$ACFS_MIN_UBUNTU_VERSION")

    if [[ "$result" == "-1" ]]; then
        log_error "Ubuntu $current is below minimum version $ACFS_MIN_UBUNTU_VERSION"
        return 1
    fi

    log_success "Ubuntu $current meets minimum requirement ($ACFS_MIN_UBUNTU_VERSION)"
    return 0
}

# Check if Ubuntu needs upgrade to target version
# Usage: needs_ubuntu_upgrade
# Returns: 0 if upgrade needed, 1 if already at target or higher
needs_ubuntu_upgrade() {
    local current
    current="$(get_ubuntu_version)"

    local result
    result=$(version_compare "$current" "$ACFS_TARGET_UBUNTU_VERSION")

    [[ "$result" == "-1" ]] && return 0
    return 1
}

# Get the next Ubuntu release version
# Usage: get_next_release "24.04"
# Output: "24.10"
get_next_release() {
    local current="$1"
    local major="${current%%.*}"
    local minor="${current#*.}"

    if [[ "$minor" == "04" ]]; then
        echo "${major}.10"
    else
        echo "$((major + 1)).04"
    fi
}

# Check if running as root
# Usage: is_root
# Returns: 0 if root, 1 otherwise
is_root() {
    [[ "$(id -u)" -eq 0 ]]
}

# Check if sudo is available and functional
# Usage: has_sudo
# Returns: 0 if sudo available, 1 otherwise
has_sudo() {
    command -v sudo &>/dev/null && sudo -n true 2>/dev/null
}

# Get system architecture
# Usage: get_arch
# Output: "amd64", "arm64", etc.
get_arch() {
    local arch
    arch="$(uname -m)"
    case "$arch" in
        x86_64) echo "amd64" ;;
        aarch64) echo "arm64" ;;
        armv7l) echo "armhf" ;;
        *) echo "$arch" ;;
    esac
}

# Check available disk space (in GB)
# Usage: get_available_disk_gb [path]
get_available_disk_gb() {
    local path="${1:-/}"
    df -BG "$path" 2>/dev/null | tail -1 | awk '{print $4}' | tr -d 'G'
}

# Check if there's enough disk space
# Usage: has_enough_disk 10  # Check for 10GB
# Returns: 0 if enough space, 1 otherwise
has_enough_disk() {
    local required_gb="${1:-5}"
    local available
    available=$(get_available_disk_gb "/")

    [[ "$available" -ge "$required_gb" ]]
}

# Print system information summary
# Usage: print_system_info
print_system_info() {
    log_divider
    log_detail "System Information:"
    log_detail "  OS: $(is_ubuntu && echo 'Ubuntu' || echo 'Unknown')"
    log_detail "  Version: $(get_ubuntu_version)"
    log_detail "  Codename: $(get_ubuntu_codename)"
    log_detail "  Architecture: $(get_arch)"
    log_detail "  Available disk: $(get_available_disk_gb)GB"
    log_detail "  User: $(whoami)"
    log_detail "  Running as root: $(is_root && echo 'yes' || echo 'no')"
    log_divider
}

# Validate system requirements
# Usage: validate_system_requirements
# Returns: 0 if all requirements met, 1 otherwise
validate_system_requirements() {
    local errors=0

    log_info "Validating system requirements..."

    if ! is_ubuntu; then
        log_error "ACFS requires Ubuntu Linux"
        ((errors++))
    fi

    if ! check_ubuntu_minimum; then
        ((errors++))
    fi

    if ! has_enough_disk 5; then
        log_error "Insufficient disk space (need at least 5GB)"
        ((errors++))
    fi

    if ! is_root && ! has_sudo; then
        log_error "Sudo access required for installation"
        ((errors++))
    fi

    if [[ "$errors" -gt 0 ]]; then
        log_error "System validation failed with $errors error(s)"
        return 1
    fi

    log_success "All system requirements met"
    return 0
}
