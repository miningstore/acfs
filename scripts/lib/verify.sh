#!/bin/bash
# ACFS Verification Library
# Checksum validation and installation verification

# Source dependencies
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/logging.sh" 2>/dev/null || true

# Prevent double-sourcing
[[ -n "${ACFS_VERIFY_LOADED:-}" ]] && return 0
readonly ACFS_VERIFY_LOADED=1

# Checksums file location
readonly ACFS_CHECKSUMS_FILE="${ACFS_CHECKSUMS_FILE:-$HOME/.acfs/checksums.yaml}"

# Calculate SHA256 checksum of a file
# Usage: sha256_file /path/to/file
sha256_file() {
    local file="$1"
    if [[ ! -f "$file" ]]; then
        log_error "File not found: $file"
        return 1
    fi
    sha256sum "$file" 2>/dev/null | cut -d' ' -f1
}

# Calculate SHA256 checksum of content from stdin
# Usage: echo "content" | sha256_stdin
sha256_stdin() {
    sha256sum - 2>/dev/null | cut -d' ' -f1
}

# Download and verify a file with checksum
# Usage: download_verified URL OUTPUT_FILE EXPECTED_SHA256
# Returns: 0 if download and verification succeed, 1 otherwise
download_verified() {
    local url="$1"
    local output="$2"
    local expected_sha256="${3:-}"

    log_detail "Downloading: $url"

    # Enforce HTTPS
    if [[ ! "$url" =~ ^https:// ]]; then
        log_error "HTTPS required for downloads (got: $url)"
        return 1
    fi

    # Download to temp file
    local temp_file
    temp_file="$(mktemp)"
    if ! curl -fsSL "$url" -o "$temp_file"; then
        log_error "Download failed: $url"
        rm -f "$temp_file"
        return 1
    fi

    # Verify checksum if provided
    if [[ -n "$expected_sha256" ]]; then
        local actual_sha256
        actual_sha256=$(sha256_file "$temp_file")
        if [[ "$actual_sha256" != "$expected_sha256" ]]; then
            log_error "Checksum mismatch for $url"
            log_detail "Expected: $expected_sha256"
            log_detail "Got: $actual_sha256"
            rm -f "$temp_file"
            return 1
        fi
        log_success "Checksum verified"
    fi

    # Move to final location
    mv "$temp_file" "$output"
    log_success "Downloaded: $output"
    return 0
}

# Download and execute a verified script
# Usage: run_verified_script URL [EXPECTED_SHA256]
run_verified_script() {
    local url="$1"
    local expected_sha256="${2:-}"

    # Enforce HTTPS
    if [[ ! "$url" =~ ^https:// ]]; then
        log_error "HTTPS required for script execution (got: $url)"
        return 1
    fi

    log_detail "Fetching script: $url"

    local temp_script
    temp_script="$(mktemp)"

    if ! curl -fsSL "$url" -o "$temp_script"; then
        log_error "Failed to download script: $url"
        rm -f "$temp_script"
        return 1
    fi

    # Verify checksum if provided
    if [[ -n "$expected_sha256" ]]; then
        local actual_sha256
        actual_sha256=$(sha256_file "$temp_script")
        if [[ "$actual_sha256" != "$expected_sha256" ]]; then
            log_error "Script checksum mismatch"
            log_detail "Expected: $expected_sha256"
            log_detail "Got: $actual_sha256"
            rm -f "$temp_script"
            return 1
        fi
        log_success "Script checksum verified"
    else
        log_warning "Running script without checksum verification"
    fi

    # Execute script
    chmod +x "$temp_script"
    bash "$temp_script"
    local exit_code=$?
    rm -f "$temp_script"

    return $exit_code
}

# Verify command is available
# Usage: verify_command "git"
# Returns: 0 if command exists, 1 otherwise
verify_command() {
    local cmd="$1"
    command -v "$cmd" &>/dev/null
}

# Verify command output contains expected string
# Usage: verify_command_output "git --version" "git version"
# Returns: 0 if output matches, 1 otherwise
verify_command_output() {
    local cmd="$1"
    local expected="$2"

    local output
    output=$(eval "$cmd" 2>&1)

    [[ "$output" == *"$expected"* ]]
}

# Verify file exists and is readable
# Usage: verify_file "/path/to/file"
verify_file() {
    local path="$1"
    [[ -f "$path" && -r "$path" ]]
}

# Verify directory exists
# Usage: verify_directory "/path/to/dir"
verify_directory() {
    local path="$1"
    [[ -d "$path" ]]
}

# Verify a tool installation by running its verify command
# Usage: verify_tool_install "zsh" "zsh --version"
# Returns: 0 if verification passes, 1 otherwise
verify_tool_install() {
    local tool="$1"
    local verify_cmd="$2"

    log_detail "Verifying $tool installation..."

    if eval "$verify_cmd" &>/dev/null; then
        log_success "$tool verified"
        return 0
    else
        log_error "$tool verification failed"
        return 1
    fi
}

# Load checksum from checksums file
# Usage: get_checksum "oh-my-zsh"
get_checksum() {
    local tool="$1"

    if [[ ! -f "$ACFS_CHECKSUMS_FILE" ]]; then
        echo ""
        return
    fi

    # Parse YAML-style checksums file
    grep -E "^${tool}:" "$ACFS_CHECKSUMS_FILE" 2>/dev/null | \
        sed 's/.*:\s*//' | tr -d ' '
}

# Store checksum in checksums file
# Usage: store_checksum "oh-my-zsh" "abc123..."
store_checksum() {
    local tool="$1"
    local checksum="$2"

    mkdir -p "$(dirname "$ACFS_CHECKSUMS_FILE")"

    # Remove existing entry if present
    if [[ -f "$ACFS_CHECKSUMS_FILE" ]]; then
        grep -v "^${tool}:" "$ACFS_CHECKSUMS_FILE" > "${ACFS_CHECKSUMS_FILE}.tmp" || true
        mv "${ACFS_CHECKSUMS_FILE}.tmp" "$ACFS_CHECKSUMS_FILE"
    fi

    # Add new entry
    echo "${tool}: ${checksum}" >> "$ACFS_CHECKSUMS_FILE"
    log_detail "Stored checksum for $tool"
}

# Verify GPG signature (for APT repositories)
# Usage: verify_gpg_key KEY_URL KEY_FILE
verify_gpg_key() {
    local key_url="$1"
    local key_file="$2"

    if [[ ! "$key_url" =~ ^https:// ]]; then
        log_error "HTTPS required for GPG keys"
        return 1
    fi

    local temp_key
    temp_key="$(mktemp)"

    if ! curl -fsSL "$key_url" -o "$temp_key"; then
        log_error "Failed to download GPG key"
        rm -f "$temp_key"
        return 1
    fi

    # Convert to dearmored format if needed
    if file "$temp_key" | grep -q "PGP public key"; then
        gpg --dearmor < "$temp_key" > "$key_file" 2>/dev/null
    else
        mv "$temp_key" "$key_file"
    fi

    log_success "GPG key installed: $key_file"
    return 0
}

# Verify an installation meets minimum version
# Usage: verify_min_version "node --version" "v18.0.0"
verify_min_version() {
    local version_cmd="$1"
    local min_version="$2"

    local installed
    installed=$(eval "$version_cmd" 2>/dev/null | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1)

    if [[ -z "$installed" ]]; then
        log_error "Could not determine installed version"
        return 1
    fi

    # Simple version comparison (works for X.Y.Z format)
    local installed_parts min_parts
    IFS='.' read -ra installed_parts <<< "$installed"
    IFS='.' read -ra min_parts <<< "${min_version#v}"

    for i in 0 1 2; do
        local inst="${installed_parts[$i]:-0}"
        local min="${min_parts[$i]:-0}"
        if [[ "$inst" -lt "$min" ]]; then
            log_error "Version $installed is below minimum $min_version"
            return 1
        elif [[ "$inst" -gt "$min" ]]; then
            return 0
        fi
    done

    return 0  # Equal versions
}
