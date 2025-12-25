
# AI coding assistants

install_claude_code() {
    echo -e "\033[34m[Installing] claude-code\033[0m"
    echo -e "\033[90mAnthropic Claude Code CLI\033[0m"

    # Check if already installed
    if claude-code --version &> /dev/null; then
        echo -e "\033[32m✓ claude-code is already installed\033[0m"
        return 0
    fi

    # Install the tool
    npm install -g @anthropic-ai/claude-code

    # Run post-install commands if specified
    

    # Verify installation
    if claude-code --version &> /dev/null; then
        echo -e "\033[32m✓ claude-code installed successfully\033[0m"
        update_state_checkpoint "claude-code" "completed"
    else
        echo -e "\033[31m✖ claude-code installation failed\033[0m"
        exit 1
    fi
}\n\n
install_codex_cli() {
    echo -e "\033[34m[Installing] codex-cli\033[0m"
    echo -e "\033[90mOpenAI Codex CLI\033[0m"

    # Check if already installed
    if codex --version &> /dev/null; then
        echo -e "\033[32m✓ codex-cli is already installed\033[0m"
        return 0
    fi

    # Install the tool
    npm install -g codex-cli

    # Run post-install commands if specified
    

    # Verify installation
    if codex --version &> /dev/null; then
        echo -e "\033[32m✓ codex-cli installed successfully\033[0m"
        update_state_checkpoint "codex-cli" "completed"
    else
        echo -e "\033[31m✖ codex-cli installation failed\033[0m"
        exit 1
    fi
}\n\n
install_gemini_cli() {
    echo -e "\033[34m[Installing] gemini-cli\033[0m"
    echo -e "\033[90mGoogle Gemini CLI\033[0m"

    # Check if already installed
    if gemini --version &> /dev/null; then
        echo -e "\033[32m✓ gemini-cli is already installed\033[0m"
        return 0
    fi

    # Install the tool
    npm install -g gemini-cli

    # Run post-install commands if specified
    

    # Verify installation
    if gemini --version &> /dev/null; then
        echo -e "\033[32m✓ gemini-cli installed successfully\033[0m"
        update_state_checkpoint "gemini-cli" "completed"
    else
        echo -e "\033[31m✖ gemini-cli installation failed\033[0m"
        exit 1
    fi
}

install_coding_agents_tools() {
    echo -e "\033[34m[Category] AI coding assistants\033[0m"

    install_claude_code\n    install_codex_cli\n    install_gemini_cli

    echo -e "\033[32m✓ coding_agents tools installation completed\033[0m"
}