
# Development utilities

install_tmux() {
    echo -e "\033[34m[Installing] tmux\033[0m"
    echo -e "\033[90mTerminal multiplexer\033[0m"

    # Check if already installed
    if tmux -V &> /dev/null; then
        echo -e "\033[32m✓ tmux is already installed\033[0m"
        return 0
    fi

    # Install the tool
    apt-get update && apt-get install -y tmux

    # Run post-install commands if specified
    

    # Verify installation
    if tmux -V &> /dev/null; then
        echo -e "\033[32m✓ tmux installed successfully\033[0m"
        update_state_checkpoint "tmux" "completed"
    else
        echo -e "\033[31m✖ tmux installation failed\033[0m"
        exit 1
    fi
}\n\n
install_ripgrep() {
    echo -e "\033[34m[Installing] ripgrep\033[0m"
    echo -e "\033[90mFast text search tool\033[0m"

    # Check if already installed
    if rg --version &> /dev/null; then
        echo -e "\033[32m✓ ripgrep is already installed\033[0m"
        return 0
    fi

    # Install the tool
    apt-get update && apt-get install -y ripgrep

    # Run post-install commands if specified
    

    # Verify installation
    if rg --version &> /dev/null; then
        echo -e "\033[32m✓ ripgrep installed successfully\033[0m"
        update_state_checkpoint "ripgrep" "completed"
    else
        echo -e "\033[31m✖ ripgrep installation failed\033[0m"
        exit 1
    fi
}\n\n
install_ast_grep() {
    echo -e "\033[34m[Installing] ast-grep\033[0m"
    echo -e "\033[90mStructural search and replace tool\033[0m"

    # Check if already installed
    if ast-grep --version &> /dev/null; then
        echo -e "\033[32m✓ ast-grep is already installed\033[0m"
        return 0
    fi

    # Install the tool
    cargo install ast-grep

    # Run post-install commands if specified
    

    # Verify installation
    if ast-grep --version &> /dev/null; then
        echo -e "\033[32m✓ ast-grep installed successfully\033[0m"
        update_state_checkpoint "ast-grep" "completed"
    else
        echo -e "\033[31m✖ ast-grep installation failed\033[0m"
        exit 1
    fi
}\n\n
install_lazygit() {
    echo -e "\033[34m[Installing] lazygit\033[0m"
    echo -e "\033[90mSimple terminal UI for git commands\033[0m"

    # Check if already installed
    if lazygit --version &> /dev/null; then
        echo -e "\033[32m✓ lazygit is already installed\033[0m"
        return 0
    fi

    # Install the tool
    echo -e "\033[31m✖ GitHub release installer not implemented for jesseduffield/lazygit\033[0m"
    return 1

    # Run post-install commands if specified
    

    # Verify installation
    if lazygit --version &> /dev/null; then
        echo -e "\033[32m✓ lazygit installed successfully\033[0m"
        update_state_checkpoint "lazygit" "completed"
    else
        echo -e "\033[31m✖ lazygit installation failed\033[0m"
        exit 1
    fi
}\n\n
install_bat() {
    echo -e "\033[34m[Installing] bat\033[0m"
    echo -e "\033[90mCat clone with syntax highlighting\033[0m"

    # Check if already installed
    if bat --version &> /dev/null; then
        echo -e "\033[32m✓ bat is already installed\033[0m"
        return 0
    fi

    # Install the tool
    apt-get update && apt-get install -y bat

    # Run post-install commands if specified
    

    # Verify installation
    if bat --version &> /dev/null; then
        echo -e "\033[32m✓ bat installed successfully\033[0m"
        update_state_checkpoint "bat" "completed"
    else
        echo -e "\033[31m✖ bat installation failed\033[0m"
        exit 1
    fi
}\n\n
install_neovim() {
    echo -e "\033[34m[Installing] neovim\033[0m"
    echo -e "\033[90mModern Vim-based editor\033[0m"

    # Check if already installed
    if nvim --version &> /dev/null; then
        echo -e "\033[32m✓ neovim is already installed\033[0m"
        return 0
    fi

    # Install the tool
    apt-get update && apt-get install -y neovim

    # Run post-install commands if specified
    

    # Verify installation
    if nvim --version &> /dev/null; then
        echo -e "\033[32m✓ neovim installed successfully\033[0m"
        update_state_checkpoint "neovim" "completed"
    else
        echo -e "\033[31m✖ neovim installation failed\033[0m"
        exit 1
    fi
}

install_dev_tools_tools() {
    echo -e "\033[34m[Category] Development utilities\033[0m"

    install_tmux\n    install_ripgrep\n    install_ast_grep\n    install_lazygit\n    install_bat\n    install_neovim

    echo -e "\033[32m✓ dev_tools tools installation completed\033[0m"
}