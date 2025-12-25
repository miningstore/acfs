
# Modern shell environment

install_zsh() {
    echo -e "\033[34m[Installing] zsh\033[0m"
    echo -e "\033[90mZ shell with advanced features\033[0m"

    # Check if already installed
    if zsh --version &> /dev/null; then
        echo -e "\033[32m✓ zsh is already installed\033[0m"
        return 0
    fi

    # Install the tool
    apt-get update && apt-get install -y zsh

    # Run post-install commands if specified
    

    # Verify installation
    if zsh --version &> /dev/null; then
        echo -e "\033[32m✓ zsh installed successfully\033[0m"
        update_state_checkpoint "zsh" "completed"
    else
        echo -e "\033[31m✖ zsh installation failed\033[0m"
        exit 1
    fi
}\n\n
install_oh_my_zsh() {
    echo -e "\033[34m[Installing] oh-my-zsh\033[0m"
    echo -e "\033[90mFramework for managing Zsh configuration\033[0m"

    # Check if already installed
    if test -d ~/.oh-my-zsh &> /dev/null; then
        echo -e "\033[32m✓ oh-my-zsh is already installed\033[0m"
        return 0
    fi

    # Install the tool
    curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh | bash

    # Run post-install commands if specified
    

    # Verify installation
    if test -d ~/.oh-my-zsh &> /dev/null; then
        echo -e "\033[32m✓ oh-my-zsh installed successfully\033[0m"
        update_state_checkpoint "oh-my-zsh" "completed"
    else
        echo -e "\033[31m✖ oh-my-zsh installation failed\033[0m"
        exit 1
    fi
}\n\n
install_powerlevel10k() {
    echo -e "\033[34m[Installing] powerlevel10k\033[0m"
    echo -e "\033[90mFast and flexible Zsh theme\033[0m"

    # Check if already installed
    if test -d ~/.oh-my-zsh/custom/themes/powerlevel10k &> /dev/null; then
        echo -e "\033[32m✓ powerlevel10k is already installed\033[0m"
        return 0
    fi

    # Install the tool
    git clone https://github.com/romkatv/powerlevel10k.git ~/.oh-my-zsh/custom/themes/powerlevel10k

    # Run post-install commands if specified
    

    # Verify installation
    if test -d ~/.oh-my-zsh/custom/themes/powerlevel10k &> /dev/null; then
        echo -e "\033[32m✓ powerlevel10k installed successfully\033[0m"
        update_state_checkpoint "powerlevel10k" "completed"
    else
        echo -e "\033[31m✖ powerlevel10k installation failed\033[0m"
        exit 1
    fi
}\n\n
install_lsd() {
    echo -e "\033[34m[Installing] lsd\033[0m"
    echo -e "\033[90mModern ls replacement with colors and icons\033[0m"

    # Check if already installed
    if lsd --version &> /dev/null; then
        echo -e "\033[32m✓ lsd is already installed\033[0m"
        return 0
    fi

    # Install the tool
    cargo install lsd

    # Run post-install commands if specified
    

    # Verify installation
    if lsd --version &> /dev/null; then
        echo -e "\033[32m✓ lsd installed successfully\033[0m"
        update_state_checkpoint "lsd" "completed"
    else
        echo -e "\033[31m✖ lsd installation failed\033[0m"
        exit 1
    fi
}\n\n
install_eza() {
    echo -e "\033[34m[Installing] eza\033[0m"
    echo -e "\033[90mModern ls replacement (alternative to lsd)\033[0m"

    # Check if already installed
    if eza --version &> /dev/null; then
        echo -e "\033[32m✓ eza is already installed\033[0m"
        return 0
    fi

    # Install the tool
    cargo install eza

    # Run post-install commands if specified
    

    # Verify installation
    if eza --version &> /dev/null; then
        echo -e "\033[32m✓ eza installed successfully\033[0m"
        update_state_checkpoint "eza" "completed"
    else
        echo -e "\033[31m✖ eza installation failed\033[0m"
        exit 1
    fi
}\n\n
install_atuin() {
    echo -e "\033[34m[Installing] atuin\033[0m"
    echo -e "\033[90mShell history replacement\033[0m"

    # Check if already installed
    if atuin --version &> /dev/null; then
        echo -e "\033[32m✓ atuin is already installed\033[0m"
        return 0
    fi

    # Install the tool
    curl -fsSL https://raw.githubusercontent.com/atuinsh/atuin/main/install.sh | bash

    # Run post-install commands if specified
    

    # Verify installation
    if atuin --version &> /dev/null; then
        echo -e "\033[32m✓ atuin installed successfully\033[0m"
        update_state_checkpoint "atuin" "completed"
    else
        echo -e "\033[31m✖ atuin installation failed\033[0m"
        exit 1
    fi
}\n\n
install_fzf() {
    echo -e "\033[34m[Installing] fzf\033[0m"
    echo -e "\033[90mCommand-line fuzzy finder\033[0m"

    # Check if already installed
    if fzf --version &> /dev/null; then
        echo -e "\033[32m✓ fzf is already installed\033[0m"
        return 0
    fi

    # Install the tool
    git clone https://github.com/junegunn/fzf.git ~/.fzf

    # Run post-install commands if specified
    ~/.fzf/install --all

    # Verify installation
    if fzf --version &> /dev/null; then
        echo -e "\033[32m✓ fzf installed successfully\033[0m"
        update_state_checkpoint "fzf" "completed"
    else
        echo -e "\033[31m✖ fzf installation failed\033[0m"
        exit 1
    fi
}\n\n
install_zoxide() {
    echo -e "\033[34m[Installing] zoxide\033[0m"
    echo -e "\033[90mSmart cd replacement\033[0m"

    # Check if already installed
    if zoxide --version &> /dev/null; then
        echo -e "\033[32m✓ zoxide is already installed\033[0m"
        return 0
    fi

    # Install the tool
    cargo install zoxide

    # Run post-install commands if specified
    

    # Verify installation
    if zoxide --version &> /dev/null; then
        echo -e "\033[32m✓ zoxide installed successfully\033[0m"
        update_state_checkpoint "zoxide" "completed"
    else
        echo -e "\033[31m✖ zoxide installation failed\033[0m"
        exit 1
    fi
}\n\n
install_direnv() {
    echo -e "\033[34m[Installing] direnv\033[0m"
    echo -e "\033[90mEnvironment variable manager\033[0m"

    # Check if already installed
    if direnv --version &> /dev/null; then
        echo -e "\033[32m✓ direnv is already installed\033[0m"
        return 0
    fi

    # Install the tool
    apt-get update && apt-get install -y direnv

    # Run post-install commands if specified
    

    # Verify installation
    if direnv --version &> /dev/null; then
        echo -e "\033[32m✓ direnv installed successfully\033[0m"
        update_state_checkpoint "direnv" "completed"
    else
        echo -e "\033[31m✖ direnv installation failed\033[0m"
        exit 1
    fi
}

install_shell_tools() {
    echo -e "\033[34m[Category] Modern shell environment\033[0m"

    install_zsh\n    install_oh_my_zsh\n    install_powerlevel10k\n    install_lsd\n    install_eza\n    install_atuin\n    install_fzf\n    install_zoxide\n    install_direnv

    echo -e "\033[32m✓ shell tools installation completed\033[0m"
}