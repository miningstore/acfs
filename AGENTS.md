# AGENTS.md: Agentic Coding Flywheel Setup Documentation

## Core Rules & Safety

**Rule 1 - Absolute:** "You may NOT delete any file or directory unless I explicitly give the exact command in this session." Deletion requires clear written approval before any command is proposed.

**Irreversible Actions Forbidden:** Commands like `git reset --hard`, `git clean -fd`, and `rm -rf` absolutely require explicit authorization with exact command text, impact listing, and confirmation.

## Project Architecture

ACFS comprises five integrated components:

1. **Website Wizard** (`apps/web/`) - Next.js 16 App Router deployment guiding users from laptop setup to configured VPS
2. **Installer** (`install.sh` + `scripts/`) - Bash-based, idempotent, auto-upgrades Ubuntu 22.04+ to 25.10 via sequential releases
3. **Onboarding TUI** (`packages/onboard/`) - Interactive shell tutorial teaching Linux fundamentals and agent workflows
4. **Module Manifest** (`acfs.manifest.yaml`) - Single source of truth for all installed tools, generating website content and installer scripts
5. **ACFS Configs** (`acfs/`) - Shell configurations, tmux settings, and onboard lessons deployed to `~/.acfs/`

## Generated Files Protocol

Files in `scripts/generated/` are auto-generated from the manifest and overwritten during regeneration. Modifications require:

1. Identify generator in `packages/manifest/src/generate.ts`
2. Edit the generator, not output files
3. Run `cd packages/manifest && bun run generate`
4. Validate with `shellcheck scripts/generated/*.sh`

Manual edits to generated files will be lost on next regeneration cycle.

## Toolchain Requirements

**Node/JS:** Use exclusively `bun`. Prohibit `npm`, `yarn`, `pnpm`. Only lockfile: `bun.lock`.

**Target OS:** Ubuntu 25.10 (installer handles auto-upgrade from 22.04+; can skip with `--skip-ubuntu-upgrade` flag).

## Third-Party Tools Installed

**Shell & Terminal:** zsh, oh-my-zsh, powerlevel10k, lsd/eza, atuin, fzf, zoxide, direnv

**Languages:** bun, uv (Python), Rust/cargo, Go

**Dev Tools:** tmux, ripgrep, ast-grep, lazygit, bat

**Coding Agents:** Claude Code, Codex CLI, Gemini CLI

**Cloud:** PostgreSQL 18, Vault, Wrangler, Supabase CLI, Vercel CLI

**Dicklesworthstone Stack (8 tools):**
- ntm (Named Tmux Manager)
- mcp_agent_mail (multi-agent coordination)
- ultimate_bug_scanner (ubs)
- beads_viewer (bv)
- coding_agent_session_search (cass)
- cass_memory_system (cm)
- coding_agent_account_manager (caam)
- simultaneous_launch_button (slb)

## MCP Agent Mail: Multi-Agent Coordination

Agent Mail provides identity management, inbox/outbox, file reservations (leases), and persistent threading.

**Core Flow (Same Repo):**

1. Register identity: `ensure_project` then `register_agent` with absolute repo path
2. Reserve files before editing: `file_reservation_paths(project_key, agent_name, ["src/**"], ttl_seconds=3600, exclusive=true)`
3. Communicate: `send_message(..., thread_id="FEAT-123")`
4. Retrieve: `fetch_inbox`, then `acknowledge_message`

**Fast Reads:** Use `resource://inbox/{Agent}?project=<path>&limit=20` or `resource://thread/{id}?project=<path>&include_bodies=true`

**Macros vs Granular:** Prefer macros (`macro_start_session`, `macro_prepare_thread`, `macro_file_reservation_cycle`, `macro_contact_handshake`) for speed; use granular tools for explicit control.

**Common Issues:** "from_agent not registered" → call `register_agent` with correct `project_key`; `FILE_RESERVATION_CONFLICT` → adjust patterns or wait for lease expiry.

## Issue Tracking with bd (beads)

All tracking uses **bd**; no alternative TODO systems allowed.

**Invariant:** `.beads/` is authoritative and must always commit with code changes.

**Basic Commands:**

```
bd ready --json                    # Find unblocked work
bd create "Title" -t bug -p 0-4    # Create issue (types: bug, feature, task, epic, chore)
bd update bd-42 --status in_progress
bd close bd-42 --reason "Completed"
```

**Agent Workflow:**
1. Check ready work with `bd ready`
2. Claim: `bd update <id> --status in_progress`
3. Implement and test
4. Create dependent issues with `discovered-from:<parent-id>` if needed
5. Close when done
6. Commit `.beads/` in same commit as code

## bv (Beads Viewer) as AI Sidecar

bv is a graph-aware triage engine with precomputed metrics. **Critical:** Use only `--robot-*` flags; bare `bv` launches blocking TUI.

**Scope:** bv handles what to work on (triage, priority, planning). For agent coordination, use MCP Agent Mail instead.

## Session Completion (Landing the Plane)

**Mandatory Workflow:**
1. File issues for remaining work
2. Run quality gates (tests, linters, builds if code changed)
3. Update issue status (close finished work)
4. Push to remote: `git pull --rebase && bd sync && git push && git status`
5. Clean up stashes and prune branches
6. Verify all changes are committed and pushed
7. Provide handoff context

**Critical Rules:**
- Work is NOT complete until `git push` succeeds
- Never stop before pushing (leaves work stranded)
- Never say "ready to push when you are"—YOU must push
- If push fails, resolve and retry

## Code Discipline & Architecture

**Generated Code:** Never manually edit files in `scripts/generated/`. Modify generators instead.

**Backwards Compatibility:** Optimize for clean architecture now, not backwards compatibility. Migrate callers when behavior changes; remove old code.

**File Sprawl:** The bar for adding new files is very high. New files only for genuinely new domains that don't fit existing modules.

**Large Changes:** Break mechanical refactors into smaller, explicit edits with careful diff review.

## Website Development (apps/web)

Next.js 16 App Router with shadcn/ui and Tailwind CSS:

```bash
cd apps/web
bun install
bun run dev        # Development server
bun run build      # Production build
bun run lint       # Lint check
bun run type-check # TypeScript validation
```

**Architecture:** All pages in `app/` directory; state via URL params and localStorage (no backend required).

## Memory System: cass-memory

The procedural memory system stores context for later retrieval:

**Quick Start:** `cm save "context" && cm list && cm show <id>`

**Protocol:** Store session summaries, dependency graphs, and decision logs.

**Key Flags:** `--project`, `--agent`, `--scope`, `--expires`

## Console Output (Installer Scripts)

Progress to stderr (keeping stdout clean for piping):

```bash
echo -e "\033[34m[1/8] Step\033[0m"      # Blue steps
echo -e "\033[90m Details...\033[0m"     # Gray details
echo -e "\033[33m⚠️ Warning\033[0m"      # Yellow
echo -e "\033[31m✖ Error\033[0m"         # Red
echo -e "\033[32m✔ Success\033[0m"       # Green
```

Use `--quiet` flag to suppress progress while preserving errors.

## Installer Testing

```bash
shellcheck install.sh scripts/lib/*.sh  # Local validation
./tests/vm/test_install_ubuntu.sh       # Full Docker integration test
```

---

**Summary:** ACFS integrates website wizard, bash installer, TUI onboarding, manifest-driven configuration, and the Dicklesworthstone Stack of 8 tools for multi-agent coordination, bug scanning, memory, and safety controls—all enforcing strict file deletion policies, generated code immutability, and mandatory remote synchronization before session completion.