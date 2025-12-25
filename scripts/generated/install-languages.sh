
# Programming language runtimes

install_bun() {
    echo -e "\033[34m[Installing] bun\033[0m"
    echo -e "\033[90mFast JavaScript runtime and package manager\033[0m"

    # Check if already installed
    if bun --version &> /dev/null; then
        echo -e "\033[32m✓ bun is already installed\033[0m"
        return 0
    fi

    # Install the tool
    curl -fsSL https://bun.sh/install | bash

    # Run post-install commands if specified
    

    # Verify installation
    if bun --version &> /dev/null; then
        echo -e "\033[32m✓ bun installed successfully\033[0m"
        update_state_checkpoint "bun" "completed"
    else
        echo -e "\033[31m✖ bun installation failed\033[0m"
        exit 1
    fi
}\n\n
install_uv() {
    echo -e "\033[34m[Installing] uv\033[0m"
    echo -e "\033[90mFast Python package installer\033[0m"

    # Check if already installed
    if uv --version &> /dev/null; then
        echo -e "\033[32m✓ uv is already installed\033[0m"
        return 0
    fi

    # Install the tool
    curl -fsSL https://astral.sh/uv/install.sh | bash

    # Run post-install commands if specified
    

    # Verify installation
    if uv --version &> /dev/null; then
        echo -e "\033[32m✓ uv installed successfully\033[0m"
        update_state_checkpoint "uv" "completed"
    else
        echo -e "\033[31m✖ uv installation failed\033[0m"
        exit 1
    fi
}\n\n
install_rust() {
    echo -e "\033[34m[Installing] rust\033[0m"
    echo -e "\033[90mRust programming language\033[0m"

    # Check if already installed
    if rustc --version &> /dev/null; then
        echo -e "\033[32m✓ rust is already installed\033[0m"
        return 0
    fi

    # Install the tool
    curl -fsSL https://sh.rustup.rs | bash

    # Run post-install commands if specified
    

    # Verify installation
    if rustc --version &> /dev/null; then
        echo -e "\033[32m✓ rust installed successfully\033[0m"
        update_state_checkpoint "rust" "completed"
    else
        echo -e "\033[31m✖ rust installation failed\033[0m"
        exit 1
    fi
}\n\n
install_go() {
    echo -e "\033[34m[Installing] go\033[0m"
    echo -e "\033[90mGo programming language\033[0m"

    # Check if already installed
    if go version &> /dev/null; then
        echo -e "\033[32m✓ go is already installed\033[0m"
        return 0
    fi

    # Install the tool
    echo -e "\033[31m✖ Official installer not implemented for go\033[0m"
    return 1

    # Run post-install commands if specified
    

    # Verify installation
    if go version &> /dev/null; then
        echo -e "\033[32m✓ go installed successfully\033[0m"
        update_state_checkpoint "go" "completed"
    else
        echo -e "\033[31m✖ go installation failed\033[0m"
        exit 1
    fi
}

install_languages_tools() {
    echo -e "\033[34m[Category] Programming language runtimes\033[0m"

    install_bun\n    install_uv\n    install_rust\n    install_go

    echo -e "\033[32m✓ languages tools installation completed\033[0m"
}