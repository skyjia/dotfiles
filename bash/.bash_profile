# Bash login shell configuration
# Loaded for login shells (e.g., ssh login, terminal login)

# Load shared environment (POSIX-compatible)
if [ -f "$HOME/.config/shell/env.sh" ]; then
    . "$HOME/.config/shell/env.sh"
fi

# asdf Java (bash version)
if [ -f "$HOME/.asdf/plugins/java/set-java-home.bash" ]; then
    . "$HOME/.asdf/plugins/java/set-java-home.bash"
fi

# LM Studio CLI (lms)
export PATH="$PATH:$HOME/.lmstudio/bin"

# Atopile CLI
if [ -f "$HOME/Library/Application Support/Code/User/globalStorage/atopile.atopile/uv/env" ]; then
    . "$HOME/Library/Application Support/Code/User/globalStorage/atopile.atopile/uv/env"
fi

# Secure profile (tokens, API keys for login shells)
if [ -f "$HOME/.bash_profile_secure.sh" ]; then
    . "$HOME/.bash_profile_secure.sh"
fi

# Load interactive configuration
if [ -f "$HOME/.bashrc" ]; then
    . "$HOME/.bashrc"
fi
