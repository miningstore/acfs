#!/bin/bash
# ACFS Color Definitions
# Standardized ANSI color codes for consistent console output

# Prevent double-sourcing
[[ -n "${ACFS_COLORS_LOADED:-}" ]] && return 0
readonly ACFS_COLORS_LOADED=1

# Primary colors for status messages
readonly ACFS_RED='\033[31m'
readonly ACFS_GREEN='\033[32m'
readonly ACFS_YELLOW='\033[33m'
readonly ACFS_BLUE='\033[34m'
readonly ACFS_GRAY='\033[90m'
readonly ACFS_NC='\033[0m' # No Color / Reset

# Semantic aliases for clearer intent
readonly ACFS_COLOR_ERROR="$ACFS_RED"
readonly ACFS_COLOR_SUCCESS="$ACFS_GREEN"
readonly ACFS_COLOR_WARNING="$ACFS_YELLOW"
readonly ACFS_COLOR_INFO="$ACFS_BLUE"
readonly ACFS_COLOR_DETAIL="$ACFS_GRAY"
readonly ACFS_COLOR_RESET="$ACFS_NC"
