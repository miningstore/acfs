#!/bin/bash
# ACFS Library Index
# Source this file to load all ACFS library functions
#
# Usage: source /path/to/scripts/lib/acfs.sh
#
# This loads:
#   - colors.sh    - ANSI color definitions
#   - logging.sh   - Colored logging functions
#   - state.sh     - Checkpoint-based state management
#   - system.sh    - Ubuntu version detection
#   - verify.sh    - Checksum validation and verification
#   - idempotent.sh - Safe, repeatable operations

# Prevent double-sourcing
[[ -n "${ACFS_LOADED:-}" ]] && return 0
readonly ACFS_LOADED=1

# Get script directory
ACFS_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source all library files in order (dependencies first)
source "${ACFS_LIB_DIR}/colors.sh"
source "${ACFS_LIB_DIR}/logging.sh"
source "${ACFS_LIB_DIR}/state.sh"
source "${ACFS_LIB_DIR}/system.sh"
source "${ACFS_LIB_DIR}/verify.sh"
source "${ACFS_LIB_DIR}/idempotent.sh"

# Export ACFS_LIB_DIR for use by other scripts
export ACFS_LIB_DIR
