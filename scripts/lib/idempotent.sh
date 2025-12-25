#!/bin/bash
# ACFS Idempotent Operations Library
# Safe, repeatable operations that can be run multiple times without side effects

# Source dependencies
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/logging.sh" 2>/dev/null || true
source "${SCRIPT_DIR}/state.sh" 2>/dev/null || true
source "${SCRIPT_DIR}/verify.sh" 2>/dev/null || true

# Prevent double-sourcing
[[ -n "${ACFS_IDEMPOTENT_LOADED:-}" ]] && return 0
readonly ACFS_IDEMPOTENT_LOADED=1

# Run a command only if a file doesn't exist
# Usage: run_if_missing FILE COMMAND
run_if_missing() {
    local file="$1"
    shift
    local cmd="$*"

    if [[ -e "$file" ]]; then
        log_skip "$file" "already exists"
        return 0
    fi

    log_cmd "$cmd"
    eval "$cmd"
}

# Run a command only if a command is not available
# Usage: run_if_no_command COMMAND INSTALL_COMMAND
run_if_no_command() {
    local check_cmd="$1"
    shift
    local install_cmd="$*"

    if command -v "$check_cmd" &>/dev/null; then
        log_skip "$check_cmd" "already installed"
        return 0
    fi

    log_cmd "$install_cmd"
    eval "$install_cmd"
}

# Run a command only if a checkpoint hasn't completed
# Usage: run_if_checkpoint_pending CHECKPOINT COMMAND
run_if_checkpoint_pending() {
    local checkpoint="$1"
    shift
    local cmd="$*"

    if is_checkpoint_complete "$checkpoint" 2>/dev/null; then
        log_skip "$checkpoint" "already completed"
        return 0
    fi

    log_cmd "$cmd"
    if eval "$cmd"; then
        update_checkpoint "$checkpoint" "completed"
        return 0
    else
        update_checkpoint "$checkpoint" "failed"
        return 1
    fi
}

# Install an APT package idempotently
# Usage: apt_install PACKAGE [PACKAGE...]
apt_install() {
    local packages=("$@")
    local to_install=()

    for pkg in "${packages[@]}"; do
        if dpkg -s "$pkg" &>/dev/null; then
            log_skip "$pkg" "already installed"
        else
            to_install+=("$pkg")
        fi
    done

    if [[ ${#to_install[@]} -eq 0 ]]; then
        return 0
    fi

    log_detail "Installing: ${to_install[*]}"
    sudo apt-get update -qq
    sudo apt-get install -y "${to_install[@]}"
}

# Install a global npm package idempotently
# Usage: npm_install_global PACKAGE [PACKAGE...]
npm_install_global() {
    local packages=("$@")
    local to_install=()

    for pkg in "${packages[@]}"; do
        # Handle scoped packages
        local pkg_name="${pkg%@*}"  # Remove version suffix if present
        if npm list -g "$pkg_name" &>/dev/null 2>&1; then
            log_skip "$pkg" "already installed"
        else
            to_install+=("$pkg")
        fi
    done

    if [[ ${#to_install[@]} -eq 0 ]]; then
        return 0
    fi

    log_detail "Installing npm packages: ${to_install[*]}"
    npm install -g "${to_install[@]}"
}

# Install a cargo package idempotently
# Usage: cargo_install PACKAGE [PACKAGE...]
cargo_install() {
    local packages=("$@")
    local to_install=()

    for pkg in "${packages[@]}"; do
        if cargo install --list 2>/dev/null | grep -q "^${pkg} "; then
            log_skip "$pkg" "already installed"
        else
            to_install+=("$pkg")
        fi
    done

    if [[ ${#to_install[@]} -eq 0 ]]; then
        return 0
    fi

    log_detail "Installing cargo packages: ${to_install[*]}"
    for pkg in "${to_install[@]}"; do
        cargo install "$pkg"
    done
}

# Install a pip package idempotently
# Usage: pip_install PACKAGE [PACKAGE...]
pip_install() {
    local packages=("$@")
    local to_install=()

    for pkg in "${packages[@]}"; do
        if pip show "$pkg" &>/dev/null 2>&1; then
            log_skip "$pkg" "already installed"
        else
            to_install+=("$pkg")
        fi
    done

    if [[ ${#to_install[@]} -eq 0 ]]; then
        return 0
    fi

    log_detail "Installing pip packages: ${to_install[*]}"
    pip install "${to_install[@]}"
}

# Clone a git repository idempotently
# Usage: git_clone URL DESTINATION [BRANCH]
git_clone() {
    local url="$1"
    local dest="$2"
    local branch="${3:-}"

    if [[ -d "$dest/.git" ]]; then
        log_skip "$dest" "already cloned"
        return 0
    fi

    log_detail "Cloning: $url -> $dest"
    if [[ -n "$branch" ]]; then
        git clone --depth 1 --branch "$branch" "$url" "$dest"
    else
        git clone --depth 1 "$url" "$dest"
    fi
}

# Ensure a directory exists
# Usage: ensure_directory PATH [MODE]
ensure_directory() {
    local path="$1"
    local mode="${2:-755}"

    if [[ -d "$path" ]]; then
        log_skip "$path" "directory exists"
        return 0
    fi

    log_detail "Creating directory: $path"
    mkdir -p "$path"
    chmod "$mode" "$path"
}

# Append a line to a file if not already present
# Usage: ensure_line_in_file FILE LINE
ensure_line_in_file() {
    local file="$1"
    local line="$2"

    if [[ ! -f "$file" ]]; then
        echo "$line" > "$file"
        log_detail "Created $file with line"
        return 0
    fi

    if grep -Fxq "$line" "$file"; then
        log_skip "line in $file" "already present"
        return 0
    fi

    echo "$line" >> "$file"
    log_detail "Added line to $file"
}

# Symlink a file/directory idempotently
# Usage: ensure_symlink TARGET LINK_NAME
ensure_symlink() {
    local target="$1"
    local link_name="$2"

    if [[ -L "$link_name" ]]; then
        local current_target
        current_target=$(readlink "$link_name")
        if [[ "$current_target" == "$target" ]]; then
            log_skip "$link_name" "symlink exists"
            return 0
        fi
        log_detail "Updating symlink: $link_name"
        rm "$link_name"
    elif [[ -e "$link_name" ]]; then
        log_error "$link_name exists and is not a symlink"
        return 1
    fi

    ln -s "$target" "$link_name"
    log_detail "Created symlink: $link_name -> $target"
}

# Download and install a binary from GitHub releases
# Usage: github_release_install OWNER/REPO BINARY_NAME [VERSION]
github_release_install() {
    local repo="$1"
    local binary="$2"
    local version="${3:-latest}"

    if command -v "$binary" &>/dev/null; then
        log_skip "$binary" "already installed"
        return 0
    fi

    log_detail "Installing $binary from $repo"

    local arch
    arch=$(uname -m)
    case "$arch" in
        x86_64) arch="amd64" ;;
        aarch64) arch="arm64" ;;
    esac

    local url
    if [[ "$version" == "latest" ]]; then
        url="https://api.github.com/repos/${repo}/releases/latest"
    else
        url="https://api.github.com/repos/${repo}/releases/tags/${version}"
    fi

    # This is a placeholder - actual implementation would parse GitHub API response
    log_warning "GitHub release installation requires manual configuration"
    return 1
}

# Run a tool installation with full idempotency
# Usage: install_tool NAME VERIFY_CMD INSTALL_CMD [POST_INSTALL_CMD]
install_tool() {
    local name="$1"
    local verify_cmd="$2"
    local install_cmd="$3"
    local post_install="${4:-}"

    log_installing "$name"

    # Check if already installed
    if eval "$verify_cmd" &>/dev/null; then
        log_success "$name is already installed"
        return 0
    fi

    # Install
    if ! eval "$install_cmd"; then
        log_error "$name installation failed"
        return 1
    fi

    # Run post-install if specified
    if [[ -n "$post_install" ]]; then
        log_detail "Running post-install for $name"
        eval "$post_install" || log_warning "Post-install command failed"
    fi

    # Verify installation
    if eval "$verify_cmd" &>/dev/null; then
        log_success "$name installed successfully"
        update_checkpoint "$name" "completed" 2>/dev/null || true
        return 0
    else
        log_error "$name verification failed after installation"
        return 1
    fi
}

# Retry a command with exponential backoff
# Usage: retry_with_backoff MAX_ATTEMPTS COMMAND
retry_with_backoff() {
    local max_attempts="$1"
    shift
    local cmd="$*"

    local attempt=1
    local delay=1

    while [[ $attempt -le $max_attempts ]]; do
        if eval "$cmd"; then
            return 0
        fi

        if [[ $attempt -lt $max_attempts ]]; then
            log_warning "Attempt $attempt failed, retrying in ${delay}s..."
            sleep "$delay"
            ((delay *= 2))
        fi
        ((attempt++))
    done

    log_error "Command failed after $max_attempts attempts"
    return 1
}
