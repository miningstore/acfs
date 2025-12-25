#!/bin/bash
# ACFS State Management Library
# Checkpoint-based state tracking for idempotent installations
# State is stored in ~/.acfs/state.json

# Source dependencies
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/logging.sh" 2>/dev/null || true

# Prevent double-sourcing
[[ -n "${ACFS_STATE_LOADED:-}" ]] && return 0
readonly ACFS_STATE_LOADED=1

# Configuration
readonly ACFS_STATE_DIR="${ACFS_STATE_DIR:-$HOME/.acfs}"
readonly ACFS_STATE_FILE="${ACFS_STATE_FILE:-$ACFS_STATE_DIR/state.json}"

# Ensure state directory exists
# Usage: ensure_state_dir
ensure_state_dir() {
    if [[ ! -d "$ACFS_STATE_DIR" ]]; then
        mkdir -p "$ACFS_STATE_DIR"
        log_detail "Created state directory: $ACFS_STATE_DIR"
    fi
}

# Initialize a fresh state file
# Usage: init_state
init_state() {
    ensure_state_dir
    if [[ ! -f "$ACFS_STATE_FILE" ]]; then
        cat > "$ACFS_STATE_FILE" << 'EOF'
{
  "version": "1.0.0",
  "started_at": null,
  "completed_at": null,
  "checkpoints": {}
}
EOF
        log_detail "Initialized state file: $ACFS_STATE_FILE"
    fi
}

# Update a checkpoint status
# Usage: update_checkpoint "ubuntu_upgrade" "completed"
update_checkpoint() {
    local checkpoint="$1"
    local status="$2"
    local timestamp
    timestamp="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

    ensure_state_dir

    # Create state file if it doesn't exist
    if [[ ! -f "$ACFS_STATE_FILE" ]]; then
        init_state
    fi

    # Use a temp file for atomic update
    local temp_file
    temp_file="$(mktemp)"

    # Simple append approach (accumulates checkpoint entries)
    # The installer can parse the latest entry for each checkpoint
    if command -v jq &>/dev/null; then
        jq --arg cp "$checkpoint" --arg st "$status" --arg ts "$timestamp" \
            '.checkpoints[$cp] = {"status": $st, "timestamp": $ts}' \
            "$ACFS_STATE_FILE" > "$temp_file" && mv "$temp_file" "$ACFS_STATE_FILE"
    else
        # Fallback without jq: append to a JSONL log
        echo "{\"checkpoint\": \"$checkpoint\", \"status\": \"$status\", \"timestamp\": \"$timestamp\"}" >> "${ACFS_STATE_FILE}.log"
    fi

    log_detail "Checkpoint '$checkpoint' marked as '$status'"
}

# Check if a checkpoint has completed
# Usage: is_checkpoint_complete "ubuntu_upgrade"
# Returns: 0 if complete, 1 otherwise
is_checkpoint_complete() {
    local checkpoint="$1"

    [[ ! -f "$ACFS_STATE_FILE" ]] && return 1

    if command -v jq &>/dev/null; then
        local status
        status=$(jq -r --arg cp "$checkpoint" '.checkpoints[$cp].status // "pending"' "$ACFS_STATE_FILE" 2>/dev/null)
        [[ "$status" == "completed" ]] && return 0
    else
        # Fallback: check the log file for latest status
        if [[ -f "${ACFS_STATE_FILE}.log" ]]; then
            grep -E "\"checkpoint\":\\s*\"$checkpoint\"" "${ACFS_STATE_FILE}.log" | \
                tail -1 | grep -q '"status":\s*"completed"' && return 0
        fi
    fi

    return 1
}

# Get the status of a checkpoint
# Usage: get_checkpoint_status "ubuntu_upgrade"
get_checkpoint_status() {
    local checkpoint="$1"

    [[ ! -f "$ACFS_STATE_FILE" ]] && echo "unknown" && return

    if command -v jq &>/dev/null; then
        jq -r --arg cp "$checkpoint" '.checkpoints[$cp].status // "pending"' "$ACFS_STATE_FILE" 2>/dev/null
    else
        echo "unknown"
    fi
}

# Mark installation as started
# Usage: mark_started
mark_started() {
    ensure_state_dir
    init_state

    local timestamp
    timestamp="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

    if command -v jq &>/dev/null; then
        local temp_file
        temp_file="$(mktemp)"
        jq --arg ts "$timestamp" '.started_at = $ts' "$ACFS_STATE_FILE" > "$temp_file" && \
            mv "$temp_file" "$ACFS_STATE_FILE"
    fi

    log_detail "Installation started at $timestamp"
}

# Mark installation as completed
# Usage: mark_completed
mark_completed() {
    local timestamp
    timestamp="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

    if command -v jq &>/dev/null && [[ -f "$ACFS_STATE_FILE" ]]; then
        local temp_file
        temp_file="$(mktemp)"
        jq --arg ts "$timestamp" '.completed_at = $ts' "$ACFS_STATE_FILE" > "$temp_file" && \
            mv "$temp_file" "$ACFS_STATE_FILE"
    fi

    log_success "Installation completed at $timestamp"
}

# Check if installation is complete
# Usage: is_installation_complete
# Returns: 0 if complete, 1 otherwise
is_installation_complete() {
    [[ ! -f "$ACFS_STATE_FILE" ]] && return 1

    if command -v jq &>/dev/null; then
        local completed_at
        completed_at=$(jq -r '.completed_at // "null"' "$ACFS_STATE_FILE" 2>/dev/null)
        [[ "$completed_at" != "null" ]] && return 0
    fi

    return 1
}

# Get all checkpoints and their statuses
# Usage: list_checkpoints
list_checkpoints() {
    [[ ! -f "$ACFS_STATE_FILE" ]] && return

    if command -v jq &>/dev/null; then
        jq -r '.checkpoints | to_entries[] | "\(.key): \(.value.status)"' "$ACFS_STATE_FILE" 2>/dev/null
    fi
}

# Reset a specific checkpoint (for retrying failed steps)
# Usage: reset_checkpoint "ubuntu_upgrade"
reset_checkpoint() {
    local checkpoint="$1"
    update_checkpoint "$checkpoint" "pending"
    log_warning "Checkpoint '$checkpoint' reset to pending"
}

# Reset all state (use with caution)
# Usage: reset_all_state
reset_all_state() {
    if [[ -f "$ACFS_STATE_FILE" ]]; then
        rm -f "$ACFS_STATE_FILE"
        rm -f "${ACFS_STATE_FILE}.log"
        log_warning "All state has been reset"
    fi
    init_state
}
