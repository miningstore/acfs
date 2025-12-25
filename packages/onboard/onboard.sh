#!/usr/bin/env bash
set -euo pipefail

ONBOARD_DIR="$HOME/.acfs/onboard"
STATE_FILE="$ONBOARD_DIR/state.json"
LESSON_COUNT=9

usage() {
  cat <<'EOF'
ACFS Onboarding TUI

Usage:
  onboard.sh                Resume from last checkpoint (default)
  onboard.sh --start        Start from lesson 1
  onboard.sh --resume       Resume from last checkpoint
  onboard.sh --lesson N     Run a specific lesson number (1-9)
  onboard.sh --list         List all lessons
  onboard.sh --reset        Clear progress checkpoint
  onboard.sh --help         Show this help
EOF
}

ensure_state_dir() {
  mkdir -p "$ONBOARD_DIR"
}

write_state() {
  local step="$1"
  local completed="${2:-false}"
  ensure_state_dir
  printf '{ "step": %s, "completed": %s }\n' "$step" "$completed" > "$STATE_FILE"
}

read_state_step() {
  if [[ -f "$STATE_FILE" ]]; then
    sed -n 's/.*"step":[[:space:]]*\([0-9][0-9]*\).*/\1/p' "$STATE_FILE" | head -n1
  else
    echo "1"
  fi
}

divider() {
  printf '\n%s\n\n' "------------------------------------------------------------"
}

prompt_continue() {
  local prompt="${1:-Press Enter to continue}"
  read -r -p "$prompt" _
}

lesson_title() {
  case "$1" in
    1) echo "Welcome to the terminal" ;;
    2) echo "Files and directories" ;;
    3) echo "Reading and editing text" ;;
    4) echo "Pipes, redirects, and search" ;;
    5) echo "Permissions and environment" ;;
    6) echo "Packages and runtimes" ;;
    7) echo "Git fundamentals" ;;
    8) echo "Beads + Agent Mail workflow" ;;
    9) echo "Multi-agent operating habits" ;;
    *) echo "Unknown lesson" ;;
  esac
}

lesson_body() {
  case "$1" in
    1)
      cat <<'EOF'
You are in a shell. The goal is to move with confidence and inspect your
environment before you change it.

Core commands:
  pwd           # print working directory
  ls            # list files
  whoami        # current user
  uname -a      # kernel info

Practice:
  1) Run: pwd
  2) Run: ls -la
  3) Run: whoami

Goal: get comfortable reading the output and spotting what looks unfamiliar.
EOF
      ;;
    2)
      cat <<'EOF'
Now we manipulate files and directories safely.

Core commands:
  mkdir project
  cd project
  touch notes.txt
  ls -la
  cat notes.txt

Practice:
  1) Create a folder called "sandbox".
  2) Enter it and create "hello.txt".
  3) Print the file with cat.

Reminder: avoid destructive commands until you are confident.
EOF
      ;;
    3)
      cat <<'EOF'
Reading and editing text is your daily routine. Start with safe tools.

Core commands:
  cat file.txt
  less file.txt
  nano file.txt
  rg "search" file.txt

Practice:
  1) Open a file with less and quit with q.
  2) Use rg to find a word in a file.
  3) Edit a file with nano (or your editor of choice).
EOF
      ;;
    4)
      cat <<'EOF'
Pipes and redirects let you chain commands and save output.

Core patterns:
  command | rg "pattern"
  command > output.txt
  command >> output.txt
  command 2> errors.txt

Practice:
  1) Run: ls -la | rg "txt"
  2) Save: echo "hello" > notes.txt
  3) Append: echo "world" >> notes.txt
EOF
      ;;
    5)
      cat <<'EOF'
Permissions and environment variables affect everything you run.

Core commands:
  ls -l
  chmod +x script.sh
  env
  export NAME=value

Practice:
  1) Inspect permissions with ls -l.
  2) Create a script and make it executable.
  3) Set an env var and echo it.
EOF
      ;;
    6)
      cat <<'EOF'
ACFS relies on packages and language runtimes to be consistent.

Core commands:
  sudo apt-get update
  sudo apt-get install -y <pkg>
  bun --version
  uv --version

Practice:
  1) Check versions: bun --version, uv --version
  2) List installed packages: dpkg -l | rg "zsh"
EOF
      ;;
    7)
      cat <<'EOF'
Git lets you track changes and collaborate safely.

Core commands:
  git status
  git diff
  git add <file>
  git commit -m "message"

Practice:
  1) Run git status in a repo.
  2) Make a small edit and view git diff.
  3) Stage a file and create a commit (if appropriate).
EOF
      ;;
    8)
      cat <<'EOF'
Beads track work. Agent Mail coordinates across agents.

Core commands:
  bd ready --json
  bd update <id> --status in_progress
  bd close <id> --reason "Completed"

Agent Mail flow:
  ensure_project -> register_agent -> file_reservation_paths -> send_message

Practice:
  1) Run bd ready --json.
  2) Pick an issue and mark it in_progress.
  3) Send an update message to another agent.
EOF
      ;;
    9)
      cat <<'EOF'
Multi-agent work stays smooth when you communicate and reserve files.

Checklist:
  - Reserve files before editing.
  - Post short progress updates in Agent Mail.
  - Keep beads status current.
  - Use bv --robot-next when stuck.
  - Run tests and push before ending a session.

Practice:
  1) Call file_reservation_paths for the files you plan to touch.
  2) Post a status update.
  3) Release reservations when done.
EOF
      ;;
  esac
}

list_lessons() {
  local i
  for i in $(seq 1 "$LESSON_COUNT"); do
    printf "%s) %s\n" "$i" "$(lesson_title "$i")"
  done
}

run_lesson() {
  local step="$1"
  divider
  printf "Lesson %s/%s: %s\n" "$step" "$LESSON_COUNT" "$(lesson_title "$step")"
  divider
  lesson_body "$step"
  divider
  prompt_continue
}

run_lessons_from() {
  local start="$1"
  local i
  for i in $(seq "$start" "$LESSON_COUNT"); do
    run_lesson "$i"
    write_state "$((i + 1))" false
  done
  write_state "$((LESSON_COUNT + 1))" true
  echo "Onboarding complete. You can rerun with --lesson N to review."
}

main() {
  local mode="${1:-}"
  local arg="${2:-}"

  case "$mode" in
    --help|-h)
      usage
      ;;
    --list)
      list_lessons
      ;;
    --reset)
      write_state 1 false
      echo "Progress reset. Run with --start to begin."
      ;;
    --start)
      write_state 1 false
      run_lessons_from 1
      ;;
    --resume|"")
      local step
      step="$(read_state_step)"
      if [[ "$step" -gt "$LESSON_COUNT" ]]; then
        echo "Onboarding already completed. Use --lesson N to review."
        exit 0
      fi
      run_lessons_from "$step"
      ;;
    --lesson)
      if [[ -z "$arg" ]]; then
        echo "Missing lesson number."
        exit 1
      fi
      if [[ "$arg" -lt 1 || "$arg" -gt "$LESSON_COUNT" ]]; then
        echo "Lesson number must be between 1 and $LESSON_COUNT."
        exit 1
      fi
      run_lesson "$arg"
      ;;
    *)
      echo "Unknown option: $mode"
      usage
      exit 1
      ;;
  esac
}

main "$@"
