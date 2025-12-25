
# Cloud platform tools

install_postgresql() {
    echo -e "\033[34m[Installing] postgresql\033[0m"
    echo -e "\033[90mPostgreSQL 18 database\033[0m"

    # Check if already installed
    if psql --version &> /dev/null; then
        echo -e "\033[32m✓ postgresql is already installed\033[0m"
        return 0
    fi

    # Install the tool
    apt-get update && apt-get install -y postgresql-18

    # Run post-install commands if specified
    

    # Verify installation
    if psql --version &> /dev/null; then
        echo -e "\033[32m✓ postgresql installed successfully\033[0m"
        update_state_checkpoint "postgresql" "completed"
    else
        echo -e "\033[31m✖ postgresql installation failed\033[0m"
        exit 1
    fi
}\n\n
install_vault() {
    echo -e "\033[34m[Installing] vault\033[0m"
    echo -e "\033[90mHashiCorp Vault\033[0m"

    # Check if already installed
    if vault version &> /dev/null; then
        echo -e "\033[32m✓ vault is already installed\033[0m"
        return 0
    fi

    # Install the tool
    echo -e "\033[31m✖ Official installer not implemented for vault\033[0m"
    return 1

    # Run post-install commands if specified
    

    # Verify installation
    if vault version &> /dev/null; then
        echo -e "\033[32m✓ vault installed successfully\033[0m"
        update_state_checkpoint "vault" "completed"
    else
        echo -e "\033[31m✖ vault installation failed\033[0m"
        exit 1
    fi
}\n\n
install_wrangler() {
    echo -e "\033[34m[Installing] wrangler\033[0m"
    echo -e "\033[90mCloudflare Workers CLI\033[0m"

    # Check if already installed
    if wrangler --version &> /dev/null; then
        echo -e "\033[32m✓ wrangler is already installed\033[0m"
        return 0
    fi

    # Install the tool
    bun add -g wrangler

    # Run post-install commands if specified
    

    # Verify installation
    if wrangler --version &> /dev/null; then
        echo -e "\033[32m✓ wrangler installed successfully\033[0m"
        update_state_checkpoint "wrangler" "completed"
    else
        echo -e "\033[31m✖ wrangler installation failed\033[0m"
        exit 1
    fi
}\n\n
install_supabase() {
    echo -e "\033[34m[Installing] supabase\033[0m"
    echo -e "\033[90mSupabase CLI\033[0m"

    # Check if already installed
    if supabase --version &> /dev/null; then
        echo -e "\033[32m✓ supabase is already installed\033[0m"
        return 0
    fi

    # Install the tool
    bun add -g supabase

    # Run post-install commands if specified
    

    # Verify installation
    if supabase --version &> /dev/null; then
        echo -e "\033[32m✓ supabase installed successfully\033[0m"
        update_state_checkpoint "supabase" "completed"
    else
        echo -e "\033[31m✖ supabase installation failed\033[0m"
        exit 1
    fi
}\n\n
install_vercel() {
    echo -e "\033[34m[Installing] vercel\033[0m"
    echo -e "\033[90mVercel CLI\033[0m"

    # Check if already installed
    if vercel --version &> /dev/null; then
        echo -e "\033[32m✓ vercel is already installed\033[0m"
        return 0
    fi

    # Install the tool
    bun add -g vercel

    # Run post-install commands if specified
    

    # Verify installation
    if vercel --version &> /dev/null; then
        echo -e "\033[32m✓ vercel installed successfully\033[0m"
        update_state_checkpoint "vercel" "completed"
    else
        echo -e "\033[31m✖ vercel installation failed\033[0m"
        exit 1
    fi
}

install_cloud_tools() {
    echo -e "\033[34m[Category] Cloud platform tools\033[0m"

    install_postgresql\n    install_vault\n    install_wrangler\n    install_supabase\n    install_vercel

    echo -e "\033[32m✓ cloud tools installation completed\033[0m"
}